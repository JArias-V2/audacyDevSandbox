import { LightningElement, api } from 'lwc';

export default class extends LightningElement {
    @api participant;
    @api viapicklist;


    toggleParticipant(event){
        if(event.target.checked){
            this.dispatchEvent(new CustomEvent('participantadded', {detail:this.participant}));
        }else {
            this.dispatchEvent(new CustomEvent('participantremoved', {detail:this.participant}));
        }
       
    }

    handleParticipantNameClick(){
        let obj = {value: this.participant};
        this.dispatchEvent(new CustomEvent('selectedparticipant', {detail:obj}));
    }
}