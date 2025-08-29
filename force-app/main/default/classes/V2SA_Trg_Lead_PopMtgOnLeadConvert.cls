/**
 * @version 1.0.1
 * @description Populates fields on Meeting Summaries related to converted Leads, ensuring records are transferred when Leads convert to an existing Account.
 **/
public without sharing class V2SA_Trg_Lead_PopMtgOnLeadConvert {
	private List<Meeting_Summary__c> listMtgToUpdate = new List<Meeting_Summary__c> ();
	private Id agencyRecordTypeId = V2SA_AccountRecordType.AGENCY;
	private Id advertiserRecordTypeId = V2SA_AccountRecordType.ADVERTISER;

	/**
	 * @description Populates Account, Contact, and Opportunity fields on Meeting Summaries related to converted Leads.
	 * @param mapNewLeadsById Map<Id, Lead> Lead records with new values which were updated.
	 * @param mapOldLeadsById Map<Id, Lead> Lead records with old values before update happened.
	 */
	public void populateMtg(Map<Id, Lead> mapNewLeadsById, Map<Id, Lead> mapOldLeadsById) {
		Map<Id, Lead> mapConvertedLeadsById = getConvertedLeads(mapNewLeadsById, mapOldLeadsById);
		Map<Id, Account> mapConvertedAcctById = getConvertedAcctsWithAdditionalFields(mapConvertedLeadsById);
		Map<Id, Meeting_Summary__c> mapMtgNeedToUpdateById = getRelatedToLeadsMtg(mapConvertedLeadsById.keySet());

		listMtgToUpdate = populateFieldsOnMtgs(mapMtgNeedToUpdateById, mapConvertedLeadsById, mapConvertedAcctById);
		
		// Update the related Meeting Summaries with the new Account, Contact, and Opportunity details
		if (!listMtgToUpdate.isEmpty()) {
			update listMtgToUpdate;
		}
	}

	/**
	 * @description Checks if Lead sObject is converted in the current context.
	 * @param newLead Lead New Lead sObject to check.
	 * @param oldLead Lead Old Lead sObject to check.
	 * @return Boolean If Lead is converted.
	 */
	private Boolean isLeadConverted(Lead newLead, Lead oldLead) {
		return newLead.IsConverted && !oldLead.IsConverted;
	}

	/**
	 * @description Gets Leads converted in the current context.
	 * @param mapNewLeadsById Map<Id, Lead> New Leads.
	 * @param mapOldLeadsById Map<Id, Lead> Old Leads.
	 * @return Map<Id, Lead> Map with Leads converted in the current context.
	 */
	private Map<Id, Lead> getConvertedLeads(Map<Id, Lead> mapNewLeadsById, Map<Id, Lead> mapOldLeadsById) {
		Map<Id, Lead> mapConvertedLeadById = new Map<Id, Lead> ();
		// Extract only converted Leads
		for (Lead tempLead : mapNewLeadsById.values()) {
			if (isLeadConverted(tempLead, mapOldLeadsById.get(tempLead.Id))) {
				mapConvertedLeadById.put(tempLead.Id, tempLead);
			}
		}
		return mapConvertedLeadById;
	}

	/**
	 * @description Gets related Meeting Summaries based on Lead IDs.
	 * @param setLeadIds Set<Id> Lead IDs to get related Meeting Summaries.
	 * @return Map<Id, Meeting_Summary__c> Map of Meeting Summaries related to the provided Leads.
	 */
	private Map<Id, Meeting_Summary__c> getRelatedToLeadsMtg(Set<Id> setLeadIds) {
		Map<Id, Meeting_Summary__c> mapMtgById = new Map<Id, Meeting_Summary__c> ();
		List<Meeting_Summary__c> listMtg = [SELECT Id, Lead__c FROM Meeting_Summary__c WHERE Lead__c IN :setLeadIds];
		mapMtgById = new Map<Id, Meeting_Summary__c> (listMtg);
		return mapMtgById;
	}

	/**
	 * @description Gets Accounts from the database which were inserted as a result of Lead conversions.
	 * @param mapConvertedLeadsById Map<Id, Lead> Map of converted Leads.
	 * @return Map<Id, Account> Map of Accounts with additional fields.
	 */
	private Map<Id, Account> getConvertedAcctsWithAdditionalFields(Map<Id, Lead> mapConvertedLeadsById) {
		Set<Id> setConvertedAcctId = new Set<Id>();
		for (Lead lead : mapConvertedLeadsById.values()) {
			setConvertedAcctId.add(lead.ConvertedAccountId);
		}
		
		Map<Id, Account> mapAcctById = new Map<Id, Account> ();
		List<Account> listAcct = [SELECT Id, RecordTypeId FROM Account WHERE Id IN :setConvertedAcctId];
		mapAcctById = new Map<Id, Account> (listAcct);
		return mapAcctById;
	}

	/**
	 * @description Populates fields (Agency__c or Advertiser__c, Primary_Agency_Contact__c or Primary_Advertiser_Contact__c, and Opportunity__c) on Meeting Summaries.
	 * @param mapMtgNeedToUpdateById Map<Id, Meeting_Summary__c> Map of Meeting Summaries that need field updates.
	 * @param mapConvertedLeadsById Map<Id, Lead> Map of converted Leads.
	 * @param mapConvertedAcctById Map<Id, Account> Map of Accounts related to converted Leads.
	 * @return List<Meeting_Summary__c> List of Meeting Summaries with updated fields.
	 */
	private List<Meeting_Summary__c> populateFieldsOnMtgs(Map<Id, Meeting_Summary__c> mapMtgNeedToUpdateById, Map<Id, Lead> mapConvertedLeadsById, Map<Id, Account> mapConvertedAcctById) {
		List<Meeting_Summary__c> listMtg = new List<Meeting_Summary__c> ();
		// Iterate through Meeting Summaries and populate fields based on the converted Account, Contact, and Opportunity
		for (Meeting_Summary__c tempMtg : mapMtgNeedToUpdateById.values()) {
			Boolean updateMtg = false;
			Lead tempLead = mapConvertedLeadsById.get(tempMtg.Lead__c);

			// If Opportunity was created during conversion, update Meeting Summary
			if (tempLead.ConvertedOpportunityId != null) {
				tempMtg.Opportunity__c = tempLead.ConvertedOpportunityId;
				updateMtg = true;
			}

			// If the converted Account is of Agency RecordType
			if (mapConvertedAcctById.get(tempLead.ConvertedAccountId).RecordTypeId == agencyRecordTypeId) {
				tempMtg.Agency__c = tempLead.ConvertedAccountId;
				tempMtg.Primary_Agency_Contact__c = tempLead.ConvertedContactId;
				updateMtg = true;
			} 
			// If the converted Account is of Advertiser/Brand RecordType
			else if (mapConvertedAcctById.get(tempLead.ConvertedAccountId).RecordTypeId == advertiserRecordTypeId) { 
				tempMtg.Advertiser__c = tempLead.ConvertedAccountId;
				tempMtg.Primary_Advertiser_Contact__c = tempLead.ConvertedContactId;
				updateMtg = true;
			}

			if (updateMtg) {
				listMtg.add(tempMtg);
			}
		}
		return listMtg;
	}
}