import { LightningElement, api, wire, track } from 'lwc';
import { refreshApex } from "@salesforce/apex";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

import findListPBEsBasedOnFilters from '@salesforce/apex/V2SAProductCatalogController.findListPBEsBasedOnFilters';
import getMarketNames from '@salesforce/apex/V2SAProductCatalogController.getMarketNames';
import getStationCallLetters from '@salesforce/apex/V2SAProductCatalogController.getStationCallLetters';
import getOLIsByMarket from '@salesforce/apex/V2SAProductCatalogController.getOLIsByMarket';
import getDefaultMarket from '@salesforce/apex/V2SAProductCatalogController.getDefaultMarket';
import totalNumberOfRowstoLoadMax from '@salesforce/apex/V2SAProductCatalogController.totalNumberOfRowstoLoadMax';

import { getPicklistValues } from "lightning/uiObjectInfoApi";
import PRODUCT2_FAMILY_FIELD from "@salesforce/schema/Product2.Family";

const columns = [
    {
        type: 'button-icon',
        initialWidth: 40,
        typeAttributes:
        {
            iconName: 'utility:new',
            name: 'new',
            iconClass: 'slds-icon_small',
            value: 'new',
            disabled: false,
            variant: 'bare'
        }
    },
    { 
        label: 'Line Item', 
        fieldName: 'ProductName', 
        sortable: true,
        cellAttributes: { alignment: 'left' }, 
    },
    { 
        label: 'Market', 
        initialWidth: 180,
        fieldName: 'MarketName',
        sortable: true,
        cellAttributes: { alignment: 'left' }, 
    },
    { 
        label: 'Line Item Type', 
        initialWidth: 180,
        fieldName: 'Family', 
        sortable: true,
        cellAttributes: { alignment: 'left' },
    },
    { 
        label: 'Station Name', 
        initialWidth: 180,
        fieldName: 'StationCallLetters', 
        sortable: true,
        cellAttributes: { alignment: 'left' },
    },
    { 
        label: 'Line Item Description', 
        fieldName: 'ProductDescription', 
        sortable: true,
        cellAttributes: { alignment: 'left' },
    },
];


export default class ProductCatalog extends LightningElement {
    @track data = [];
    searchable = [];
    market = null;
    previousMarket = 0;
    station = null;
    family = null;
    productName = "";
    searchAllValue;

    columns = columns;
    @track sortBy;
    @track sortDirection;
    fieldName;
    directionSort;

    doneTypingInterval = 0;
    marketPickListValues;
    stationPickListValues;
    familyPickListValues;
    @api oppId;

    totalNumberOfRows; // stop the infinite load after this threshold count
    // offSetCount to send to apex to get the subsequent result. 0 in offSetCount signifies for the initial load of records on component load.
    offSetCount = 0;
    loadMoreStatus;
    targetDatatable; // capture the loadmore event to fetch data and stop infinite loading
 


    @wire(getPicklistValues, {
        recordTypeId: "012000000000000AAA",
        fieldApiName: PRODUCT2_FAMILY_FIELD
    })
    familyPickLists({ error, data }) {
        if (error) {
            console.error("error", error);
        } else if (data) {
            this.familyPickListValues = [
                { label: "Line Item Type", value: null },
                ...data.values
            ];
        }
    }  

    @wire(getMarketNames)
    marketPickList({ error, data }) {
        if (data) {
            const cleanData = [];
            data.forEach(element => {
                let market = {};
                market.label = element.Name;
                market.value = element.Id;
                cleanData.push(market);
            });
            this.marketPickListValues = [
                { label: "Market", value: null },
                ...cleanData
            ];
        } else {
            console.error("error", error);
        }
    }

    @wire(getStationCallLetters, { MarketId : '$market'})
    stationPicklist({error, data}) {
        if (data) {
            const cleanData = [];
            data.forEach(element => {
                let station = {};
                station.label = element.Call_Letters__c;
                station.value = element.Id;
                cleanData.push(station);
            });
            this.stationPickListValues = [
                { label: "Station", value: null },
                ...cleanData
            ];
        } else {
            console.error("error", error);
        }
    }

    totalRecordMax(){
        return totalNumberOfRowstoLoadMax({OppId : this.oppId, ProductName: this.productName,  StationName: this.station,  MarketName: this.market,  ProductFamily: this.family})
        .then( result => {
            this.totalNumberOfRows = result;
        })
        .catch( error => {
            console.log(error);
        })
    }

    connectedCallback() {
        this.findDefaultMarket();
    }

    loadData(){
        return findListPBEsBasedOnFilters({OppId : this.oppId, ProductName: this.productName,  StationName: this.station,  MarketName: this.market,  ProductFamily: this.family, OffSet: this.offSetCount, FieldNameToOrder: this.fieldName, OrderDirection: this.directionSort})
        .then( result => {
            const cleanData = [];
            result = JSON.parse(JSON.stringify(result));

            result.forEach(element => {
                let OLI = {};
                OLI.Id = element.Id;
                OLI.ProductName = element.Product2.Name;
                OLI.ProductId = element.Product2Id;
                element.Product2.Description ? OLI.ProductDescription = element.Product2.Description : OLI.ProductDescription = "";

                if (element.Product2.Market__r) {
                    OLI.MarketName = element.Product2.Market__r.Name;
                    OLI.MarketId = element.Product2.Market__c;
                } else {
                    OLI.MarketId = '';
                    OLI.MarketName = '';
                }

                if (element.Product2.Station__r) {
                    OLI.Station = element.Product2.Station__c;
                    OLI.StationCallLetters = element.Product2.Station__r.Call_Letters__c;
                } else {
                    OLI.StationCallLetters = '';
                }

                OLI.Family = element.Product2.Family;
                cleanData.push(OLI);
                        
            });
            let tempData = [...this.data, ...cleanData];
            // let tempData = this.data;
            const ids = tempData.map(o => o.Id);
            this.data = tempData.filter(({Id}, index) => !ids.includes(Id, index + 1));

            this.error = undefined;
            this.loadMoreStatus = '';

            if (this.targetDatatable && this.data.length >= this.totalNumberOfRows) {
                //stop Infinite Loading when threshold is reached
                this.targetDatatable.enableInfiniteLoading = false;
            }

            //Disable a spinner to signal that data has been loaded
            if (this.targetDatatable) 
                this.targetDatatable.isLoading = false;

        })
        .catch( error => {
            this.error = error;
            this.data = undefined;
        });
    }

    findDefaultMarket() {
        getDefaultMarket()
        .then( result => {
            this.market = result;
            this.resetData()
            this.loadData();
        })
        .catch( error => {
            console.error(error);
        })
    }

    loadMoreData(event) {
        event.preventDefault();
       /// increase the offset count by 20 on every loadmore event
       this.offSetCount = this.offSetCount + 20;
       //Display a spinner to signal that data is being loaded
       event.target.isLoading = true;
       //Set the onloadmore event taraget to make it visible to imperative call response to apex.
       this.targetDatatable = event.target;
       // Get new set of records and append to this.data
       this.isOffSet = true;
       this.loadData();

    }

    handleChange(event) {
        this[event.target.name] = event.target.value;
        if (event.target.name == "market") {
            if (this.market != this.previousMarket) {
                this.station = null;
                this.previousMarket = this.market;
            }
        }
        this.resetData();
    }

    handleKeyUp(event) {
        clearTimeout(this.typingTimer);
        let value = event.target.value;
        let name = event.target.name;

        this.typingTimer = setTimeout(() => {
            this[name] = value;
        }, this.doneTypingInterval);
    }

    handleSearchAll(event) {
        this.searchAllValue = event.target.value;
        this.searchAll();
    }

    searchAll() {
        let searchStr = this.searchAllValue.toLowerCase();
        if (searchStr.length >= 0) {
            this.productName = searchStr;
            this.resetData();
        } else {
            this.productName = null;
            this.resetData();
        }
    }

    doSort(event) {
        this.sortBy = event.detail.fieldName;
        this.sortDirection = event.detail.sortDirection;
        this.sortData(this.sortBy, this.sortDirection)
    }

    sortData(fieldname, direction) {
        switch (fieldname) {
            case 'ProductName':
                this.fieldName = 'Product2.Name';
                break;
            case 'MarketName':
                this.fieldName = 'Product2.Market__r.Name';
                break;
            case 'StationCallLetters':
                this.fieldName = 'Product2.Station__r.Call_Letters__c';
                break;
            case 'Family':
                this.fieldName = 'Product2.Family';
                break;
            case 'ProductDescription':
                this.fieldName = 'Product2.Description';
                break;
            default:
                this.fieldName = null;
                break;
        }
        this.directionSort = direction;
        this.resetData();
    }

    callRowAction(event) {

        const pricebookEntryId = event.detail.row.Id;

        let result = {};
        let Oli = this.data.find(item => item.Id == pricebookEntryId);
        result.OLIId = Oli.ProductId;
        result.Market = Oli.MarketId;
        result.OLIs = [];

        getOLIsByMarket({MarketId: result.Market,OppId: this.oppId})
        .then( data => {
            data.forEach(element => {
                let unfilteredOLI = {};
                unfilteredOLI.ProductName = element.Product2.Name;
                unfilteredOLI.ProductId = element.Product2Id;
                
                if (element.Product2.Market__r) {
                    unfilteredOLI.MarketName = element.Product2.Market__r.Name;
                    unfilteredOLI.MarketId = element.Product2.Market__c;
                } else {
                    OLunfilteredOLII.MarketId = '';
                    unfilteredOLI.MarketName = '';
                }
                result.OLIs.push(unfilteredOLI);
            });
            const recordToAdd = new CustomEvent("sendrecordtoadd", {
                detail: result});
    
            this.dispatchEvent(recordToAdd);
            
        })
        .catch( error =>{
            console.error(error);
        })
    }

    resetData() {
        this.data = [];
        if (this.targetDatatable) {
            this.targetDatatable.enableInfiniteLoading = true;
        }
        this.offSetCount = 0;
        this.totalRecordMax();
        this.loadData();
    }

    get datatableHeight() {
        if (this.data && this.data.length > 7) {
            return 'height: 150px;overflow-y: scroll;';
        } else {
            return '';
        }
    }
}