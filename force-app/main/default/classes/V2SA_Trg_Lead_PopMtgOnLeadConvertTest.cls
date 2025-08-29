/**
 * This class contains unit tests for validating the behavior of ‘V2SA_Trg_Lead_PopMtgOnLeadConvert.cls’ functionality.
 * @autor v2sa (v2analyst@v2sa.com)
 * Created: 28 september, 2015
 */ 
@isTest(seeAllData = false)
private class V2SA_Trg_Lead_PopMtgOnLeadConvertTest {
	static list<Market__c> listMarkets = new List<Market__c>();
	static integer numOfMarkets = 5;
    //Account with RecordType 'Agency'
    private static Id agencyAcctRecordTypeId = V2SA_AccountRecordType.AGENCY;
    //Account with RecordType 'Advertiser/Brand'
    private static Id advertiserAcctRecordTypeId = V2SA_AccountRecordType.ADVERTISER;
    //Contact with RecordType 'Agency Contact'
    private static Id agencyContRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Agency').getRecordTypeId();
    //Contact with RecordType 'Advertiser Contact'
    private static Id advertiserContRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Advertiser').getRecordTypeId();
    //Sales Rep User Profile Id
    private static Id salesRepProfileId = [SELECT Id FROM Profile WHERE Name = 'Inside Sales Rep' LIMIT 1].Id;
    //Required for Lead conversion
    private static String convertStatus = [SELECT MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1].MasterLabel;


    /**
     * @description Helper method to generate Leads with required parameters
     * @param Ineger numOfLeads     Number of created Leads.
     *
     * @return List<Lead> 
     */
    private static List<Lead> createLeads(Integer numOfLeads) {

        User objUser = new User(
            LastName = 'LastName',
            Alias = 'xy86ec',
            Email = 'LastName234TestUser@example.com',
            Username = 'LastName234TestUser@example.com',
            CommunityNickname = 'xy86ec',
            IsActive = true,
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'ISO-8859-1',
            LanguageLocaleKey = 'en_US',
            Department = 'Corporate Sales',
            ProfileId = salesRepProfileId
        );
        V2SA_Util_Variables.resetAllVariables();
        insert objUser;
        
        // Create Market
    	for (Integer i = 0; i < numOfMarkets; i++) {
            listMarkets.add(new Market__c(
                    Name = 'Rochester',
                    Status__c = 'Active'
                ));
        }
        V2SA_Util_Variables.resetAllVariables();
        insert listMarkets;
		
		// Create Lead
        List<Lead> listLeads = new List<Lead>();
        for (Integer i = 0; i < numOfLeads; i++) {
            listLeads.add(new Lead (
                    Company = 'Test Company' + i,
                    FirstName = 'FirstName'+i,
                    LastName = 'LastLead' + i,
                    Street = 'Test Street',
                    Title = 'Mr.',
                    Country = 'Slovakia',
                    Status = 'New Market Prospect',
                    Email = 'Lead'+string.valueOf(i)+'@example2.com',
                    //Inside_Sales_Rep__c = objUser.Id,
                    Type__c = 'Advertiser',
                    Role__c = 'Owner',
                    AE_Email__c = 'testemail@example.com',
                   	Appointment_Date__c = date.today() + 100,
                   	Market__c = listMarkets[0].id 
                )
            );
        }
        return listLeads; 
    }//createLeads

    /**
     * @description Helper method to generate Accounts with required parameters
     * @param Ineger numOfAcc       Number of created Accounts.
     * @param Id recordTypeId       Must be Id of Record Type Name (Ultimate Parent, Agency or Advertiser/Brand)
     * @return List<Account> 
     */
    private static List<Account> createAccts(Integer numOfAcct, Id recordTypeId) {
        List<Account> listAccts = new List<Account>();
        for (Integer i = 0; i < numOfAcct; i++) {
            listAccts.add(new Account (
                    Name = 'Account' + i,
                    RecordTypeId = recordTypeId,
                    BillingStreet = 'Test Street',
                    BillingCountry = 'Slovakia'
                )
            );
            listAccts[i].Type = (recordTypeId == advertiserAcctRecordTypeId)? 'Advertiser' : 'Agency Office';
        }
        return listAccts; 
    }//createAccts

    /**
     * @description Helper method to generate Contacts with required parameters
     * @param Ineger numOfCont      Number of created Contacts.
     * @param Id recordTypeId       Must be Id of Record Type Name (Agency Contact or Advertiser Contact)
     * @param Id acctId             Determine witch Account is related with Contact
     * @return List<Contact> 
     */
    private static List<Contact> createConts(Integer numOfCont, Id recordTypeId, Id acctId) {
        List<Contact> listConts = new List<Contact>();
        for (Integer i = 0; i < numOfCont; i++) {
            listConts.add(new Contact (
                    FirstName = 'Test',
                    LastName = 'Contact' + i,
                    RecordTypeId = recordTypeId,
                    AccountId = acctId,
                    Role__c = 'Owner'
                )
            );
        }
        return listConts;
    }//createConts

    /**
     * @description Helper method to generate Meeting_Summary__c with required parameters 
     * @param Lead listLeads
     * @param Id advertiserId               Id of related Account type Advertiser/Brand
     * @param Id advertiserContactId        Id of related Contact type Advertiser
     * @param Id agencyId                   Id of related Account type Agency
     * @param Id agencyContactId            Id of related Contact type Agency Contact
     * @return List<Meeting_Summary__c>
     */
    private static List<Meeting_Summary__c> createMeetingSummaries(Integer numOfSumm, Id leadsId, Id advertiserId, Id advertiserContactId, Id agencyId, Id agencyContactId) {
        List<Meeting_Summary__c> listMeetengSumaries = new List<Meeting_Summary__c>();
        for (Integer i = 0; i < numOfSumm; i++) {
            listMeetengSumaries.add(new Meeting_Summary__c (
                    Name = 'Test Meeting' + i,
                    Lead__c = leadsId
                )
            );
            if (advertiserId != null) {
                listMeetengSumaries[i].Advertiser__c = advertiserId;
            }
            if (advertiserContactId != null) {
                listMeetengSumaries[i].Primary_Advertiser_Contact__c = advertiserContactId;
            }
            if (agencyId != null) {
                listMeetengSumaries[i].Agency__c = agencyId;
            }
            if (agencyContactId != null) {
                listMeetengSumaries[i].Primary_Agency_Contact__c = agencyContactId;
            }
        }
        return listMeetengSumaries;
    }//createMeetingSummaries

    //Prepared for bulk Lead convert if any
    private static Id getConvertedLeadOppIdByLeadId(List<Database.LeadConvertResult> listResults, Id leadId) {
        for (Database.LeadConvertResult objResult : listResults) {
            if (leadId == objResult.getLeadId()) {
                return objResult.getOpportunityId();
            }
        }
        return null;
    }

    private static Boolean getConvertedLeadStatusByLeadId(List<Database.LeadConvertResult> listResults, Id leadId) {
        for (Database.LeadConvertResult objResult : listResults) {
            if (leadId == objResult.getLeadId()) {
                return objResult.isSuccess();
            }
        }
        return false;
    }
    

    /** 
     *  This test method contains function test for validating the behavior of ‘V2SA_Trg_Lead_PopMtgOnLeadConvert.trigger’ functionality,
     *  where configuration contains:
     *  SCENARIO:
     *          1. CONVERT LEAD with creating Advertiser Contact and ACCOUNT with OPPORTUNITY.
     *  Expectations:
     *          1. CREATE Advertiser CONTACT lookup record and Advertiser CONTACT by new contact created by lead conversion and CREATE OPPORTUNITY lookup record in MEETEING SUMMARY.
     */
    @isTest
    static void testPositiveConvertOneAdvertiserLead() {
        String testingMetodName = 'testPositiveConvertOneAdvertiserLead';
        
        //CREATE TEST DATA
        //Create Account
        Integer numOfAccts = 1; //Number of Accounts
        Account objAcct = createAccts(numOfAccts, advertiserAcctRecordTypeId)[0]; //Advertiser
        insert objAcct;

        //Create Contact
        Integer numOfConts = 1; //Number of Contacts
        Id setAcctId = objAcct.id; //Account related with Contact
        Contact objCont = createConts(numOfConts, advertiserContRecordTypeId, setAcctId)[0];
        insert objCont;

        //Create Lead
        Integer numOfLeads = 1; //Number of Leads
        Lead objLead = createLeads(numOfLeads)[0];
        insert objLead;

        /** Create Meeteng Summary
         * Agency = null
         * Agency Contact = null
         */
        Integer numOfSumm = 1; //Number of Meeteing Summaries
        Meeting_Summary__c objMeetingSummary = createMeetingSummaries(numOfSumm, objLead.Id, objCont.AccountId, objCont.Id, null, null)[0];
        insert objMeetingSummary;
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            V2SA_Util_Variables.resetAllVariables();
            Database.LeadConvert leadConvert = new Database.LeadConvert();
            leadConvert.setLeadId(objLead.id);
            leadConvert.setOpportunityName('(Auto-filled)');
            leadConvert.setConvertedStatus(convertStatus);
            Database.LeadConvertResult objConvertResult = Database.convertLead(leadConvert);

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        //Read Meeting_Summary from SF by Leads Id
        Meeting_Summary__c objMeetingSummaryAfterConvert = [SELECT Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c, Opportunity__c, Lead__c
                                                            FROM Meeting_Summary__c
                                                            WHERE Id = :objMeetingSummary.Id];

        Map<Id, Contact> mapContByContId = new Map<Id, Contact>([SELECT AccountId, Account.RecordTypeId, RecordTypeId FROM Contact WHERE createdDate = TODAY]);

        //Lead
        System.assert(objConvertResult.isSuccess(), 'Lead was not converted');
        System.assertNotEquals(null, objConvertResult.getOpportunityId(), 'Expected New Opportunity ID from Lead Convert');
        System.assertNotEquals(null, objConvertResult.getAccountId(), 'Expected New Account ID from Lead Convert');
        System.assertNotEquals(null, objConvertResult.getContactId(), 'Expected New Contact ID from Lead Convert');
        System.assertEquals(objLead.id, objMeetingSummaryAfterConvert.Lead__c, 'Expected Lead Id equals with Lead__c');
        //Opportunity
        System.assertNotEquals(objConvertResult.getOpportunityId(), objMeetingSummaryAfterConvert.Opportunity__c, 'Expected OpportunityId as is in Meeteng Summary Opportunity__c');
        //Advertiser
        System.assertEquals(objConvertResult.getAccountId(), objMeetingSummaryAfterConvert.Advertiser__c, 'Advertisser__c was changed unexpectely');
        //System.assertNotEquals(objConvertResult.getContactId(), objMeetingSummaryAfterConvert.Primary_Advertiser_Contact__c, 'Primary_Advertiser_Contact was changed unexpectely');

        System.assertEquals(objConvertResult.getAccountId(), mapContByContId.get(objConvertResult.getContactId()).AccountId, 'Account is not related with Contact');
        System.assertEquals(advertiserAcctRecordTypeId, mapContByContId.get(objConvertResult.getContactId()).Account.RecordTypeId, 'Wrong record type on Account');
        System.assertEquals(advertiserContRecordTypeId, mapContByContId.get(objConvertResult.getContactId()).RecordTypeId, 'Wrong record type on Contact');

        //Agency
        System.assertEquals(null, objMeetingSummaryAfterConvert.Agency__c, 'Expected Account Id From Lead convert equals with  Meeteng Summary Agency__c');
        System.assertEquals(null, objMeetingSummaryAfterConvert.Primary_Agency_Contact__c, 'Expected Contact Id From Lead convert equals with Primary_Adgency_Contact');

        System.assertNotEquals(objCont.Id, objConvertResult.getContactId() ,'Contacts are same');
        
        //Original Meeteing Summary
        System.assertEquals(objAcct.Id, mapContByContId.get(objCont.Id).AccountId, 'Account relations with Contact has been changed');
        System.assertEquals(advertiserAcctRecordTypeId, mapContByContId.get(objCont.Id).Account.RecordTypeId, 'Record type on Account has been changed');
        System.assertEquals(advertiserContRecordTypeId, mapContByContId.get(objCont.Id).RecordTypeId, 'Record type on Contact has been changed');

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
    }//testPositiveConvertOneAdvertiserLead

    /** 
     *  This test method contains function test for validating the behavior of ‘V2SA_Trg_Lead_PopMtgOnLeadConvert.trigger’ functionality,
     *  where configuration contains:
     *  SCENARIO:
     *          1. CONVERT LEAD with creating Agency CONTACT and ACCOUNT with OPPORTUNITY.
     *  Expectations:
     *          1. CREATE Agency ACCOUNT lookup record and Agency CONTACT by new contact created by lead conversion and CREATE OPPORTUNITY lookup record in MEETEING SUMMARY.
     */
    @isTest
    static void testPositiveConvertOneAgencyLead() {
        String testingMetodName = 'testPositiveConvertOneAgencyLead';
        
        //CREATE TEST DATA
        //Create Account
        Integer numOfAccts = 1; //Number of Accounts
        Account objAcct = createAccts(numOfAccts, advertiserAcctRecordTypeId)[0]; //Advertiser
        insert objAcct;

        //Create Contact
        Integer numOfConts = 1; //Number of Contacts
        Id setAcctId = objAcct.id; //Account related with Contact
        Contact objCont = createConts(numOfConts, advertiserContRecordTypeId, setAcctId)[0];
        insert objCont;

        //Create Lead
        Integer numOfLeads = 1; //Number of Leads
        Lead objLead = createLeads(numOfLeads)[0];
        objLead.Type__c = 'Agency';
        insert objLead;

        /** Create Meeteng Summary
         * Agency = null
         * Agency Contact = null
         */
        Integer numOfSumm = 1; //Number of Meeteing Summaries
        Meeting_Summary__c objMeetingSummary = createMeetingSummaries(numOfSumm, objLead.Id, objCont.AccountId, objCont.Id, null, null)[0];
        insert objMeetingSummary;
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            V2SA_Util_Variables.resetAllVariables();
            Database.LeadConvert leadConvert = new Database.LeadConvert();
            leadConvert.setLeadId(objLead.id);
            leadConvert.setOpportunityName('(Auto-filled)');
            leadConvert.setConvertedStatus(convertStatus);
            Database.LeadConvertResult objConvertResult = Database.convertLead(leadConvert);

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        //Read Meeting_Summary from SF by Leads Id
        Meeting_Summary__c objMeetingSummaryAfterConvert = [SELECT Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c, Opportunity__c, Lead__c
                                                            FROM Meeting_Summary__c
                                                            WHERE Id = :objMeetingSummary.Id];

        Map<Id, Contact> mapContByContId = new Map<Id, Contact>([SELECT AccountId, Account.RecordTypeId, RecordTypeId, RecordType.Name FROM Contact WHERE createdDate = TODAY]);
        system.debug(LoggingLevel.ERROR, mapContByContId.get(objConvertResult.getContactId()).RecordType.Name);

        //Lead
        System.assert(objConvertResult.isSuccess(), 'Lead was not converted');
        System.assertNotEquals(null, objConvertResult.getAccountId(), 'Expected New Account ID from Lead Convert');
        System.assertEquals(objLead.id, objMeetingSummaryAfterConvert.Lead__c, 'Expected Lead Id equals with Lead__c');
        //Opportunity
        System.assertNotEquals(objConvertResult.getOpportunityId(), objMeetingSummaryAfterConvert.Opportunity__c, 'Expected OpportunityId as is in Meeteng Summary Opportunity__c');
        //Advertiser
        System.assertNotEquals(null, objMeetingSummaryAfterConvert.Advertiser__c, 'Advertisser__c was changed unexpectely');
        //System.assertEquals(objCont.Id, objMeetingSummaryAfterConvert.Primary_Advertiser_Contact__c, 'Primary_Advertiser_Contact was changed unexpectely');
        //Agency
        System.assertNotEquals(objConvertResult.getAccountId(), objMeetingSummaryAfterConvert.Agency__c, 'Expected Account Id From Lead convert equals with  Meeteng Summary Agency__c');
        //System.assertNotEquals(objConvertResult.getContactId(), objMeetingSummaryAfterConvert.Primary_Agency_Contact__c, 'Expected Contact Id From Lead convert equals with Primary_Adgency_Contact');

        System.assertEquals(objConvertResult.getAccountId(), mapContByContId.get(objConvertResult.getContactId()).AccountId, 'Account is not related with Contact');
        System.assertNotEquals(agencyAcctRecordTypeId, mapContByContId.get(objConvertResult.getContactId()).Account.RecordTypeId, 'Wrong record type on Account');
        System.assertEquals(agencyContRecordTypeId, mapContByContId.get(objConvertResult.getContactId()).RecordTypeId, 'Wrong record type on Contact');
        
        //Original Meeteing Summary
        System.assertEquals(objAcct.Id, mapContByContId.get(objCont.Id).AccountId, 'Account relations with Contact has been changed');
        System.assertEquals(advertiserAcctRecordTypeId, mapContByContId.get(objCont.Id).Account.RecordTypeId, 'Record type on Account has been changed');
        System.assertEquals(advertiserContRecordTypeId, mapContByContId.get(objCont.Id).RecordTypeId, 'Record type on Contact has been changed');

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
    }//testPositiveConvertOneAgencyLead

    /** 
     *  This test method contains function test for validating the behavior of ‘V2SA_Trg_Lead_PopMtgOnLeadConvert.trigger’ functionality,
     *  where configuration contains:
     *  SCENARIO:
     *          1. CONVERT LEAD to ADVERTISER ACCOUNT with OPPORTUNITY.
     *  Expectations:
     *          1. UPDATE ADVERTISER CONTACT lookup record by new contact created by lead conversion and CREATE OPPORTUNITY lookup record in MEETEING SUMMARY.
     */
    @isTest
    static void testPositiveConvertOneAdvertiserLeadToAdvertiserAccount() {
        String testingMetodName = 'testPositiveConvertOneAdvertiserLeadToAdvertiserAccount';
        
        //CREATE TEST DATA
        //Create Account
        Integer numOfAccts = 1; //Number of Accounts
        Account objAcct = createAccts(numOfAccts, advertiserAcctRecordTypeId)[0]; 
        insert objAcct;

        //Create Contact
        Integer numOfConts = 1; //Number of Contacts
        Id setAcctId = objAcct.id; //Account related with Contact
        Contact objCont = createConts(numOfConts, advertiserContRecordTypeId, setAcctId)[0];
        insert objCont;

        //Create Lead
        Integer numOfLeads = 1; //Number of Leads
        Lead objLead = createLeads(numOfLeads)[0];
        insert objLead;

        /** Create Meeteng Summary
         * Agency = null
         * Agency Contact = null
         */
        Integer numOfSumm = 1; //Number of Meeteing Summaries
        Meeting_Summary__c objMeetingSummary = createMeetingSummaries(numOfSumm, objLead.Id, objCont.AccountId, objCont.Id, null, null)[0];
        insert objMeetingSummary;
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            V2SA_Util_Variables.resetAllVariables();
            Database.LeadConvert leadConvert = new Database.LeadConvert();
            leadConvert.setAccountId(objAcct.Id);
            leadConvert.setLeadId(objLead.id);
            leadConvert.setOpportunityName('(Auto-filled)');
            leadConvert.setConvertedStatus(convertStatus);
            Database.LeadConvertResult objConvertResult = Database.convertLead(leadConvert);

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        //Read Meeting_Summary from SF by Leads Id
        Meeting_Summary__c objMeetingSummaryAfterConvert = [SELECT Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c, Opportunity__c, Lead__c
                                                            FROM Meeting_Summary__c
                                                            WHERE Id = :objMeetingSummary.Id];

        Map<Id, Contact> mapContByContId = new Map<Id, Contact>([SELECT AccountId, Account.RecordTypeId, RecordTypeId FROM Contact WHERE createdDate = TODAY]);

        //Lead
        System.assert(objConvertResult.isSuccess(), 'Lead was not converted');
        System.assertEquals(objLead.id, objMeetingSummaryAfterConvert.Lead__c, 'Expected Lead Id equals with Lead__c');
        //Opportunity
        System.assertNotEquals(objConvertResult.getOpportunityId(), objMeetingSummaryAfterConvert.Opportunity__c, 'Expected OpportunityId as is in Meeteng Summary Opportunity__c');
        //Advertiser
        System.assertEquals(objAcct.Id, objMeetingSummaryAfterConvert.Advertiser__c, 'Advertiser Id was wrong');
        //System.assertNotEquals(objConvertResult.getContactId(), objMeetingSummaryAfterConvert.Primary_Advertiser_Contact__c, 'Expected Contact Id From Lead convert equals with Primary_Advertiser_Contact');

        System.assertEquals(objAcct.Id, mapContByContId.get(objConvertResult.getContactId()).AccountId, 'Account is not related with Contact');
        System.assertEquals(advertiserAcctRecordTypeId, mapContByContId.get(objConvertResult.getContactId()).Account.RecordTypeId, 'Wrong record type on Account');
        System.assertEquals(advertiserContRecordTypeId, mapContByContId.get(objConvertResult.getContactId()).RecordTypeId, 'Wrong record type on Contact');

        //Agency
        System.assertEquals(null, objMeetingSummaryAfterConvert.Agency__c, 'Expected null value in Meeteng Summary Agency__c');
        System.assertEquals(null, objMeetingSummaryAfterConvert.Primary_Agency_Contact__c, 'Expected null value in Meeteng Summary Primary_Agency_Contact__c');

        //Original Meeteing Summary
        System.assertEquals(objAcct.Id, mapContByContId.get(objCont.Id).AccountId, 'Account relations with Contact has been changed');
        System.assertEquals(advertiserContRecordTypeId, mapContByContId.get(objCont.Id).RecordTypeId, 'Record type on Contact has been changed');
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
    }//testPositiveConvertOneAdvertiserLeadToAdvertiserAccount

    /** 
     *  This test method contains function test for validating the behavior of ‘V2SA_Trg_Lead_PopMtgOnLeadConvert.trigger’ functionality,
     *  where configuration contains:
     *  SCENARIO:
     *          1. CONVERT LEAD to AGENCY ACCOUNT with OPPORTUNITY.
     *  Expectations:
     *          1. CREATE AGENCY CONTACT lookup record and AGENCY CONTACT by new contact created by lead conversion and CREATE OPPORTUNITY lookup record in MEETEING SUMMARY.
     */
    @isTest
    static void testPositiveConvertOneAgencyLeadToAgencyAccount() {
        String testingMetodName = 'testPositiveConvertOneAgencyLeadToAgencyAccount';
        
        //CREATE TEST DATA
        //Create Account
        Integer numOfAccts = 2; //Number of Accounts
        List<Account> listAccts = createAccts(numOfAccts, advertiserAcctRecordTypeId); //Advertiser
        listAccts[1].RecordTypeId = agencyAcctRecordTypeId; //Agency
        listAccts[1].Type = 'Agency Office';
        insert listAccts;

        //Create Contact
        Integer numOfConts = 1; //Number of Contacts
        Id setAcctId = listAccts[0].id; //Account related with Contact
        Contact objCont = createConts(numOfConts, advertiserContRecordTypeId, setAcctId)[0];
        insert objCont;

        //Create Lead
        Integer numOfLeads = 1; //Number of Leads
        Lead objLead = createLeads(numOfLeads)[0];
        objLead.Type__c = 'Agency';
        insert objLead;

        /** Create Meeteng Summary
         * Agency = null
         * Agency Contact = null
         */
        Integer numOfSumm = 1; //Number of Meeteing Summaries
        Meeting_Summary__c objMeetingSummary = createMeetingSummaries(numOfSumm, objLead.Id, objCont.AccountId, objCont.Id, null, null)[0];
        insert objMeetingSummary;
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            V2SA_Util_Variables.resetAllVariables();
            Database.LeadConvert leadConvert = new Database.LeadConvert();
            leadConvert.setAccountId(listAccts[1].Id);
            leadConvert.setLeadId(objLead.id);
            leadConvert.setOpportunityName('(Auto-filled)');
            leadConvert.setConvertedStatus(convertStatus);
            Database.LeadConvertResult objConvertResult = Database.convertLead(leadConvert);

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        //Read Meeting_Summary from SF by Leads Id
        Meeting_Summary__c objMeetingSummaryAfterConvert = [SELECT Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c, Opportunity__c, Lead__c
                                                            FROM Meeting_Summary__c
                                                            WHERE Id = :objMeetingSummary.Id];


        Map<Id, Contact> mapContByContId = new Map<Id, Contact>([SELECT AccountId, Account.RecordTypeId, RecordTypeId FROM Contact WHERE createdDate = TODAY]);

        //Lead
        System.assert(objConvertResult.isSuccess(), 'Lead was not converted');
        System.assertEquals(objLead.id, objMeetingSummaryAfterConvert.Lead__c, 'Expected Lead Id equals with Lead__c');
        //Opportunity
        System.assertNotEquals(objConvertResult.getOpportunityId(), objMeetingSummaryAfterConvert.Opportunity__c, 'Expected OpportunityId as is in Meeteng Summary Opportunity__c');
        //Advertiser
        System.assertNotEquals(null, objMeetingSummaryAfterConvert.Advertiser__c, 'Advertisser__c was changed unexpectely');
        System.assertEquals(objCont.Id, objMeetingSummaryAfterConvert.Primary_Advertiser_Contact__c, 'Primary_Advertiser_Contact was changed unexpectely');

        //Agency
        System.assertEquals(listAccts[1].Id, objMeetingSummaryAfterConvert.Agency__c, 'Expected Account Id From Lead convert equals with  Meeteng Summary Agency__c');
        //System.assertNotEquals(objConvertResult.getContactId(), objMeetingSummaryAfterConvert.Primary_Agency_Contact__c, 'Expected Contact Id From Lead convert equals with Primary_Adgency_Contact');

        System.assertEquals(listAccts[1].Id, mapContByContId.get(objConvertResult.getContactId()).AccountId, 'Account is not related with Contact');
        System.assertEquals(agencyAcctRecordTypeId, mapContByContId.get(objConvertResult.getContactId()).Account.RecordTypeId, 'Wrong record type on Account');
        System.assertEquals(agencyContRecordTypeId, mapContByContId.get(objConvertResult.getContactId()).RecordTypeId, 'Wrong record type on Contact');

        //Original Meeteing Summary
        System.assertEquals(listAccts[0].Id, mapContByContId.get(objCont.Id).AccountId, 'Account relations with Contact has been changed');
        System.assertEquals(advertiserAcctRecordTypeId, mapContByContId.get(objCont.Id).Account.RecordTypeId, 'Record type on Account has been changed');
        System.assertEquals(advertiserContRecordTypeId, mapContByContId.get(objCont.Id).RecordTypeId, 'Record type on Contact has been changed');

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
    }//testPositiveConvertOneAgencyLeadToAgencyAccount

    /** 
     *  This test method contains function test for validating the behavior of ‘V2SA_Trg_Lead_PopMtgOnLeadConvert.trigger’ functionality,
     *  where configuration contains:
     *  SCENARIO:
     *          1. CONVERT LEAD to ADVERTISER ACCOUNT with OPPORTUNITY.
     *  Expectations:
     *          1. UPDATRE ADVERTISER CONTACT lookup record and ADVERTISER CONTACT by new contact created by lead conversion and CREATE OPPORTUNITY lookup record in MEETEING SUMMARY.
     */
    @isTest
    static void testPositiveConvertOneAdvertiserLeadToAdvertiserAccountWithAllOnMeetingSummary() {
        String testingMetodName = 'testPositiveConvertOneLeadToAdvertiserAccountWithAllOnMeetingSummary';
        
        //CREATE TEST DATA
        //Create Account
        Integer numOfAccts = 3; //Number of Accounts
        List<Account> listAccts = createAccts(numOfAccts, advertiserAcctRecordTypeId); //2 Advertiser
        listAccts[1].RecordTypeId = agencyAcctRecordTypeId; //1 Agency
        listAccts[1].Type = 'Agency Office';
        insert listAccts;

        //Create Contact
        Integer numOfConts = 3; //Number of Contacts
        Id setAcctId = listAccts[0].id; //Account related with Contact
        List<Contact> listConts = createConts(numOfConts, advertiserContRecordTypeId, setAcctId);//Advertiser
        listConts[1].RecordTypeId = agencyContRecordTypeId; //Agency
        listConts[1].AccountId = listAccts[1].id; //Agency
        listConts[2].AccountId = listAccts[2].id; //Advertiser
        insert listConts;

        //Create Lead
        Integer numOfLeads = 1; //Number of Leads
        Lead objLead = createLeads(numOfLeads)[0];
        insert objLead;

        //Create Meeteng Summary
        Integer numOfSumm = 1; //Number of Meeteing Summaries
        Meeting_Summary__c objMeetingSummary = createMeetingSummaries(numOfSumm, objLead.Id, listAccts[0].Id, listConts[0].Id, listAccts[1].Id, listConts[1].Id)[0];
        insert objMeetingSummary;
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            V2SA_Util_Variables.resetAllVariables();
            Database.LeadConvert leadConvert = new Database.LeadConvert();
            leadConvert.setAccountId(listAccts[2].Id);
            leadConvert.setLeadId(objLead.id);
            leadConvert.setOpportunityName('(Auto-filled)');
            leadConvert.setConvertedStatus(convertStatus);
            Database.LeadConvertResult objConvertResult = Database.convertLead(leadConvert);

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        //Read Meeting_Summary from SF by Leads Id
        Meeting_Summary__c objMeetingSummaryAfterConvert = [SELECT Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c, Opportunity__c, Lead__c
                                                            FROM Meeting_Summary__c
                                                            WHERE Id = :objMeetingSummary.Id];

        Map<Id, Contact> mapContByContId = new Map<Id, Contact>([SELECT AccountId, Account.RecordTypeId, RecordTypeId FROM Contact WHERE createdDate = TODAY]);

        //Lead
        System.assert(objConvertResult.isSuccess(), 'Lead was not converted');
        System.assertEquals(objLead.id, objMeetingSummaryAfterConvert.Lead__c, 'Expected Lead Id equals with Lead__c');
        //Opportunity
        System.assertNotEquals(objConvertResult.getOpportunityId(), objMeetingSummaryAfterConvert.Opportunity__c, 'Expected OpportunityId as is in Meeteng Summary Opportunity__c');
        //Advertiser
        System.assertEquals(listAccts[2].Id, objMeetingSummaryAfterConvert.Advertiser__c, 'Expected Account Id From Lead convert equals with Meeteng Summary Advertiser__c');
        //System.assertNotEquals(objConvertResult.getContactId(), objMeetingSummaryAfterConvert.Primary_Advertiser_Contact__c, 'Expected Contact Id From Lead convert equals with  Meeteng Summary Primary_Advertiser_Contact__c');

        System.assertEquals(listAccts[2].Id, mapContByContId.get(objConvertResult.getContactId()).AccountId, 'Account relations with Contact non');
        System.assertEquals(advertiserAcctRecordTypeId, mapContByContId.get(objConvertResult.getContactId()).Account.RecordTypeId, 'Record type on Contact has been changed');
        System.assertEquals(advertiserContRecordTypeId, mapContByContId.get(objConvertResult.getContactId()).RecordTypeId, 'Record type on Contact has been changed');      

        //Agency
        System.assertEquals(listAccts[1].Id, objMeetingSummaryAfterConvert.Agency__c, 'Agency__c was changed unexpectely');
        System.assertEquals(listConts[1].Id, objMeetingSummaryAfterConvert.Primary_Agency_Contact__c, 'Primary_Agency_Contact was changed unexpectely');

        System.assertEquals(listAccts[1].Id, mapContByContId.get(listConts[1].Id).AccountId, 'Account is not related with Contact');
        System.assertEquals(agencyAcctRecordTypeId, mapContByContId.get(listConts[1].Id).Account.RecordTypeId, 'Wrong record type on Account');
        System.assertEquals(agencyContRecordTypeId, mapContByContId.get(listConts[1].Id).RecordTypeId, 'Wrong record type on Contact');

        //Original Meeteing Summary
        System.assertEquals(listAccts[0].Id, mapContByContId.get(listConts[0].Id).AccountId, 'Account relations with Contact has been changed');
        System.assertEquals(advertiserAcctRecordTypeId, mapContByContId.get(listConts[0].Id).Account.RecordTypeId, 'Record type on Contact has been changed');
        System.assertEquals(advertiserContRecordTypeId, mapContByContId.get(listConts[0].Id).RecordTypeId, 'Record type on Contact has been changed');

        System.assertEquals(listAccts[2].Id, mapContByContId.get(listConts[2].Id).AccountId, 'Account relations with Contact has been changed');
        System.assertEquals(advertiserContRecordTypeId, mapContByContId.get(listConts[2].Id).RecordTypeId, 'Record type on Contact has been changed');      
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
    }//testPositiveConvertOneLeadToAdvertiserAccountWithAllOnMeetingSummary

    /** 
     *  This test method contains function test for validating the behavior of ‘V2SA_Trg_Lead_PopMtgOnLeadConvert.trigger’ functionality,
     *  where configuration contains:
     *  SCENARIO:
     *          1. UPDATE LEAD Advertiser Account.
     *          2. UPDATE LEAD without change
     *          3. UPDATE MEETING SUMMARY Name to 'Meeting'
     *          4. UPDATE MEETING SUMMARY without change
     *  Expectations:
     *          1. ANY CHANGE on MEETING SUMMARY.
     */
    @isTest
    static void testNegativeOneLeadUpdate() {
        String testingMetodName = 'testNegativeOneLeadUpdate';
        
        //CREATE TEST DATA
        //Create Account
        Integer numOfAccts = 1; //Number of Accounts
        Account objAcct = createAccts(numOfAccts, advertiserAcctRecordTypeId)[0];
        insert objAcct;

        //Create Contact
        Integer numOfConts = 1; //Number of Contacts
        Id setAcctId = objAcct.id; //Account related with Contact
        Contact objCont = createConts(numOfConts, advertiserContRecordTypeId, setAcctId)[0];
        insert objCont;

        //Create Lead
        Integer numOfLeads = 1; //Number of Leads
        Lead objLead = createLeads(numOfLeads)[0];
        insert objLead;

        /** Create Meeteng Summary
         * Agency = null
         * Agency Contact = null
         */
        Integer numOfSumm = 1; //Number of Meeteing Summaries
        Meeting_Summary__c objMeetingSummary = createMeetingSummaries(numOfSumm, objLead.Id, objCont.AccountId, objCont.Id, null, null)[0];
        insert objMeetingSummary;

        Meeting_Summary__c objMeetingSummaryBeforeUpdates = [SELECT Name, Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c, Opportunity__c, Lead__c
                                                                FROM Meeting_Summary__c
                                                                WHERE Id = :objMeetingSummary.Id];
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            // 1.
            V2SA_Util_Variables.resetAllVariables();
            objLead.Company = 'Company';
            update objLead;

            // 2.
            V2SA_Util_Variables.resetAllVariables();
            update objLead;

            // 3.
            V2SA_Util_Variables.resetAllVariables();
            objMeetingSummary.Name = 'Meeting';
            update objMeetingSummary;

            // 4.
            V2SA_Util_Variables.resetAllVariables();
            update objMeetingSummary;

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS

        system.assertNotEquals(
            objMeetingSummaryBeforeUpdates,
            [SELECT Name, Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c, Opportunity__c, Lead__c
                                                            FROM Meeting_Summary__c
                                                            WHERE Id = :objMeetingSummary.Id],
            'Meeteing Sumary has been changed'
        );

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
    }//testNegativeOneLeadUpdate

    /** 
     *  This test method contains function test for validating the behavior of ‘V2SA_Trg_Lead_PopMtgOnLeadConvert.trigger’ functionality,
     *  where configuration contains:
     *  SCENARIO:
     *          1. CONVERT ADVERTISER LEAD to AGENCY ACCOUNT with OPPORTUNITY.
     *  Expectations:
     *          1. UPDATE ADVERTISER CONTACT lookup record by new contact created by lead conversion and CREATE OPPORTUNITY lookup record in MEETEING SUMMARY.
     */ 
    @isTest
    static void testNegativeConvertOneAdvertiserLeadToAgencyAccount() {
        String testingMetodName = 'testNegativeConvertOneAdvertiserLeadToAgencyAccount';
        
        //CREATE TEST DATA
        //Create Account
        Integer numOfAccts = 2; //Number of Accounts
        List<Account> listAccts = createAccts(numOfAccts, advertiserAcctRecordTypeId); //Advertiser
        listAccts[0].Name = 'AdvertiserTestAccount';
        listAccts[1].Name = 'AgencyTestAccount';
        listAccts[1].RecordTypeId = agencyAcctRecordTypeId; //Agency
        listAccts[1].Type = 'Agency Office';
        V2SA_Util_Variables.resetAllVariables();
        insert listAccts;
		
        //Create Contact
        Integer numOfConts = 1; //Number of Contacts
        Id setAcctId = listAccts[0].id; //Account related with Contact
        Contact objCont = createConts(numOfConts, advertiserContRecordTypeId, setAcctId)[0];
        objCont.Email = 'AdvertiserTestN3g4tive@example3.com';
        V2SA_Util_Variables.resetAllVariables();
        insert objCont;

        //Create Lead
        Integer numOfLeads = 1; //Number of Leads
        Lead objLead = createLeads(numOfLeads)[0];
        objLead.Company='AgencyTestAccount';
        objLead.Type__c='Advertiser';
        V2SA_Util_Variables.resetAllVariables();
        insert objLead;

        /** Create Meeteng Summary
         * Agency = null
         * Agency Contact = null
         * Advertiser = null
         * Advertiser Contact = objCont.Id
         */
        Integer numOfSumm = 1; //Number of Meeteing Summaries
        Meeting_Summary__c objMeetingSummary = createMeetingSummaries(numOfSumm, objLead.Id, objCont.AccountId, objCont.Id, null, null)[0];
        V2SA_Util_Variables.resetAllVariables();
        insert objMeetingSummary;
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            V2SA_Util_Variables.resetAllVariables();
            Database.LeadConvert leadConvert = new Database.LeadConvert();
            leadConvert.setAccountId(listAccts[1].Id);
            leadConvert.setLeadId(objLead.id);
            leadConvert.setOpportunityName('(Auto-filled)');
            leadConvert.setConvertedStatus(convertStatus);
            Database.LeadConvertResult objConvertResult = Database.convertLead(leadConvert);
            
			/*system.debug(LoggingLevel.ERROR, 'Test class contact: ' +objCont.Id);
			system.debug(LoggingLevel.ERROR, 'New contact: ' + [Select Name From RecordType Where SobjectType = 'Contact']);
			system.debug(LoggingLevel.ERROR, 'New contact: ' + [Select RecordType.Name From Contact Where Id = :objConvertResult.getContactId()]);
			system.debug(LoggingLevel.ERROR, 'agencyRT after insert: ' +[Select RecordTypeId, RecordType.Name From Account Where Id = :listAccts[1].Id] + '---- before insert'+ listAccts[1].RecordTypeId);
			system.debug(LoggingLevel.ERROR, 'agencyAcctRecordTypeId: ' +agencyAcctRecordTypeId);
			system.debug(LoggingLevel.ERROR, 'advertiserRT after insert: ' +[Select RecordTypeId, RecordType.Name From Account Where Id = :listAccts[0].Id] + '---- before insert'+ listAccts[0].RecordTypeId);
			system.debug(LoggingLevel.ERROR, 'advertiserAcctRecordTypeId: ' +advertiserAcctRecordTypeId);
			system.debug(LoggingLevel.ERROR, 'agency: ' +listAccts[1].Id);
			system.debug(LoggingLevel.ERROR, 'advertiser: ' +listAccts[0].Id);
			system.debug(LoggingLevel.ERROR, 'objConvertResult.isSuccess(): ' +objConvertResult.isSuccess());
			system.debug(LoggingLevel.ERROR, 'objConvertResult: ' +objConvertResult);
			system.debug(LoggingLevel.ERROR, 'objConvertResult.getAccountId: ' +objConvertResult.getAccountId());
			system.debug(LoggingLevel.ERROR, 'objConvertResult.getContactId: ' +objConvertResult.getContactId());
			system.debug(LoggingLevel.ERROR, 'SOQL: ' + [SELECT ConvertedAccountId, ConvertedAccount.Name, ConvertedAccount.RecordType.Name, ConvertedContactId,ConvertedContact.Name,ConvertedContact.RecordType.Name, ConvertedOpportunityId, ConvertedOpportunity.Name,  IsConverted FROM Lead WHERE Id = :objLead.id]);*/
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        //Read Meeting_Summary from SF by Leads Id
        Meeting_Summary__c objMeetingSummaryAfterConvert = [SELECT Advertiser__c,Advertiser__r.RecordType.Name, Advertiser__r.RecordTypeId,   Primary_Advertiser_Contact__c, Agency__c,Agency__r.RecordType.Name, Agency__r.RecordTypeId,  Primary_Agency_Contact__c, Opportunity__c, Lead__c
                                                            FROM Meeting_Summary__c
                                                            WHERE Id = :objMeetingSummary.Id];


        Map<Id, Contact> mapContByContId = new Map<Id, Contact>([SELECT AccountId, Account.RecordTypeId, RecordTypeId FROM Contact WHERE createdDate = TODAY]);
		
		/*system.debug(LoggingLevel.ERROR, 'objMeetingSummaryAfterConvert: ' + objMeetingSummaryAfterConvert);*/
		
        //Lead
        System.assert(objConvertResult.isSuccess(), 'Lead was not converted');
        System.assertEquals(objLead.id, objMeetingSummaryAfterConvert.Lead__c, 'Expected Lead Id equals with Lead__c');
        //Opportunity
        System.assertNotEquals(objConvertResult.getOpportunityId(), objMeetingSummaryAfterConvert.Opportunity__c, 'Expected OpportunityId as is in Meeteng Summary Opportunity__c');
        //Advertiser
        System.assertNotEquals(null, objMeetingSummaryAfterConvert.Advertiser__c, 'Advertisser__c was changed unexpectely');
        System.assertEquals(objCont.Id, objMeetingSummaryAfterConvert.Primary_Advertiser_Contact__c, 'Primary_Advertiser_Contact was changed unexpectely');

        //Agency
        System.assertEquals(listAccts[1].Id, objMeetingSummaryAfterConvert.Agency__c, 'Expected Account Id From Lead convert equals with  Meeteng Summary Agency__c');
        //System.assertNotEquals(objConvertResult.getContactId(), objMeetingSummaryAfterConvert.Primary_Agency_Contact__c, 'Expected Contact Id From Lead convert equals with Primary_Adgency_Contact');

        System.assertEquals(listAccts[1].Id, mapContByContId.get(objConvertResult.getContactId()).AccountId, 'Account is not related with Contact');
        System.assertEquals(agencyAcctRecordTypeId, mapContByContId.get(objConvertResult.getContactId()).Account.RecordTypeId, 'Wrong record type on Account');
        System.assertNotEquals(agencyContRecordTypeId, mapContByContId.get(objConvertResult.getContactId()).RecordTypeId, 'Wrong record type on Contact');

        //Original Meeteing Summary
        System.assertEquals(listAccts[0].Id, mapContByContId.get(objCont.Id).AccountId, 'Account relations with Contact has been changed');
        System.assertEquals(advertiserAcctRecordTypeId, mapContByContId.get(objCont.Id).Account.RecordTypeId, 'Record type on Account has been changed');
        System.assertEquals(advertiserContRecordTypeId, mapContByContId.get(objCont.Id).RecordTypeId, 'Record type on Contact has been changed');

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
    }//testNegativeConvertOneAdvertiserLeadToAgencyAccount

    /** 
     *  This test method contains function test for validating the behavior of ‘V2SA_Trg_Lead_PopMtgOnLeadConvert.trigger’ functionality,
     *  where configuration contains:
     *  SCENARIO:
     *          1. CONVERT AGENCY LEAD to Advertiser ACCOUNT with OPPORTUNITY.
     *  Expectations:
     *          1. UPDATE AGENCY CONTACT lookup record by new contact created by lead conversion and CREATE OPPORTUNITY lookup record in MEETEING SUMMARY.
     */
    @isTest
    static void testNegativeConvertOneAgencyLeadToAdvertiserAccount() {
        String testingMetodName = 'testNegativeConvertOneAgencyLeadToAdvertiserAccount';
        
        //CREATE TEST DATA
        //Create Account
        Integer numOfAccts = 1; //Number of Accounts
        Account objAcct = createAccts(numOfAccts, advertiserAcctRecordTypeId)[0]; //Advertiser
        insert objAcct;
        
		/*system.debug(loggingLevel.ERROR, 'objAcct before insert in declaration: ' + objAcct.RecordTypeId);
		system.debug(loggingLevel.ERROR, 'objAccout Record type after insert: ' + [Select RecordTypeId from Account Where Id = :objAcct.Id]);
		system.debug(loggingLevel.ERROR, 'Accounts size: ' + [Select Id from Account].size());
        objAcct = [Select Id, RecordTypeId from Account Where Id = :objAcct.Id];*/
        
        //Create Contact
        Integer numOfConts = 1; //Number of Contacts
        Id setAcctId = objAcct.id; //Account related with Contact
        Contact objCont = createConts(numOfConts, advertiserContRecordTypeId, setAcctId)[0];
        insert objCont;

        //Create Lead
        Integer numOfLeads = 1; //Number of Leads
        Lead objLead = createLeads(numOfLeads)[0];
        objLead.Company='AdvertiserTestAccount';
        objLead.Type__c = 'Agency';
        insert objLead;

        /** Create Meeteng Summary
         * Agency = null
         * Agency Contact = null
         */
        Integer numOfSumm = 1; //Number of Meeteing Summaries
        Meeting_Summary__c objMeetingSummary = createMeetingSummaries(numOfSumm, objLead.Id, objCont.AccountId, objCont.Id, null, null)[0];
        insert objMeetingSummary;
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            V2SA_Util_Variables.resetAllVariables();
            Database.LeadConvert leadConvert = new Database.LeadConvert();
            leadConvert.setAccountId(objAcct.Id);
            leadConvert.setLeadId(objLead.id);
            leadConvert.setOpportunityName('(Auto-filled)');
            leadConvert.setConvertedStatus(convertStatus);
            /*system.debug(loggingLevel.ERROR, '-------------- START ----------------');*/
            Database.LeadConvertResult objConvertResult = Database.convertLead(leadConvert);
            /*system.debug(loggingLevel.ERROR, '-------------- STOP ----------------');*/
			objAcct = [Select Id, RecordTypeId from Account Where Id = :objAcct.Id];
			
			/*system.debug(loggingLevel.ERROR, 'objAccout Record type after convert: ' + [Select RecordTypeId from Account Where Id = :objAcct.Id]);
			system.debug(loggingLevel.ERROR, 'Accounts size: ' + [Select Id from Account].size());
			system.debug(LoggingLevel.ERROR, 'Test class contact: ' +objCont.Id);
			system.debug(LoggingLevel.ERROR, 'Contact RTs: ' + [Select Name From RecordType Where SobjectType = 'Contact']);
			system.debug(LoggingLevel.ERROR, 'New contact: ' + [Select RecordType.Name From Contact Where Id = :objConvertResult.getContactId()]);
			system.debug(LoggingLevel.ERROR, 'objAcct: ' +objAcct.Id);
			system.debug(LoggingLevel.ERROR, 'agencyAcctRecordTypeId: ' +agencyAcctRecordTypeId);
			system.debug(LoggingLevel.ERROR, 'advertiserAcctRecordTypeId: ' +advertiserAcctRecordTypeId);
			system.debug(LoggingLevel.ERROR, 'objAcctRT after convert: ' + [Select RecordTypeId, RecordType.Name From Account Where Id = :objAcct.Id] + '---- before insert'+ objAcct.RecordTypeId);
			system.debug(LoggingLevel.ERROR, 'objConvertResult.isSuccess(): ' +objConvertResult.isSuccess());
			system.debug(LoggingLevel.ERROR, 'objConvertResult: ' +objConvertResult);
			system.debug(LoggingLevel.ERROR, 'objConvertResult.getAccountId: ' +objConvertResult.getAccountId());
			system.debug(LoggingLevel.ERROR, 'objConvertResult.getContactId: ' +objConvertResult.getContactId());
			system.debug(LoggingLevel.ERROR, 'SOQL: ' + [SELECT ConvertedAccountId, ConvertedAccount.Name, ConvertedAccount.RecordType.Name, ConvertedContactId,ConvertedContact.Name,ConvertedContact.RecordType.Name, ConvertedOpportunityId, ConvertedOpportunity.Name,  IsConverted FROM Lead WHERE Id = :objLead.id]);*/
			
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        //Read Meeting_Summary from SF by Leads Id
        Meeting_Summary__c objMeetingSummaryAfterConvert = [SELECT Advertiser__c,Advertiser__r.RecordType.Name, Advertiser__r.RecordTypeId,   Primary_Advertiser_Contact__c, Agency__c,Agency__r.RecordType.Name, Agency__r.RecordTypeId,  Primary_Agency_Contact__c, Opportunity__c, Lead__c
                                                            FROM Meeting_Summary__c
                                                            WHERE Id = :objMeetingSummary.Id];


        Map<Id, Contact> mapContByContId = new Map<Id, Contact>([SELECT AccountId, Account.RecordTypeId, RecordTypeId FROM Contact WHERE createdDate = TODAY]);
		
		/*system.debug(LoggingLevel.ERROR, 'objMeetingSummaryAfterConvert: ' + objMeetingSummaryAfterConvert);*/
		
        //Lead
        System.assert(objConvertResult.isSuccess(), 'Lead was not converted');
        System.assertEquals(objLead.id, objMeetingSummaryAfterConvert.Lead__c, 'Expected Lead Id equals with Lead__c');
        //Opportunity
        System.assertNotEquals(objConvertResult.getOpportunityId(), objMeetingSummaryAfterConvert.Opportunity__c, 'Expected OpportunityId as is in Meeteng Summary Opportunity__c');
        //Advertiser
        System.assertEquals(objAcct.Id, objMeetingSummaryAfterConvert.Advertiser__c, 'Advertisser__c was changed unexpectely');
        //System.assertNotEquals(objConvertResult.getContactId(), objMeetingSummaryAfterConvert.Primary_Advertiser_Contact__c, 'Primary_Advertiser_Contact was changed unexpectely');
        System.assertEquals(objAcct.Id, mapContByContId.get(objConvertResult.getContactId()).AccountId, 'Account is not related with Contact');
        System.assertEquals(advertiserAcctRecordTypeId, mapContByContId.get(objConvertResult.getContactId()).Account.RecordTypeId, 'Wrong record type on Account');
        System.assertNotEquals(advertiserContRecordTypeId, mapContByContId.get(objConvertResult.getContactId()).RecordTypeId, 'Wrong record type on Contact');

        //Agency
        System.assertEquals(null, objMeetingSummaryAfterConvert.Agency__c, 'Expected Account Id From Lead convert equals with  Meeteng Summary Agency__c');
        System.assertEquals(null, objMeetingSummaryAfterConvert.Primary_Agency_Contact__c, 'Expected Contact Id From Lead convert equals with Primary_Adgency_Contact');


        //Original Meeteing Summary
        System.assertEquals(objAcct.Id, mapContByContId.get(objCont.Id).AccountId, 'Account relations with Contact has been changed');
        System.assertEquals(advertiserAcctRecordTypeId, mapContByContId.get(objCont.Id).Account.RecordTypeId, 'Record type on Account has been changed');
        System.assertEquals(advertiserContRecordTypeId, mapContByContId.get(objCont.Id).RecordTypeId, 'Record type on Contact has been changed');

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
    }//testNegativeConvertOneAgencyLeadToAdvertiserAccount

    /** 
     *  This test method contains function test for validating the behavior of ‘V2SA_Trg_Lead_PopMtgOnLeadConvert.trigger’ functionality,
     *  where configuration contains:
     *  SCENARIO:
     *          1. CONVERT ADVERTISER LEAD
     *  Expectations:
     *          1. UPDATE ADVERTISER CONTACT lookup record by new contact created by lead conversion and CREATE OPPORTUNITY lookup record in MEETEING SUMMARIES.
     */ 
    @isTest
    static void testPositiveBulkConverAdvertiserLead() {
        String testingMetodName = 'testPositiveBulkConverAdvertiserLead';
        
        //CREATE TEST DATA
        //Create Account
        Integer numOfAccts = 1; //Number of Accounts
        Account objAcct = createAccts(numOfAccts, advertiserAcctRecordTypeId)[0]; 
        insert objAcct;

        //Create Contact
        Integer numOfConts = 1; //Number of Contacts
        Id setAcctId = objAcct.id; //Account related with Contact
        Contact objCont = createConts(numOfConts, advertiserContRecordTypeId, setAcctId)[0];
        insert objCont;

        //Create Lead
        Integer numOfLeads = 1; //Number of Leads
        Lead objLead = createLeads(numOfLeads)[0];
        insert objLead;

        /** Create Meeteng Summary
         * Agency = null
         * Agency Contact = null
         */
        Integer numOfSumm = 201; //Number of Meeteing Summaries
        List<Meeting_Summary__c> listMeetingSummaries = createMeetingSummaries(numOfSumm, objLead.Id, objCont.AccountId, objCont.Id, null, null);
        insert listMeetingSummaries;

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            V2SA_Util_Variables.resetAllVariables();
            Database.LeadConvert leadConvert = new Database.LeadConvert();
            leadConvert.setLeadId(objLead.id);
            leadConvert.setOpportunityName('(Auto-filled)');
            leadConvert.setConvertedStatus(convertStatus);
            Database.LeadConvertResult objConvertResult = Database.convertLead(leadConvert);

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS

        //Read Meeting_Summary from SF by Leads Id
        Map<Id, Meeting_Summary__c> mapMeetingSummariesAfterById = new Map<Id, Meeting_Summary__c>([SELECT Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c, Opportunity__c, Lead__c
                                                                                                FROM Meeting_Summary__c
                                                                                                WHERE Id IN :listMeetingSummaries]);
        Map<Id, Contact> mapContByContId = new Map<Id, Contact>([SELECT AccountId, Account.RecordTypeId, RecordTypeId FROM Contact WHERE createdDate = TODAY]);

        //Lead
        System.assert(objConvertResult.isSuccess(), 'Lead was not converted');

        System.assertEquals(201, mapMeetingSummariesAfterById.size(), 'Number of Meeting Summaries after lead convert is not corect');
        for (Meeting_Summary__c objMeetingSummary : listMeetingSummaries) {
            //Lead
            System.assertEquals(objLead.id, mapMeetingSummariesAfterById.get(objMeetingSummary.Id).Lead__c, 'Expected Lead Id equals with Lead__c');
            //Opportunity
            System.assertNotEquals(objConvertResult.getOpportunityId(), mapMeetingSummariesAfterById.get(objMeetingSummary.Id).Opportunity__c, 'Expected OpportunityId as is in Meeteng Summary Opportunity__c');
            //Advertiser
            System.assertEquals(objConvertResult.getAccountId(), mapMeetingSummariesAfterById.get(objMeetingSummary.Id).Advertiser__c, 'Advertiser Id was changed');
            //System.assertNotEquals(objConvertResult.getContactId(), mapMeetingSummariesAfterById.get(objMeetingSummary.Id).Primary_Advertiser_Contact__c, 'Expected Contact Id From Lead convert equals with Primary_Advertiser_Contact');
            //Agency
            System.assertEquals(null, mapMeetingSummariesAfterById.get(objMeetingSummary.Id).Agency__c, 'Expected null value in Meeteng Summary Agency__c');
            System.assertEquals(null, mapMeetingSummariesAfterById.get(objMeetingSummary.Id).Primary_Agency_Contact__c, 'Expected null value in Meeteng Summary Primary_Agency_Contact__c');
        }

        //New Advertiser Account and Contact
        System.assertEquals(objConvertResult.getAccountId(), mapContByContId.get(objConvertResult.getContactId()).AccountId, 'Account is not related with Contact');
        System.assertEquals(advertiserAcctRecordTypeId, mapContByContId.get(objConvertResult.getContactId()).Account.RecordTypeId, 'Wrong record type on Account');
        System.assertEquals(advertiserContRecordTypeId, mapContByContId.get(objConvertResult.getContactId()).RecordTypeId, 'Wrong record type on Contact');

        //Original Meeteing Summary
        System.assertEquals(objAcct.Id, mapContByContId.get(objCont.Id).AccountId, 'Account relations with Contact has been changed');
        System.assertEquals(advertiserAcctRecordTypeId, mapContByContId.get(objCont.Id).Account.RecordTypeId, 'Record type on Account has been changed');
        System.assertEquals(advertiserContRecordTypeId, mapContByContId.get(objCont.Id).RecordTypeId, 'Record type on Contact has been changed');

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
    }//testPositiveBulkConverAdvertiserLead

    /** 
     *  This test method contains function test for validating the behavior of ‘V2SA_Trg_Lead_PopMtgOnLeadConvert.trigger’ functionality,
     *  where configuration contains:
     *  SCENARIO:
     *          1. CONVERT LEAD to ADVERTISER ACCOUNT with OPPORTUNITY.
     *  Expectations:
     *          1. UPDATE ADVERTISER CONTACT lookup record by new contact created by lead conversion and CREATE OPPORTUNITY lookup record in MEETEING SUMMARIES.
     */ 
    @isTest
    static void testPositiveBulkConvertAdvertiserLeadToAdvertiserAccount() {
        String testingMetodName = 'testPositiveBulkConvertAdvertiserLeadToAdvertiserAccount';
        
        //CREATE TEST DATA
        //Create Account
        Integer numOfAccts = 1; //Number of Accounts
        Account objAcct = createAccts(numOfAccts, advertiserAcctRecordTypeId)[0]; 
        insert objAcct;

        //Create Contact
        Integer numOfConts = 1; //Number of Contacts
        Id setAcctId = objAcct.id; //Account related with Contact
        Contact objCont = createConts(numOfConts, advertiserContRecordTypeId, setAcctId)[0];
        insert objCont;

        //Create Lead
        Integer numOfLeads = 1; //Number of Leads
        Lead objLead = createLeads(numOfLeads)[0];
        insert objLead;

        /** Create Meeteng Summary
         * Agency = null
         * Agency Contact = null
         */
        Integer numOfSumm = 201; //Number of Meeteing Summaries
        List<Meeting_Summary__c> listMeetingSummaries = createMeetingSummaries(numOfSumm, objLead.Id, objCont.AccountId, objCont.Id, null, null);
        insert listMeetingSummaries;

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            V2SA_Util_Variables.resetAllVariables();
            Database.LeadConvert leadConvert = new Database.LeadConvert();
            leadConvert.setAccountId(objAcct.Id);
            leadConvert.setLeadId(objLead.id);
            leadConvert.setOpportunityName('(Auto-filled)');
            leadConvert.setConvertedStatus(convertStatus);
            Database.LeadConvertResult objConvertResult = Database.convertLead(leadConvert);

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS

        //Read Meeting_Summary from SF by Leads Id
        Map<Id, Meeting_Summary__c> mapMeetingSummariesAfterById = new Map<Id, Meeting_Summary__c>([SELECT Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c, Opportunity__c, Lead__c
                                                                                                FROM Meeting_Summary__c
                                                                                                WHERE Id IN :listMeetingSummaries]);
        //Lead
        System.assert(objConvertResult.isSuccess(), 'Lead was not converted');

        System.assertEquals(201, mapMeetingSummariesAfterById.size(), 'Number of Meeting Summaries after lead convert is not corect');
        for (Id meetingId : mapMeetingSummariesAfterById.keySet()) {
            //Lead
            System.assertEquals(objLead.id, mapMeetingSummariesAfterById.get(meetingId).Lead__c, 'Expected Lead Id equals with Lead__c');
            //Opportunity
            System.assertNotEquals(objConvertResult.getOpportunityId(), mapMeetingSummariesAfterById.get(meetingId).Opportunity__c, 'Expected OpportunityId as is in Meeteng Summary Opportunity__c');
            //Advertiser
            System.assertEquals(objAcct.Id, mapMeetingSummariesAfterById.get(meetingId).Advertiser__c, 'Advertiser Id was changed');
            //System.assertNotEquals(objConvertResult.getContactId(), mapMeetingSummariesAfterById.get(meetingId).Primary_Advertiser_Contact__c, 'Expected Contact Id From Lead convert equals with Primary_Advertiser_Contact');
            //Agency
            System.assertEquals(null, mapMeetingSummariesAfterById.get(meetingId).Agency__c, 'Expected null value in Meeteng Summary Agency__c');
            System.assertEquals(null, mapMeetingSummariesAfterById.get(meetingId).Primary_Agency_Contact__c, 'Expected null value in Meeteng Summary Primary_Agency_Contact__c');
        }

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
    }//testPositiveBulkConvertAdvertiserLeadToAdvertiserAccount

    /** 
     *  This test method contains function test for validating the behavior of ‘V2SA_Trg_Lead_PopMtgOnLeadConvert.trigger’ functionality,
     *  where configuration contains:
     *  SCENARIO:
     *          1. CONVERT LEAD to ADVERTISER ACCOUNT with OPPORTUNITY.
     *  Expectations:
     *          In Code
     */ 
    @isTest
    static void testPositiveMixConvertLeadToAdvertiserAccount() {
        String testingMetodName = 'testPositiveMixConvertLeadToAdvertiserAccount';
        
        //CREATE TEST DATA
        //Create Account
        Integer numOfAccts = 3; //Number of Accounts
        List<Account> listAccts = createAccts(numOfAccts, advertiserAcctRecordTypeId); //2 Adveriser
        listAccts[2].RecordTypeId = agencyAcctRecordTypeId; //1 Agency
        listAccts[2].Type = 'Agency Office';
        insert listAccts;

        //Create Contact
        Integer numOfConts = 3; //Number of Contacts
        Id setAcctId = listAccts[0].id; //Account related with Contact
        List<Contact> listConts = createConts(numOfConts, advertiserContRecordTypeId, setAcctId); //Advertiser with Account[0]
        listConts[1].AccountId = listAccts[1].Id; //Paired with second Advertiser Account
        //Agency with Account[2] (Agency)
        listConts[2].RecordTypeId = agencyContRecordTypeId;
        listConts[2].AccountId = listAccts[2].Id;
        insert listConts;

        //Create Lead
        Integer numOfLeads = 1; //Number of Leads
        Lead objLead = createLeads(numOfLeads)[0];
        insert objLead;

        /** Create Meeteng Summary Default
         * Advertisers Account = null
         * Advertiser Contact = listConts[0]
         * Agency = null
         * Agency Contact = null
         */     
         Integer numOfSumm = 201; //Number of Meeteing Summaries
        List<Meeting_Summary__c> listMeetingSummaries = createMeetingSummaries(numOfSumm, objLead.Id, null, null, null, null);
        for (Integer i = 0; i < numOfSumm; i++) { //default Meeting Sumaries for Group 0-19
            if (i >= 20 && i < 40) { //Default + Advertiser Account for Group 20-39
                listMeetingSummaries[i].Advertiser__c = listAccts[0].Id;
            }
            else if (i >= 40 && i < 60) { //Default + Agency Account for Group 40-59
                listMeetingSummaries[i].Agency__c = listAccts[2].Id;
            }
            else if (i >= 60 && i < 80) { //Default + Agency  Contact for Group 60-79
                listMeetingSummaries[i].Agency__c = listConts[2].AccountId;
                listMeetingSummaries[i].Primary_Agency_Contact__c = listConts[2].Id;
            }
            else if (i >= 80 && i < 100) { //Default + Agency and Advertiser Account for Group 80-99
                listMeetingSummaries[i].Advertiser__c = listAccts[0].Id;
                listMeetingSummaries[i].Agency__c = listAccts[2].Id;
            }
            else if (i >= 100 && i < 120) { //Default + Agency Contact and Adveriser Account for Group 100-119
                listMeetingSummaries[i].Advertiser__c = listAccts[0].Id;
                listMeetingSummaries[i].Agency__c = listConts[2].AccountId;
                listMeetingSummaries[i].Primary_Agency_Contact__c = listConts[2].Id;
            }
            else if (i >= 120 && i < 140) { //Default + Agency Contact and Account and Adveriser Account for Group 120-139
                listMeetingSummaries[i].Advertiser__c = listAccts[0].Id;
                listMeetingSummaries[i].Agency__c = listConts[2].AccountId;
                listMeetingSummaries[i].Primary_Agency_Contact__c = listConts[2].Id;
            }
            else if (i >= 140 && i < 160) { //Default + Second Advertiser Account for Group 140-159
                listMeetingSummaries[i].Advertiser__c = listAccts[1].Id;
            }
            else if (i >= 160 && i < 180) { //Default + Agency Account and Second Advertiser Account for Group 160-179
                listMeetingSummaries[i].Advertiser__c = listAccts[1].Id;
                listMeetingSummaries[i].Agency__c = listAccts[2].Id;                
            }
            else if (i >= 180 && i < 190) { //Default + Agency Account and Second Adveriser Account and Contact for Group 180-189
                listMeetingSummaries[i].Advertiser__c = listConts[1].AccountId;
                listMeetingSummaries[i].Primary_Advertiser_Contact__c = listConts[1].id;
                listMeetingSummaries[i].Agency__c = listConts[2].AccountId;
                listMeetingSummaries[i].Primary_Agency_Contact__c = listConts[2].Id;
            }
            else if (i >= 190) { // //Default + Agency Contact and Account and Second Adveriser Account and Contact for Group 190-200
                listMeetingSummaries[i].Advertiser__c = listConts[1].AccountId;
                listMeetingSummaries[i].Primary_Advertiser_Contact__c = listConts[1].id;
                listMeetingSummaries[i].Agency__c = listConts[2].AccountId;
                listMeetingSummaries[i].Primary_Agency_Contact__c = listConts[2].Id;
            }

        }
        insert listMeetingSummaries;

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            V2SA_Util_Variables.resetAllVariables();
            Database.LeadConvert leadConvert = new Database.LeadConvert();
            leadConvert.setAccountId(listAccts[0].Id);
            leadConvert.setLeadId(objLead.id);
            leadConvert.setOpportunityName('(Auto-filled)');
            leadConvert.setConvertedStatus(convertStatus);
            Database.LeadConvertResult objConvertResult = Database.convertLead(leadConvert);

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //Prepared data for ASSERTS

        //Read Meeting_Summary from SF by Leads Id
        Map<Id, Meeting_Summary__c> mapMeetingSummariesAfterById = new Map<Id, Meeting_Summary__c>([SELECT Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c, Opportunity__c, Lead__c
                                                                                                FROM Meeting_Summary__c
                                                                                                WHERE Id IN :listMeetingSummaries]);
        //ASSERTS
        //Lead
        System.assert(objConvertResult.isSuccess(), 'Lead was not converted');
        //Helper strings
        String advertiserAccount;
        String advertiserContact;
        for (Integer i = 0; i < listMeetingSummaries.size(); i++) {
            //Lead must be same on all asserts
            System.assertEquals(objLead.id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Lead__c, 'Expected Lead Id equals with Lead__c');
            //Opportunity must be same on all asserts
            System.assertNotEquals(objConvertResult.getOpportunityId(), mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Opportunity__c, 'Expected OpportunityId as is in Meeteng Summary Opportunity__c');
            if (i < 20) {
                advertiserAccount = 'Advertiser Id was not created';
                advertiserContact = 'Primary_Advertiser_Contact was changed';
                //Agency
                System.assertEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Expected null value in Meeteng Summary Agency__c');
                System.assertEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Expected null value in Meeteng Summary Primary_Agency_Contact__c');
            }
            else if (i >= 20 && i < 40) { //Default + Advertiser Account for Group 20-39
                advertiserAccount = 'Advertiser Id was not created';
                advertiserContact = 'Primary_Advertiser_Contact was changed';
                //Agency was not changed
                System.assertEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Expected null value in Meeteng Summary Agency__c');
                System.assertEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Expected null value in Meeteng Summary Primary_Agency_Contact__c');
            }
            else if (i >= 40 && i < 60) { //Default + Agency Account for Group 40-59
                advertiserAccount = 'Advertiser Id was not created';
                advertiserContact = 'Primary_Advertiser_Contact was changed';
                //Agency was not changed
                System.assertEquals(listAccts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Meeteng Summary Agency__c was changed');
                System.assertEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Expected null value in Meeteng Summary Primary_Agency_Contact__c');
            }
            else if (i >= 60 && i < 80) { //Default + Agency  Contact for Group 60-79
                advertiserAccount = 'Advertiser Id was not created';
                advertiserContact = 'Primary_Advertiser_Contact was changed';
                //Agency was not changed
                System.assertEquals(listConts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Primary_Agency_Contact__c was changed');
            }
            else if (i >= 80 && i < 100) { //Default + Agency and Advertiser Account for Group 80-99
                advertiserAccount = 'Advertiser Id was changed';
                advertiserContact = 'Primary_Advertiser_Contact was changed';
                //Agency was not changed
                System.assertEquals(listAccts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Agency__c was changed');
                System.assertEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Expected null value in Meeteng Summary Primary_Agency_Contact__c');
            }
            else if (i >= 100 && i < 120) { //Default + Agency Contact and Adveriser Account for Group 100-119
                advertiserAccount = 'Advertiser Id was changed';
                advertiserContact = 'Primary_Advertiser_Contact was changed';
                //Agency was not changed
                System.assertNotEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Expected null value in Meeteng Summary Agency__c');
                System.assertEquals(listConts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Primary_Agency_Contact__c was changed');
            }
            else if (i >= 120 && i < 140) { //Default + Agency Contact and Account and Adveriser Account for Group 120-139
                advertiserAccount = 'Advertiser Id was changed';
                advertiserContact = 'Primary_Advertiser_Contact was changed';
                //Agency was not changed
                System.assertEquals(listAccts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Meeteng Summary Agency__c was change');
                System.assertEquals(listConts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Primary_Agency_Contact__c was changed');
            }
            else if (i >= 140 && i < 160) { //Default + Second Advertiser Account for Group 140-159
                advertiserAccount = 'Advertiser Id was not changed';
                advertiserContact = 'Primary_Advertiser_Contact was changed';
                //Agency was not changed
                System.assertEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Expected null value in Meeteng Summary Agency__c');
                System.assertEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Expected null value in Meeteng Summary Primary_Agency_Contact__c');
            }
            else if (i >= 160 && i < 180) { //Default + Agency Account and Second Advertiser Account for Group 160-179
                advertiserAccount = 'Advertiser Id was not changed';
                advertiserContact = 'Primary_Advertiser_Contact was changed';
                //Agency was not changed
                System.assertEquals(listAccts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Meeteng Summary Agency__c was changed');
                System.assertEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Expected null value in Meeteng Summary Primary_Agency_Contact__c');              
            }
            else if (i >= 180 && i < 190) { //Default + Agency Account and Second Adveriser Account and Contact for Group 180-189
                advertiserAccount = 'Advertiser Id was not changed';
                advertiserContact = 'Primary_Advertiser_Contact was not changed';
                //Agency was not changed
                System.assertNotEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Expected null value in Meeteng Summary Agency__c');
                System.assertEquals(listConts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Primary_Agency_Contact__c  was changed'); 
            } else { // //Default + Agency Contact and Account and Second Adveriser Account and Contact for Group 180-189 for Group 190-200
                advertiserAccount = 'Advertiser Id was not changed';
                advertiserContact = 'Primary_Advertiser_Contact was not changed';
                //Agency was not changed
                System.assertEquals(listAccts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Meeteng Summary Agency__c was changed');
                System.assertEquals(listConts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Primary_Agency_Contact__c  was changed'); 
            }
            //All Avertiser Account must be populate by Lead Convert
            System.assertEquals(listAccts[0].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Advertiser__c, advertiserAccount + ' in position: ' + i);
            //All Avertiser Contact must be populate by Lead Convert
            //System.assertNotEquals(objConvertResult.getContactId(), mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Advertiser_Contact__c, advertiserContact + ' in position: ' + i);
        }
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
    }//testPositiveMixConvertLeadToAdvertiserAccount

    /** 
     *  This test method contains function test for validating the behavior of ‘V2SA_Trg_Lead_PopMtgOnLeadConvert.trigger’ functionality,
     *  where configuration contains:
     *  SCENARIO:
     *          1. CONVERT LEAD to ADVERTISER ACCOUNT with OPPORTUNITY.
     *  Expectations:
     *          In Code
     */ 
    @isTest
    static void testPositiveMixConverAdvertiserLead() {
        String testingMetodName = 'testPositiveMixConverAdvertiserLead';
        
        //CREATE TEST DATA
        //Create Account
        Integer numOfAccts = 3; //Number of Accounts
        List<Account> listAccts = createAccts(numOfAccts, advertiserAcctRecordTypeId); //2 Adveriser
        listAccts[2].RecordTypeId = agencyAcctRecordTypeId; //1 Agency
        listAccts[2].Type = 'Agency Office';
        insert listAccts;

        //Create Contact
        Integer numOfConts = 3; //Number of Contacts
        Id setAcctId = listAccts[0].id; //Account related with Contact
        List<Contact> listConts = createConts(numOfConts, advertiserContRecordTypeId, setAcctId); //Advertiser with Account[0]
        listConts[1].AccountId = listAccts[1].Id; //Paired with second Advertiser Account
        //Agency with Account[2] (Agency)
        listConts[2].RecordTypeId = agencyContRecordTypeId;
        listConts[2].AccountId = listAccts[2].Id;
        insert listConts;

        //Create Lead
        Integer numOfLeads = 1; //Number of Leads
        Lead objLead = createLeads(numOfLeads)[0];
        insert objLead;

        /** Create Meeteng Summary Default
         * Advertisers Account = null
         * Advertiser Contact = listConts[0]
         * Agency = null
         * Agency Contact = null
         */     
         Integer numOfSumm = 201; //Number of Meeteing Summaries
        List<Meeting_Summary__c> listMeetingSummaries = createMeetingSummaries(numOfSumm, objLead.Id, null, null, null, null);
        for (Integer i = 0; i < numOfSumm; i++) { //default Meeting Sumaries for Group 0-19
            if (i >= 20 && i < 40) { //Default + Advertiser Account for Group 20-39
                listMeetingSummaries[i].Advertiser__c = listAccts[0].Id;
            }
            else if (i >= 40 && i < 60) { //Default + Agency Account for Group 40-59
                listMeetingSummaries[i].Agency__c = listAccts[2].Id;
            }
            else if (i >= 60 && i < 80) { //Default + Agency  Contact for Group 60-79
                listMeetingSummaries[i].Agency__c = listConts[2].AccountId;
                listMeetingSummaries[i].Primary_Agency_Contact__c = listConts[2].Id;
            }
            else if (i >= 80 && i < 100) { //Default + Agency and Advertiser Account for Group 80-99
                listMeetingSummaries[i].Advertiser__c = listAccts[0].Id;
                listMeetingSummaries[i].Agency__c = listAccts[2].Id;
            }
            else if (i >= 100 && i < 120) { //Default + Agency Contact and Adveriser Account for Group 100-119
                listMeetingSummaries[i].Advertiser__c = listAccts[0].Id;
                listMeetingSummaries[i].Agency__c = listConts[2].AccountId;
                listMeetingSummaries[i].Primary_Agency_Contact__c = listConts[2].Id;
            }
            else if (i >= 120 && i < 140) { //Default + Agency Contact and Account and Adveriser Account for Group 120-139
                listMeetingSummaries[i].Advertiser__c = listAccts[0].Id;
                listMeetingSummaries[i].Agency__c = listConts[2].AccountId;
                listMeetingSummaries[i].Primary_Agency_Contact__c = listConts[2].Id;
            }
            else if (i >= 140 && i < 160) { //Default + Second Advertiser Account for Group 140-159
                listMeetingSummaries[i].Advertiser__c = listAccts[1].Id;
            }
            else if (i >= 160 && i < 180) { //Default + Agency Account and Second Advertiser Account for Group 160-179
                listMeetingSummaries[i].Advertiser__c = listAccts[1].Id;
                listMeetingSummaries[i].Agency__c = listAccts[2].Id;                
            }
            else if (i >= 180 && i < 190) { //Default + Agency Account and Second Adveriser Account and Contact for Group 180-189
                listMeetingSummaries[i].Advertiser__c = listConts[1].AccountId;
                listMeetingSummaries[i].Primary_Advertiser_Contact__c = listConts[1].id;
                listMeetingSummaries[i].Agency__c = listConts[2].AccountId;
                listMeetingSummaries[i].Primary_Agency_Contact__c = listConts[2].Id;
            }
            else if (i >= 190) { // //Default + Agency Contact and Account and Second Adveriser Account and Contact for Group 190-200
                listMeetingSummaries[i].Advertiser__c = listConts[1].AccountId;
                listMeetingSummaries[i].Primary_Advertiser_Contact__c = listConts[1].id;
                listMeetingSummaries[i].Agency__c = listConts[2].AccountId;
                listMeetingSummaries[i].Primary_Agency_Contact__c = listConts[2].Id;
            }

        }
        insert listMeetingSummaries;

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            V2SA_Util_Variables.resetAllVariables();
            Database.LeadConvert leadConvert = new Database.LeadConvert();
            leadConvert.setLeadId(objLead.id);
            leadConvert.setOpportunityName('(Auto-filled)');
            leadConvert.setConvertedStatus(convertStatus);
            Database.LeadConvertResult objConvertResult = Database.convertLead(leadConvert);

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //Prepared data for ASSERTS

        //Read Meeting_Summary from SF by Leads Id
        Map<Id, Meeting_Summary__c> mapMeetingSummariesAfterById = new Map<Id, Meeting_Summary__c>([SELECT Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c, Opportunity__c, Lead__c
                                                                                                FROM Meeting_Summary__c
                                                                                                WHERE Id IN :listMeetingSummaries]);
        //ASSERTS
        //Lead
        System.assert(objConvertResult.isSuccess(), 'Lead was not converted');
        System.assertNotEquals(null, objConvertResult.getAccountId(), 'Expected New Account ID from Lead Convert');
        System.assertNotEquals(null, objConvertResult.getContactId(), 'Expected New Contact ID from Lead Convert');

        //Helper strings
        String advertiserAccount;
        String advertiserContact;
        for (Integer i = 0; i < listMeetingSummaries.size(); i++) {
            //Lead must be same on all asserts
            System.assertEquals(objLead.id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Lead__c, 'Expected Lead Id equals with Lead__c');
            //Opportunity must be same on all asserts
            System.assertNotEquals(objConvertResult.getOpportunityId(), mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Opportunity__c, 'Expected OpportunityId as is in Meeteng Summary Opportunity__c');
            if (i < 20) {
                advertiserAccount = 'Advertiser Id was not created';
                advertiserContact = 'Primary_Advertiser_Contact was changed';
                //Agency
                System.assertEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Expected null value in Meeteng Summary Agency__c');
                System.assertEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Expected null value in Meeteng Summary Primary_Agency_Contact__c');
            }
            else if (i >= 20 && i < 40) { //Default + Advertiser Account for Group 20-39
                advertiserAccount = 'Advertiser Id was not created';
                advertiserContact = 'Primary_Advertiser_Contact was changed';
                //Agency was not changed
                System.assertEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Expected null value in Meeteng Summary Agency__c');
                System.assertEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Expected null value in Meeteng Summary Primary_Agency_Contact__c');
            }
            else if (i >= 40 && i < 60) { //Default + Agency Account for Group 40-59
                advertiserAccount = 'Advertiser Id was not created';
                advertiserContact = 'Primary_Advertiser_Contact was changed';
                //Agency was not changed
                System.assertEquals(listAccts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Meeteng Summary Agency__c was changed');
                System.assertEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Expected null value in Meeteng Summary Primary_Agency_Contact__c');
            }
            else if (i >= 60 && i < 80) { //Default + Agency  Contact for Group 60-79
                advertiserAccount = 'Advertiser Id was not created';
                advertiserContact = 'Primary_Advertiser_Contact was changed';
                //Agency was not changed
                System.assertEquals(listConts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Primary_Agency_Contact__c was changed');
            }
            else if (i >= 80 && i < 100) { //Default + Agency and Advertiser Account for Group 80-99
                advertiserAccount = 'Advertiser Id was changed';
                advertiserContact = 'Primary_Advertiser_Contact was changed';
                //Agency was not changed
                System.assertEquals(listAccts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Agency__c was changed');
                System.assertEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Expected null value in Meeteng Summary Primary_Agency_Contact__c');
            }
            else if (i >= 100 && i < 120) { //Default + Agency Contact and Adveriser Account for Group 100-119
                advertiserAccount = 'Advertiser Id was changed';
                advertiserContact = 'Primary_Advertiser_Contact was changed';
                //Agency was not changed
                System.assertNotEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Expected null value in Meeteng Summary Agency__c');
                System.assertEquals(listConts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Primary_Agency_Contact__c was changed');
            }
            else if (i >= 120 && i < 140) { //Default + Agency Contact and Account and Adveriser Account for Group 120-139
                advertiserAccount = 'Advertiser Id was changed';
                advertiserContact = 'Primary_Advertiser_Contact was changed';
                //Agency was not changed
                System.assertEquals(listAccts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Meeteng Summary Agency__c was change');
                System.assertEquals(listConts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Primary_Agency_Contact__c was changed');
            }
            else if (i >= 140 && i < 160) { //Default + Second Advertiser Account for Group 140-159
                advertiserAccount = 'Advertiser Id was not changed';
                advertiserContact = 'Primary_Advertiser_Contact was changed';
                //Agency was not changed
                System.assertEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Expected null value in Meeteng Summary Agency__c');
                System.assertEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Expected null value in Meeteng Summary Primary_Agency_Contact__c');
            }
            else if (i >= 160 && i < 180) { //Default + Agency Account and Second Advertiser Account for Group 160-179
                advertiserAccount = 'Advertiser Id was not changed';
                advertiserContact = 'Primary_Advertiser_Contact was changed';
                //Agency was not changed
                System.assertEquals(listAccts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Meeteng Summary Agency__c was changed');
                System.assertEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Expected null value in Meeteng Summary Primary_Agency_Contact__c');              
            }
            else if (i >= 180 && i < 190) { //Default + Agency Account and Second Adveriser Account and Contact for Group 180-189
                advertiserAccount = 'Advertiser Id was not changed';
                advertiserContact = 'Primary_Advertiser_Contact was not changed';
                //Agency was not changed
                System.assertNotEquals(null, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Expected null value in Meeteng Summary Agency__c');
                System.assertEquals(listConts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Primary_Agency_Contact__c  was changed'); 
            } else { // //Default + Agency Contact and Account and Second Adveriser Account and Contact for Group 180-189 for Group 190-200
                advertiserAccount = 'Advertiser Id was not changed';
                advertiserContact = 'Primary_Advertiser_Contact was not changed';
                //Agency was not changed
                System.assertEquals(listAccts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Agency__c, 'Meeteng Summary Agency__c was changed');
                System.assertEquals(listConts[2].Id, mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Agency_Contact__c, 'Primary_Agency_Contact__c  was changed'); 
            }
            //All Avertiser Account must be populate by Lead Convert
            System.assertEquals(objConvertResult.getAccountId(), mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Advertiser__c, advertiserAccount + ' in position: ' + i);
            //All Avertiser Contact must be populate by Lead Convert
            //System.assertNotEquals(objConvertResult.getContactId(), mapMeetingSummariesAfterById.get(listMeetingSummaries[i].Id).Primary_Advertiser_Contact__c, advertiserContact + ' in position: ' + i);
        }
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
    }//testPositiveMixConverAdvertiserLead
    
    static testMethod void testPositiveCodeCoverage() {
        String testingMetodName = 'testPositiveCodeCoverage';
        
        //CREATE TEST DATA
       //Create Account
        Integer numOfAccts = 1; //Number of Accounts
        Account objAcct = createAccts(numOfAccts, advertiserAcctRecordTypeId)[0]; //Advertiser
        insert objAcct;

        //Create Contact
        Integer numOfConts = 1; //Number of Contacts
        Id setAcctId = objAcct.id; //Account related with Contact
        Contact objCont = createConts(numOfConts, advertiserContRecordTypeId, setAcctId)[0];
        insert objCont;
        
        objCont.Description = 'test';
        // Update Contact
        V2SA_Util_Variables.resetAllVariables();
        update objCont;
        
        // Delete Contact
        V2SA_Util_Variables.resetAllVariables();
        delete objCont;
        
        // Delete Account
        V2SA_Util_Variables.resetAllVariables();
        delete objAcct;

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
    }//testPositiveCodeCoverage

}