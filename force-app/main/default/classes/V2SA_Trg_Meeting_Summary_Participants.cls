/**
 *  Helper class for V2SA_Trg_Meeting_Summary class to handle automated creation of ACBJ Participants
 */
public class V2SA_Trg_Meeting_Summary_Participants {
    /**
     * @description	Create a ACBJ Participant record for newly created Meeting Summaries (making it the Owner).
     * @param listMeetingSummaries  List of Meeting Summaries to process.
     */
    public void addOwnerAsMeetingParticipant(List<Meeting_Summary__c> listMeetingSummaries){
        List<Internal_Participant__c> listACBJPartsToCreate = new List<Internal_Participant__c>();
		
        // Iterate over Meeting Summary records and create a ACBJ Participant for the record Owner
        for(Meeting_Summary__c meetSum : listMeetingSummaries){
            Internal_Participant__c newPart = new Internal_Participant__c();
            newPart.Participant_Name__c = meetSum.OwnerId;
            newPart.Meeting_Owner__c = true;
            newPart.Meeting__c = meetSum.Id;
            listACBJPartsToCreate.add(newPart);                 
        }
        
        system.debug('*** listACBJPartsToCreate --> ' + listACBJPartsToCreate);
        insert listACBJPartsToCreate;
        
    }
    
    /**
     * @description	Create a ACBJ Participant record for newly created Meeting Summaries (making it the Owner).
     * @param listMeetingSummaries  List of Meeting Summaries to process.
     */
    public void addNewOwnerAsMeetingParticipant(List<Meeting_Summary__c> listMeetingSummaries, Set<Id> setIdMeetingSummaries){
        
        List<Internal_Participant__c> listACBJPartsToCreate = new List<Internal_Participant__c>();
        Map<Id,Set<Id>> mapExistingACBJPartsFullMeetingSummaryId = new Map<Id,Set<Id>>();
        Map<Id,Map<Id,Internal_Participant__c>> mapExistingACBJPartsFull = new Map<Id,Map<Id,Internal_Participant__c>>();
        List<Internal_Participant__c> listACBJPartsExisting = [SELECT Id, Participant_Name__c, Meeting__c, Meeting_Owner__c FROM Internal_Participant__c WHERE Meeting__c IN: setIdMeetingSummaries];
        List<Internal_Participant__c> listACBJPartsToUnflag = new List<Internal_Participant__c>();
        
        // Populate both maps (one with a Set of Ids, one with a nested map with the full objects) of ACBJ Participants
        for(Internal_Participant__c ACBJPart : listACBJPartsExisting){
            if(mapExistingACBJPartsFullMeetingSummaryId.containsKey(ACBJPart.Meeting__c)){	// If key exists for the Meeting Summary, add records to the set/map
                mapExistingACBJPartsFullMeetingSummaryId.get(ACBJPart.Meeting__c).add(ACBJPart.Participant_Name__c);
                mapExistingACBJPartsFull.get(ACBJPart.Meeting__c).put(ACBJPart.Participant_Name__c,ACBJPart);
            }else{	// If key doesn't exist for the Meeting Summary, create new entry and instantiate set/map variables
                mapExistingACBJPartsFullMeetingSummaryId.put(ACBJPart.Meeting__c, new Set<Id>{ACBJPart.Participant_Name__c});
                mapExistingACBJPartsFull.put(ACBJPart.Meeting__c, new Map<Id,Internal_Participant__c>{ACBJPart.Participant_Name__c => ACBJPart});
            }
        }
        
        // Iterate over Meeting Summary records and assess the scenario
        // 1st Scenario: No ACBJ Participant record exist for the new Owner of the Meeting Summary (or none at all exist) -> create new ACBJ Participant
        // 2nd Scenario: A ACBJ Participant record exist for the new Owner of the Meeting Summary -> update "Meeting Owner" flag on record
        // 3rd scenario: none of the above -> skip this Meeting Summary record (no changes needed)
        for(Meeting_Summary__c meetSum : listMeetingSummaries){
            if(!(mapExistingACBJPartsFullMeetingSummaryId.get(meetSum.Id).contains(meetSum.OwnerId)) || mapExistingACBJPartsFullMeetingSummaryId.size() == 0){
                Internal_Participant__c newPart = new Internal_Participant__c();
                newPart.Participant_Name__c = meetSum.OwnerId;
                newPart.Meeting_Owner__c = true;
                newPart.Meeting__c = meetSum.Id;
                listACBJPartsToCreate.add(newPart);                 
            }else if(mapExistingACBJPartsFullMeetingSummaryId.get(meetSum.Id).contains(meetSum.OwnerId) && V2SA_Trg_InternalParticipant_Owner.isUpdateFromInternalPart == FALSE){
                Internal_Participant__c newPart = new Internal_Participant__c();
                newPart.Id = mapExistingACBJPartsFull.get(meetSum.Id).get(meetSum.OwnerId).Id;
                newPart.Meeting_Owner__c = true;
                listACBJPartsToCreate.add(newPart); 
            }else{
                continue;
            }
        }
        
        // Unflag all other ACBJ Participant records to ensure only the newly created/updated one is the Owner
        set<id> ACBJPartsToUnflagIDs = new set<id>();
        for(Internal_Participant__c ACBJPart : listACBJPartsExisting){
            if(ACBJPart.Meeting_Owner__c == FALSE)
                continue;
            else {
                for(Meeting_Summary__c ms : listMeetingSummaries){
                    if(!ACBJPartsToUnflagIDs.contains(ACBJPart.Id)) {
                        if(ACBJPart.Participant_Name__c != ms.OwnerId){
                        	ACBJPart.Meeting_Owner__c = FALSE;
                			listACBJPartsToUnflag.add(ACBJPart);
                            ACBJPartsToUnflagIDs.add(ACBJPart.Id);
                    	}
                    }
                                        
				}                    
            }
        }
        
        if(V2SA_Trg_InternalParticipant_Owner.isUpdateFromInternalPart == false)
        update listACBJPartsToUnflag;
        
        system.debug('*** listACBJPartsToUnflag --> ' + listACBJPartsToUnflag);
        upsert listACBJPartsToCreate;
		
    }
    
    /**
     * @description	Create External Participant records for Primary Advertiser Contact on Meeting Summaries
     * @param listMeetingSummaries  List of Meeting Summaries to process.
     */
    public void addPrimaryAdvContactAsMeetingParticipant(List<Meeting_Summary__c> listMeetingSummaries){
        
        system.debug('*** addPrimaryAdvContactAsMeetingParticipant --> inside method');
        List<Internal_Participant__c> listExtADVPartsToCreate = new List<Internal_Participant__c>();
        for(Meeting_Summary__c meetSum : listMeetingSummaries){
            if(meetSum.Primary_Advertiser_Contact__c != null){
                // Create External Participant record for Primary Advertiser Contact
                Internal_Participant__c newAdvExtPart = new Internal_Participant__c();
                newAdvExtPart.Participant_Name_Contact__c = meetSum.Primary_Advertiser_Contact__c ;
                //newAdvExtPart.Primary_Advertiser_Contact__c = true;	// Mark this record as Primary Contact
                newAdvExtPart.Meeting__c = meetSum.Id;
                newAdvExtPart.ParticipantType__c = 'External';
                listExtADVPartsToCreate.add(newAdvExtPart); 
                
            }
        }
        
        system.debug('*** listExtADVPartsToCreate --> ' + listExtADVPartsToCreate);
    
        // Insert newly created External Partipants
        if(listExtADVPartsToCreate.size() > 0)
	        insert listExtADVPartsToCreate;
       
    }
    
    /**
     * @description		Create External Participant records for Primary Agency Contacts on Meeting Summaries
     * @param listMeetingSummaries  List of Meeting Summaries to process.
     */
    public void addPrimaryAgyContactAsMeetingParticipant(List<Meeting_Summary__c> listMeetingSummaries){
        
        List<Internal_Participant__c> listExtAgyPartsToCreate = new List<Internal_Participant__c>();
        for(Meeting_Summary__c meetSum : listMeetingSummaries){
            if(meetSum.Primary_Agency_Contact__c != null){
                // Create External Participant record for Primary Agency Contact
                Internal_Participant__c newAgyExtPart = new Internal_Participant__c();
                newAgyExtPart.Participant_Name_Contact__c = meetSum.Primary_Agency_Contact__c  ;
                //newAgyExtPart.Primary_Agency_Contact__c  = true;	// Mark this record as Primary Contact
                newAgyExtPart.Meeting__c = meetSum.Id;
                newAgyExtPart.ParticipantType__c = 'External';
                listExtAgyPartsToCreate.add(newAgyExtPart);  
            }
        }
        
        
        // Insert newly created External Partipants
        if(listExtAgyPartsToCreate.size() > 0)
	        insert listExtAgyPartsToCreate;  
		
    }

    /**
     * @description		Create External Participant records for Leads on Meeting Summaries
     * @param listMeetingSummaries  List of Meeting Summaries to process.
     */
    public void addLeadsAsMeetingParticipant(List<Meeting_Summary__c> listMeetingSummaries){        
        List<Internal_Participant__c> leadParticipants = new List<Internal_Participant__c>();
        for(Meeting_Summary__c meetSum : listMeetingSummaries){
            if(meetSum.Lead__c != null){
                Internal_Participant__c part = new Internal_Participant__c();
                part.Participant_Name_Lead__c = meetSum.Lead__c  ;
                part.Meeting__c = meetSum.Id;
                part.ParticipantType__c = 'External';
                leadParticipants.add(part);  
            }
        }        
        
        // Insert newly created External Partipants
        if(leadParticipants.size() > 0)
	        insert leadParticipants;  		
    }
    
    /**
     * @description		
     * Confirm that current Meeting Summary records have seen an update to Primary_Advertiser_Contact__c or Primary_Agency_Contact__c
     * and if so, unflag current contacts related to the meeting summary record. 	
     */
    public void updatePrimaryContactMeetingParticipants(Map <Id, Meeting_Summary__c> mapNewMeetingSummaries, Map <Id, Meeting_Summary__c> mapOldMeetingSummaries){
        Map<Id, Meeting_Summary__c> listMeetingSummariesForAdvs = new Map<Id, Meeting_Summary__c>();
        Map<Id, Meeting_Summary__c> listMeetingSummariesForAgys = new Map<Id, Meeting_Summary__c>();
        Map<Id, Meeting_Summary__c> listMeetingSummariesForLeads = new Map<Id, Meeting_Summary__c>();
        Set<id> meetingSummaryIds = new Set<id>();

        Set<id> externalParticipants = new Set<id>();
        Set<id> externalParticipantsNew = new Set<id>();

        for(Meeting_Summary__c meetSum : mapNewMeetingSummaries.values()){
            if(mapOldMeetingSummaries.get(meetSum.Id).Primary_Advertiser_Contact__c != mapNewMeetingSummaries.get(meetSum.Id).Primary_Advertiser_Contact__c){
                meetingSummaryIds.add(mapOldMeetingSummaries.get(meetSum.Id).id);
                system.debug('ids'+ mapOldMeetingSummaries.get(meetSum.Id));
                listMeetingSummariesForAdvs.put(meetSum.Id, meetSum);
                externalParticipants.add(mapOldMeetingSummaries.get(meetSum.Id).Primary_Advertiser_Contact__c);
                externalParticipantsNew.add(mapNewMeetingSummaries.get(meetSum.Id).Primary_Advertiser_Contact__c);

            }
            if(mapOldMeetingSummaries.get(meetSum.Id).Primary_Agency_Contact__c != mapNewMeetingSummaries.get(meetSum.Id).Primary_Agency_Contact__c){
                meetingSummaryIds.add(mapOldMeetingSummaries.get(meetSum.Id).id);
                listMeetingSummariesForAgys.put(meetSum.Id, meetSum);
                externalParticipants.add(mapOldMeetingSummaries.get(meetSum.Id).Primary_Agency_Contact__c);
                externalParticipantsNew.add(mapNewMeetingSummaries.get(meetSum.Id).Primary_Agency_Contact__c);
            }
            if(mapOldMeetingSummaries.get(meetSum.Id).Lead__c != mapNewMeetingSummaries.get(meetSum.Id).Lead__c){
                meetingSummaryIds.add(mapOldMeetingSummaries.get(meetSum.Id).id);
                listMeetingSummariesForLeads.put(meetSum.Id, meetSum);
                externalParticipants.add(mapOldMeetingSummaries.get(meetSum.Id).Lead__c);
                externalParticipantsNew.add(mapNewMeetingSummaries.get(meetSum.Id).Lead__c);
            }
        }

        externalParticipants.remove(null);
        externalParticipantsNew.remove(null);

        if(externalParticipantsNew.size() > 0){
            for (Internal_Participant__c ip : [ SELECT Id, Meeting__c, Participant_Name_Contact__c, Participant_Name_Lead__c FROM Internal_Participant__c WHERE Meeting__c IN :meetingSummaryIDs AND 
            (Participant_Name_Contact__c IN :externalParticipantsNew OR Participant_Name_Lead__c IN :externalParticipantsNew)
            AND ParticipantType__c = 'External']) {
                system.debug('*** updatePrimaryContactMeetingParticipants  REMOVING DUPLICATES--> ' + ip);
                if(listMeetingSummariesForAdvs.get(ip.Meeting__c)?.Primary_Advertiser_Contact__c == ip.Participant_Name_Contact__c)
                    listMeetingSummariesForAdvs.remove(ip.Meeting__c);
                if(listMeetingSummariesForAgys.get(ip.Meeting__c)?.Primary_Agency_Contact__c == ip.Participant_Name_Contact__c)
                    listMeetingSummariesForAgys.remove(ip.Meeting__c);
                if(listMeetingSummariesForLeads.get(ip.Meeting__c)?.Lead__c == ip.Participant_Name_Lead__c)
                    listMeetingSummariesForLeads.remove(ip.Meeting__c);
            }   
        }

        system.debug('*** updatePrimaryContactMeetingParticipants --> ' + externalParticipants);
        if(listMeetingSummariesForAdvs.values().size() > 0 || listMeetingSummariesForAgys.values().size() > 0){
            //Remove all the External Participants with a Participant_Name_Contact__c matching the meeting Primary_Agency_Contact__c/Primary_Advertiser_Contact__c, independent from the meeting
            if(externalParticipants.size() > 0){   
                List<Internal_Participant__c> setParticipantsRelatedToSummaryMeeting = [ SELECT Id 
                                                                                    FROM Internal_Participant__c 
                                                                                    WHERE Meeting__c IN :meetingSummaryIDs 
                                                                                    AND Participant_Name_Contact__c IN :externalParticipants AND Participant_Name_Contact__c != null AND ParticipantType__c = 'External'];
                delete  setParticipantsRelatedToSummaryMeeting;
            }
            addPrimaryAdvContactAsMeetingParticipant(listMeetingSummariesForAdvs.values());
            addPrimaryAgyContactAsMeetingParticipant(listMeetingSummariesForAgys.values());           
        }

        if(listMeetingSummariesForLeads.values().size() > 0){
            if(externalParticipants.size() > 0){   
                List<Internal_Participant__c> setParticipantsRelatedToSummaryMeeting = [ SELECT Id 
                                                                                    FROM Internal_Participant__c 
                                                                                    WHERE Meeting__c IN :meetingSummaryIDs 
                                                                                    AND Participant_Name_Lead__c IN :externalParticipants AND Participant_Name_Lead__c != null AND ParticipantType__c = 'External'];
                delete  setParticipantsRelatedToSummaryMeeting;
            }
            addLeadsAsMeetingParticipant(listMeetingSummariesForLeads.values());
        }
    }
}