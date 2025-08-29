/**
 *  @description Handler class for V2SA_OpportunityTrigger trigger, created as part of trigger handler pattern.
 */
public without sharing class V2SA_OpportunityTriggerHandler {
    public static Set<Id> alreadyExecutedBefore = new Set<Id> ();
	public static Set<Id> alreadyExecutedAfter = new Set<Id> ();

    /**
	 * @description Called for after update trigger execution.
	 * @param opptiesNewValues Opportunity records with new values after the update.
	 * @param mapOldOpptyValuesById Opportunity records map with old values before update happened
	 * @return null
	 */
	public static void afterUpdate(List<Opportunity> opptiesNewValues, Map<Id, Opportunity> mapOldOpptyValuesById) {
		List<Opportunity> opportunitiesWithRelatedData = [
			SELECT 
				Id,
				StageName,
				Sync_to_Boostr__c,
				Boostr_Deal_Id__c,
				Boostr_Deal_Closed_Booked__c,
				Boostr_Link__c,
				Boostr_Sync_Status__c,
				Last_Boostr_Sync__c,
				Owner.Home_Market__c,
				Owner.Name,
				AccountId,
				Agency__c,
				Agency__r.Id,
				Agency__r.Name,
				Agency__r.RecordTypeId,
				Advertiser_Click_Through_Link__c,
				Apply_15_Agency_Commission__c,
				Date_of_Request__c,
				Digital_Campaign_Start_Date__c,
				Digital_Campaign_End_Date__c,
				Amount,
				Primary_Goal_of_Campaign__c,
				Geo_Targeting_Requirements__c,
				Targeting_Demo_Behavioral_Content_etc__c,
				Sensitive_Client_Category__c,
				Attribution__c,
				Additional_Planning_Notes__c,
				Billing_Calendar__c,
				CloseDate,				
				Brand__c,
				Brand_Category__c,
				Plan_due_date__c,
				Plan_Net_or_Gross__c,
				Include_on_Strategy_Call__c,
				Account.Name,
				Account.Id,
				Account.RecordTypeId,
				Account.Market__c,
				Account.Industry,
				Account.ParentId,
				Account.Phone,
				Account.Website,
				Account.BillingAddress,
				Account.BillingStreet,
				Account.BillingPostalCode,
				Account.BillingCity,
				Account.BillingState,
				Account.BillingCountry
			FROM Opportunity 
			WHERE Id IN :opptiesNewValues
		];
		
		NamedCredential namedCredential = [
			SELECT 
				DeveloperName, 
				Endpoint 
			FROM NamedCredential 
			WHERE DeveloperName = 'Boostr_Legacy'
			LIMIT 1];
		
		List<Advisr_Campaign__c> primaryAdvisorCampaigns = [
			SELECT
				Advisr_Campaign_Url__c,
				Opportunity__c
			FROM Advisr_Campaign__c
			WHERE 
				Opportunity__c IN :opptiesNewValues
				AND Advisr_Campaign_Is_Primary__c = true
		];

		/*List<OpportunitySplit> opptySplits = [
			SELECT
				OpportunityId,
				UserId,
				SplitOwnerId,
				SplitPercentage
			FROM OpportunitySplit
			WHERE OpportunityId IN :opptiesNewValues];
		*/
		Map<Id, Advisr_Campaign__c> mapAdvisorCampaignByOppty = new Map<Id, Advisr_Campaign__c>();

		for (Advisr_Campaign__c advisorCampaign : primaryAdvisorCampaigns) {
			mapAdvisorCampaignByOppty.put(advisorCampaign.Opportunity__c, advisorCampaign);
		}
		V2SA_OpportunityTriggerHelper triggerHelper = new V2SA_OpportunityTriggerHelper();

		for (Opportunity opportunity : opportunitiesWithRelatedData) {		
			Boolean hasBoostrDeal = opportunity.Boostr_Deal_Id__c != null && String.isNotEmpty(opportunity.Boostr_Deal_Id__c);

			// Sync Boostr was activated. Sync to Boostr
			if(opportunity.Sync_to_Boostr__c 
			&& !mapOldOpptyValuesById.get(opportunity.Id).Sync_to_Boostr__c
			&& !hasBoostrDeal){
				triggerHelper.sendOpportunityToBoostr(opportunity, namedCredential, mapAdvisorCampaignByOppty);
			}

			// StageName was changed. Send Stage Data to Boostr
			if(opportunity.StageName != mapOldOpptyValuesById.get(opportunity.Id).StageName
			&& hasBoostrDeal 
			&& !opportunity.Boostr_Deal_Closed_Booked__c
			&& triggerHelper.getOpportunityOpenTypeOrClosedLostStages().contains(opportunity.StageName)){
				triggerHelper.sendStageToBoostr(opportunity, namedCredential);
			}

			// Account was changed. Send Account data to Boostr
			if(hasBoostrDeal
			&& !opportunity.Boostr_Deal_Closed_Booked__c
			&& (opportunity.AccountId != mapOldOpptyValuesById.get(opportunity.Id).AccountId
			|| opportunity.Agency__c != mapOldOpptyValuesById.get(opportunity.Id).Agency__c)){
				triggerHelper.sendAccountToBoostr(opportunity, namedCredential);
			}
		}
    }
}