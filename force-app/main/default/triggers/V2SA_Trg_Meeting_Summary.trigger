/**
*  Single trigger on Meeting_Summary__c to cover all situations and have control over execution order
*  Uses V2SA_Trg_Meeting_Summary class as part of trigger handler pattern.
*  Created by: V2 Strategic Advisors
*  Created date: 2017/09/27
*  Updates:
*  V2SA - 2017/09/27 - Created Trigger
*/

trigger V2SA_Trg_Meeting_Summary on Meeting_Summary__c (after delete, after insert, after undelete, after update, before delete, before insert, before update) {
	// list of fields, for which we can run trigger if they are changed      
 
 	Map<Id, Meeting_Summary__c> mapNewTSForExecute = new Map<Id, Meeting_Summary__c> ();
    Map<Id, Meeting_Summary__c> mapOldTSForExecute = new Map<Id, Meeting_Summary__c> ();
   
    Set<String> setOfFields = new Set<String> {
        'Primary_Agency_Contact__c', 'Primary_Advertiser_Contact__c', 'OwnerId', 'Lead__c'
    };
    
   
    if (!V2SA_Util.needToRunTrigger(setOfFields, mapNewTSForExecute, mapOldTSForExecute, V2SA_Trg_Internal_Participant.alreadyExecutedBefore, V2SA_Trg_Internal_Participant.alreadyExecutedAfter)) {
       return;
    }
    
    System.debug('*** mapNewTSForExecute --> ' + mapNewTSForExecute);
    System.debug('*** mapOldTSForExecute --> ' + mapOldTSForExecute);

    
    if (Trigger.isBefore) {
        if (Trigger.isInsert) {
            V2SA_Trg_Meeting_Summary.BeforeInsert(Trigger.new);
        }
        if (Trigger.isUpdate) {
            V2SA_Trg_Meeting_Summary.BeforeUpdate(mapNewTSForExecute, mapOldTSForExecute);
        }
        if (Trigger.isDelete) {
            V2SA_Trg_Meeting_Summary.BeforeDelete(mapOldTSForExecute);
        }
    } else if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            V2SA_Trg_Meeting_Summary.AfterInsert(mapNewTSForExecute);
        }
        if (Trigger.isUpdate) {
            V2SA_Trg_Meeting_Summary.AfterUpdate(mapNewTSForExecute, mapOldTSForExecute);
        }
        if (Trigger.isDelete) {
            V2SA_Trg_Meeting_Summary.AfterDelete(mapOldTSForExecute);
        }
        if (Trigger.isUndelete) {
          V2SA_Trg_Meeting_Summary.AfterUnDelete(mapOldTSForExecute);
        }
    }
}