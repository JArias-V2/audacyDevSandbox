/**
 *  Single trigger on Internal_Participant__c to cover all situations and have control over execution order
 *  Uses V2SA_Trg_Internal_Participant class as part of trigger handler pattern.
 *  Created by: V2 Strategic Advisors
 *  Created date: 2019/02/25
 *  Updates: 
 */
trigger V2SA_Trg_Internal_Participant on Internal_Participant__c (after delete, after insert, after undelete, after update, before delete, before insert, before update) {
  	Map<Id, Internal_Participant__c> mapNewTSForExecute = new Map<Id, Internal_Participant__c> ();
    Map<Id, Internal_Participant__c> mapOldTSForExecute = new Map<Id, Internal_Participant__c> ();
   
    // fields (API names) actively being monitored for updates. Any field expected to cause a full trigger run MUST be added to this set.
    Set<String> setOfFields = new Set<String> {
        'Meeting_Owner__c','Participant_Notes__c'
    };
        
    if (!V2SA_Util.needToRunTrigger(setOfFields, mapNewTSForExecute, mapOldTSForExecute, V2SA_Trg_Internal_Participant.alreadyExecutedBefore, V2SA_Trg_Internal_Participant.alreadyExecutedAfter)) {
       return;
    }
    
    if (Trigger.isBefore) {
        if (Trigger.isInsert) {
            V2SA_Trg_Internal_Participant.BeforeInsert(Trigger.new);
        }
        if (Trigger.isUpdate) {
            V2SA_Trg_Internal_Participant.BeforeUpdate(mapNewTSForExecute, mapOldTSForExecute);
        }
        if (Trigger.isDelete) {
            V2SA_Trg_Internal_Participant.BeforeDelete(mapOldTSForExecute);
        }
    } else if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            V2SA_Trg_Internal_Participant.AfterInsert(mapNewTSForExecute);
        }
        if (Trigger.isUpdate) {
            V2SA_Trg_Internal_Participant.AfterUpdate(mapNewTSForExecute, mapOldTSForExecute);
        }
        if (Trigger.isDelete) {
            // Uncomment when functionality is added
            //V2SA_Trg_Internal_Participant.AfterDelete(mapOldTSForExecute);
        }
        if (Trigger.isUndelete) {
            // Uncomment when functionality is added
            //V2SA_Trg_Internal_Participant.AfterUnDelete(mapOldTSForExecute);
        }
    }
}