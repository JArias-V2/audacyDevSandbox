public without sharing class V2SA_PrimaryCampaignOLIButtonController {
    @TestVisible private static final String NO_CAMPAIGN_ERROR = 'A Primary Advisr Campaign is required. Please create and build a new Campaign before selecting the sync button.';
   
    @AuraEnabled(cacheable=false)
    public static String doLogic(String opportunityId) {
        V2SA_AdvisrEventTriggerHandler handler = new V2SA_AdvisrEventTriggerHandler();

        List<Advisr_Campaign__c> advisrCampaign = [SELECT Advisr_Campaign_Id__c FROM Advisr_Campaign__c WHERE Advisr_Campaign_Is_Primary__c = TRUE AND Opportunity__c = :opportunityId];
        if(advisrCampaign.size() == 0) {
            return V2SA_PrimaryCampaignOLIButtonController.NO_CAMPAIGN_ERROR;
        }

        return handler.primaryCampaignOLIUpdates(new Set<String>{advisrCampaign.get(0).Advisr_Campaign_Id__c});
    }
}