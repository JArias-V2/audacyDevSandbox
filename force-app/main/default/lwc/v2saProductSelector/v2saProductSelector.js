import { LightningElement, api, track } from 'lwc';

export default class V2SAProductSelector extends LightningElement {

    @api recordId;
    @track recordAdd;
    @api objectApiName;
    @api
    availableActions = [];

    handleNewLineItem(event) {
        this.recordAdd = event.detail;
        console.log("1", this.recordAdd.OLIId)
        console.log("2", JSON.stringify(this.recordAdd.OLIs))
        console.log("3", this.recordAdd.Market)
        this.template.querySelector('c-v2sa-line-items')?.handleNewLineItem(this.recordAdd.OLIId, this.recordAdd.OLIs, this.recordAdd.Market);
    }
}