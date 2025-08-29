/**
* This class contains unit tests for validating the behavior of ‘V2SA_Trg_Lead_PopOwner.cls’ functionality.
* @autor v2sa (v2analyst@v2sa.com)
* Created: 21 october, 2015
*/ 
@isTest(seeAllData = false)
private class V2SA_Trg_Lead_PopOwnerTest {
    static list<Lead> listLeads = new List<Lead>();
    static list<User> listUsers = new List<User>();
    static list<Market__c> listMarkets = new List<Market__c>();
    static integer numOfLeads = 1;
    static integer numOfUsers = 25;
    static integer numOfMarkets = 1;
    static String adminProfile = 'System Administrator';
    static String insideSalesRepProfile ='Inside Sales Rep';
    static String marketSalesRep ='Market Sales Rep';
    static String APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED = 'Met with Customer - Qualified';
    //Admin Profile Id
    private static Id adminProfileId = [SELECT Id FROM Profile WHERE Name = :adminProfile LIMIT 1].Id;
    //Inside Sales Rep Profile Id
    private static Id salesRepProfileId = [SELECT Id FROM Profile WHERE Name = :insideSalesRepProfile LIMIT 1].Id;
    // Market Sales Rep Prfile Id
    private static Id marketSalesRepProfileId = [SELECT Id FROM Profile WHERE Name = :marketSalesRep LIMIT 1].Id;
    //Required for Lead conversion
    private static String convertStatus = [SELECT MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1].MasterLabel;
    
    @testSetup
    static void createTestUsers() {
        listUsers = new List<User>();
        for(Integer i=0;i<numOfUsers;i++) {
            listUsers.add(
                new User(
                    LastName 			= 	'T3stLastName'+String.ValueOf(i),
                    Alias 				= 	'xy'+ String.ValueOf(i),
                    Email 				= 	adminProfile.deleteWhitespace()+String.ValueOf(i)+'@example.com',
                    Username 			= 	adminProfile.deleteWhitespace()+String.ValueOf(i)+'@example.com',
                    CommunityNickname  	= 	'xy'+ String.ValueOf(i),
                    //UserRoleId 		= 	Role.id,
                    IsActive 			= 	true,
                    TimeZoneSidKey 		= 	'America/New_York',
                    LocaleSidKey 		= 	'en_US',
                    EmailEncodingKey 	= 	'ISO-8859-1',
                    ProfileId 			= 	marketSalesRepProfileId, //salesRepProfileId ,//adminProfileId,
                    LanguageLocaleKey 	= 	'en_US', 
                    Department 			= 	'Corporate Sales'
                )
            );
        }
        V2SA_Util_Variables.resetAllVariables();
        insert listUsers;
    }
    
    /**
* The purpose of this method is to create test data used in unit tests.
* @return     void
*/
    static void createTestData() {
        // generate User Object 
        /*for(Integer i=0;i<numOfUsers;i++) {
                listUsers.add(
                new User(
                LastName 			= 	'T3stLastName'+String.ValueOf(i),
                Alias 				= 	'xy'+ String.ValueOf(i),
                Email 				= 	adminProfile.deleteWhitespace()+String.ValueOf(i)+'@example.com',
                Username 			= 	adminProfile.deleteWhitespace()+String.ValueOf(i)+'@example.com',
                CommunityNickname  	= 	'xy'+ String.ValueOf(i),
                //UserRoleId 		= 	Role.id,
                IsActive 			= 	true,
                TimeZoneSidKey 		= 	'America/New_York',
                LocaleSidKey 		= 	'en_US',
                EmailEncodingKey 	= 	'ISO-8859-1',
                ProfileId 			= 	marketSalesRepProfileId, //salesRepProfileId ,//adminProfileId,
                LanguageLocaleKey 	= 	'en_US', 
                Department 			= 	'Corporate Sales'
                )
		);
                }
                V2SA_Util_Variables.resetAllVariables();
                insert listUsers;*/
        
       	listUsers = [SELECT LastName, Alias, Email, Username, CommunityNickname, IsActive, TimeZoneSidKey, LocaleSidKey, EmailEncodingKey,  ProfileId, LanguageLocaleKey, Department FROM User WHERE ProfileId = :marketSalesRepProfileId AND IsActive = TRUE];
        System.debug('listUsers: ' + listUsers);
        
        // Create Market
        listMarkets = new List<Market__c>();
        for (Integer i = 0; i < numOfMarkets; i++) {
            listMarkets.add(new Market__c(
                Name = 'Rochester',
                Status__c = 'Active'
            ));
        }
        V2SA_Util_Variables.resetAllVariables();
        insert listMarkets;
        
        system.debug(logginglevel.error, 'listMarkets:' + listMarkets);
        
        // Create Leads
        listLeads = new List<Lead>();
        for (Integer i = 0; i < numOfLeads; i++) {
            listLeads.add(new Lead (
                Company = 'Test Company' + i,
                FirstName = 'Test',
                LastName = 'Lead' + i,
                Street = 'Test Street',
                Country = 'Slovakia',
                Status = 'New Market Prospect',
                Email = 'First'+String.ValueOf(i)+'LastName'+String.ValueOf(i)+'@example.com',
                Type__c = 'Advertiser',
                Role__c = 'Owner',
                //Inside_Sales_Rep__c = listUsers[0].id,
                Appointment_Status__c = APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED,
                //Account_Executive__c = listUsers[1].id,
                //Submit_to_Inside_Sales__c = true,
                AE_Email__c = 'testemail@example.com',
                Appointment_Date__c = date.today() + 100,
                Market__c = listMarkets[0].id,
                Disqualified_Reason__c = 'Pricing'  // 7-jan-2016 because was added validation rule
            ));
        }
        
        //insert listLeads;
    }// createTestData
    /**
* The purpose of this unit test is to test the 1 RECORD behavior,
* and verify that a single record produces the correct, expected result.
* Scenario: Business Story + Configuration + invoke/call to run test: Insert.
* --------------------------------------------------------------------------------------------------------------------------------------------------------------
* 1. Insert one Lead who has Appointment Status equals Met with Customer - Qualifie and Account Executive is populate.
* 		Expectations: 	a) We are expecting that Owner will be set on User who was set in Account Executive.
* --------------------------------------------------------------------------------------------------------------------------------------------------------------
*/
    static testmethod void testPositiveInsertOneRecord() {
        String testingMetodName = 'testPositiveInsertOneRecord';
        
        numOfLeads = 1;
        
        //CREATE TEST DATA
        CreateTestData();
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();
        
        // INSERT LEAD
        V2SA_Util_Variables.resetAllVariables();
        listLeads[0].Account_Executive__c = listUsers[1].id;
        system.debug(logginglevel.error, 'listLeads[0]:' + listLeads[0]);
        insert listLeads;
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();
        
        list<Lead>leadToAssert = [SELECT Id, Account_Executive__c, Account_Executive__r.Name, Appointment_Status__c, OwnerId,Owner.Name, Owner_Name__c
                                  FROM Lead
                                  WHERE Id IN:listLeads];
        
        System.assertEquals(numOfLeads, leadToAssert.size());
        System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadToAssert[0].Appointment_Status__c);
        System.assertNotEquals(leadToAssert[0].Account_Executive__c, leadToAssert[0].OwnerId);
        System.assertNotEquals(leadToAssert[0].Account_Executive__r.Name, leadToAssert[0].Owner.Name);
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());	
    }//testPositiveInsertOneRecord()
    
    /**
* The purpose of this unit test is to test the 1 RECORD behavior,
* and verify that a single record produces the correct, expected result.
* Scenario: Business Story + Configuration + invoke/call to run test: Insert.
* --------------------------------------------------------------------------------------------------------------------------------------------------------------
* 1. Insert one Lead who has Appointment Status equals Met with Customer - Qualifie and Account Executive is populate.
* 		Expectations: 	a) We are expecting that Owner will be set on User who was set in Account Executive.
* --------------------------------------------------------------------------------------------------------------------------------------------------------------
* 2. Convert Lead who has Appointment Status equals Met with Customer - Qualifie and Account Executive is populate.
* 		Expectations: 	a) We are expecting that Owner will be set on User who was set in Account Executive.
* --------------------------------------------------------------------------------------------------------------------------------------------------------------
*/
    static testmethod void testPositiveConvertOneRecord() {
        String testingMetodName = 'testPositiveConvertOneRecord';
        
        numOfLeads = 1;
        
        //CREATE TEST DATA
        CreateTestData();
        
        // INSERT LEAD
        V2SA_Util_Variables.resetAllVariables();
        listLeads[0].Account_Executive__c 
            = listUsers[1].id;
        insert listLeads;
        
        
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();
        
        // Convert Lead
        V2SA_Util_Variables.resetAllVariables();
        
        
        Database.LeadConvert leadConvert = new Database.LeadConvert();
        leadConvert.setLeadId(listLeads[0].id);
        leadConvert.setOpportunityName('(Auto-filled)');
        leadConvert.setConvertedStatus(convertStatus);
        Database.LeadConvertResult objConvertResult = Database.convertLead(leadConvert);
        
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();
        
        //ASSERTS
        list<Lead> leadToAssert = [SELECT Id, Account_Executive__c, Account_Executive__r.Name, Appointment_Status__c, OwnerId,Owner.Name, Owner_Name__c
                                   FROM Lead
                                   WHERE Id IN:listLeads];
        System.assertEquals(numOfLeads, leadToAssert.size());
        System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadToAssert[0].Appointment_Status__c,'Appointment Status was not populated correctly.');
        System.assertNotEquals(leadToAssert[0].Account_Executive__c, leadToAssert[0].OwnerId, 'Account Executive Id was not equal Owner Id.');
        System.assertNotEquals(leadToAssert[0].Account_Executive__r.Name, leadToAssert[0].Owner.Name, 'Account Executive Name was not equal Owner Name.');
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());	
    }//testPositiveConvertOneRecord()
    /**
* The purpose of this unit test is to test the 1 RECORD behavior,
* and verify that a single record produces the correct, expected result.
* Scenario: Business Story + Configuration + invoke/call to run test: Insert.
* --------------------------------------------------------------------------------------------------------------------------------------------------------------
* 1. Insert one Lead who has Appointment Status equals Met with Customer - Qualifie and Account Executive is populate.
* 		Expectations: 	a) We are expecting that Owner will be set on User who was set in Account Executive.
* --------------------------------------------------------------------------------------------------------------------------------------------------------------
* 2. Update Lead -> Account Executive = listUsers[1].id change to listUsers[2].id
* 		Expectations: 	a) We are expecting that Owner will be set on User who was set in Account Executive.
* --------------------------------------------------------------------------------------------------------------------------------------------------------------
*/
    static testmethod void testPositiveUpdateOneRecord() {
        String testingMetodName = 'testPositiveUpdateOneRecord';
        
        numOfLeads = 1;
        
        //CREATE TEST DATA
        CreateTestData();
        
        // 1. INSERT LEAD
        V2SA_Util_Variables.resetAllVariables();
        listLeads[0].Account_Executive__c = listUsers[1].id;
        insert listLeads;
        
        //ASSERTS
        list<Lead> leadToAssert = [SELECT Id, Account_Executive__c, Account_Executive__r.Name, Appointment_Status__c, OwnerId,Owner.Name, Owner_Name__c
                                   FROM Lead
                                   WHERE Id IN:listLeads];
        System.assertEquals(numOfLeads, leadToAssert.size());
        System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadToAssert[0].Appointment_Status__c,'Appointment Status was not populated correctly.');
        System.assertNotEquals(leadToAssert[0].Account_Executive__c, leadToAssert[0].OwnerId, 'Account Executive Id was not equal Owner Id.');
        System.assertNotEquals(leadToAssert[0].Account_Executive__r.Name, leadToAssert[0].Owner.Name, 'Account Executive Name was not equal Owner Name.');
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();
        
        // 2. UPDATE LEAD
        listLeads[0].Account_Executive__c = listUsers[2].id;
        V2SA_Util_Variables.resetAllVariables();
        update listLeads;
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();
        
        leadToAssert = [SELECT Id, Account_Executive__c, Account_Executive__r.Name, Appointment_Status__c, OwnerId,Owner.Name, Owner_Name__c
                        FROM Lead
                        WHERE Id IN:listLeads];
        System.assertEquals(numOfLeads, leadToAssert.size());
        System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadToAssert[0].Appointment_Status__c,'Appointment Status was not populated correctly.');
        System.assertNotEquals(leadToAssert[0].Account_Executive__c, leadToAssert[0].OwnerId, 'Account Executive Id was not equal Owner Id.');
        System.assertNotEquals(leadToAssert[0].Account_Executive__r.Name, leadToAssert[0].Owner.Name, 'Account Executive Name was not equal Owner Name.');
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());	
    }//testPositiveUpdateOneRecord()
    
    /**
* The purpose of this unit test is to test the 1 RECORD behavior,
* and verify that a single record produces the correct, expected result.
* Scenario: Business Story + Configuration + invoke/call to run test: Insert.
* --------------------------------------------------------------------------------------------------------------------------------------------------------------
* 1. Insert one Lead who has Appointment Status equals Met with Customer - Qualifie and Account Executive is populate.
* 		Expectations: 	a) We are expecting that Owner will be set on User who was set in Account Executive.
* --------------------------------------------------------------------------------------------------------------------------------------------------------------
* 2. Delete one Lead who has Appointment Status equals Met with Customer - Qualifie and Account Executive is populate.
* 		Expectations: 	a) Lead wil be deleted..
* --------------------------------------------------------------------------------------------------------------------------------------------------------------
*/
    static testmethod void testPositiveDeleteOneRecord() {
        String testingMetodName = 'testPositiveDeleteOneRecord';
        
        numOfLeads = 1;
        
        //CREATE TEST DATA
        CreateTestData();
        
        // INSERT LEAD
        V2SA_Util_Variables.resetAllVariables();
        listLeads[0].Account_Executive__c = listUsers[1].id;
        insert listLeads;
        
        //ASSERTS
        list<Lead> leadToAssert = [SELECT Id, Account_Executive__c, Account_Executive__r.Name, Appointment_Status__c, OwnerId,Owner.Name, Owner_Name__c
                                   FROM Lead
                                   WHERE Id IN:listLeads];
        System.assertEquals(numOfLeads, leadToAssert.size());
        System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadToAssert[0].Appointment_Status__c,'Appointment Status was not populated correctly.');
        System.assertNotEquals(leadToAssert[0].Account_Executive__c, leadToAssert[0].OwnerId, 'Account Executive Id was not equal Owner Id.');
        System.assertNotEquals(leadToAssert[0].Account_Executive__r.Name, leadToAssert[0].Owner.Name, 'Account Executive Name was not equal Owner Name.');
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();
        
        // INSERT LEAD
        V2SA_Util_Variables.resetAllVariables();
        delete listLeads;
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();
        
        leadToAssert = [SELECT Id, Account_Executive__c, Account_Executive__r.Name, Appointment_Status__c, OwnerId,Owner.Name, Owner_Name__c
                        FROM Lead
                        WHERE Id IN:listLeads];
        System.assertEquals(0, leadToAssert.size(), 'Lead was not deleted.');
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());	
    }//testPositiveDeleteOneRecord()
    
    /**
* The purpose of this unit test is to test the bulk records behavior,
* and verify that bulk records produce the correct, expected result.
* Scenario: Business Story + Configuration + invoke/call to run test: Insert.
* --------------------------------------------------------------------------------------------------------------------------------------------------------------
* 1. Insert bulk Leads who have Appointment Status equals Met with Customer - Qualifie and Account Executive is populate.
* 		Expectations: 	a) We are expecting that Owner will be set on User who was set in Account Executive.
* --------------------------------------------------------------------------------------------------------------------------------------------------------------
*/
    static testmethod void testPositiveInsertBulkData() {
        String testingMetodName = 'testPositiveInsertBulkData';
        
        numOfLeads = 201;
        
        //CREATE TEST DATA
        CreateTestData();
        
        // SET LEADS
        for (Integer i = 0; i < numOfLeads; i++) { 
            listLeads[i].Appointment_Status__c = APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED;
            listLeads[i].Account_Executive__c = listUsers[1].id;
        }
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();
        
        // INSERT LEAD
        V2SA_Util_Variables.resetAllVariables();
        insert listLeads;
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();
        
        //ASSERTS
        list<Lead> leadToAssert = [SELECT Id, Account_Executive__c, LastName, Account_Executive__r.Name, Appointment_Status__c, OwnerId,Owner.Name, Owner_Name__c
                                   FROM Lead
                                   WHERE Id IN:listLeads order by ID desc];
        System.assertEquals(numOfLeads, leadToAssert.size());
        
        
        for(Lead objLead : leadToAssert){
            System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, objLead.Appointment_Status__c,'Appointment Status was not populated correctly.');
            System.assertNotEquals(objLead.Account_Executive__c, objLead.OwnerId, 'Account Executive Id was not equal Owner Id.');
            System.assertNotEquals(objLead.Account_Executive__r.Name, objLead.Owner.Name, 'Account Executive Name was not equal Owner Name.');
        }
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());	
    }//testPositiveInsertBulkData()
    
    /**
* The purpose of this unit test is to test the bulk records behavior,
* and verify that bulk records produce the correct, expected result.
* Scenario: Business Story + Configuration + invoke/call to run test: Insert.
* --------------------------------------------------------------------------------------------------------------------------------------------------------------
* 1. Insert 201 Leads where:
* 	a) listLeads[0] - listLeads[24].id have set: Appointment Status = Met with Customer - Qualifie and Account_Executive = listUsers[1].id
* 	b) listLeads[24] - listLeads[49].id have set: Appointment Status = Met with Customer - Disqualified and Account_Executive = null
* 	c) listLeads[50] - listLeads[99].id have set: Appointment Status = Met with Customer - Qualifie and Account_Executive = listUsers[2].id
* 	d) listLeads[100] - listLeads[149].id have set: Appointment Status = Met with Customer - Qualifie and Account_Executive = null
* 	e) listLeads[150] - listLeads[199].id have set: Appointment Status = Met with Customer - Disqualified and Account_Executive = null
* 		Expectations: 	a) We are expecting that Owner will be set on User who was set in Account Executive.
* 		 				b) We are expecting that Owner will be set and Account Executive stay NULL.
* 		 				c) We are expecting that Owner will be set on User who was set in Account Executive.
* 		 				d) We are expecting that Owner will be set and Account Executive stay NULL.
* 		 				e) We are expecting that Owner will be set and Account Executive stay NULL.
* 		 				f) We are expecting that Owner will be set on User who was set in Account Executive.
* --------------------------------------------------------------------------------------------------------------------------------------------------------------
*/
    static testmethod void testPositiveInsertMixData() {
        String testingMetodName = 'testPositiveInsertMixData';
        
        numOfLeads = 201;
        
        //CREATE TEST DATA
        CreateTestData();
        
        // SET LEADS
        for (Integer i = 0; i < 25; i++) {  // a)
            listLeads[i].Appointment_Status__c = APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED;
            listLeads[i].Account_Executive__c = listUsers[1].id;
        }
        for (Integer i = 25; i < 50; i++) { // b)
            listLeads[i].Appointment_Status__c = 'Met with Customer - Disqualified';
            listLeads[i].Submit_to_Inside_Sales__c = false;
            listLeads[i].Account_Executive__c = null;
            listLeads[i].OwnerId = UserInfo.getUserId();
        }
        for (Integer i = 50; i < 100; i++) { // c)
            listLeads[i].Appointment_Status__c = APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED;
            listLeads[i].Account_Executive__c = listUsers[2].id;
        }
        for (Integer i = 100; i < 150; i++) { // d)
            listLeads[i].Appointment_Status__c = APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED;
            listLeads[i].Submit_to_Inside_Sales__c = false;
            listLeads[i].Account_Executive__c = null;
            listLeads[i].OwnerId = UserInfo.getUserId();
        }
        for (Integer i = 150; i < 200; i++) { // e)
            listLeads[i].Appointment_Status__c = 'Met with Customer - Disqualified';
            listLeads[i].Account_Executive__c = listUsers[1].id;
        }
        // f)
        listLeads[200].Account_Executive__c = listUsers[0].id;
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();
        
        // INSERT LEAD
        V2SA_Util_Variables.resetAllVariables();
        insert listLeads;
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();
        
        //ASSERTS
        list<Lead> leadToAssert = [SELECT Id, Account_Executive__c, Account_Executive__r.Name, Appointment_Status__c, OwnerId,Owner.Name, Owner_Name__c
                                   FROM Lead
                                   WHERE Id IN:listLeads order by ID];
        System.assertEquals(numOfLeads, leadToAssert.size());
        
        for(Lead leadObject : leadToAssert){ // a)
            if(leadObject.id == listLeads[0].id){
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c,'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__c, leadObject.OwnerId, 'Account Executive Id was not equal Owner Id.');
                System.assertNotEquals(leadObject.Account_Executive__r.Name, leadObject.Owner.Name, 'Account Executive Name was not equal Owner Name.');
                
            }
            if(leadObject.id == listLeads[30].id){ // b)
                System.assertEquals('Met with Customer - Disqualified', leadObject.Appointment_Status__c, 'Appointment Status was not populated correctly.');
                System.assertEquals(leadObject.Account_Executive__c, null, 'Account Executive Id was not null.');
                System.assertNotEquals(null, leadObject.OwnerId, 'Owner name was not populated.');
                
            }
            if(leadObject.id == listLeads[80].id){ //c)
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c,'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__c, leadObject.OwnerId, 'Account Executive Id was not equal Owner Id.');
                System.assertNotEquals(leadObject.Account_Executive__r.Name, leadObject.Owner.Name, 'Account Executive Name was not equal Owner Name.');
                
            }
            if(leadObject.id == listLeads[120].id){ // d)
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c,'Appointment Status was not populated correctly.');
                System.assertEquals(leadObject.Account_Executive__c, null, 'Account Executive Id was not null.');
                System.assertNotEquals(null, leadObject.OwnerId, 'Owner name was not populated.');
                
            }
            if(leadObject.id == listLeads[170].id){ // e)
                System.assertEquals('Met with Customer - Disqualified', leadObject.Appointment_Status__c, 'Appointment Status was not populated correctly.');
                System.assertNotEquals(null, leadObject.OwnerId, 'Owner Id was not populated.');
                System.assertNotEquals(leadObject.Account_Executive__c, leadObject.OwnerId, 'Account Executive Id was not equal Owner Id.');
                System.assertNotEquals(null, leadObject.OwnerId, 'Owner name was not populated.');
                System.assertNotEquals(leadObject.Account_Executive__r.Name, leadObject.Owner.Name, 'Account Executive Name was not equal Owner Name.');
                
            }
            if(leadObject.id == listLeads[200].id){ // f)
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c, 'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__c, leadObject.OwnerId, 'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__r.Name, leadObject.Owner.Name, 'Account Executive Name was not equal Owner Name.');
                
            }
            
        }
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());	
    }//testPositiveInsertMixData()
    
    /**
* The purpose of this unit test is to test the bulk records behavior,
* and verify that bulk records produce the correct, expected result.
* Scenario: Business Story + Configuration + invoke/call to run test: Insert.
* --------------------------------------------------------------------------------------------------------------------------------------------------------------
* 1. Insert 201 Leads where:
* 	Appointment Status = Met with Customer - Qualifie and Account_Executive = listUsers[1].id
* --------------------------------------------------------------------------------------------------------------------------------------------------------------
* 2. Update Leads:
*	a)Leads listLeads[75] - listLeads[99].id have set: Account_Executive__c = null
*	b)Leads listLeads[175] - listLeads[199].id have set: Account_Executive__c = null
* Expectations: 	2. We are expecting that Owner will be set on User who was set in Account Executive but if Account_Executive__c = null Owner will be populate and Account Executive stay null. 
* --------------------------------------------------------------------------------------------------------------------------------------------------------------
* 3. Update Leads:
*	c) Change Leads (listLeads[75] - listLeads[99].id) with Account_Executive__c = null -> Account_Executive__c = listUsers[1].id;
*	d) Change Leads (listLeads[175] - listLeads[199].id) with Account_Executive__c = null -> Account_Executive__c = listUsers[0].id;;
*Expectations: 	3. We are expecting that Owner will be set on User who was set in Account Executive
*/
    static testmethod void testPositiveUpdateMixData() {
        String testingMetodName = 'testPositiveUpdateMixData';
        
        numOfLeads = 201;
        
        //CREATE TEST DATA
        CreateTestData();
        
        // 1. INSERT LEAD
        V2SA_Util_Variables.resetAllVariables();
        for(Integer i=0;i<numOfLeads;i++){
            listLeads[i].Account_Executive__c = listUsers[1].id;
        }
        insert listLeads;
        
        //ASSERTS
        list<Lead> leadToAssert = [SELECT Id, LastName, Account_Executive__c, Account_Executive__r.Name, Appointment_Status__c, OwnerId,Owner.Name, Owner_Name__c
                                   FROM Lead
                                   WHERE Id IN:listLeads order by ID];
        System.assertEquals(numOfLeads, leadToAssert.size());
        
        for(Lead objLead : leadToAssert){
            System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, objLead.Appointment_Status__c);
            System.assertNotEquals(objLead.Account_Executive__c, objLead.OwnerId,objLead.LastName);
            System.assertNotEquals(objLead.Account_Executive__r.Name, objLead.Owner.Name);
        }
        
        // SET LEADS
        for (Integer i = 0; i < 25; i++) {  // a)
            listLeads[i].Account_Executive__c = listUsers[0].id;
        }
        for (Integer i = 25; i < 50; i++) {  // b)
            listLeads[i].Account_Executive__c = listUsers[1].id;
        }
        for (Integer i = 50; i < 75; i++) {  // c)
            listLeads[i].Account_Executive__c = listUsers[2].id;
        }
        for (Integer i = 75; i < 100; i++) {  // d)
            listLeads[i].Submit_to_Inside_Sales__c = false;
            listLeads[i].Account_Executive__c = null;
            listLeads[i].OwnerId = UserInfo.getUserId();
        }
        for (Integer i = 100; i < 125; i++) {  // e)
            listLeads[i].Account_Executive__c = listUsers[0].id;
        }
        for (Integer i = 125; i < 150; i++) {  // f)
            listLeads[i].Account_Executive__c = listUsers[1].id;
        }
        for (Integer i = 150; i < 175; i++) {  // g)
            listLeads[i].Account_Executive__c = listUsers[2].id;
        }
        for (Integer i = 175; i < 200; i++) {  // h)
            listLeads[i].Submit_to_Inside_Sales__c = false;
            listLeads[i].Account_Executive__c = null;
            listLeads[i].OwnerId = UserInfo.getUserId();
        }
        
        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();
        
        // 2. UPDATE LEADS
        V2SA_Util_Variables.resetAllVariables();
        update listLeads;
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();
        
        // ASSERTS
        leadToAssert = [SELECT Id, Account_Executive__c, Account_Executive__r.Name, Appointment_Status__c, OwnerId,Owner.Name, Owner_Name__c
                        FROM Lead
                        WHERE Id IN:listLeads order by ID];
        System.assertEquals(numOfLeads, leadToAssert.size());
        
        for(Lead leadObject : leadToAssert){
            if(leadObject.id == listLeads[5].id){
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c, 'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__c, leadObject.OwnerId, 'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__r.Name, leadObject.Owner.Name, 'Account Executive Name was not equal Owner Name.');
            } 
            if(leadObject.id == listLeads[35].id){
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c, 'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__c, leadObject.OwnerId,'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__r.Name, leadObject.Owner.Name,'Account Executive Name was not equal Owner Name.');
            } 
            if(leadObject.id == listLeads[65].id){
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c, 'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__c, leadObject.OwnerId,'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__r.Name, leadObject.Owner.Name,'Account Executive Name was not equal Owner Name.');
            } 
            if(leadObject.id == listLeads[85].id){
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c, 'Appointment Status was not populated correctly.');
                System.assertNotEquals(null, leadObject.OwnerId,'Owner Id was null.');
                System.assertEquals(null,leadObject.Account_Executive__c, 'Account Executive was not null.');
            }
            if(leadObject.id == listLeads[105].id){
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c, 'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__c, leadObject.OwnerId,'Appointment Status was not populated correctly.');
            } 
            if(leadObject.id == listLeads[135].id){
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c, 'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__c, leadObject.OwnerId,'Appointment Status was not populated correctly.');
            } 
            if(leadObject.id == listLeads[165].id){
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c, 'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__c, leadObject.OwnerId,'Appointment Status was not populated correctly.');
            } 
            if(leadObject.id == listLeads[185].id){
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c, 'Appointment Status was not populated correctly.');
                System.assertNotEquals(null, leadObject.OwnerId, 'Owner Id was null.');
                System.assertEquals(null,leadObject.Account_Executive__c,'Account Executive was not null.');
            } 
            
        }
        
        // SET LEADS
        for (Integer i = 0; i < 25; i++) {  // a)
            listLeads[i].Account_Executive__c = listUsers[2].id;
        }
        for (Integer i = 50; i < 75; i++) {  // c)
            listLeads[i].Account_Executive__c = listUsers[0].id;
        }
        for (Integer i = 75; i < 100; i++) {  // d)
            listLeads[i].Account_Executive__c = listUsers[1].id;
        }
        for (Integer i = 175; i < 200; i++) {  // h)
            listLeads[i].Account_Executive__c = listUsers[0].id;
        }
        
        // 3. UPDATE LEADS
        V2SA_Util_Variables.resetAllVariables();
        update listLeads;
        
        // ASSERTS
        leadToAssert = [SELECT Id, Account_Executive__c, Account_Executive__r.Name, Appointment_Status__c, OwnerId,Owner.Name, Owner_Name__c
                        FROM Lead
                        WHERE Id IN:listLeads order by ID];
        System.assertEquals(numOfLeads, leadToAssert.size());
        
        for(Lead leadObject : leadToAssert){   
            if(leadObject.id == listLeads[5].id){
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c, 'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__c, leadObject.OwnerId,'Account Executive Id was not equal Owner Id.');
                System.assertNotEquals(leadObject.Account_Executive__r.Name, leadObject.Owner.Name, 'Account Executive Name was not equal Owner Name.');
            } 
            if(leadObject.id == listLeads[35].id){
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c, 'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__c, leadObject.OwnerId,'Account Executive Id was not equal Owner Id.');
                System.assertNotEquals(leadObject.Account_Executive__r.Name, leadObject.Owner.Name,'Account Executive Name was not equal Owner Name.');
            } 
            if(leadObject.id == listLeads[65].id){
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c,'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__c, leadObject.OwnerId,'Account Executive Id was not equal Owner Id.');
                System.assertNotEquals(leadObject.Account_Executive__r.Name, leadObject.Owner.Name,'Account Executive Name was not equal Owner Name.');
            } 
            if(leadObject.id == listLeads[85].id){
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c,'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__c, leadObject.OwnerId,'Account Executive Id was not equal Owner Id.');
                System.assertNotEquals(leadObject.Account_Executive__r.Name, leadObject.Owner.Name,'Account Executive Name was not equal Owner Name.');
            }
            if(leadObject.id == listLeads[105].id){
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c, 'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__c, leadObject.OwnerId,'Account Executive Id was not equal Owner Id.');
                System.assertNotEquals(leadObject.Account_Executive__r.Name, leadObject.Owner.Name);
            } 
            if(leadObject.id == listLeads[135].id){
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c,'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__c, leadObject.OwnerId,'Account Executive Id was not equal Owner Id.');
                System.assertNotEquals(leadObject.Account_Executive__r.Name, leadObject.Owner.Name,'Account Executive Name was not equal Owner Name.');
            } 
            if(leadObject.id == listLeads[165].id){
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c,'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__c, leadObject.OwnerId,'Account Executive Id was not equal Owner Id.');
                System.assertNotEquals(leadObject.Account_Executive__r.Name, leadObject.Owner.Name,'Account Executive Name was not equal Owner Name.');
            } 
            if(leadObject.id == listLeads[185].id){
                System.assertEquals(APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED, leadObject.Appointment_Status__c,'Appointment Status was not populated correctly.');
                System.assertNotEquals(leadObject.Account_Executive__c, leadObject.OwnerId,'Account Executive Id was not equal Owner Id.');
                System.assertNotEquals(leadObject.Account_Executive__r.Name, leadObject.Owner.Name,'Account Executive Name was not equal Owner Name.');
            } 
        }
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());	
    }//testPositiveUpdateMixData()
}