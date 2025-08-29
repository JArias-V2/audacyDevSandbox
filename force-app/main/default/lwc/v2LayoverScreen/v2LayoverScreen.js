/*eslint-env jquery*/

import { LightningElement, api, track } from 'lwc';
import lookupViewAllSearch from '@salesforce/apex/V2_PartMgr.getTextSearchPartWrappersByOffset';
import getDataByPicklist from '@salesforce/apex/V2_PartMgr.getParticipantCandidatePicklist';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import jquery from '@salesforce/resourceUrl/jQuery224';
import { loadScript } from 'lightning/platformResourceLoader';

export default class V2LayoverScreen extends LightningElement {
    @api viapicklist;
    @api picklistvalue;
    @api searchterm;
    @api recordid;
    @track candidatesList = [];
    @track offset = 0;
    @track contactsQueried = false;
    @api
    participantAddedCallback(participant) {
        this.template.querySelector('c-v2-layover-table').participantAddedCallback(participant);
    }

    loadCandidatesByText(self) {
        let queryLimit = Math.ceil(self.template.querySelector('.slds-modal__content').clientHeight / 28) + 1;

        if (!self.viapicklist) {
            let params = {
                searchTerm: self.searchterm, meetingSummaryID: self.recordid, offset: self.offset, queryLimit: queryLimit,
                contactsQueried: self.contactsQueried
            };

            lookupViewAllSearch(params)
                .then(results => {
                    console.log(results);
                    self.offset = results.offset;
                    self.contactsQueried = results.contactsQueried;
                    results.Candidates.forEach(part => {
                        if (part.participantType === 'Internal') {
                            part.icon = 'standard:user';
                        }
                        else if (part.participantType === 'External - Contact') {
                            part.icon = 'standard:contact';

                        }
                        else if (part.participantType === 'External - Lead') {
                            part.icon = 'standard:lead';

                        }
                        self.candidatesList.push(part);
                    });
                    self.template.querySelector('c-v2-layover-table').refreshData([...self.candidatesList]);
                })
                .catch(error => {
                    self.notifyUser('Lookup Error', 'An error occured while doing view all operation of lookup field.', 'error');
                    // eslint-disable-next-line no-console
                    console.error('Lookup error', JSON.stringify(error));
                });
        }
    }


    connectedCallback() {
        Promise.all([
            loadScript(this, jquery),
        ]).then(() => {
            let self = this;
            this.candidatesList = [];
            this.loadCandidatesByText(self);

            $(self.template.querySelector('.slds-modal__content')).scroll(function () {
                if ($(this).scrollTop() === ($(this)[0].scrollHeight - $(this).innerHeight())) {
                    self.loadCandidatesByText(self);
                }
            });
        })
            .catch(() => {
                this.notifyUser('Error loading jquery', 'An error occured while loading jquery library.', 'error')
            });

        //do initial query
        if (this.viapicklist) {
            let params = { textToSearch: this.picklistvalue, meetingSummaryID: this.recordid, isViewAll: true };

            getDataByPicklist(params)
                .then(results => {
                    results?.Candidates?.forEach(part => {
                        if (part.participantType === 'Internal') {
                            part.icon = 'standard:user';
                        }
                        else if (part.participantType === 'External - Contact') {
                            part.icon = 'standard:contact';

                        }
                        else if (part.participantType === 'External - Lead') {
                            part.icon = 'standard:lead';

                        }
                    });
                    this.template.querySelector('c-v2-layover-table').refreshData([...results.Candidates]);
                    this.candidatesList = results.Candidates;
                })
                .catch(error => {
                    this.notifyUser('Picklist Error', 'An error occured while searching all participants and candidates through picklist option.', 'error');
                    // eslint-disable-next-line no-console
                    console.error('Picklist Error', JSON.stringify(error));
                });
        }
    }

    notifyUser(title, message, variant) {
        // Notify via toast
        const toastEvent = new ShowToastEvent({ title, message, variant });
        this.dispatchEvent(toastEvent);
    }

    handleSelectedParticipant(event) {
        this.dispatchEvent(new CustomEvent('selectedparticipant', { detail: event.detail }));
    }

    closeModal() {
        this.dispatchEvent(new CustomEvent('modalclosed'));
    }

    sendEventAddedParticipant(event) {
        this.dispatchEvent(new CustomEvent('participantadded', { detail: event.detail }));
    }

    sendEventRemovedParticipant(event) {
        this.dispatchEvent(new CustomEvent('participantremoved', { detail: event.detail }));
    }
}