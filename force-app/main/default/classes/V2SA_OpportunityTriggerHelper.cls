/**
 * @description Helper class that contains methods to be called by the V2SA_OpportunityTriggerHandler class.
 */
public without sharing class V2SA_OpportunityTriggerHelper {    
    private Set<String> opportunityOpenStages;
    private List<Advertiser_Direct_Agency_Account__c> advertiserDirectAgencyAccounts;
    private List<OpportunityLineItem> relatedOlis;
    private List<OpportunitySplit> opportunitySplits;
    private Id agencyRecordTypeId;

    /**
	 * @description Enqueues a V2SA_SendDataToBoostrQueueable job with the Opportunity data and related records data.
	 * @param opportunity Opportunity record to send Stage Name data to Boostr.
	 * @return null
	 */
    public void sendStageToBoostr(Opportunity opportunity, NamedCredential namedCredential){
        System.enqueueJob(new V2SA_SendDataToBoostrQueueable(opportunity, namedCredential));
    }

    /**
	 * @description Enqueues a V2SA_SendDataToBoostrQueueable job with the Opportunity data and related records data.
	 * @param opportunity Opportunity record used to send data to Boostr.
	 * @return null
	 */
    public void sendOpportunityToBoostr(Opportunity opportunity, NamedCredential namedCredential, Map<Id, Advisr_Campaign__c> mapAdvisorCapaignByOppty){
        
        String primaryAdvisorCampaignLink = getPrimaryAdvisorCampaignLink(opportunity.Id, mapAdvisorCapaignByOppty);

        List<OpportunityLineItem> olis = getRelatedOlis(opportunity);

        List<OpportunitySplit> opportunitySplits  = getOpportunitySplits(opportunity.Id);

        Id advertiserDirectAgencyId;

        if(isWorkingWithAgency(opportunity.Agency__r.RecordTypeId)){
            advertiserDirectAgencyId = null;
        }else{
            advertiserDirectAgencyId = getAdvertiserDirectAgencyId(
                opportunity.Agency__r.Id,
                opportunity.Agency__r.Name
            );
            opportunity.Agency__c = null;
        }
        System.enqueueJob(new V2SA_SendDataToBoostrQueueable(opportunity, olis, opportunitySplits, advertiserDirectAgencyId, primaryAdvisorCampaignLink, namedCredential));         
    }

    /**
	 * * @description Enqueues a V2SA_SendDataToBoostrQueueable job with the Opportunity data and related records data.
	 * @param opportunity Opportunity record used to send Account data to Boostr.
	 * @return null
	 */
    public void sendAccountToBoostr(Opportunity opportunity, NamedCredential namedCredential){
        Id advertiserDirectAgencyId;

        if(isWorkingWithAgency(opportunity.Agency__r.RecordTypeId)){
            advertiserDirectAgencyId = null;
        }else{
            advertiserDirectAgencyId = getAdvertiserDirectAgencyId(
                opportunity.Agency__r.Id,

                opportunity.Agency__r.Name
            );
            opportunity.Agency__c = null;
        }        

        System.enqueueJob(new V2SA_SendDataToBoostrQueueable(opportunity, advertiserDirectAgencyId, namedCredential));       
    }

    /**
	 * @description Gets all Stage Names of type Open or with Closed Lost name.
	 * @return Set of String with the Stage Names
	 */
    public Set<String> getOpportunityOpenTypeOrClosedLostStages(){
        if(opportunityOpenStages != null && opportunityOpenStages.size() > 0){
            return opportunityOpenStages;
        }
        List<OpportunityStage> nonCloseOpportunityStages = [
            SELECT MasterLabel
            FROM OpportunityStage
            WHERE 
                MasterLabel = 'Closed - Lost'
                OR (
                    IsActive = true
                    AND IsClosed = false
                )

        ];

        opportunityOpenStages = new Set<String>();
        
        for (OpportunityStage stage : nonCloseOpportunityStages) {
            opportunityOpenStages.add(stage.MasterLabel);
        }

        return opportunityOpenStages;
    }

     /**
	 * @description Gets the Id of an existing Advertiser_Direct_Agency_Account__c record related to the Opportunity Agency/Direct Advertiser account, or creates one otherwise.
     * @param accountId Id of the agency or direct advertiser related to the opportunity
     * @param accountName the name of the agency or direct advertiser related to the opportunity
	 * @return Id
	 */
    private Id getAdvertiserDirectAgencyId(Id accountId, String accountName){
        if(advertiserDirectAgencyAccounts == null || advertiserDirectAgencyAccounts.size() == 0){
            advertiserDirectAgencyAccounts = new List<Advertiser_Direct_Agency_Account__c>([
                SELECT 
                    Id, 
                    Account__c, 
                    Name
                FROM Advertiser_Direct_Agency_Account__c
		    ]);
        }
        
        for (Advertiser_Direct_Agency_Account__c advertiserDirectAgency : advertiserDirectAgencyAccounts) {
            if(advertiserDirectAgency.Account__c == accountId){
				return advertiserDirectAgency.Id;
			}
		}

		Advertiser_Direct_Agency_Account__c advertiserDirectAgency = new Advertiser_Direct_Agency_Account__c();
		advertiserDirectAgency.Account__c = accountId;
        
        final String AGENCY_SUFFIX = ' (Agency)';
        final Integer ACCOUNT_NAME_MAX_CHARS = 80;
        
        Integer agencySuffixLength = AGENCY_SUFFIX.length();
        Integer accountNameLength = accountName.length();
        
        if(agencySuffixLength + accountNameLength > ACCOUNT_NAME_MAX_CHARS){
            accountName = accountName.substring(0, ACCOUNT_NAME_MAX_CHARS - agencySuffixLength);
        }
        
        advertiserDirectAgency.Name = accountName + AGENCY_SUFFIX;

		insert advertiserDirectAgency;
		return advertiserDirectAgency.Id;
	}

    /**
	 * @description Gets Opportunity Line Items related to the triggering opportunity.
     * @param opportunity Opportunity object to search OLIs from
	 * @return List<OpportunityLineItem>
	 */
    private List<OpportunityLineItem> getRelatedOlis(Opportunity opportunity){
        if(relatedOlis == null || relatedOlis.size() == 0){
            relatedOlis = new List<OpportunityLineItem>([
                SELECT 
                    Id,
                    Product2Id,
                    Flight_Start_Date__c, 
                    Flight_End_Date__c,
                    TotalPrice,
                    OpportunityId
                FROM OpportunityLineItem
                WHERE 
                    OpportunityId = :opportunity.Id
                    AND (
                        Line_Item_Type__c = 'Podcast'
                        OR Line_Item_Type__c = 'Digital'
                    )
            ]);
        }
        return relatedOlis;
    }

    /**
	 * @description Determines if a RecordType has a Developer Name equals to Agency.
     * @param accountRecordTypeId The record type ID to search
	 * @return Boolean
	 */
    private Boolean isWorkingWithAgency(Id accountRecordTypeId){
        if (agencyRecordTypeId == null){
            RecordType agencyRecordType = [
                SELECT Id
                FROM RecordType
                WHERE
                    DeveloperName = 'Agency'
                    AND SobjectType = 'Account'
                LIMIT 1
            ];    
            agencyRecordTypeId = agencyRecordType.Id;
        }
        
        return accountRecordTypeId == agencyRecordTypeId;
    }

     /**
	 * @description Gets the Advisor Campaign Link related to the Opportunity.
     * @param opportunityId Opportunity ID to search related Advisor Campaign
	 * @return String
	 */
    private String getPrimaryAdvisorCampaignLink(Id opportunityId, Map<Id, Advisr_Campaign__c> mapAdvisrCampaignByOppty){
        Advisr_Campaign__c primaryAdvisorCampaign = mapAdvisrCampaignByOppty.get(opportunityId);

        if (primaryAdvisorCampaign == null){
            return '';
        }
        return primaryAdvisorCampaign.Advisr_Campaign_Url__c;
    }

    /**
     * @description Gets the Opportunity Splits related to the Opportunity.
     * @param opportunityId Opportunity ID to search related Opportunity Splits
     * @return List<OpportunitySplit>
     */
    private List<OpportunitySplit> getOpportunitySplits(Id opportunityId){
        if (opportunitySplits == null || opportunitySplits.size() == 0){
            opportunitySplits = new List<OpportunitySplit>([
                SELECT 
                    Id,
                    OpportunityId,
                    SplitOwnerId,
                    SplitPercentage
                FROM OpportunitySplit
                WHERE 
                    OpportunityId = :opportunityId
                    AND SplitTypeId = '1491G000000XZAWQA4'
            ]);
        }
        return opportunitySplits;
    }
}