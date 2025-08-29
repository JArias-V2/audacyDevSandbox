/* eslint-disable no-eval */
import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getLineItems from '@salesforce/apex/V2SALineItemsController.getLineItems';
import saveLineItems from '@salesforce/apex/V2SALineItemsController.saveLineItems';
import recalculateRevenueCodeMapping from '@salesforce/apex/V2SALineItemsController.recalculateRevenueCodeMapping';
import { FlowNavigationNextEvent, FlowNavigationFinishEvent } from "lightning/flowSupport";

export default class V2SALineItems extends LightningElement {

    maxProductNumber = 0;
    _oppId;
    hasBeenModified = false;
    isLoading = false;
    showErrorsPopover = false;
    popoverErrors = [];
    currentDate = '';
    @api objectApiName;
    @api
    availableActions = [];

    get isNewOpportunityMode() {
        return this.objectApiName !== 'Opportunity'
    }

    @api
    get oppId() {
        return this._oppId;
    }
    set oppId(e) {
        this._oppId = e;
        if (!e) return;
        console.log("SET - oppId", e);
        this.getLineItemsService(e);
    }
    get noSavedLineItems() {
        let flag = false;
        if (this.lineItemsData) {
            this.lineItemsData.forEach((el) => {
                if (el.IsNew === false) {
                    flag = true;
                }
            })
        }
        return !flag || this.hasBeenModified;
    }

    sortBy = '';
    isSortAsc = true;

    @track lineItemsData;

    get isDataEmpty() {
        return this.lineItemsData && this.lineItemsData.length === 0
    }
    /* @track lineItemsData = [
        {
            Id: "4343566",
            ProductId: "2idgrdsge",
            ProductLabel: "WJZ-FM (Baltimore) - Radio",
            ProductOptions: [{
                label: "--None--",
                value: ""
            }, {
                label: "WJZ-FM (Baltimore) - Radio",
                value: "2idgrdsge"
            },
            {
                label: "3",
                value: "3idgrdsge"
            }],
            RevenueCode: "2",
            RevenueCodeOptions: [
                {
                    label: "DIG O&O",
                    value: "1"
                },
                {
                    label: "Events 1",
                    value: "2"
                }
            ],
            StartDate: "2022-01-01",
            EndDate: "2023-01-01",
            Budget: 1500.50,
            Description: "Morning Drive test 123",
            IsNew: false
        }, {
            Id: this.maxProductNumber.toString(),
            ProductId: "4idgrdsge",
            ProductLabel: "WJZ-FM (Dallas) - Radio2",
            ProductOptions: [{
                label: "--None--",
                value: ""
            }, {
                label: "WJZ-FM (Dallas) - Radio 2",
                value: "4idgrdsge"
            },
            {
                label: "5",
                value: "5idgrdsge"
            }],
            RevenueCode: "1",
            RevenueCodeOptions: [
                {
                    label: "DIG O&O",
                    value: "1"
                },
                {
                    label: "Events",
                    value: "2"
                }
            ],
            StartDate: "2022-02-02",
            EndDate: "2023-02-02",
            Budget: 2500.50,
            Description: "Morning Drive test 456",
            IsNew: true,
            IsEditedCell_Actions: "edited-cell",
            IsEditedCell_ProductId: "edited-cell",
            IsEditedCell_RevenueCode: "edited-cell",
            IsEditedCell_StartDate: "edited-cell",
            IsEditedCell_EndDate: "edited-cell",
            IsEditedCell_Budget: "edited-cell",
            IsEditedCell_Description: "edited-cell",
        }
    ]; */

    @api
    handleNewLineItem(oliId, oliOptions, market) {
        console.log("NEW PRODUCT - 0", JSON.stringify(oliOptions))
        this.maxProductNumber++;
        let newRow = {
            Id: this.maxProductNumber.toString(),
            ProductId: oliId,
            ProductLabel: oliOptions.length > 0 ? oliOptions.filter((e) => { return e.ProductId === oliId })[0].ProductName : '',
            ProductOptions: oliOptions.length > 0 ? oliOptions.map(({ ProductId, ProductName }) => ({ label: ProductName, value: ProductId })) : [],
            IsNew: true,
            IsEditedCell_Actions: "edited-cell",
            IsEditedCell_ProductId: "edited-cell",
            IsEditedCell_RevenueCode: "edited-cell",
            IsEditedCell_StartDate: "edited-cell",
            IsEditedCell_EndDate: "edited-cell",
            IsEditedCell_Budget: "edited-cell",
            IsEditedCell_Description: "edited-cell"
        };
        this.lineItemsData = [...this.lineItemsData, newRow];
        this.recalculateRevenueCode(this.lineItemsData.filter((e) => { return e.Id === this.maxProductNumber.toString() })[0]);
        console.log("NEW PRODUCT - " + market, JSON.stringify(this.lineItemsData))
        this.hasBeenModified = true;
    }


    handleCellChange(ev) {
        if (!ev.target.dataset || !ev.target.dataset.id || !ev.target.dataset.key) return;

        this.lineItemsData.forEach((el) => {
            if (el.Id === ev.target.dataset.id) {
                if (ev.target.type === 'checkbox')
                    el[ev.target.dataset.key] = ev.target.checked;
                else if (ev.target.type === 'number') {
                    el[ev.target.dataset.key] = ev.target.value = Math.round(ev.target.value * 100) / 100;
                    ev.currentTarget.reportValidity();
                }
                else
                    el[ev.target.dataset.key] = ev.target.value;
                el['IsEditedCell_' + ev.target.dataset.key] = 'edited-cell';
                this.hasBeenModified = true;
                if (ev.target.dataset.key === 'ProductId') {
                    el.ProductLabel = el.ProductOptions.length > 0 ? el.ProductOptions.filter((e) => { return e.value === el.ProductId })[0].label : '';
                    this.recalculateRevenueCode(el);
                }
            }
        })
        console.log("CELL UPDATE", JSON.stringify(this.lineItemsData))
    }

    handleCloneProduct(ev) {
        if (!ev.currentTarget.dataset || !ev.currentTarget.dataset.id) return;

        let c = JSON.parse(JSON.stringify(this.lineItemsData.filter((el) => {
            return el.Id === ev.currentTarget.dataset.id;
        })[0]));
        if (!c) return;

        this.maxProductNumber++;
        c.Id = this.maxProductNumber.toString()
        c.IsEditedCell_Actions = c.IsEditedCell_ProductId = c.IsEditedCell_RevenueCode = c.IsEditedCell_StartDate = c.IsEditedCell_EndDate = c.IsEditedCell_Budget = c.IsEditedCell_Description = "edited-cell";
        c.IsNew = true;
        //Code to fill default the Revenue Code when there's only 1 option.
        c.RevenueCode = '';
        let valuesNotEmpty = c.RevenueCodeOptions.filter((e) => { return e.value !== '' });
        console.log("handleCloneProduct", JSON.stringify(valuesNotEmpty))
        if (valuesNotEmpty && valuesNotEmpty.length === 1) c.RevenueCode = valuesNotEmpty[0]?.value;

        this.lineItemsData = [
            ...this.lineItemsData, c
        ]
        this.hasBeenModified = true;
    }

    handleDeleteProduct(ev) {
        ev.preventDefault();
        if (!ev.currentTarget.dataset || !ev.currentTarget.dataset.id) return;

        this.lineItemsData = this.lineItemsData.filter((el) => {
            return el.Id !== ev.currentTarget.dataset.id;
        })
        this.hasBeenModified = true;
    }

    validateFields() {
        this.popoverErrors = [];
        let flag = true;
        this.template.querySelectorAll('lightning-input-field').forEach(element => {
            if (!element.reportValidity()) flag = false;
        });
        this.template.querySelectorAll('lightning-input').forEach(element => {
            if (!element.reportValidity()) {
                this.popoverErrors.push(this.getErrorMessage(element));
                flag = false;
            }
        });
        this.template.querySelectorAll('lightning-combobox').forEach(element => {
            if (!element.reportValidity()) {
                this.popoverErrors.push(this.getErrorMessage(element));
                flag = false;
            }
        });
        if (this.popoverErrors && this.popoverErrors.length > 0) this.showErrorsPopover = true;
        console.log("ERROR - ", this.popoverErrors)
        return flag;

        //DISPLAY MESSAGE
    }

    getErrorMessage(e) {
        /*        console.log("ERROR3", e.getAttribute("data-id"));
               console.log("ERROR33", e.getAttribute("data-key")); */
        let errors = [];
        this.lineItemsData.forEach((el) => {
            if (el.Id === e.getAttribute("data-id")) {
                if (e.getAttribute("data-key") === 'ProductId') {
                    if (el.ProductId === "" || el.ProductId === null || el.ProductId === undefined) {
                        errors.push('The Line Item field is required');
                    }
                    else errors.push('Invalid Line Item value');
                }
                else if (e.getAttribute("data-key") === 'RevenueCode') {
                    if (el.RevenueCode === "" || el.RevenueCode === null || el.RevenueCode === undefined) {
                        errors.push('The Revenue Code field is required');
                    }
                    else errors.push('Invalid Revenue Code value');
                }
                else if (e.getAttribute("data-key") === 'StartDate') {
                    if (el.StartDate === "" || el.StartDate === null || el.StartDate === undefined) {
                        errors.push('The Start Date field is required');
                    }
                    else {
                        if (el.StartDate < this.currentDate) errors.push('The Start Date must be today or later');
                        else errors.push('Invalid Start Date value');
                    }
                }
                else if (e.getAttribute("data-key") === 'EndDate') {
                    if (el.EndDate === "" || el.EndDate === null || el.EndDate === undefined) {
                        errors.push('The End Date field is required');
                    }
                    else {
                        if (el.EndDate < el.StartDate) errors.push('The End Date must be after the Start Date');
                        else errors.push('Invalid End Date value');
                    }
                }
                else if (e.getAttribute("data-key") === 'Budget') {
                    if (el.Budget === null || el.Budget === undefined || el.Budget.toString() === "") {
                        errors.push('The Budget field is required');
                    }
                    else {
                        if (el.Budget <= 1) errors.push('The Budget value must be greater than 0')
                        else errors.push('Invalid Budget value');
                    }
                }
            }
        })
        return errors;
    }

    handleSave() {
        if (!this.validateFields()) {
            return;
        }
        this.isLoading = true;
        console.log("saveLineItems-OK - 0", JSON.stringify(this.lineItemsData))
        saveLineItems({ oppId: this.oppId, dataStr: JSON.stringify(this.lineItemsData) })
            .then(() => {
                this.fireToastNotification("Records saved successfully", "", "success");
                console.log("saveLineItems-OK")
                this.isLoading = false;
                this.handleReset();
                eval("$A.get('e.force:refreshView').fire();");
            })
            .catch((error) => {
                console.error("b", error)
                this.fireToastNotification("Error", error.body.message, "error");
                this.isLoading = false;
            });
    }

    handleReset() {
        this.isLoading = false;
        this.maxProductNumber = 0;
        this.hasBeenModified = false;
        this.getLineItemsService(this.oppId, true);
        this.template.querySelectorAll('th.slds-is-sortable').forEach(element => {
            element.classList.remove('slds-is-sorted');
            element.classList.remove('slds-is-sorted_asc');
            element.classList.remove('slds-is-sorted_desc');
        });
    }

    getLineItemsService(recordId, isReset) {
        this.isLoading = true;
        getLineItems({ oppId: recordId })
            .then((result) => {
                this.lineItemsData = result;
                console.log("getLineItems-OK", result)
                this.isLoading = false;
                if (isReset) Promise.resolve().then(() => { this.validateFields(); });
            })
            .catch((error) => {
                console.error("b", error)
                this.fireToastNotification("Error", error.body.message, "error");
                this.isLoading = false;
            });
    }


    fireToastNotification(title, message, type) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: type,
        });
        this.dispatchEvent(evt);
    }

    recalculateRevenueCode(el) {
        el.RevenueCodeOptions = [{ label: '--None--', value: '' }];
        el.RevenueCode = '';
        console.log('recalculateRevenueCode ', JSON.stringify(el));
        recalculateRevenueCodeMapping({ productId: el.ProductId })
            .then((result) => {
                console.log('recalculateRevenueCode 2', result);
                if (result) {
                    el.RevenueCodeOptions = result;
                    let valuesNotEmpty = result.filter((e) => { return e.value !== '' });
                    if (valuesNotEmpty && valuesNotEmpty.length === 1) el.RevenueCode = valuesNotEmpty[0]?.value;
                }
            })
            .catch((error) => {
                console.error("b", error)
                this.fireToastNotification("Error", error.body.message, "error");
                this.isLoading = false;
            });
    }
    closePopover() {
        this.showErrorsPopover = false;
        console.log('Closing Popover');
    }

    handleSort(ev) {
        if (!ev.currentTarget.dataset || !ev.currentTarget.dataset.key || !this.lineItemsData || !this.lineItemsData.length) return;
        console.log('handleSort', ev.currentTarget.dataset.key);

        if (ev.currentTarget.dataset.key === this.sortBy) {
            this.isSortAsc = !this.isSortAsc;
        }
        else {
            this.isSortAsc = true;
            this.sortBy = ev.currentTarget.dataset.key;
        }


        this.template.querySelectorAll('th.slds-is-sortable').forEach(element => {
            element.classList.remove('slds-is-sorted');
            element.classList.remove('slds-is-sorted_asc');
            element.classList.remove('slds-is-sorted_desc');
        });

        if (!this.isSortAsc) {
            ev.currentTarget.classList.add('slds-is-sorted', 'slds-is-sorted_asc');
        }
        else {
            ev.currentTarget.classList.add('slds-is-sorted', 'slds-is-sorted_desc');
        }
        /*  console.log('handleSort2', this.isSortAsc);
         console.log('handleSort3', this.sortBy);
         console.log('handleSort4', ev.currentTarget.dataset.key); */

        this.lineItemsData.sort((a, b) => {
            console.log('handleSort5', typeof a[ev.currentTarget.dataset.key]);
            let nameA = a[ev.currentTarget.dataset.key];
            let nameB = b[ev.currentTarget.dataset.key];
            if (nameA && nameB && typeof nameA !== 'number') {
                nameA = nameA.toUpperCase(); // ignore upper and lowercase
                nameB = nameB.toUpperCase(); // ignore upper and lowercase
            }
            if (nameA === nameB) {
                return 0;
            }
            if (nameA === undefined || nameA === null || nameA === '') {
                return -1;
            }
            if (nameA < nameB) {
                return -1;
            }
            if (nameA > nameB) {
                return 1;
            }
            return 0;
        });
        if (!this.isSortAsc) this.lineItemsData.reverse();

    }

    handleModalFinish() {
        console.log('FLOW FINISH', JSON.stringify(this.availableActions));
        if (this.availableActions.find(action => action === 'NEXT')) {
            const navigateNextEvent = new FlowNavigationNextEvent();
            this.dispatchEvent(navigateNextEvent);
        } else if (this.availableActions.find(action => action === 'FINISH')) {
            const navigateFinishEvent = new FlowNavigationFinishEvent();
            this.dispatchEvent(navigateFinishEvent);
        }
    }

    connectedCallback() {
        let d = new Date();
        d.setHours(0, 0, 0, 0);
        this.currentDate = d.toISOString();
        console.log('connectedCallback- DATE', this.currentDate);

        this.stylesCss = document.createElement('style');
        this.stylesCss.id = 'opsLwcCssId';
        this.stylesCss.innerText = '.ops-grid lightning-helptext[lightning-input_input],.ops-grid lightning-helptext[lightning-combobox_combobox]{display: none}' +
            'table.ops-grid .slds-form-element__help { display: none;} ' +
            'flowruntime-lwc-body {padding:0 !important} ';


        console.log('CONNECTED CALLBACK RECORD ID 2', this.objectApiName);
        if (this.isNewOpportunityMode) {
            this.stylesCss.innerText = this.stylesCss.innerText +
                '.slds-modal__container {width: 90% !important;max-width: 90% !important;} ' +  
                'c-v2sa-line-items div[lightning-basecombobox_basecombobox] {max-height:310px !important;} '+ 
                'flowruntime-flow[flowruntime-flow_flow-host] {max-height: none !important;}' + 
                'c-v2-s-a-product-catalog div.cmp-dataTable {min-height: 120px;}';
        }
        document.body.appendChild(this.stylesCss);

        console.log('CONNECTED CALLBACK RECORD ID ', this.oppId);
    }

    disconnectedCallback() {
        if (this.stylesCss) {
            document.body.removeChild(this.stylesCss);
            console.log('LWC CLOSED2')
        }
    }
}