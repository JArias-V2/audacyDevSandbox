/**
 * @description Handler class for V2SA_OpportunitySplitTrigger trigger, created as part of trigger handler pattern.
 * @Date 1 September 2025
 */
public without sharing class V2SA_OpportunitySplitTriggerHandler {
    
    public static Set<Id> alreadyExecutedBefore = new Set<Id> ();
    public static Set<Id> alreadyExecutedAfter = new Set<Id> ();
    public static Set<Id> opportunityIds = new Set<Id>();
    
    public static void afterUpdate(List<OpportunitySplit> opptySplits, Map<Id, OpportunitySplit> mapOldValuesById){
        List<OpportunitySplit> opportunitySplits = [
            SELECT 
                Id,
                SplitOwnerId,
                SplitPercentage
                FROM OpportunitySplit
                WHERE Id IN :opptySplits
        ];
        NamedCredential namedCredential = [
			SELECT 
				DeveloperName, 
				Endpoint 
			FROM NamedCredential 
			WHERE DeveloperName = 'Boostr_Legacy'
			LIMIT 1];
        V2SA_OpportunitySplitTriggerHelper triggerHelper = new V2SA_OpportunitySplitTriggerHelper();
        for(OpportunitySplit split : opportunitySplits){
            
            if(split.SplitOwnerId != mapOldValuesById.get(split.Id).SplitOwnerId ||
            split.SplitPercentage != mapOldValuesById.get(split.Id).SplitPercentage){
                opportunityIds.add(split.OpportunityId);
            }
        }
        
        Map<Id,Opportunity> opptysMap = new Map<Id,Opportunity>([                
                SELECT 
                    Id,
                    Boostr_Deal_Id__c
                    FROM Opportunity
                    WHERE Id IN :opportunityIds]);
        for(OpportunitySplit oppSplit : opportunitySplits){
            if(opptysMap.containsKey(oppSplit.OpportunityId)){
                Opportunity parentOpp = opptysMap.get(oppSplit.OpportunityId);
                if(parentOpp.Boostr_Deal_Id__c != null && String.isNotEmpty(parentOpp.Boostr_Deal_Id__c)){
                    triggerHelper.sendSplitToBoostr(oppSplit, namedCredential);
                }
            }
        }
    }
}