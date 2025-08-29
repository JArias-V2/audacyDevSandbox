import { LightningElement, track, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import apexSearch from '@salesforce/apex/V2_PartMgr.searchByText';
import addParticipant from '@salesforce/apex/V2_PartMgr.addParticipantFromLightning';
import removeParticipant from '@salesforce/apex/V2_PartMgr.removeParticipantFromLightning';
import getPicklistOptions from '@salesforce/apex/V2_PartMgr.getPickListForSearch';
import getDataByPicklist from '@salesforce/apex/V2_PartMgr.getParticipantCandidatePicklist';
import { getRecord } from 'lightning/uiRecordApi';


export default class V2PartMgrMain extends LightningElement {
    @track meetingRecord;
    @track error;

    // Use alerts instead of toast to notify user
    @api notifyViaAlerts = false;
    @api recordId;
    @track initialSelection = [];
    //@track errors = [];
    @track selected = [];
    @track showViewAll = false;
    @track picklistValue = 'Meeting Participants';
    @track picklistOptions = [];
    @track modalActive = false;
    @track searchTerm = '';
    @track viaPicklist = false;
    @track partCounter = '0';

    @wire(getRecord, { recordId: '$recordId', fields: ['Meeting_Summary__c.OwnerId'] })
    wiredAccount({ error, data }) {
        if (data) {
            this.meetingRecord = data;
            this.picklistValue = 'Meeting Participants';
            this.searchByPicklist();
            this.refreshPicklistOptions();
        } else if (error) {
            this.error = error;
        }
    }

    refreshPicklistOptions() {
        let params = { meetingSummaryID: this.recordId };
        getPicklistOptions(params)
            .then(results => {
                //console.log('getPicklistOptions', JSON.stringify(results));
                this.picklistOptions = results;
                this.searchByPicklist();
            })
            .catch(error => {
                this.notifyUser('Picklist Error', 'An error occured while searching for options in participants types picklist.', 'error');
                // eslint-disable-next-line no-console
                console.error('Picklist Error', JSON.stringify(error));
                //this.errors = [error];
            });
    }

    connectedCallback() {
        // initialize component
        this.refreshPicklistOptions();
    }

    removeParticipant(event) {
        let participant = event.detail;

        let partW = [{
            objPrefix: participant.parentId.substring(0, 3),
            participantId: participant.participantId,
            parentId: participant.parentId,
            participantType: participant.participantType,
            meetingSummaryId: this.recordId
        }];
        console.log('Removing', partW);

        let partWfy = JSON.stringify(partW);
        let params = { participant: partWfy };

        removeParticipant(params)
            .then(result => {
                if (result) {
                    this.notifyUser('Remove Error', result, 'error');
                }

                console.error('Remove Success', JSON.stringify(result));
                eval("$A.get('e.force:refreshView').fire();");
                this.searchByPicklist();
            })
            .catch(error => {

                this.notifyUser('Remove Error', 'An error occured while removing the participant.', 'error');
                // eslint-disable-next-line no-console
                console.error('Remove error', JSON.stringify(error));
            });
    }

    addNewParticipant(event) {
        let participant = event.detail;

        //delete record from index
        //this.selected.splice(data.index, 1);

        //let newPart = {...data.participant, isSelected: true};
        //insert participant at the top
        //this.selected.unshift(newPart);              

        let partW = [{
            objPrefix: participant.parentId.substring(0, 3),
            participantId: participant.participantId,
            parentId: participant.parentId,
            participantType: participant.participantType,
            meetingSummaryId: this.recordId
        }];

        let partWfy = JSON.stringify(partW);
        let params = { participant: partWfy };

        addParticipant(params)
            .then(result => {
                console.log('addParticipant', JSON.stringify(result));
                partW[0].participantId = result;
                this.template.querySelector('c-v2-layover-screen')?.participantAddedCallback(partW[0]);
                //this.picklistValue = 'Meeting Participants';
                this.searchByPicklist();
            })
            .catch(error => {
                this.notifyUser('Add Error', 'An error occured while adding the participant.', 'error');
                // eslint-disable-next-line no-console
                console.error('Add error', JSON.stringify(error));
                //this.errors = [error];
            });
    }

    searchByPicklist() {
        let params = { textToSearch: this.picklistValue, meetingSummaryID: this.recordId, isViewAll: false };

        getDataByPicklist(params)
            .then(results => {
                //console.log('getDataByPicklist', JSON.stringify(results));
                if (this.picklistValue === 'Meeting Participants') {
                    let plusSign = results.ShowViewAll ? '+' : '';
                    this.partCounter = results.Candidates.length.toString() + plusSign;
                }

                this.showViewAll = results.ShowViewAll;
                this.selected = results.Candidates;
            })
            .catch(error => {
                this.notifyUser('Picklist Error', 'An error occured while searching participants and candidates through picklist option.', 'error');
                // eslint-disable-next-line no-console
                console.error('Picklist Error', JSON.stringify(error));
            });
    }

    handlePicklistChange(event) {
        this.template.querySelector('c-v2-util-lookup').clearSearchTerm();
        this.picklistValue = event.detail.value;
        this.searchByPicklist();
    }

    handleViewAllLookup() {
        this.viaPicklist = false;
        this.modalActive = true;
    }

    handleViewAllTiles() {
        this.viaPicklist = true;
        this.modalActive = true;
    }

    handleSearch(event) {
        let ids = [];
        this.selected.forEach(candidate => ids.push(candidate.participantId));
        this.searchTerm = event.detail.searchTerm;
        let params = { searchTerm: event.detail.searchTerm, selectedIds: ids, meetingSummaryID: this.recordId };
        apexSearch(params)
            .then(results => {
                //console.log('Lookup result', JSON.stringify(results));
                this.template.querySelector('c-v2-util-lookup').setSearchResults(results);
            })
            .catch(error => {
                this.notifyUser('Lookup Error', 'An error occured while searching with the lookup field.', 'error');
                // eslint-disable-next-line no-console
                console.error('Lookup error', JSON.stringify(error));
            });
    }

    handleSelectionChange = (event) => {
        let participant = event.detail.value;

        let partW = [{
            objPrefix: participant.parentId.substring(0, 3),
            participantId: participant.participantId,
            parentId: participant.parentId,
            participantType: participant.participantType,
            meetingSummaryId: this.recordId
        }];

        let partWfy = JSON.stringify(partW);
        let params = { participant: partWfy };

        addParticipant(params)
            .then(() => {
                this.picklistValue = 'Meeting Participants';
                this.searchByPicklist();
                this.modalActive = false;
            })
            .catch(error => {
                this.notifyUser('Lookup Error', 'An error occured while saving the participant.', 'error');
                // eslint-disable-next-line no-console
                console.error('Lookup error', JSON.stringify(error));
            });
    }

    notifyUser(title, message, variant) {
        if (this.notifyViaAlerts) {
            // Notify via alert
            // eslint-disable-next-line no-alert
            alert(`${title}\n${message}`);
        } else {
            // Notify via toast
            const toastEvent = new ShowToastEvent({ title, message, variant });
            this.dispatchEvent(toastEvent);
        }
    }

    handleModalClose() {
        this.modalActive = false;
    }
}