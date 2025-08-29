/**
 *  Handler class for V2SA_Trg_OLI trigger, created as part of trigger handler pattern.
 */
public without sharing class V2SA_Trg_OLI {
	public static Set<Id> alreadyExecutedBefore = new Set<Id> ();
	public static Set<Id> alreadyExecutedAfter = new Set<Id> ();

	/**
	 * Called for before insert trigger execution.
	 * 
	 * @param listNewOLIs new OpportunityLineItem records that must be inserted
	 * @return null
	 */
	public static void beforeInsert(List<OpportunityLineItem> listNewOLIs) {

	}

	/**
	 * Called for before update trigger execution.
	 * 
	 * @param mapNewOLIsById        OpportunityLineItem records with new values to be updated
	 * @param mapOldOLIsById        OpportunityLineItem records with current field values
	 * @return null
	 */
	public static void beforeUpdate(Map<Id, OpportunityLineItem> mapNewOLIsById, Map<Id, OpportunityLineItem> mapOldOLIsById) {
	}

	/**
	 * Called for before delete trigger execution.
	 * 
	 * @param mapOldOLIsById OpportunityLineItem records which will be deleted
	 * @return null
	 */
	public static void beforeDelete(Map<Id, OpportunityLineItem> mapOldOLIsById) {
	}

	/**
	 * Called for after insert trigger execution.
	 *
	 * @param mapNewOLIsById new OpportunityLineItem records that were inserted
	 * @return null
	 */
	public static void afterInsert(Map<Id, OpportunityLineItem> mapNewOLIsById) {
		V2SA_Trg_OLI_CreateMonthlyRevenue monthRevHelper = new V2SA_Trg_OLI_CreateMonthlyRevenue();
		monthRevHelper.insertMonthlyRevenue(mapNewOLIsById);
	}

	/**
	 * Called for after update trigger execution.
	 *
	 * @param mapNewOLIsById OpportunityLineItem records with new values which were updated
	 * @param mapOldOLIsById OpportunityLineItem records with old values before update happened
	 * @return null
	 */
	public static void afterUpdate(Map<Id, OpportunityLineItem> mapNewOLIsById, Map<Id, OpportunityLineItem> mapOldOLIsById) {
		V2SA_Trg_OLI_CreateMonthlyRevenue monthRevHelper = new V2SA_Trg_OLI_CreateMonthlyRevenue();
		monthRevHelper.regenerateMonthlyRevenue(mapNewOLIsById, mapOldOLIsById);
	}

	/**
	 * Called for after delete trigger execution.
	 *
	 * @param mapOldOLIsById OpportunityLineItem records which were deleted
	 * @return null
	 */
	public static void afterDelete(Map<Id, OpportunityLineItem> mapOldOLIsById) {
		V2SA_Trg_OLI_CreateMonthlyRevenue monthRevHelper = new V2SA_Trg_OLI_CreateMonthlyRevenue();
		monthRevHelper.deleteMonthlyRevenues(mapOldOLIsById);
	}
}