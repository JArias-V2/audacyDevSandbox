import { LightningElement, api, track } from 'lwc';

export default class V2LayoverTable extends LightningElement {
    @track candidatesList;
    @api viapicklist;

    @api
    refreshData(candidates) {
        this.candidatesList = candidates;
    }
    @api
    participantAddedCallback(participant) {
        this.candidatesList.forEach(e => {
            if (e && (e.parentId === participant.parentId)) {
                e.participantId = participant.participantId;
                e.isSelected = true;
            }
        });
    }

    handleSelectedParticipant(event) {
        this.dispatchEvent(new CustomEvent('selectedparticipant', { detail: event.detail }));
    }

    sendEventAddedParticipant(event) {
        this.dispatchEvent(new CustomEvent('participantadded', { detail: event.detail }));
    }

    sendEventRemovedParticipant(event) {
        this.dispatchEvent(new CustomEvent('participantremoved', { detail: event.detail }));
    }
}