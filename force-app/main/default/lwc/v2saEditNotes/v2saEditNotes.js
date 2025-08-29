import { LightningElement, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class V2saEditNotes extends LightningElement {
    _participant
    @api
    get participant() {
        return this._participant;
    }
    set participant(e) {

        this._participant = e;
        console.log("DVP2", JSON.stringify(e))
    };
    objectApiName = 'Internal_Participant__c';
    autosaveLabel = 'Last saved: ' + new Date().toLocaleString();
    searchThrottlingTimeout;
    submitFlag = false;

    handleClose() {
        this.dispatchEvent(new CustomEvent('modalclosed', { detail: this.participant }));
    }

    handleSubmit(event) {
        event.preventDefault();       // stop the form from submitting
        this.submitFlag = true;
        this.template.querySelector('lightning-record-edit-form').submit();
    }


    handleChange(event) {
        let notes = event.detail.id;
        this.autosaveLabel = '* Draft Version';
        // Apply search throttling (prevents search if user is still typing)
        if (this.searchThrottlingTimeout) {
            clearTimeout(this.searchThrottlingTimeout);
        }
        // eslint-disable-next-line @lwc/lwc/no-async-operation
        this.searchThrottlingTimeout = setTimeout(() => {
            this.template.querySelector('lightning-record-edit-form').submit();
            this.searchThrottlingTimeout = null;
        },
            30000
        );
    }
    handleSuccess(event) {
        console.log("Edit Notes: Meeting Participant Notes updated successfully", this.searchThrottlingTimeout)
        this.autosaveLabel = 'Last saved: ' + new Date().toLocaleString();
        const toastEvent = new ShowToastEvent({ title: 'Success', message: 'Meeting Participant Notes updated successfully', variant: 'success' });
        this.dispatchEvent(toastEvent);
        this.submitFlag && this.handleClose();
    }
    connectedCallback() {
        this.stylesCss = document.createElement('style');
        this.stylesCss.id = 'opsLwcCssId';
        this.stylesCss.innerText = 'lightning-input-field textarea.slds-textarea { height: 20vh; !important}';

        document.body.appendChild(this.stylesCss);

    }
    disconnectedCallback() {
        if (this.stylesCss) {
            document.body.removeChild(this.stylesCss);
            console.log('LWC CLOSED2')
        }
    }
}