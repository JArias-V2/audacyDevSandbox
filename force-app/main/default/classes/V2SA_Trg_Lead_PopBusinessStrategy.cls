/**
 * 
 * @description Helper class for populating Business Strategy fields associated with Lead after conversion
 * @author v2analyst@v2sa.com
 * @created 2015-12-17
 * Updates:
*/

public class V2SA_Trg_Lead_PopBusinessStrategy {
    
    
    /**
    *
    * @description method set Opportunity and Account field on Business Strategy associated with Lead after conversion
    * @param Map<Id, Lead> mapOldLeadsById
    * @param Map<Id, Lead> mapNewLeadsById
    * @return none
    *
    */
    
    public void populateBusinessStrategyFieldsAfterLeadConversion(Map<Id, Lead> mapOldLeadsById, Map<Id, Lead> mapNewLeadsById){
    	set<Id> setConvertedLeadIds = new set<Id>();
    	map<Id, Id> mapOpportunityIdByConvertedLeadId = new map<Id,Id>();
    	map<Id, Id> mapAccountIdByConvertedLeadId = new map<Id,Id>();
    	for(Id leadId : mapNewLeadsById.keySet()){
			//lead is converted; 
			if(!mapOldLeadsById.get(leadId).isConverted 
				&& mapNewLeadsById.get(leadId).isConverted){
				setConvertedLeadIds.add(leadId);
				mapOpportunityIdByConvertedLeadId.put(leadId, mapNewLeadsById.get(leadId).ConvertedOpportunityId);
				mapAccountIdByConvertedLeadId.put(leadId, mapNewLeadsById.get(leadId).ConvertedAccountId);
			}
		}
		//list Business Strategies associated with converted Leads
    	list<Business_Strategy__c> listBusinessStartegiesForUpd = [SELECT Id
																		  ,Opportunity__c
																		  ,Account__c
																		  ,Leads__c
																	 FROM Business_Strategy__c
																	WHERE Leads__c IN :setConvertedLeadIds];
																	
		for(Business_Strategy__c businessStrategy : listBusinessStartegiesForUpd){
			businessStrategy.Opportunity__c = mapOpportunityIdByConvertedLeadId.get(businessStrategy.Leads__c);
			businessStrategy.Account__c = mapAccountIdByConvertedLeadId.get(businessStrategy.Leads__c);
		}

    	update listBusinessStartegiesForUpd;
    }
    
}