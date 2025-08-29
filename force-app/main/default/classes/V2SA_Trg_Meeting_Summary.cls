/**
 *  Handler class for Meeting_Summary__c trigger, created as part of trigger handler pattern.
 *  Created by: V2 Strategic Advisors
 *  Created date: 2017/09/27
 *  Updates:
 *  V2SA - 2017/09/27 - Created Handler Class
 */
public class V2SA_Trg_Meeting_Summary {
  public static Boolean skipAfterUpdateTrigger = false;
	public static Set<Id> alreadyExecutedBefore = new Set<Id> ();
	public static Set<Id> alreadyExecutedAfter = new Set<Id> ();
    
    /**
     * Called for before insert trigger execution.
     * 
     * @param listNewMeetingSummaries New Meeting Summary records that must be inserted
     */
    public static void beforeInsert(List<Meeting_Summary__c> listNewMeetingSummaries){
    }

    /**
     * @description Called for before update trigger execution.
     * 
     * @param mapNewMeetingSummaries    Meeting Summary records with new values to be updated
     * @param mapOldMeetingSummaries    Meeting Summary records with current field values
     */
    public static void beforeUpdate(Map <Id, Meeting_Summary__c> mapNewMeetingSummaries, Map <Id, Meeting_Summary__c > mapOldMeetingSummaries) {
    }

    /**
     * @description Called for before delete trigger execution.
     * 
     * @param mapOldMeetingSummaries   Meeting Summary records which will be deleted
     */
    public static void beforeDelete(Map <Id, Meeting_Summary__c> mapOldMeetingSummaries) {
    }

    /**
     * @description Called for after insert trigger execution.
     * 
     * @param mapNewMeetingSummaries    new Meeting Summary records that were inserted
     */
    public static void afterInsert(Map <Id, Meeting_Summary__c> mapNewMeetingSummaries) {
		//V2SA_Trg_Meeting_Summary_UpdateDateOnAcc fillDateAccount = new V2SA_Trg_Meeting_Summary_UpdateDateOnAcc();
		//fillDateAccount.fillDateOnAccount(mapNewMeetingSummaries,null);

        // Automatically create an Intersection Participant record for the Owner of the meeting
        // as well as for the Primary Advertiser/Agency Contacts referenced on the Meeting Summary record
        V2SA_Trg_Meeting_Summary_Participants participantHelper = new V2SA_Trg_Meeting_Summary_Participants();
        participantHelper.addOwnerAsMeetingParticipant(mapNewMeetingSummaries.values());
        participantHelper.addPrimaryAdvContactAsMeetingParticipant(mapNewMeetingSummaries.values());
        participantHelper.addPrimaryAgyContactAsMeetingParticipant(mapNewMeetingSummaries.values());
        participantHelper.addLeadsAsMeetingParticipant(mapNewMeetingSummaries.values());
        
    }

    /**
     * @description Called for after update trigger execution.
     * 
     * @param mapNewMeetingSummaries    Meeting Summary records with new values which were updated
     * @param mapOldMeetingSummaries    Participant records with old values before update happened
     */
    public static void afterUpdate(Map <Id, Meeting_Summary__c> mapNewMeetingSummaries, Map <Id, Meeting_Summary__c> mapOldMeetingSummaries) {
		//V2SA_Trg_Meeting_Summary_UpdateDateOnAcc fillDateAccount = new V2SA_Trg_Meeting_Summary_UpdateDateOnAcc();
		//fillDateAccount.fillDateOnAccount(mapNewMeetingSummaries,mapOldMeetingSummaries);

        // Automatically create External Participant records for the Primary Advertiser/Agency Contacts referenced on the Meeting Summary record
        // removing any other External Participant records that are flagged as Primary Contact
        if(!skipAfterUpdateTrigger){
          V2SA_Trg_Meeting_Summary_Participants participantHelper = new V2SA_Trg_Meeting_Summary_Participants();
          participantHelper.updatePrimaryContactMeetingParticipants(mapNewMeetingSummaries, mapOldMeetingSummaries);
          participantHelper.addNewOwnerAsMeetingParticipant(mapNewMeetingSummaries.values(), mapNewMeetingSummaries.keySet());
        }
    }

    /**
     * @description Called for after delete trigger execution.
     * 
     * @param mapOldMeetingSummaries   Meeting Summary records which were deleted
     */
    public static void afterDelete(Map <Id, Meeting_Summary__c> mapOldMeetingSummaries) {
		//V2SA_Trg_Meeting_Summary_UpdateDateOnAcc fillDateAccount = new V2SA_Trg_Meeting_Summary_UpdateDateOnAcc();
		//fillDateAccount.fillDateOnAccount(null,mapOldMeetingSummaries);	
    }

    /**
     * @description Called for undelete trigger execution.
     * 
     * @param mapOldMeetingSummaries   Meeting Summary records which were undeleted
     */
    public static void afterUnDelete(Map <Id, Meeting_Summary__c> mapOldMeetingSummaries) {
    }
    
    
}