public class V2_PartMgr {
  
    /************************** Variables *******************************/
    /************************** ********* *******************************/
    @AuraEnabled
    public static Meeting_Summary__c meetingSummary { get; set; }
    @AuraEnabled
    public static String selectObject { get; set; } { selectObject = 'Meeting Participants'; }
    @AuraEnabled
    public static List<SelectOption> picklistSearchObject { get; set; }
    @AuraEnabled
    public static Integer count {get; set;}
    @AuraEnabled
    public static List<Contact> listAdvContacts { get; set;}
    @AuraEnabled
    public static List<Contact> listAgyContacts { get; set;}
    @AuraEnabled
    public static List<User> listRelatedUsers { get; set;}
    @AuraEnabled
    public static Set<Id> setExistingParticipants { get; set;}
    @AuraEnabled
    public static Map<Id,Internal_Participant__c> mapExistingExtParticipants { get; set;}
    @AuraEnabled
    public static Map<Id,Internal_Participant__c> mapExistingExtLeadParticipants { get; set;}
    @AuraEnabled
    public static Map<Id,Internal_Participant__c> mapExistingForbesParticipants { get; set;}
    @AuraEnabled
    public static Set<Id> setExistingPartUserIds { get; set;}
    @AuraEnabled
    public static Boolean renderRefreshMsg { get; set;}
    @AuraEnabled
    public static Account advertiserAccount { get; set;} { advertiserAccount = new Account();}
    @AuraEnabled
    public static Account agencyAccount { get; set;} { agencyAccount = new Account();}
    @AuraEnabled
    public static String advertiserPicklistVal { get; set;}
    @AuraEnabled
    public static String agencyPicklistVal { get; set;}
    @AuraEnabled
    public static List<participantCandidateWrapper> listParticipantCandidates { get; set;}
    private final static Integer MAX_LOOKUP_RESULTS = 5;
    public final static Integer MAX_CANDIDATES = 7;
    
    /************************** END Variables *******************************/
    /************************** ********* *******************************/
    
     // Controller Constructor
    @AuraEnabled
    public static void V2_PartMgr_Init(Meeting_Summary__c meetingRecord){
        renderRefreshMsg = false;
        count = 0;
        listParticipantCandidates = new List<participantCandidateWrapper>();
        listRelatedUsers = new List<User>();
        listAdvContacts = new List<Contact>();
        listAgyContacts = new List<Contact>();
        meetingSummary = meetingRecord; //(Meeting_Summary__c)stdController.getRecord();
        setExistingParticipants = new Set<Id>();
        setExistingPartUserIds = new Set<Id>();
        mapExistingExtParticipants = new Map<Id,Internal_Participant__c>();
        mapExistingExtLeadParticipants = new Map<Id,Internal_Participant__c>();
        mapExistingForbesParticipants = new Map<Id,Internal_Participant__c>();
        
        if(meetingSummary.Advertiser__c != null){
            advertiserAccount = [SELECT Id, Name FROM Account WHERE Id =: meetingSummary.Advertiser__c LIMIT 1];
            advertiserPicklistVal = advertiserAccount.Name + ' Contacts';
        }else{
            advertiserPicklistVal = '';
            // MT@V2SA - 5/17/208 - Instantiace advertiserAccount variable to prevent nullpointers when filtering by its ID on SOQL
            advertiserAccount = new Account();
        }
            
        
        if(meetingSummary.Agency__c != null){
            agencyAccount = [SELECT Id, Name FROM Account WHERE Id =: meetingSummary.Agency__c LIMIT 1];
            agencyPicklistVal = agencyAccount.Name + ' Contacts';
        }else{
            agencyPicklistVal = '';    
            // MT@V2SA - 5/17/208 - Instantiace agencyAccount variable to prevent nullpointers when filtering by its ID on SOQL
            agencyAccount = new Account();
        }

        
        // Identify existing External/Forbes Participant records
        for(Internal_Participant__c forbesPart : [SELECT Id, Participant_Name__c, Participant_Name_Text__c, Title__c, Participant_Notes__c, ParticipantType__c FROM Internal_Participant__c  WHERE Meeting__c =: meetingSummary.Id AND ParticipantType__c = 'Internal']){
          setExistingParticipants.add(forbesPart.Participant_Name__c);         
            setExistingPartUserIds.add(forbesPart.Participant_Name__c);
            mapExistingForbesParticipants.put(forbesPart.Participant_Name__c, forbesPart);
        }

		//April 17, 2018: Added "Participant_Name__r.Account.Id" so the Account Name is linkeable.
        for(Internal_Participant__c extPart : [SELECT Id, Participant_Name_Contact__c, Participant_Name__r.Account.Id, Participant_Name_Text__c, Title__c, Account__c, Level_of_Influence__c, ParticipantType__c  FROM Internal_Participant__c WHERE Meeting__c =: meetingSummary.Id AND ParticipantType__c = 'External' AND Participant_Name_Contact__c != null]){
            setExistingParticipants.add(extPart.Participant_Name_Contact__c);       
              mapExistingExtParticipants.put(extPart.Participant_Name_Contact__c, extPart);
        }   

        //April 17, 2018: Added "Participant_Name__r.Account.Id" so the Account Name is linkeable.
        for(Internal_Participant__c extLeadPart : [SELECT Id, Participant_Name_Contact__c, Participant_Name__r.Account.Id, Participant_Name_Text__c, Title__c, Account__c, Level_of_Influence__c, ParticipantType__c, Participant_Name_Lead__c  FROM Internal_Participant__c WHERE Meeting__c =: meetingSummary.Id AND ParticipantType__c = 'External' AND Participant_Name_Lead__c != null]){
        setExistingParticipants.add(extLeadPart.Participant_Name_Lead__c);       
            mapExistingExtLeadParticipants.put(extLeadPart.Participant_Name_Lead__c, extLeadPart);
        }        
        
        // Call logic to complete remaining page setup tasks
        //findParticipantCandidates();    // Generates wrapper records for any found External/Forbes Participant records
    }
    
    private static void asignIsInternalToList(List<participantCandidateWrapper> participantsList){
        for (ParticipantCandidateWrapper candidateWrapper : participantsList) {
    		//String objPrefix = candidateWrapper.parentId.substring(0,3);
    		String participantType = candidateWrapper.participantType;
                
            if(participantType != null && participantType.contains('External')){
                candidateWrapper.isInternal = false;
            }
            else if(participantType == 'Internal'){
                candidateWrapper.isInternal = true;
            }
        }
    }

    public static limitedCandidatesWrapper takeLimitedResults(List<participantCandidateWrapper> listCandidates, boolean isViewAll){
        List<participantCandidateWrapper> limitedResults = new List<participantCandidateWrapper>();
        Integer counter = 0;
        
        if(isViewAll) {
             return new limitedCandidatesWrapper(false, listCandidates);
        }
                
        while(counter<MAX_CANDIDATES && counter<listCandidates.size()) {
            limitedResults.add(listCandidates[counter++]);
        }
        return new limitedCandidatesWrapper(listCandidates.size() > MAX_CANDIDATES, limitedResults);
    }
    
    //AC@V2Sa: March 15, 2018 
    @AuraEnabled
    public static limitedCandidatesWrapper getParticipantCandidatePicklist(String textToSearch, String meetingSummaryID, boolean isViewAll){
        selectObject = textToSearch;
        Meeting_Summary__c meetingRecord = [SELECT Id, OwnerId, Advertiser__c, Agency__c FROM Meeting_Summary__c WHERE Id = :meetingSummaryID LIMIT 1];
        V2_PartMgr_Init(meetingRecord);
        findParticipantCandidatesByPicklist();
        system.debug('*******HEY****');
        system.debug(listAdvContacts.size());
        system.debug(listAgyContacts.size());
        generateWrappers(isViewAll);
        
        asignIsInternalToList(listParticipantCandidates);
        system.debug('*******HEY2****'+ listParticipantCandidates);
            
        return takeLimitedResults(listParticipantCandidates, isViewAll);
    }
    
    //AC@V2Sa: March 15, 2018
    @AuraEnabled
    public static void findParticipantCandidatesByPicklist(){
        // Clear all values from current lists
        listParticipantCandidates.clear();    
        listAdvContacts.clear();
        listAgyContacts.clear();
        listRelatedUsers.clear();
        
        // Preemptively query associated Users
        Set<Id> setAccTeamMemberIds = new Set<Id>();
        for(AccountTeamMember accTeamMember : [SELECT UserId FROM AccountTeamMember WHERE AccountId =: advertiserAccount.Id OR AccountId =: agencyAccount.Id]){
            setAccTeamMemberIds.add(accTeamMember.UserId);
        }
        
        // Define set variable for SOQL Querying on unrelated contacts/users
        Set<ID> setRelatedContactIDs = new Set<Id>();    
        
        // Query Contact/User records for potential Participants based on picklist input
   		if(selectObject.equals('All Related Contacts/Users')){
            listAdvContacts = [SELECT Id, Name, Title, Account.Name,Level_of_Influence__c  FROM Contact WHERE Status__c != 'Inactive' and Account.Id =: meetingSummary.Advertiser__c];
            listAgyContacts = [SELECT Id, Name, Title, Account.Name,Level_of_Influence__c FROM Contact WHERE Status__c != 'Inactive' and Account.Id =: meetingSummary.Agency__c];
            listRelatedUsers = [SELECT Id, Name, Title, SmallPhotoUrl, CompanyName FROM User WHERE isActive=true and (Id IN: setAccTeamMemberIds OR Id =: meetingSummary.OwnerId)];
        }else if(selectObject.equals(advertiserPicklistVal)){
            listAdvContacts = [SELECT Id, Name, Title, Account.Name,Level_of_Influence__c FROM Contact WHERE Status__c != 'Inactive' and Account.Id =: meetingSummary.Advertiser__c];
        }else if(selectObject.equals(agencyPicklistVal)){
            listAgyContacts = [SELECT Id, Name, Title, Account.Name,Level_of_Influence__c FROM Contact WHERE Status__c != 'Inactive' and Account.Id =: meetingSummary.Agency__c];
        }else if(selectObject.equals('Forbes Account Team')){
            // Query for Users based on Account Team Membership
            listRelatedUsers = [SELECT Id, Name, Title, SmallPhotoUrl, CompanyName FROM User WHERE isActive=true and (Id IN: setAccTeamMemberIds OR Id =: meetingSummary.OwnerId)];
        }else if(selectObject.equals('Meeting Participants')){
            generateWrappersExistingParts();
        }            
    }
    
    @AuraEnabled
    public static List<V2_LookupSearchResult> searchByText(String searchTerm, List<String> selectedIds, String meetingSummaryID) {
       	// Prepare query paramters
        searchTerm = '%' + searchTerm + '%';
		Meeting_summary__c meetingSummary = [select id, Advertiser__c, Agency__c from Meeting_summary__c where id=: meetingSummaryID];
        
      	V2_PartMgr_Init(meetingSummary);
                
        
        List<User> userSearchResults = [select Id, Name, Title, SmallPhotoUrl, UserRole.Name, Profile.Name, CompanyName from User WHERE isActive=true and id NOT IN :selectedIds AND id NOT IN :setExistingParticipants and Name like :searchTerm
                                        LIMIT :MAX_LOOKUP_RESULTS];
        
        /*List<Contact> contactSearchResults = [select Id, Name, Title, AccountId, Account.Name, Level_of_Influence__c from Contact WHERE Status__c != 'Inactive'
                                           and id NOT IN :selectedIds AND id NOT IN :setExistingParticipants and Name like :searchTerm
                                           AND (Account.Id =: meetingSummary.Advertiser__c OR Account.Id =: meetingSummary.Agency__c) LIMIT :MAX_LOOKUP_RESULTS];*/
        
        List<Contact> contactSearchResults = [select Id, Name, Title, AccountId, Account.Name, Level_of_Influence__c from Contact WHERE Status__c != 'Inactive'
                                           and id NOT IN :selectedIds AND id NOT IN :setExistingParticipants and Name like :searchTerm LIMIT :MAX_LOOKUP_RESULTS];
      
        List<Lead> leadsSearchResults = [select Id, Title, Name, Status, Company FROM Lead WHERE IsConverted = false
                                           and Id NOT IN :selectedIds AND Id NOT IN :setExistingParticipants and Name like :searchTerm LIMIT :MAX_LOOKUP_RESULTS];
        // Prepare results
        List<V2_LookupSearchResult> results = new List<V2_LookupSearchResult>();

        String userIcon = 'standard:user';
        for (User usr : userSearchResults) {
            
            participantCandidateWrapper partWrapper = new participantCandidateWrapper(usr);
            partWrapper.parentType = 'Forbes User';
            partWrapper.participantType = 'Internal';
            partWrapper.index = listParticipantCandidates.size();

            listParticipantCandidates.add(partWrapper);      

            partWrapper.isInternal = true;
            
            if(results.size() < MAX_LOOKUP_RESULTS){
                results.add(new V2_LookupSearchResult(usr.Id, 'User', userIcon, usr.Name, 'User • '+ partWrapper.AccountName, partWrapper));
            }            
        }

        // Extract Opportunities & convert them into V2_LookupSearchResult
        String contactIcon = 'standard:contact';
        for (Contact cont : contactSearchResults) {
            
            participantCandidateWrapper partWrapper = new participantCandidateWrapper(cont);
            partWrapper.parentType = 'Other Contact';
            partWrapper.participantType = 'External - Contact';
            partWrapper.index = listParticipantCandidates.size();
            
            listParticipantCandidates.add(partWrapper);
            
           	partWrapper.isInternal = false;
 
            if(results.size() - userSearchResults.size() < MAX_LOOKUP_RESULTS){
                 results.add(new V2_LookupSearchResult(cont.Id, 'Contact', contactIcon, cont.Name, 'Contact • '+ partWrapper.AccountName, partWrapper));
            }           
        }
        
        // Extract Leads & convert them into V2_LookupSearchResult
        String leadIcon = 'standard:lead';
        for (Lead lead : leadsSearchResults) {
            
            participantCandidateWrapper partWrapper = new participantCandidateWrapper(lead);
            partWrapper.parentType = 'Lead';
            partWrapper.participantType = 'External - Lead';
            partWrapper.index = listParticipantCandidates.size();
            
            listParticipantCandidates.add(partWrapper);
            
           	partWrapper.isInternal = false;
 
            if(results.size() - userSearchResults.size() - contactSearchResults.size() < MAX_LOOKUP_RESULTS){
                 results.add(new V2_LookupSearchResult(lead.Id, 'Lead', leadIcon, lead.Name, 'Lead • '+ partWrapper.AccountName, partWrapper));
            }           
        }
        return results;
    }
    
    @AuraEnabled
    public static offsetCandidatesWrapper getTextSearchPartWrappersByOffset(String searchTerm, String meetingSummaryID, integer queryLimit, integer offset, boolean contactsQueried) {
        Meeting_summary__c meetingSummary = [select id, Advertiser__c, Agency__c from Meeting_summary__c where id=: meetingSummaryID];
        V2_PartMgr_Init(meetingSummary);
        searchTerm = '%' + searchTerm + '%';
        system.debug(searchTerm);
        system.debug(meetingSummaryID);
        system.debug(queryLimit);
        system.debug(offset);
        system.debug(contactsQueried);
        List<User> users = new List<User>();
        
        if(!contactsQueried){
             users = [SELECT Id, Name, Title, SmallPhotoUrl, UserRole.Name, Profile.Name, CompanyName from USER WHERE isActive=true and id NOT IN :setExistingParticipants and Name like :searchTerm order by Name  Limit :queryLimit OFFSET :offset];
                system.debug('paso 5');
        }
       
        List<Contact> contacts = new List<Contact>();
        
        if(users.size()<queryLimit){
            if(!contactsQueried){
                contactsQueried = true;
                offset = 0;
            }
            // MT@V2SA - 4/18/2019 - Updated Contact query parameter to ensure text-based search looks for ALL contacts in the Org when the overlay
            // is launched from the text search combobox.
            contacts = [SELECT Id, Name, Title, AccountId, Account.Name, Level_of_Influence__c from CONTACT WHERE Status__c != 'Inactive' and id NOT IN :setExistingParticipants and Name like :searchTerm 
                        /*AND (Account.Id =: meetingSummary.Advertiser__c OR Account.Id =: meetingSummary.Agency__c)*/ order by Name Limit :queryLimit OFFSET :offset];
        }
        List<Lead> leads = new List<Lead>();
        
        if(users.size() + contacts.size() < queryLimit){
            leads = [SELECT Id, Title, Name, Status, Company FROM Lead WHERE IsConverted = false and id NOT IN :setExistingParticipants and Name like :searchTerm order by Name  Limit :queryLimit OFFSET :offset];
            system.debug('getTextSearchPartWrappersByOffset - ' + leads);
        }
       
        
        for (User usr : users) {
            
            participantCandidateWrapper partWrapper = new participantCandidateWrapper(usr);
            partWrapper.parentType = 'Forbes User';
            partWrapper.index = listParticipantCandidates.size();

            listParticipantCandidates.add(partWrapper);      
            //String objPrefix = partWrapper.parentId.substring(0,3);
            partWrapper.participantType = 'Internal';
            partWrapper.isInternal = true;
        }
        
        for (Contact cont : contacts) {
            
            participantCandidateWrapper partWrapper = new participantCandidateWrapper(cont);
            partWrapper.parentType = 'Other Contact';
            partWrapper.index = listParticipantCandidates.size();
            
            listParticipantCandidates.add(partWrapper);
            
            //String objPrefix = partWrapper.parentId.substring(0,3);
            partWrapper.participantType = 'External - Contact';
            partWrapper.isInternal = false;
                    
        }
        for (Lead ld : leads) {
            
            participantCandidateWrapper partWrapper = new participantCandidateWrapper(ld);
            partWrapper.parentType = 'Lead';
            partWrapper.index = listParticipantCandidates.size();

            listParticipantCandidates.add(partWrapper);      
            //String objPrefix = partWrapper.parentId.substring(0,3);
            partWrapper.participantType = 'External - Lead';
            partWrapper.isInternal = false;
        }
        offset += listParticipantCandidates.size();
        
        system.debug(new offsetCandidatesWrapper(contactsQueried, offset, listParticipantCandidates));
        return new offsetCandidatesWrapper(contactsQueried, offset, listParticipantCandidates);
    }
    
    public static void addWrappersToListBasedOnTheirExistence(boolean existent, boolean isViewAll){
        // Generate wrappers for each Adv Contact found
        system.debug('***WEPPP1**');
        system.debug(listAdvContacts.size());
        for(Contact ctc : listAdvContacts){
            participantCandidateWrapper partWrapper = new participantCandidateWrapper(ctc);
            partWrapper.parentType = 'Advertiser Contact';
            partWrapper.participantType = 'External - Contact';
            partWrapper.index = listParticipantCandidates.size();
            partWrapper.isSelected = setExistingParticipants.contains(ctc.Id) ? TRUE : FALSE;
            if(partWrapper.isSelected == TRUE)
                partWrapper.participantId = mapExistingExtParticipants.get(partWrapper.parentId).Id;
            
            if((existent && partWrapper.isSelected == TRUE) || (!existent && partWrapper.isSelected == false)){
               
                if(!isViewAll && listParticipantCandidates.size() > MAX_CANDIDATES){
                     return;
                }
                System.debug('paso adv add');
                listParticipantCandidates.add(partWrapper); 
            }
        }

        system.debug('***WEPPP2**');
        system.debug(listAgyContacts.size());
        // Generate wrappers for each Agy Contact found        
        for(Contact ctc : listAgyContacts){
            participantCandidateWrapper partWrapper = new participantCandidateWrapper(ctc);
            partWrapper.parentType = 'Agency Contact';
            partWrapper.participantType = 'External - Contact';
            partWrapper.index = listParticipantCandidates.size();
            partWrapper.isSelected = setExistingParticipants.contains(ctc.Id) ? TRUE : FALSE;
            if(partWrapper.isSelected == TRUE)
                partWrapper.participantId = mapExistingExtParticipants.get(partWrapper.parentId).Id;
            if((existent && partWrapper.isSelected == TRUE) || (!existent && partWrapper.isSelected == false)){
                system.debug('***MINUT****');
                system.debug(listParticipantCandidates.size());
                if(!isViewAll && listParticipantCandidates.size() > MAX_CANDIDATES){
                     return;
                }
                System.debug('paso agency add');
                listParticipantCandidates.add(partWrapper);
            }
        }
        
        system.debug('***WEPPP3**');
        system.debug(listRelatedUsers.size());
        // Generate wrappers for each User record
        for(User usr : listRelatedUsers){
            participantCandidateWrapper partWrapper = new participantCandidateWrapper(usr);
            partWrapper.parentType = 'Forbes User';
            partWrapper.participantType = 'Internal';
            partWrapper.index = listParticipantCandidates.size();
            partWrapper.isSelected = setExistingParticipants.contains(usr.Id) ? TRUE : FALSE;
            
            if(partWrapper.isSelected == TRUE){
                Internal_Participant__c intPart = mapExistingForbesParticipants.get(partWrapper.parentId);                
                partWrapper.participantId = intPart.Id;
                partWrapper.notes = intPart.Participant_Notes__c;
            }
            
            if((existent && partWrapper.isSelected == TRUE) || (!existent && partWrapper.isSelected == false)){
                if(!isViewAll && listParticipantCandidates.size() > MAX_CANDIDATES ){
                    return;
                }
            	listParticipantCandidates.add(partWrapper);

            }
        }
    }
    
     // Call method to generate wrapper variables for each and all Contact/User on the various lists
    @AuraEnabled
    public static void generateWrappers(boolean isViewAll){        
         addWrappersToListBasedOnTheirExistence(true, isViewAll);
         addWrappersToListBasedOnTheirExistence(false, isViewAll);
    }	
    
    //When the user searches for 'Existing Meeting Participants'
    public static void generateWrappersExistingParts(){        
        // Generate wrappers for each Adv Contact found
        for(Internal_Participant__c extPart : mapExistingExtLeadParticipants.values()){
            participantCandidateWrapper partWrapper = new participantCandidateWrapper();
            partWrapper.participantId = extPart.Id;
            partWrapper.parentId = extPart.Participant_Name_Lead__c;
            partWrapper.participantType = 'External - Lead';
            partWrapper.Name = extPart.Participant_Name_Text__c;
            partWrapper.LOI = extPart.Level_of_Influence__c;
            partWrapper.Title = extPart.Title__c;
            partWrapper.accountName = extPart.Account__c;
            partWrapper.parentType = 'Related Lead';
            partWrapper.isSelected = TRUE;
            
            listParticipantCandidates.add(partWrapper);
            
            
        }
        
        // Generate wrappers for each Lead found
        for(Internal_Participant__c extPart : mapExistingExtParticipants.values()){
            participantCandidateWrapper partWrapper = new participantCandidateWrapper();
            partWrapper.participantId = extPart.Id;
            partWrapper.parentId = extPart.Participant_Name_Contact__c;
            partWrapper.participantType = 'External - Contact';
            partWrapper.Name = extPart.Participant_Name_Text__c;
            partWrapper.LOI = extPart.Level_of_Influence__c;
            partWrapper.Title = extPart.Title__c;
            partWrapper.accountName = extPart.Account__c;
            partWrapper.accountId = extPart.Participant_Name__r.Account.Id; //April 17, 2018: Adding Account Id so the Account Name is linkeable.
            if(extPart.Account__c  == advertiserAccount.Name)
              partWrapper.parentType = 'Advertiser Contact';
            else if(extPart.Account__c  == agencyAccount.Name)
                partWrapper.parentType = 'Agency Contact';
          //  partWrapper.index = listParticipantCandidates.size();
            partWrapper.isSelected = TRUE;
            
            listParticipantCandidates.add(partWrapper);
            
            
        }
        map<Id, User> usrs =  new Map<Id, User>([Select Id, SmallPhotoUrl, CompanyName, Title FROM User where isActive=true and Id in: setExistingPartUserIds]);
        
        for(Internal_Participant__c intPart : mapExistingForbesParticipants.values()){
            participantCandidateWrapper partWrapper = new participantCandidateWrapper();
            partWrapper.participantId = intPart.Id;
            partWrapper.parentId = intPart.Participant_Name__c;
            partWrapper.participantType = intPart.ParticipantType__c;
            partWrapper.Name = intPart.Participant_Name_Text__c;
            partWrapper.Title = string.isBlank(usrs.get(intPart.Participant_Name__c)?.Title) ? '-' : usrs.get(intPart.Participant_Name__c)?.Title;
            partWrapper.accountName = string.isBlank(usrs.get(intPart.Participant_Name__c)?.CompanyName) ? 'Audacy' : usrs.get(intPart.Participant_Name__c)?.CompanyName;
            partWrapper.LOI = 0;
            partWrapper.parentType = 'Forbes User';
            partWrapper.notes = intPart.Participant_Notes__c ;
           // partWrapper.index = listParticipantCandidates.size();
            partWrapper.isSelected = TRUE;
            partWrapper.profilePicUrl = usrs.get(intPart.Participant_Name__c) != null ? usrs.get(intPart.Participant_Name__c).SmallPhotoUrl : '';
            listParticipantCandidates.add(partWrapper);
            
        }

        // If no wrapper variables were created, show error message to user
        if(listParticipantCandidates.size() == 0){
          //  ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'No results were found. Review your search criteria and try again.'));
        }

    }
    
    // Dynamically generate the various picklist options for Search functionality
    @AuraEnabled
    public static List<LocalSelect> getPickListForSearch(String meetingSummaryID){
        
        //START -- This is needed only to populate the values for 'advertiserPicklistVal' and 'agencyPicklistVal'
        Meeting_Summary__c meetingRecord = [SELECT Id, Advertiser__c, Agency__c FROM Meeting_Summary__c WHERE Id = :meetingSummaryID LIMIT 1];
        V2_PartMgr_Init(meetingRecord);
        //END -- This is needed only to populate the values for 'advertiserPicklistVal' and 'agencyPicklistVal'
        
        List<LocalSelect> componentMap  = new List<LocalSelect>();
        componentMap.add(new LocalSelect('Meeting Participants', 'Meeting Participants'));
        componentMap.add(new LocalSelect('All Related Contacts/Users', 'All Related Contacts/Users'));
        
        if(advertiserPicklistVal != ''){
            componentMap.add(new LocalSelect(advertiserPicklistVal, advertiserPicklistVal));
        }
        
        if(agencyPicklistVal != ''){
            componentMap.add(new LocalSelect(agencyPicklistVal, agencyPicklistVal));
        }
                
		return componentMap;         
    }

    @AuraEnabled
    public static Id addParticipantFromLightning(String participant){
        // Deserialize string to get all ParticipantWrapper
        List<ParticipantWrapper> participantWrapperPlain = (List<ParticipantWrapper>)System.JSON.deserializeStrict(participant, List<ParticipantWrapper>.Class);
        //String objPrefix = participantWrapperPlain[0].objPrefix;
        Id parentId = participantWrapperPlain[0].parentId;
        Id meetingSummaryId = participantWrapperPlain[0].meetingSummaryId;
        string participantType = participantWrapperPlain[0].participantType;
       	// Id participantId = participantWrapperPlain[0].participantId;
        
        system.debug('addParticipant inside ***' + participant);
        
        Internal_Participant__c intPart = new Internal_Participant__c();
        // Check if wrapper is set for External Participant Creation
        if(participantType == 'External - Contact'){ // TODO: CHANGE FOR PARTICIPANT TYPE  EXTERNAL PARTICIPANT 
            intPart.Participant_Name_Contact__c = parentId;
            intPart.Meeting__c = meetingSummaryId;
            intPart.ParticipantType__c = 'External';
            insert intPart;
        }
        // Check if wrapper is set for Forbes Participant Creation
        else if(participantType == 'Internal'){
            intPart.Participant_Name__c = parentId;
            intPart.Meeting__c = meetingSummaryId;
            intPart.ParticipantType__c = 'Internal';
            insert intPart;
        }
        // Check if wrapper is set for Forbes Participant Creation
        else if(participantType == 'External - Lead'){
            intPart.Participant_Name_Lead__c = parentId;
            intPart.Meeting__c = meetingSummaryId;
            intPart.ParticipantType__c = 'External';
            insert intPart;
        }else{
            system.debug('Invalid participant Type ' + participantType);
        }
        
        
		system.debug('here');
		return intPart.Id;        
    }
    
    
    
    // Method for removing Participants
    // Returns error message or blank if none occurred
    @AuraEnabled
    public static String removeParticipantFromLightning(String participant){
        // Deserialize string to get all ParticipantWrapper
        List<ParticipantWrapper> participantWrapperPlain = (List<ParticipantWrapper>)System.JSON.deserializeStrict(participant, List<ParticipantWrapper>.Class);
        //String objPrefix = participantWrapperPlain[0].objPrefix;
       
        //Id parentId = participantWrapperPlain[0].parentId;
        Id meetingSummaryId = participantWrapperPlain[0].meetingSummaryId;
        Id participantId = participantWrapperPlain[0].participantId;
        string participantType = participantWrapperPlain[0].participantType;
        
        try {
            /*// Check if wrapper is set for External Participant deletion
            if(participantType == 'External - Contact'){
                Internal_Participant__c extPart = New Internal_Participant__c(Id=participantId);
                delete extPart;
                system.debug('** the following 003 participant was removed ');
                system.debug(extPart);
            }
            // Check if wrapper is set for Forbes Participant deletion
            else if(participantType == 'Internal'){
                system.debug('id');
                system.debug(participantWrapperPlain[0]);
                Internal_Participant__c intPart = new Internal_Participant__c(Id=participantId);
                delete intPart;
            }else{
                system.debug('Invalid parentId Prefix ' + objPrefix);
                return 'Invalid parentId Prefix ' + objPrefix;                
            }
            */
            Internal_Participant__c part = New Internal_Participant__c(Id=participantId);
            delete part;
            system.debug('** the following participant was removed ');
            system.debug(part);
        }
        catch(Exception ex){
            if(ex.getMessage().Contains('This record cannot be deleted due it is flagged as Meeting Owner')){
                return 'You cannot remove the Meeting Summary Owner from the Participant List. Change the Owner first to remove this Participant.';    
            }
            return 'The following exception has occurred: ' + ex.getMessage();
        }
        return '';
    } 
    
    public class offsetCandidatesWrapper {
     	@AuraEnabled
        public Boolean contactsQueried { get; set; }
        @AuraEnabled
        public Integer offset { get; set; }
     	@AuraEnabled
        public List<participantCandidateWrapper> Candidates { get; set; }
        
        public offsetCandidatesWrapper(Boolean contactsQueried, Integer offset, List<participantCandidateWrapper> Candidates){
            this.contactsQueried = contactsQueried;
            this.offset = offset;
            this.Candidates = Candidates;
        }
    }
           
    public class limitedCandidatesWrapper {
     	@AuraEnabled
        public Boolean ShowViewAll { get; set; }
     	@AuraEnabled
        public List<participantCandidateWrapper> Candidates { get; set; }
        
        public limitedCandidatesWrapper(Boolean ShowViewAll, List<participantCandidateWrapper> Candidates){
            this.ShowViewAll = ShowViewAll;
            this.Candidates = Candidates;
        }
    }
    
    // Inner Wrapper class for both Contacts/Users as potential External/Forbes Participant
    public class participantCandidateWrapper{
        // Basic, displayable properties
     	@AuraEnabled
        public String Name { get; set; }
     	@AuraEnabled
        public String Title { get; set; }
        @AuraEnabled
        public String jobFunction { get; set; }
     	@AuraEnabled
        public String accountId { get; set; }
     	@AuraEnabled
        public String accountName { get; set; }
     	@AuraEnabled
        public Decimal LOI { get; set; }
        @AuraEnabled
        public String parentType { get; set; }
        @AuraEnabled
        public String participantType { get; set; }
        @AuraEnabled
        public String profilePicUrl { get; set; }
        
        // Fields capturing the object (Contact or User) represented by each wrapper record
     	@AuraEnabled
        public String parentId { get; set; }
     	@AuraEnabled
        public Id participantId { get; set;}
        
        // Utility properties for VF Page manipulation
     	@AuraEnabled
        public Boolean isSelected { get; set; }

     	@AuraEnabled
        public Integer index { get; set; }
    
        @AuraEnabled
        public boolean isInternal { get; set;}
        
        @AuraEnabled
        public String notes { get; set;}
        
        public participantCandidateWrapper(){
        }
        
    	// Custom Constructor for Contact objects     
        public participantCandidateWrapper(Contact contactForWrapper){
            this.Name = contactForWrapper.Name;
            this.Title = contactForWrapper.Title;
            this.AccountId = contactForWrapper.AccountId;
            this.AccountName = contactForWrapper.Account.Name;
            this.LOI = contactForWrapper.Level_of_Influence__c;
            this.parentId = contactForWrapper.Id;
            this.profilePicUrl = '';
        }

    	// Custom Constructor for Lead objects     
        public participantCandidateWrapper(Lead contactForWrapper){
            this.Name = contactForWrapper.Name;
            this.Title = contactForWrapper.Title;
            this.parentId = contactForWrapper.Id;
            this.AccountName = contactForWrapper.Company;
        }
        
        // Custom Constructor for User objects
        public participantCandidateWrapper(User userForWrapper){
            system.debug(userForWrapper);
            this.Name = userForWrapper.Name;
            this.Title = string.isBlank(userForWrapper.Title) ? '-' : userForWrapper.Title;
            this.LOI = 0;
            this.AccountName = string.isBlank(userForWrapper.CompanyName) ? 'Audacy' :  userForWrapper.CompanyName;
            this.parentId = userForWrapper.Id;
            this.profilePicUrl = userForWrapper.SmallPhotoUrl;
        }
    }
    
    //This is because the standard SelectOption class doesn't have the @AuraEnabled annotation
    //you'll need to create your own SelectOption class.
    public class LocalSelect {
     	@AuraEnabled
        public string value {get; set;}
        @AuraEnabled
        public string label {get; set;}
        
        public LocalSelect(string value, string label){           
            this.value = value;
            this.label = label;
        }
    }
    
    /**
    * @description Participant Wrapper
    */
    public with sharing class ParticipantWrapper{
        @AuraEnabled public String objPrefix {get; set;}
        @AuraEnabled public Id participantId {get; set;}
        @AuraEnabled public Id parentId {get; set;}
        @AuraEnabled public Id meetingSummaryId {get; set;}
        @AuraEnabled public string participantType {get; set;}
         
        //Intializes the variables and flags used by the wrapper.
        public ParticipantWrapper(String objPrefix, Id participantId, Id parentId, Id meetingSummaryId, string participantType){            
          	this.objPrefix = objPrefix;
            this.participantId = participantId;
            this.parentId = parentId;
            this.meetingSummaryId = meetingSummaryId;
            this.participantType = participantType;
        }
    }
}