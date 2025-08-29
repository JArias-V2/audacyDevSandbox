/**
 *  Helper class for V2SA_Trg_Meeting_Summary class to handle reassignation of Meeting Summary record ownership based on changes at the Internal Participant level,
 *  prevent deletion of Internal Participant records flagged as Meeting Owner.
 */
public class V2SA_Trg_InternalParticipant_Owner {
    // Boolean flag used to control special case of recursion when an update to an Internal Participant implies an update to its Meeting Summary's OwnerId field (via this helper)
    // and that second update fires the V2SA_Trg_Meeting_Summary trigger.
    public static boolean isUpdateFromInternalPart = FALSE;
    
     /**
     * @description Identifies the Int Participant records recently flagged as Meeting Owners and update the OwnerId value of the respective Meeting Summary records
     * 				Also unflags all other Int Participant records under each meeting to keep only the latest record flagged as owner.
     * 
     * @param mapNewIntParticipants    Int Participant records with new values which were updated
     * @param mapOldIntParticipants    Int Participant records with old values before update happened
     */
    public void updateMeetingSummaryOwnership(Map <Id,Internal_Participant__c> mapNewIntParticipants, Map<Id,Internal_Participant__c> mapOldIntParticipants){
        isUpdateFromInternalPart = TRUE;
        List<Internal_Participant__c> listUpdatedIntParticipants = new List<Internal_Participant__c>();
        List<Internal_Participant__c> listIntParticipantsToUnflag = new List<Internal_Participant__c>();
        Map<Id,Meeting_Summary__c> mapMeetingSummaryById;
        Set<Id> setMeetingSummaryIds = new Set<Id>();
        Set<Id> setIntIdsNotUpdateFromMS = new Set<Id>();
        
        // Get owner IDs
        Set<Id> ownerIDs = (new map<id, User>([SELECT Id FROM User WHERE isActive = true])).keySet();
        
        // Iterate over Int Participant records and extract only those who have their Meeting_Owner__c field changed
        for(Internal_Participant__c IntPart : mapNewIntParticipants.values()){
            if(mapOldIntParticipants.get(IntPart.Id).Meeting_Owner__c == FALSE && IntPart.Meeting_Owner__c == TRUE){
                setMeetingSummaryIds.add(IntPart.Meeting__c);
                listUpdatedIntParticipants.add(IntPart);
            } else if(IntPart.Meeting_Owner__c == mapOldIntParticipants.get(IntPart.Id).Meeting_Owner__c){
                setIntIdsNotUpdateFromMS.add(IntPart.Meeting__c);
            }                
        }
        // Remove Meeting Summaries that are not going to be updated
        for(Internal_Participant__c part : listUpdatedIntParticipants){
            if(setIntIdsNotUpdateFromMS.contains(part.Meeting__c)){
                setIntIdsNotUpdateFromMS.remove(part.Meeting__c);
            }
        }
        
        
        // Query all Meeting Summary records in scope
        mapMeetingSummaryById = new Map<Id,Meeting_Summary__c>([SELECT Id, OwnerId FROM Meeting_Summary__c WHERE Id IN: setMeetingSummaryIds]);

        // Query all Int Participant records to be unflagged (those associated to any Meeting Summary record and NOT in mapNewIntParticipants)
        listIntParticipantsToUnflag = [SELECT Id, Meeting_Owner__c FROM Internal_Participant__c WHERE Id NOT IN: mapNewIntParticipants.keySet() 
                                       AND Meeting__c NOT IN:setIntIdsNotUpdateFromMS 
                                       AND Meeting__c IN:setMeetingSummaryIds];

        // For all Int Participants that are flagged as Meeting Owner, confirm they are the Meeting Owner and if not, update Meeting Summary record
        for(Internal_Participant__c IntPart :listUpdatedIntParticipants){
            Meeting_Summary__c tempMeetingSummary = mapMeetingSummaryById.get(IntPart.Meeting__c);
            if(tempMeetingSummary.OwnerId != IntPart.Participant_Name__c ){
                if(ownerIDs.contains(IntPart.Participant_Name__c)){
                    tempMeetingSummary.OwnerId = IntPart.Participant_Name__c ;
                	mapMeetingSummaryById.put(IntPart.Meeting__c, tempMeetingSummary);
                } else {
                    // Throw an error if Int Participant's target User is inactive
                    IntPart.addError('This record cannot be updated since the assigned Owner is inactive.');
                }
                
            }
        }
        
        // For all other Int Participants, set the Meeting Owner flag to false
        for(Internal_Participant__c IntPart :listIntParticipantsToUnflag){
            IntPart.Meeting_Owner__c = FALSE;
        }
        
        
        try{
            update mapMeetingSummaryById.values();
        	update listIntParticipantsToUnflag;
        }
        catch (Exception e){
            for(Internal_Participant__c part : mapNewIntParticipants.values()){
                string msg = e.getMessage().substringAfterLast(',');
                part.addError(msg);
            }
        }
        
    }
        
    /**
     * @description Identifies the Int Participant records recently flagged as Meeting Owners and update the OwnerId value of the respective Meeting Summary records
     * 				Also unflags all other Int Participant records under each meeting to keep only the latest record flagged as owner.
     * 
     * @param mapNewIntParticipants    Int Participant records with new values which were Inserted
     */
    public void updateMeetingSummaryOwnership(Map <Id,Internal_Participant__c> mapNewIntParticipants){
        isUpdateFromInternalPart = true;
        List<Internal_Participant__c> listInsertedIntParticipants = new List<Internal_Participant__c>();
        List<Internal_Participant__c> listIntParticipantsToUnflag = new List<Internal_Participant__c>();
        Map<Id,Meeting_Summary__c> mapMeetingSummaryById;
        Set<Id> setMeetingSummaryIds = new Set<Id>();
        
        //Get owner IDs
        Set<Id> ownerIDs = (new map<id, User>([SELECT Id FROM User WHERE isActive = true])).keySet();
        // Iterate over Int Participant records and extract only those who have their Meeting_Owner__c field flagged
        for(Internal_Participant__c IntPart : mapNewIntParticipants.values()){
            setMeetingSummaryIds.add(IntPart.Meeting__c);
            if(IntPart.Meeting_Owner__c == True) {           	
                listInsertedIntParticipants.add(IntPart);
            }                
        }

        // Query all Meeting Summary records in scope
        mapMeetingSummaryById = new Map<Id,Meeting_Summary__c>([SELECT Id, OwnerId FROM Meeting_Summary__c WHERE Id IN: setMeetingSummaryIds]);
        
        // Query all Int Participant records to be unflagged (those associated to any Meeting Summary record and NOT in mapNewIntParticipants)
        listIntParticipantsToUnflag = [SELECT Id, Meeting_Owner__c, Meeting__c, Participant_Name__c FROM Internal_Participant__c WHERE Id NOT IN: mapNewIntParticipants.keySet() AND Meeting__c IN: setMeetingSummaryIds];
        
        // For all Int Participants that are flagged as Meeting Owner, confirm they are the Meeting Owner and if not update Meeting Summary record
        for(Internal_Participant__c IntPart :listInsertedIntParticipants){
            Meeting_Summary__c tempMeetingSummary = mapMeetingSummaryById.get(IntPart.Meeting__c);
            if(tempMeetingSummary.OwnerId != IntPart.Participant_Name__c ){
                if(ownerIDs.contains(IntPart.Participant_Name__c)){
                    tempMeetingSummary.OwnerId = IntPart.Participant_Name__c ;
                	mapMeetingSummaryById.put(IntPart.Meeting__c, tempMeetingSummary);
                }
            }
        }
        
        // For all other Int Participants, set the Meeting Owner flag to false
        for(Internal_Participant__c IntPart :listIntParticipantsToUnflag){
            if(IntPart.Participant_Name__c != mapMeetingSummaryById.get(IntPart.Meeting__c).OwnerId){
                IntPart.Meeting_Owner__c = false;
            }            
        }
        
        update mapMeetingSummaryById.values();
        update listIntParticipantsToUnflag;
    }
    
	/**
     * @description Identifies the Int Participant records sent for deletion with the Meeting Owner field flagged, and blocks the transaction.
     * 
     * @param mapOldIntParticipants    Int Participant records with old values before delete happened
     */
    public void verifyOnwershipBeforeDelete (Map<Id,Internal_Participant__c> mapOldIntParticipants) {
        for(Internal_Participant__c part: mapOldIntParticipants.values()){
            if(part.Meeting_Owner__c){
                part.addError('This record cannot be deleted due it is flagged as Meeting Owner.');
            }
        }
    }

	/**
     * @description Identifies the Int Participant records sent for deletion and sync the corresponding lookup fields in the Meeting Summary object.
     * 
     * @param mapOldIntParticipants    Int Participant records with old values before delete happened
     */
    public void syncMeetingSummaryBeforeDelete (Map<Id,Internal_Participant__c> mapOldIntParticipants) {
        Set<Id> meetingIds = new Set<Id>();
        Map<Id, Set<Id>> externalParentIdsMap = new Map<Id, Set<Id>>();
        for(Internal_Participant__c part: mapOldIntParticipants.values()){
            Set<Id> tempIds = new Set<Id>();
            if(!String.isBlank(part.Participant_Name_Contact__c)){
                tempIds.add(part.Participant_Name_Contact__c);
                meetingIds.add(part.Meeting__c);
            }
            if(!String.isBlank(part.Participant_Name_Lead__c)){
                tempIds.add(part.Participant_Name_Lead__c);
                meetingIds.add(part.Meeting__c);
            }
            if(tempIds.size() > 0){
                if(externalParentIdsMap.get(part.Meeting__c) != null){
                    externalParentIdsMap.get(part.Meeting__c).addAll(tempIds);
                }
                else{
                    externalParentIdsMap.put(part.Meeting__c, tempIds);
                }
            }
        }
        List<Meeting_Summary__c> meetingList = [SELECT Id, Primary_Advertiser_Contact__c, Primary_Agency_Contact__c, Lead__c FROM Meeting_Summary__c WHERE Id IN :meetingIds];
        Boolean needUpdateFlag = false;
        for (Meeting_Summary__c m : meetingList) {
            Set<Id> externalIds2Delete = externalParentIdsMap.get(m.Id);
            if(externalIds2Delete.contains(m.Primary_Advertiser_Contact__c)){
                m.Primary_Advertiser_Contact__c = null;
                needUpdateFlag = true;
            }
            if(externalIds2Delete.contains(m.Primary_Agency_Contact__c)){
                m.Primary_Agency_Contact__c = null;
                needUpdateFlag = true;
            }
            if(externalIds2Delete.contains(m.Lead__c)){
                m.Lead__c = null;
                needUpdateFlag = true;
            }
        }
        if(needUpdateFlag){
            V2SA_Trg_Meeting_Summary.skipAfterUpdateTrigger = true;
            update meetingList;
        }
    }
}