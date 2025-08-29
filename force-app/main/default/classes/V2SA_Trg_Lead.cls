/**
 *  Handler class for V2SA_Trg_Lead trigger, created as part of trigger handler pattern.
 *
 * Update:
 * 2016-01-04 V2SA - commented out code which populate fields on Business Strategy
 */
public without sharing class V2SA_Trg_Lead {
	public static Set<Id> alreadyExecutedBefore = new Set<Id> ();
	public static Set<Id> alreadyExecutedAfter = new Set<Id> ();

	/**
	 * Called for before insert trigger execution.
	 * 
	 * @param listNewLeads new Lead records that must be inserted
	 * @return null
	 */
	public static void beforeInsert(list<Lead> listNewLeads) {
		//populate Owner Id
		V2SA_Trg_Lead_PopOwner leadPopOwner = new V2SA_Trg_Lead_PopOwner();
		leadPopOwner.populateOwner(null,listNewLeads);
	}

	/**
	 * Called for before update trigger execution.
	 * 
	 * @param mapNewLeadsById        Lead records with new values to be updated
	 * @param mapOldLeadsById        Lead records with current field values
	 * @return null
	 */
	public static void beforeUpdate(Map<Id, Lead> mapNewLeadsById, Map<Id, Lead> mapOldLeadsById) {
		//populate Owner Id
		V2SA_Trg_Lead_PopOwner leadPopOwner = new V2SA_Trg_Lead_PopOwner();
		leadPopOwner.populateOwner(mapOldLeadsById,mapNewLeadsById.values());
		system.debug(LoggingLevel.Error, 'BEF UPD listLeadsUseDefaultAssignmentRule' + V2SA_Trg_Lead_PopOwner.listLeadsUseDefaultAssignmentRule);
	}

	/**
	 * Called for before delete trigger execution.
	 * 
	 * @param mapOldLeadsById Lead records which will be deleted
	 * @return null
	 */
	public static void beforeDelete(Map<Id, Lead> mapOldLeadsById) {
	}

	/**
	 * Called for after insert trigger execution.
	 *
	 * @param mapNewLeadsById new Lead records that were inserted
	 * @return null
	 */
	public static void afterInsert(Map<Id, Lead> mapNewLeadsById) {
		
		V2SA_Trg_Lead_PopOwner leadPopOwner = new V2SA_Trg_Lead_PopOwner();
		leadPopOwner.fireDefaultLeadAssignmentRule(V2SA_Trg_Lead_PopOwner.listLeadsUseDefaultAssignmentRule);
		system.debug(LoggingLevel.Error, 'INS listLeadsUseDefaultAssignmentRule' + V2SA_Trg_Lead_PopOwner.listLeadsUseDefaultAssignmentRule);
	}

	/**
	 * Called for after update trigger execution.
	 *
	 * @param mapNewLeadsById Lead records with new values which were updated
	 * @param mapOldLeadsById Lead records with old values before update happened
	 * @return null
	 */
	public static void afterUpdate(Map<Id, Lead> mapNewLeadsById, Map<Id, Lead> mapOldLeadsById) {
		//setting account's record type based on Type__c field on Lead
		V2SA_Trg_Lead_PopAcctRT populateAcctRT = new V2SA_Trg_Lead_PopAcctRT();
		populateAcctRT.populateAcctRT(mapOldLeadsById, mapNewLeadsById);
		
		//setting contact's record type based on Type__c field on Lead
		V2SA_Trg_Lead_PopContRT populateContRT = new V2SA_Trg_Lead_PopContRT();
		populateContRT.populateContRT(mapOldLeadsById, mapNewLeadsById);
		
		V2SA_Trg_Lead_PopMtgOnLeadConvert populateMtgHelper = new V2SA_Trg_Lead_PopMtgOnLeadConvert();
		populateMtgHelper.populateMtg(mapNewLeadsById, mapOldLeadsById);
		
		//populating Account and Opportunity fields on Business Strategy associated with Lead after conversion
		V2SA_Trg_Lead_PopBusinessStrategy populateBusinessStrategy = new V2SA_Trg_Lead_PopBusinessStrategy();
		populateBusinessStrategy.populateBusinessStrategyFieldsAfterLeadConversion(mapOldLeadsById, mapNewLeadsById);
		
		V2SA_Trg_Lead_PopOwner leadPopOwner = new V2SA_Trg_Lead_PopOwner();
		leadPopOwner.fireDefaultLeadAssignmentRule(V2SA_Trg_Lead_PopOwner.listLeadsUseDefaultAssignmentRule);
		system.debug(LoggingLevel.Error, 'AFT UPD listLeadsUseDefaultAssignmentRule' + V2SA_Trg_Lead_PopOwner.listLeadsUseDefaultAssignmentRule);
	}

	/**
	 * Called for after delete trigger execution.
	 *
	 * @param mapOldLeadsById Lead records which were deleted
	 * @return null
	 */
	public static void afterDelete(Map<Id, Lead> mapOldLeadsById) {

	}
}