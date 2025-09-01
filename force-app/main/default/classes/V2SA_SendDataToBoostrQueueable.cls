/**
 * @description Queueable Class to execute callouts sending data to Boostr.
 */
public without sharing class V2SA_SendDataToBoostrQueueable implements Queueable, Database.AllowsCallouts{
    private Opportunity opportunity;
    private List<OpportunityLineItem> olis;
    private List<OpportunitySplit> opptySplits;
    private Id advertiserDirectAgencyId;
    private String primaryAdvisorCampaignLink;
    private Boolean isSendingFullOpportunityData = false;
    private Boolean isSendingStageChange = false;
    private Boolean isSendingSplitUpdate = false;
    private String integrationAction;
    private NamedCredential namedCredential;
    private OpportunitySplit opportunitySplit;
    
    /**
     * @description Constructor for sending the Opportunity to Boostr
     */
    public V2SA_SendDataToBoostrQueueable(Opportunity opportunity, List<OpportunityLineItem> olis, List<OpportunitySplit> opptySplits, Id advertiserDirectAgencyId, String primaryAdvisorCampaignLink, NamedCredential namedCredential){
        this.opportunity = opportunity;
        this.advertiserDirectAgencyId = advertiserDirectAgencyId;
        this.olis = olis;
        this.opptySplits = opptySplits;
        this.primaryAdvisorCampaignLink = primaryAdvisorCampaignLink;
        this.isSendingFullOpportunityData = true;
        this.integrationAction = 'Send Opportunity';
        this.namedCredential = namedCredential;
    }
    
    /**
     * @description Constructor for sending the Account to Boostr
     */
    public V2SA_SendDataToBoostrQueueable(Opportunity opportunity, Id advertiserDirectAgencyId, NamedCredential namedCredential){
        this.opportunity = opportunity;
        this.advertiserDirectAgencyId = advertiserDirectAgencyId;
        this.integrationAction = 'Send Account';
        this.namedCredential = namedCredential;
    }
    
    /**
     * @description Constructor for sending the Stage Name of the Opportunity to Boostr
     */
    public V2SA_SendDataToBoostrQueueable(Opportunity opportunity, NamedCredential namedCredential){
        this.opportunity = opportunity;
        this.isSendingStageChange = true;
        this.integrationAction = 'Send Stage';
        this.namedCredential = namedCredential;
    }
    
    public V2SA_SendDataToBoostrQueueable(OpportunitySplit opportunitySplit, NamedCredential namedCredential){
        this.opportunitySplit = opportunitySplit;
        this.integrationAction = 'Send Opportunity Split';
        this.namedCredential = namedCredential;
        this.isSendingSplitUpdate = true;
    }
    /**
     * Sends Opportunity data to Boostr, depending on the Opportunity fields that were updated.
     * @param context the context of executioin for the Queueable class
     */
    public void execute(QueueableContext context){
        Integration_Log__c log = new Integration_Log__c(
            Target_System__c = 'Boostr',
        Apex_Class_Name__c = V2SA_SendDataToBoostrQueueable.class.getName(),
        Integration_Action__c = integrationAction
            );
        
        Opportunity opportunityToUpdate;
        if (isSendingFullOpportunityData){
            opportunityToUpdate = new Opportunity(
                Id = opportunity.Id,
            Boostr_Sync_Status__c = 'Failed',
            Last_Boostr_Sync__c = System.now()
                );
        }
        
        try {
            String body = composeRequestBody();
            
            httpRequest httpRequest = new httpRequest();
            httpRequest.setEndpoint('callout:Boostr_Legacy');
            httpRequest.setHeader('Content-Type', 'application/json');
            httpRequest.setMethod('POST');
            httpRequest.setBody(body);
            
            HttpResponse httpResponse = new Http().send(httpRequest);
            
            log.Input__c = body;
            log.Endpoint__c = namedCredential.EndPoint;
            log.Output__c = httpResponse.getBody();
            log.Status_Code__c = httpResponse.getStatusCode();
            
            if(httpResponse.getStatusCode() == 200) {
                log.Succeeded__c = true;
                
                if(opportunityToUpdate != null){
                    opportunityToUpdate.Boostr_Sync_Status__c = 'Succeeded';
                }
            }
            
        } catch (Exception ex) {
            log.Output__c = ex.getTypeName() + ': ' + ex.getMessage();
        }finally {
            if(opportunityToUpdate != null){
                update opportunityToUpdate;
            }
            
            insert log;
        }
    }
    
    /**
     * @description Compose the JSON body of an HTTP request, depending on the type of Integration.
     * @return String with the body.
     */
    private String composeRequestBody(){
        JSONGenerator gen = JSON.createGenerator(true);
        
        if(isSendingStageChange){
            gen.writeStartObject();
            gen.writeStringField('Opportunity ID', opportunity.Id);
            gen.writeStringField('Boostr Deal ID', opportunity.Boostr_Deal_Id__c);
            gen.writeStringField('Stage Name', opportunity.StageName);
            gen.writeEndObject();
        }else if(isSendingSplitUpdate){
            gen.writeStartObject();
            gen.writeStringField('Opportunity ID', opportunitySplit.OpportunityId);
            gen.writeStringField('Opportunity Split ID', opportunitySplit.Id);
            gen.writeStringField('Split Owner ID', opportunitySplit.SplitOwnerId);
            gen.writeNumberField('Split Percentage', opportunitySplit.SplitPercentage);
            gen.writeEndObject();
        }else{
            gen.writeStartObject();
            gen.writeStringField('Opportunity ID', opportunity.Id);
            
            if(opportunity.AccountId != null && String.isNotEmpty(opportunity.AccountId)){
                gen.writeStringField('Advertiser', opportunity.AccountId);
            }
            if(opportunity.Agency__c == null){
                gen.writeNullField('Agency');
            }else{
                gen.writeStringField('Agency', opportunity.Agency__c);
            }
            if(advertiserDirectAgencyId == null){
                gen.writeNullField('Direct-Advertiser Agency');
            }else{
                gen.writeStringField('Direct-Advertiser Agency', advertiserDirectAgencyId);
            }
            if(isSendingFullOpportunityData
                && opportunity.Owner.Home_Market__c != null
            && String.isNotEmpty(opportunity.Owner.Home_Market__c)){
                gen.writeStringField('AE Home Market', opportunity.Owner.Home_Market__c);
            }
            if(isSendingFullOpportunityData
                && opportunity.Owner.Name != null
            && String.isNotEmpty(opportunity.Owner.Name)){
                gen.writeStringField('Account Executive', opportunity.Owner.Name);
            }
            
            if(isSendingFullOpportunityData
                && opportunity.Advertiser_Click_Through_Link__c != null
            && String.isNotEmpty(opportunity.Advertiser_Click_Through_Link__c)){
                gen.writeStringField('Advertiser Click through Link', opportunity.Advertiser_Click_Through_Link__c);
            }
            if(isSendingFullOpportunityData
                && opportunity.Apply_15_Agency_Commission__c != null
            && String.isNotEmpty(opportunity.Apply_15_Agency_Commission__c)){
                gen.writeStringField('Apply 15 Agency Commission', opportunity.Apply_15_Agency_Commission__c);
            }
            if(isSendingFullOpportunityData && opportunity.Date_of_Request__c != null){
                gen.writeDateTimeField('Date of Request', opportunity.Date_of_Request__c);
            }
            if(isSendingFullOpportunityData && opportunity.Plan_due_date__c != null){
                gen.writeDateField('Plan due date', opportunity.Plan_due_date__c);
            }
            if(isSendingFullOpportunityData && opportunity.Brand__c != null){
                gen.writeStringField('Brand', opportunity.Brand__c);
            }
            if(isSendingFullOpportunityData && opportunity.Brand_Category__c != null){
                gen.writeStringField('Brand Category', opportunity.Brand_Category__c);
            }
            if(isSendingFullOpportunityData && opportunity.Digital_Campaign_Start_Date__c != null){
                gen.writeDateField('Digital Campaign Start Date', opportunity.Digital_Campaign_Start_Date__c);
            }
            if(isSendingFullOpportunityData && opportunity.Digital_Campaign_End_Date__c != null){
                gen.writeDateField('Digital Campaign End Date', opportunity.Digital_Campaign_End_Date__c);
            }
            if(isSendingFullOpportunityData && opportunity.CloseDate != null){
                gen.writeDateField('Close Date', opportunity.CloseDate);
            }
            if(isSendingFullOpportunityData && opportunity.Amount != null){
                gen.writeNumberField('Total Net Budget for entire campaign', opportunity.Amount);
            }
            if(isSendingFullOpportunityData && opportunity.Primary_Goal_of_Campaign__c != null && String.isNotEmpty(opportunity.Primary_Goal_of_Campaign__c)){
                gen.writeStringField('Primary Goal of Campaign', opportunity.Primary_Goal_of_Campaign__c);
            }
            if(isSendingFullOpportunityData && opportunity.Geo_Targeting_Requirements__c != null && String.isNotEmpty(opportunity.Geo_Targeting_Requirements__c)){
                gen.writeStringField('Geo Targeting Requirements', opportunity.Geo_Targeting_Requirements__c);
            }
            if(isSendingFullOpportunityData && opportunity.Targeting_Demo_Behavioral_Content_etc__c != null && String.isNotEmpty(opportunity.Targeting_Demo_Behavioral_Content_etc__c)){
                gen.writeStringField('Behavioral Targeting Requirements', opportunity.Targeting_Demo_Behavioral_Content_etc__c);
            }
            if(isSendingFullOpportunityData && opportunity.Sensitive_Client_Category__c != null && String.isNotEmpty(opportunity.Sensitive_Client_Category__c)){
                gen.writeStringField('Sensitive Client Category', opportunity.Sensitive_Client_Category__c);
            }
            if(isSendingFullOpportunityData && opportunity.Attribution__c != null && String.isNotEmpty(opportunity.Attribution__c)){
                gen.writeStringField('Attribution', opportunity.Attribution__c);
            }
            if(isSendingFullOpportunityData && opportunity.Additional_Planning_Notes__c != null && String.isNotEmpty(opportunity.Additional_Planning_Notes__c)){
                gen.writeStringField('Planning Notes', opportunity.Additional_Planning_Notes__c);
            }
            if(isSendingFullOpportunityData && opportunity.Billing_Calendar__c != null && String.isNotEmpty(opportunity.Billing_Calendar__c)){
                gen.writeStringField('Billing Calendar', opportunity.Billing_Calendar__c);
            }
            if(isSendingFullOpportunityData && opportunity.Plan_Net_or_Gross__c != null && String.isNotEmpty(opportunity.Plan_Net_or_Gross__c)){
                gen.writeStringField('Plan Net or Gross', opportunity.Plan_Net_or_Gross__c);
            }
            if(isSendingFullOpportunityData && opportunity.Include_on_Strategy_Call__c != null && String.isNotEmpty(opportunity.Include_on_Strategy_Call__c)){
                gen.writeStringField('Include on Strategy Call', opportunity.Include_on_Strategy_Call__c);
            }
            
            if(isSendingFullOpportunityData && olis.size() > 0){
                gen.writeFieldName('Opportunity Line Items');
                gen.writeStartArray();
                for (OpportunityLineItem oli : olis) {
                    gen.writeStartObject();
                    gen.writeStringField('Opportunity Line ID', oli.Id);
                    gen.writeStringField('Product Id', oli.Product2Id);
                    gen.writeDateField('Start Date', oli.Flight_Start_Date__c);
                    gen.writedateField('End Date', oli.Flight_End_Date__c);
                    gen.writeNumberField('Amount', oli.TotalPrice);
                    gen.writeEndObject();
                }
                gen.writeEndArray();
            }
            if(isSendingFullOpportunityData && opptySplits.size() > 0){
                gen.writeFieldName('Opportunity Splits');
                gen.writeStartArray();
                for (OpportunitySplit opptySplit : opptySplits) {
                    gen.writeStartObject();
                    gen.writeStringField('Opportunity Split ID', opptySplit.Id);
                    gen.writeStringField('SplitOwnerId', opptySplit.SplitOwnerId);
                    gen.writeNumberField('SplitPercentage', opptySplit.SplitPercentage);
                    gen.writeEndObject();
                }
                gen.writeEndArray();
            }
            if(isSendingFullOpportunityData
                && primaryAdvisorCampaignLink != null
            && String.isNotEmpty(primaryAdvisorCampaignLink)){
                gen.writeStringField('Primary Advisr Campaign Link', primaryAdvisorCampaignLink);
            }
            gen.writeEndObject();
        }
        
        return gen.getAsString();
    }
}