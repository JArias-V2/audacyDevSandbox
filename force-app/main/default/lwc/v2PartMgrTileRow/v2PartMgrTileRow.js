import { LightningElement, api, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { getRecord } from 'lightning/uiRecordApi';
import LightningConfirm from 'lightning/confirm';
import { refreshApex } from '@salesforce/apex';

const PART_FIELDS = [
    'Internal_Participant__c.Participant_Notes__c',
];

export default class V2_PartMgr_Tile_Row extends NavigationMixin(LightningElement) {
    @api participant;
    @api partindex;
    @track accountUrl;
    @track participantUrl;
    @track showNotes = false;
    editNotesModalActive = false;
    get externalIcon() {
        //console.log('DVP', JSON.stringify(this.participant));
        return (this.participant?.participantType == 'External - Lead') ? 'action:new_lead' : 'action:add_contact';
    }

    @wire(getRecord, { recordId: '$participant.participantId', fields: PART_FIELDS })
    record;

    get notes() {
        return this.record.data.fields.Participant_Notes__c.value;
    }

    get concatTitleAcc() {
        let result = this.participant.Title || '';
        if (result && this.participant.accountName) {
            result += ', ';
        }

        if (this.participant.accountName)
            result += this.participant.accountName;

        return result;
    }
    connectedCallback() {
        this.participantRecordPage = {
            type: 'standard__recordPage',
            attributes: {
                recordId: this.participant.parentId,
                objectApiName: this.participant.accountName === 'Forbes' ? 'User' : 'Contact',
                actionName: 'view'
            }
        };

        if (this[NavigationMixin.GenerateUrl](this.participantRecordPage)) {
            this[NavigationMixin.GenerateUrl](this.participantRecordPage).then(url => {
                this.participantUrl = url;
            });
        }
    }

    async removeParticipant() {
        if (this.notes && this.notes.length > 0) {
            const result = await LightningConfirm.open({
                label: 'Are you you sure?',
                message: 'The participant\'s saved notes will be deleted. Are you sure you want to proceed? ',
                theme: 'error'
            });
            if (result) {
                const removeParticipantEvent = new CustomEvent('participantremoved', { detail: this.participant });
                this.dispatchEvent(removeParticipantEvent);
            }
        }
        else {
            const removeParticipantEvent = new CustomEvent('participantremoved', { detail: this.participant });
            this.dispatchEvent(removeParticipantEvent);
        }
    }

    addParticipant() {
        //console.log("TEST", JSON.stringify(this.participant));
        const addParticipantEvent = new CustomEvent('participantadded', { detail: this.participant });
        this.dispatchEvent(addParticipantEvent);
    }

    showInternalParticipantEdition() {
        this.editNotesModalActive = true;
        /*this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.participant.participantId,
                objectApiName: 'Internal_Participant__c',
                actionName: 'edit'
            }
        });*/
    }

    showNotesValue() {
        this.showNotes = true;
    }

    hideNotesValue() {
        this.showNotes = false;
    }


    handleEditNotesModalClose(e) {
        refreshApex(this.record);
        this.editNotesModalActive = false;
    }
}