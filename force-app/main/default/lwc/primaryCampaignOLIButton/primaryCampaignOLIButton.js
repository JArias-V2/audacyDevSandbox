import { LightningElement, api, wire} from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';
import doLogic from '@salesforce/apex/V2SA_PrimaryCampaignOLIButtonController.doLogic';
import { CurrentPageReference } from 'lightning/navigation';

export default class PrimaryCampaignOLIButton extends LightningElement {
    _recordId;
    pageRef;

    isSyncing = false;
    @api recordPage;

    @wire(CurrentPageReference)
    setCurrentPageReference(pageRef) {
        this.pageRef = pageRef;
        console.log(this.pageRef);

        if(this.isRecordPage()) {
            this.isSyncing = false;
            return;
        }

        if(this._recordId != undefined)
            this.syncAdvisr();
    }

    isRecordPage() {
        return this.pageRef && this.pageRef.type === 'standard__recordPage';
    }

    @api set recordId(value) {
        this._recordId = value;
        
        if(this.isRecordPage()) {
            this.isSyncing = false;
            return;
        }

        if(this.pageRef != undefined)
            this.syncAdvisr();
    }

    get recordId() {
        return this._recordId;
    }

    syncAdvisr() {
        this.isSyncing = true;
        doLogic({opportunityId: this._recordId})
        .then(result => {
            this.isSyncing = false;
            this.showToast(result);
            this.dispatchEvent(new CloseActionScreenEvent());
            
            if(result == null || result == undefined)
                window.location = '/' + this._recordId;
        })
        .catch(error => {
            console.error(error);
            this.isSyncing = false;
            this.showToast(error.body.message);
            this.dispatchEvent(new CloseActionScreenEvent());
        });
    }

    showToast(message) {
        let toastMessage = '';
        let toastVariant = '';

        if(message == null || message == undefined) {
            toastMessage = 'Opportunity Line Item Update Success';
            toastVariant = 'success'
        } else {
            toastMessage = message;
            toastVariant = 'error';
        }

        const event = new ShowToastEvent({
            title: 'Opportunity Line Item Update',
            variant: toastVariant,
            mode: 'sticky',
            message: toastMessage
        });

        this.dispatchEvent(event);
    }
}