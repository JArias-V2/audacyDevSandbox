/**
 * @description Handler class for V2SA_OpportunitySplitTrigger trigger, created as part of trigger handler pattern.
 * @Date 1 September 2025
 */
public without sharing class V2SA_OpportunitySplitTriggerHandler {
    
    public static Set<Id> alreadyExecutedBefore = new Set<Id> ();
    public static Set<Id> alreadyExecutedAfter = new Set<Id> ();
    
    public static void afterUpdate(Map<Id, OpportunitySplit> mapNewValuesById, Map<Id, OpportunitySplit> mapOldValuesById){
        if (mapOldValuesById.isEmpty()) {
            return;
        }

        Set<Id> opportunityIds = new Set<Id>();

        for(Id splitId : mapOldValuesById.keySet()){
            opportunityIds.add(mapNewValuesById.get(splitId).OpportunityId);
        }
        
        Map<Id,Opportunity> opptysWithBoostrIdMap = new Map<Id,Opportunity>([                
                SELECT Id, Boostr_Deal_Id__c
                FROM Opportunity
                WHERE Id IN :opportunityIds AND Boostr_Deal_Id__c != null]);

        if (opptysWithBoostrIdMap.isEmpty()) {
            return;
        }

        NamedCredential namedCredential = [
			SELECT 
				DeveloperName, 
				Endpoint 
			FROM NamedCredential 
			WHERE DeveloperName = 'Boostr_Legacy'
			LIMIT 1];
        V2SA_OpportunitySplitTriggerHelper triggerHelper = new V2SA_OpportunitySplitTriggerHelper();
        for(Id splitId : mapOldValuesById.keySet()){
            OpportunitySplit changedSplit = mapNewValuesById.get(splitId);
            if(opptysWithBoostrIdMap.containsKey(changedSplit.OpportunityId)){
                triggerHelper.sendSplitToBoostr(changedSplit, namedCredential);
            }
        }
    }
}