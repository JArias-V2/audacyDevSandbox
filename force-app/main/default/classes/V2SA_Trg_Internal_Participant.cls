/**
 *  Handler class for Internal_Participant__c trigger, created as part of trigger handler pattern.
 *  Created by: V2 Strategic Advisors
 *  Created date: 2019/01/15
 *  Updates:
 */
public class V2SA_Trg_Internal_Participant {
	public static Set<Id> alreadyExecutedBefore = new Set<Id> ();
	public static Set<Id> alreadyExecutedAfter = new Set<Id> ();
    
    /**
     * Called for before insert trigger execution.
     * 
     * @param listNewIntParticipants	Participant records that must be inserted
     */
    public static void beforeInsert(List<Internal_Participant__c> listNewIntParticipants){
    }

    /**
     * @description Called for before update trigger execution.
     * 
     * @param mapNewIntParticipants    Participant records with new values to be updated
     * @param mapOldIntParticipants    Participant records with current field values
     */
    public static void beforeUpdate(Map <Id, Internal_Participant__c> mapNewIntParticipants, Map <Id, Internal_Participant__c > mapOldIntParticipants) {
    	V2SA_Trg_InternalParticipant_Owner intParticipantHelper = new V2SA_Trg_InternalParticipant_Owner();
        if(V2SA_Trg_InternalParticipant_Owner.isUpdateFromInternalPart == false)
	        intParticipantHelper.updateMeetingSummaryOwnership(mapNewIntParticipants, mapOldIntParticipants);
    }

    /**
     * @description Called for before delete trigger execution.
     * 
     * @param mapOldIntParticipants   Participant records which will be deleted
     */
    public static void beforeDelete(Map <Id, Internal_Participant__c> mapOldIntParticipants) {
        V2SA_Trg_InternalParticipant_Owner intParticipantHelper = new V2SA_Trg_InternalParticipant_Owner();
        intParticipantHelper.verifyOnwershipBeforeDelete(mapOldIntParticipants);
        intParticipantHelper.syncMeetingSummaryBeforeDelete(mapOldIntParticipants);
    }

    /**
     * @description Called for after insert trigger execution.
     * 
     * @param mapNewIntParticipants    new Participant records that were inserted
     */
    public static void afterInsert(Map <Id, Internal_Participant__c> mapNewIntParticipants) {
        V2SA_Trg_InternalParticipant_Owner intParticipantHelper = new V2SA_Trg_InternalParticipant_Owner();
        intParticipantHelper.updateMeetingSummaryOwnership(mapNewIntParticipants);
    }

    /**
     * @description Called for after update trigger execution.
     * 
     * @param mapNewIntParticipants    Participant records with new values after update happened
     * @param mapOldIntParticipants    Participant records with old values before update happened
     */
    public static void afterUpdate(Map <Id, Internal_Participant__c> mapNewIntParticipants, Map <Id, Internal_Participant__c> mapOldIntParticipants){
        
    }

    /**
     * @description Called for after delete trigger execution.
     * 
     * @param mapOldIntParticipants   Participant records which were deleted
     */
    // Uncomment when functionality is added
    //public static void afterDelete(Map <Id, Internal_Participant__c> mapOldIntParticipants) {
    //}

    /**
     * @description Called for after undelete trigger execution.
     * 
     * @param mapOldIntParticipants   Participant records which were undeleted
     */
    // Uncomment when functionality is added
	//public static void afterUnDelete(Map <Id, Internal_Participant__c> mapOldIntParticipants) {
    //}
}