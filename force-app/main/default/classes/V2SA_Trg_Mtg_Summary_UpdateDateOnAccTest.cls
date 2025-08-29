/**
* This class contains unit tests for validating the behavior of ‘V2SA_Trg_Meeting_Summary_UpdateDateOnAccTest.cls’ functionality.
* @autor v2sa (v2analyst@v2sa.com)
* Created: 22 october, 2015
* Updated: DV - Handler for Active/Inactive triggers
* Updated: DP - Removed all handlers for now, this can be removed via a destructive change as this will not be used anymore.
*/ 

@isTest(seeAllData = false)
private class V2SA_Trg_Mtg_Summary_UpdateDateOnAccTest {  
    @isTest
    static void canBeRemovedTest() {
        V2SA_Trg_Meeting_Summary_UpdateDateOnAcc test = new V2SA_Trg_Meeting_Summary_UpdateDateOnAcc();
    }
    
//        static User standardUser;
//     static Integer numOfAgencyAccts;
//     static Integer numOfAdertiserAccts;
//     static Integer numOfAdertiserConts;
//     static Integer numOfAgencyConts;
//     static Integer numOfMtg;
//     static Integer numOfLeads;
//     static list<Market__c> listMarkets = new List<Market__c>();
//     static integer numOfMarkets = 5;
//     static List<Meeting_Summary__c> meetingSummariesList = new List<Meeting_Summary__c>();
//     static List<Account> accountsList = new List<Account>();
//     static List<Lead> listLeads = new List<Lead>();
//     static Boolean isMeetingSummaryTriggerActive = true;
//     // static List<Account> listAgencyAccts = new List<Account>();
//     static List<Contact> contactsList = new List<Contact>();
//     // static List<Contact> listAdvertiserConts = new List<Contact>();
//     //Account with RecordType 'Agency'
//     private static Id agencyAcctRecordTypeId = V2SA_AccountRecordType.AGENCY;
//     //Account with RecordType 'Advertiser/Brand'
//     private static Id advertiserAcctRecordTypeId = V2SA_AccountRecordType.ADVERTISER;
//     // Account with RecordType 'UltimateParent'
//     private static Id ultimateParentAcctRecordTypeId = V2SA_AccountRecordType.ULTIMATE_PARENT;
//     //Contact with RecordType 'Agency Contact'
//     private static Id agencyContRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Agency').getRecordTypeId();
//     //Contact with RecordType 'Advertiser Contact'
//     private static Id advertiserContRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Advertiser').getRecordTypeId();
//     //Required for Lead conversion
//     private static String convertStatus = [SELECT MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1].MasterLabel;
//     /**
// * The purpose of this method is to create test data used in unit tests.
// * @return     void
// */
//     static void createTestData() {
//         ApexTrigger trg = [SELECT Id, Status FROM ApexTrigger WHERE Name = 'V2SA_Trg_Meeting_Summary'];
//         if(trg.Status == 'Inactive'){
//             isMeetingSummaryTriggerActive = false;
//         }
        
//         // Create Advertiser Account
//         for (Integer i = 0; i < numOfAdertiserAccts; i++) {
//             accountsList.add(new Account (
//                 Name = 'AccountAdvertiser' + i,
//                 RecordTypeId = advertiserAcctRecordTypeId,
//                 BillingStreet = 'Test Street',
//                 BillingCountry = 'Slovakia',
//                 Type = 'Advertiser'
                
//             )
//                             );
//         }
        
//         // Create Agency Account
//         for (Integer i = 0; i < numOfAgencyAccts; i++) {
//             accountsList.add(new Account (
//                 Name = 'AccountAgency' + i,
//                 RecordTypeId = agencyAcctRecordTypeId,
//                 BillingStreet = 'Test Street',
//                 BillingCountry = 'Slovakia',
//                 Type = 'Agency Office'
                
//             )
//                             );
//         }
//         V2SA_Util_Variables.resetAllVariables();
//         insert accountsList; 
        
//         // Create Agency Contact
//         for (Integer i = 0; i < numOfAgencyConts; i++) {
//             contactsList.add(new Contact (
//                 FirstName = 'Test',
//                 LastName = 'Contact' + i,
//                 RecordTypeId = agencyContRecordTypeId,
//                 AccountId = accountsList[1].id,
//                 Role__c = 'Owner'
//             )
//                             );
//         }
//         // Create Advertiser Contact
//         for (Integer i = 0; i < numOfAdertiserConts; i++) {
//             contactsList.add(new Contact (
//                 FirstName = 'Test',
//                 LastName = 'Contact' + i,
//                 RecordTypeId = advertiserContRecordTypeId,
//                 AccountId = accountsList[0].id,
//                 Role__c = 'Owner'
//             )
//                             );
//         }
//         V2SA_Util_Variables.resetAllVariables();
//         insert contactsList;
        
//         // Create Market
//         for (Integer i = 0; i < numOfMarkets; i++) {
//             listMarkets.add(new Market__c(
//                 Name = 'Rochester',
//                 Status__c = 'Active'
//             ));
//         }
//         V2SA_Util_Variables.resetAllVariables();
//         insert listMarkets;
        
//         // Create Lead
//         for (Integer i = 0; i < numOfLeads; i++) {
//             listLeads.add(new Lead (
//                 Company = 'Test Company' + i,
//                 FirstName = 'FirstName'+i,
//                 LastName = 'LastLead' + i,
//                 Street = 'Test Street',
//                 Title = 'Mr.',
//                 Country = 'Slovakia',
//                 Status = 'New Market Prospect',
//                 Email = 'Lead'+string.valueOf(i)+'@example2.com',
//                 Type__c = 'Advertiser',
//                 Role__c = 'Owner',
//                 AE_Email__c = 'testemail@example.com', 
//                 Appointment_Date__c = date.today() + 100,
//                 Market__c = listMarkets[0].id  
//             )
//                          );
//         }
//         V2SA_Util_Variables.resetAllVariables();
//         insert listLeads; 
        
//         // Create Meeting Summary
//         for (Integer i = 0; i < numOfMtg; i++) {
//             meetingSummariesList.add(new Meeting_Summary__c (
//                 Name = 'Test Meeting' + i,
//                 Advertiser__c = accountsList[0].Id,
//                 Agency__c = accountsList[1].id,
//                 Notes_Next_Steps__c = 'TestNotes',
//                 Primary_Advertiser_Contact__c = contactsList[1].id,
//                 Primary_Agency_Contact__c = contactsList[0].id
//             )
//                                     );
            
//         }
        
//     } // createTestData()
    
//     /**
// * The purpose of this unit test is to test the 1 RECORD behavior,
// * and verify that a single record produces the correct, expected result.
// * Scenario: Business Story + Configuration + invoke/call to run test: Insert.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 1. Insert one Meeting Summary: 
// * 		Expectations: 	a) On related Account/s will be populate field Last_Meeting_Summary_Date__c with Date when was Meeting Summary create.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// */
//     static testMethod void testPositiveInserOneMtgSummary() {
//         String testingMethodName = 'testPositiveInserOneMtgSummary';
        
//         numOfAgencyAccts = 1;
//         numOfAdertiserAccts = 1;
//         numOfAdertiserConts = 1;
//         numOfAgencyConts = 1;
//         numOfMtg = 1;
        
//         // CREATE TEST DATA
//         createTestData();
        
//         //RUN TEST
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
//         system.Test.startTest();
        
//         // INSERT MEETING SUMMARY
//         V2SA_Util_Variables.resetAllVariables();
//         insert meetingSummariesList;
        
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
//         system.Test.stopTest();
        
//         //ASSERTS
//         list<Meeting_Summary__c> mtgSummaryToAssert = [SELECT CreatedDate,/*CreateDate__c,*/ Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                        FROM Meeting_Summary__c
//                                                        WHERE Id IN: meetingSummariesList order by ID];
//         system.assertEquals(1,mtgSummaryToAssert.size());
        
//         list<Account> accountsToAssert = [SELECT Id, Name, Last_Meeting_Summary_Date__c
//                                           FROM Account 
//                                           WHERE Id IN: accountsList order by ID];	
//         system.assertEquals(2,accountsToAssert.size());									 												
        
//         system.debug('TEST accountsList-' + accountsList);
//         for(Account a : accountsList) {
//             system.debug('accountsList-Id ' + a.Id);    
//             system.debug('accountsList-Last_Meeting_Summary_Date__c ' + a.Last_Meeting_Summary_Date__c);          
//         }
        
//         system.debug('TEST DVP 1-' + mtgSummaryToAssert);
//         system.debug('TEST DVP 2-' + accountsToAssert);
        
//         for(Account a : accountsToAssert) {
//             system.debug('TEST_Account-Id ' + a.Id);    
//             system.debug('TEST_Account-Last_Meeting_Summary_Date__c ' + a.Last_Meeting_Summary_Date__c);          
//         }
        
//         if(isMeetingSummaryTriggerActive){
//             system.assertEquals((mtgSummaryToAssert[0].CreatedDate).dateGMT(),/*CreateDate__c,*/ (accountsToAssert[0].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//             system.assertEquals((mtgSummaryToAssert[0].CreatedDate).dateGMT(),/*CreateDate__c,*/ (accountsToAssert[1].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//         }
        
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage before end() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query before end() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
//     }  // testPositiveInserOneMtgSummary() 
    
//     /**
// * The purpose of this unit test is to test the 1 RECORD behavior,
// * and verify that a single record produces the correct, expected result.
// * Scenario: Business Story + Configuration + invoke/call to run test: Insert/Update
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 1. Insert one Meeting Summary with CreateDate = date.today() + 1: 
// * 		Expectations: 	1) On related Account/s will be populate field Last_Meeting_Summary_Date__c with Date when was Meeting Summary create.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 2. Update Meeting Summary: CreateDate__c = date.today() + 1 change to -> CreateDate__c = date.today() + 20
// * 		Expectations: 	2) On related Account/s will be updated field Last_Meeting_Summary_Date__c with Date which is older in CreateDate on Meeting Summary.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 3. Update Meeting Summary with CreateDate__c = date.today() + 20 change to -> CreateDate__c = date.today() - 100
// * 		Expectations: 	3) On related Account/s will be updated field Last_Meeting_Summary_Date__c with Date which is older in CreateDate on Meeting Summary.
// */
//     static testMethod void testPositiveUpdateOneMtgSummary() { return;
//                                                               String testingMethodName = 'testPositiveUpdateOneMtgSummary';
                                                              
//                                                               numOfAgencyAccts = 1;
//                                                               numOfAdertiserAccts = 1;
//                                                               numOfAdertiserConts = 1;
//                                                               numOfAgencyConts = 1;
//                                                               numOfMtg = 1;
                                                              
//                                                               // CREATE TEST DATA
//                                                               createTestData();
                                                              
//                                                               // INSERT MEETING SUMMARY	
//                                                               //	meetingSummariesList[0].CreateDate__c = date.today() + 1;
//                                                               V2SA_Util_Variables.resetAllVariables();
//                                                               insert meetingSummariesList;
                                                              
//                                                               //ASSERTS
//                                                               list<Meeting_Summary__c> mtgSummaryToAssert = [SELECT CreatedDate,/*CreateDate__c,*/ Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                                                                              FROM Meeting_Summary__c
//                                                                                                              WHERE Id IN: meetingSummariesList order by ID];
//                                                               system.assertEquals(1,mtgSummaryToAssert.size());
                                                              
//                                                               list<Account> accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                                                                                                 FROM Account 
//                                                                                                 WHERE Id IN: accountsList order by ID];	
//                                                               system.assertEquals(2,accountsToAssert.size());									 												
                                                              
//                                                               //system.assertEquals(date.today() + 1,mtgSummaryToAssert[0].CreatedDate/*CreateDate__c,*/ ,'Create Date was not correctly.'); 
//                                                               system.assertEquals(mtgSummaryToAssert[0].CreatedDate.dateGMT()/*CreateDate__c,*/ , accountsToAssert[0].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
//                                                               system.assertEquals(mtgSummaryToAssert[0].CreatedDate.dateGMT()/*CreateDate__c,*/ , accountsToAssert[1].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
                                                              
//                                                               //RUN TEST
//                                                               //system.debug(GOVERNOR_LIMITS);
//                                                               system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//                                                               system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
//                                                               system.Test.startTest();
                                                              
//                                                               // UPDATE MEETING SUMMARY
//                                                               //	meetingSummariesList[0].CreatedDate /*CreateDate__c,*/ = date.today() + 20;
//                                                               V2SA_Util_Variables.resetAllVariables();
//                                                               update meetingSummariesList;
                                                              
//                                                               system.Test.stopTest();	
//                                                               //system.debug(GOVERNOR_LIMITS);
//                                                               system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//                                                               system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
                                                              
//                                                               //ASSERTS
//                                                               mtgSummaryToAssert = [SELECT CreatedDate,/*CreateDate__c,*/ Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                                                     FROM Meeting_Summary__c
//                                                                                     WHERE Id IN: meetingSummariesList order by ID];
//                                                               system.assertEquals(1,mtgSummaryToAssert.size());
                                                              
//                                                               accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                                                                                   FROM Account 
//                                                                                   WHERE Id IN: accountsList order by ID];	
//                                                               system.assertEquals(2,accountsToAssert.size());									 												
                                                              
//                                                               //	system.assertEquals(date.today() + 20,mtgSummaryToAssert[0].CreateDate__c,'Create Date was not correctly.');
//                                                               system.assertEquals(mtgSummaryToAssert[0].CreatedDate.dateGMT()/*CreateDate__c,*/ , (accountsToAssert[0].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//                                                               system.assertEquals(mtgSummaryToAssert[0].CreatedDate.dateGMT()/*CreateDate__c,*/ , (accountsToAssert[1].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
                                                              
//                                                               // UPDATE MEETING SUMMARY
//                                                               //	meetingSummariesList[0].CreateDate__c  = date.today() - 100;
//                                                               V2SA_Util_Variables.resetAllVariables();
//                                                               update meetingSummariesList; 
                                                              
//                                                               //ASSERTS
//                                                               mtgSummaryToAssert = [SELECT CreatedDate/*CreateDate__c,*/ , Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                                                     FROM Meeting_Summary__c
//                                                                                     WHERE Id IN: meetingSummariesList order by ID];
//                                                               system.assertEquals(1,mtgSummaryToAssert.size());
                                                              
//                                                               accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                                                                                   FROM Account 
//                                                                                   WHERE Id IN: accountsList order by ID];	
//                                                               system.assertEquals(2,accountsToAssert.size());									 												
                                                              
//                                                               //	system.assertEquals(date.today() - 100,mtgSummaryToAssert[0].CreateDate__c,'Create Date was not correctly.');
//                                                               system.assertEquals(mtgSummaryToAssert[0].CreatedDate.dateGMT()/*CreateDate__c,*/ , (accountsToAssert[0].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//                                                               system.assertEquals(mtgSummaryToAssert[0].CreatedDate.dateGMT()/*CreateDate__c,*/ , (accountsToAssert[1].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
                                                              
//                                                               //system.debug(GOVERNOR_LIMITS);
//                                                               system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//                                                               system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
//                                                              }  // testPositiveUpdateOneMtgSummary() 
    
//     /**
// * The purpose of this unit test is to test the 1 RECORD behavior,
// * and verify that a single record produces the correct, expected result.
// * Scenario: Business Story + Configuration + invoke/call to run test: Insert/Delete
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 1. Insert one Meeting Summary. 
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 2. Delete Meeting Summary: 
// * 		Expectations: 	2) On related Account/s will be updated field Last_Meeting_Summary_Date__c with NULL.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// */
//     static testMethod void testPositiveDeleteOneMtgSummary() {
//         String testingMethodName = 'testPositiveDeleteOneMtgSummary';
        
//         numOfAgencyAccts = 1;
//         numOfAdertiserAccts = 1;
//         numOfAdertiserConts = 1;
//         numOfAgencyConts = 1;
//         numOfMtg = 1;
        
//         // CREATE TEST DATA
//         createTestData();
        
//         // INSERT MEETING SUMMARY			
//         V2SA_Util_Variables.resetAllVariables();
//         insert meetingSummariesList;
        
//         //ASSERTS
//         list<Meeting_Summary__c> mtgSummaryToAssert = [SELECT CreatedDate/*CreateDate__c,*/ , Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                        FROM Meeting_Summary__c
//                                                        WHERE Id IN: meetingSummariesList order by ID];
//         system.assertEquals(1,mtgSummaryToAssert.size());
        
//         list<Account> accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                                           FROM Account 
//                                           WHERE Id IN: accountsList order by ID];	
//         system.assertEquals(2,accountsToAssert.size());									 												
        
//         if(isMeetingSummaryTriggerActive){
//             system.assertEquals(mtgSummaryToAssert[0].CreatedDate.dateGMT()/*CreateDate__c,*/ , (accountsToAssert[0].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//             system.assertEquals(mtgSummaryToAssert[0].CreatedDate.dateGMT()/*CreateDate__c,*/ , (accountsToAssert[1].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//         }
//         //RUN TEST
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        
//         V2SA_Util_Variables.resetAllVariables();
//         system.Test.startTest();
        
//         // DELETE MEETING SUMMARY
//         System.debug('delete meetingSummariesList');
//         System.debug('V2SA_Trg_Meeting_Summary.alreadyExecutedBefore: ' + V2SA_Trg_Meeting_Summary.alreadyExecutedBefore);
//         System.debug('V2SA_Trg_Meeting_Summary.alreadyExecutedAfter: ' + V2SA_Trg_Meeting_Summary.alreadyExecutedAfter);
//         delete meetingSummariesList;
        
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
//         system.Test.stopTest();
        
//         //ASSERTS
//         mtgSummaryToAssert = [SELECT CreatedDate/*CreateDate__c,*/ , Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                               FROM Meeting_Summary__c
//                               WHERE Id IN: meetingSummariesList order by ID];
//         system.assertEquals(0,mtgSummaryToAssert.size(),'Meeting Summary was not deleted.');
        
//         accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                             FROM Account 
//                             WHERE Id IN: accountsList order by ID];	
//         system.assertEquals(2,accountsToAssert.size());									 												
        
//         if(isMeetingSummaryTriggerActive){
//             system.assertEquals(null, accountsToAssert[0].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
//             system.assertEquals(null, accountsToAssert[1].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
//         }  
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
//     }  // testPositiveDeleteOneMtgSummary 
    
//     /**
// * The purpose of this unit test is to test the 1 RECORD behavior,
// * and verify that a single record produces the correct, expected result.
// * Scenario: Business Story + Configuration + invoke/call to run test: Insert/Update.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 1. Insert one Meeting Summary with CreateDate = date.today() + 1: 
// * 		Expectations: 	1) On related Account/s will be populate field Last_Meeting_Summary_Date__c with Date when was Meeting Summary create.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 2. Insert another Meeting Summary with CreateDate__c = date.today() + 150:
// * 		Expectations: 	2) On related Account/s will be updated field Last_Meeting_Summary_Date__c with Date which is older in CreateDate on Meeting Summary.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 3. Update Meeting Summary with CreateDate__c = date.today() + 150 -> CreateDate__c = date.today() - 2
// * 		Expectations: 	3) On related Account/s will be updated field Last_Meeting_Summary_Date__c with Date which is older in CreateDate on Meeting Summary.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 4. Update Meeting Summary with CreateDate__c = date.today() - 2 -> CreateDate__c = date.today() +365
// * 		Expectations: 	4) On related Account/s will be updated field Last_Meeting_Summary_Date__c with Date which is older in CreateDate on Meeting Summary.
// */
//     static testMethod void testPositiveInsertUpdateMtgSummary() { return;
//                                                                  String testingMethodName = 'testPositiveInsertUpdateMtgSummary';
                                                                 
//                                                                  numOfAgencyAccts = 1;
//                                                                  numOfAdertiserAccts = 1;
//                                                                  numOfAdertiserConts = 1;
//                                                                  numOfAgencyConts = 1;
//                                                                  numOfMtg = 1;
                                                                 
//                                                                  createTestData();
                                                                 
//                                                                  // 1. INSERT MEETING SUMMARY	
//                                                                  //	meetingSummariesList[0].CreateDate__c  = date.today() + 1;
//                                                                  V2SA_Util_Variables.resetAllVariables();
//                                                                  insert meetingSummariesList;
                                                                 
//                                                                  //ASSERTS
//                                                                  list<Meeting_Summary__c> mtgSummaryToAssert = [SELECT CreatedDate/*CreateDate__c,*/ , Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                                                                                 FROM Meeting_Summary__c
//                                                                                                                 WHERE Id IN: meetingSummariesList order by ID];
//                                                                  system.assertEquals(1,mtgSummaryToAssert.size());
                                                                 
//                                                                  list<Account> accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                                                                                                    FROM Account 
//                                                                                                    WHERE Id IN: accountsList order by ID];	
//                                                                  system.assertEquals(2,accountsToAssert.size());									 												
                                                                 
//                                                                  //	system.assertEquals(date.today() + 1,mtgSummaryToAssert[0].CreateDate__c ,'Create Date was not correctly.');
//                                                                  system.assertEquals(mtgSummaryToAssert[0].CreatedDate.dateGMT()/*CreateDate__c,*/ , (accountsToAssert[0].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//                                                                  system.assertEquals(mtgSummaryToAssert[0].CreatedDate.dateGMT()/*CreateDate__c,*/ , (accountsToAssert[1].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
                                                                 
//                                                                  // CREATE ANOTHER MEETING SUMMARY
//                                                                  Meeting_Summary__c meetingSummaryObject = new Meeting_Summary__c (
//                                                                      Name = 'Test Meeting',
//                                                                      Advertiser__c = accountsList[0].Id,
//                                                                      Agency__c = accountsList[1].id,
//                                                                      Notes_Next_Steps__c = 'TestNotes',
//                                                                      Primary_Advertiser_Contact__c = contactsList[1].id,
//                                                                      Primary_Agency_Contact__c = contactsList[0].id
//                                                                      //CreatedDate/*CreateDate__c,*/  = date.today() + 150
//                                                                  );
//                                                                  meetingSummariesList.add(meetingSummaryObject);
                                                                 
//                                                                  // 2. INSERT ANOTHER MEETING SUMMARY
//                                                                  V2SA_Util_Variables.resetAllVariables();
//                                                                  insert meetingSummaryObject;
                                                                 
//                                                                  //ASSERTS
//                                                                  mtgSummaryToAssert = [SELECT CreatedDate/*CreateDate__c,*/ , Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                                                        FROM Meeting_Summary__c
//                                                                                        WHERE Id IN: meetingSummariesList order by ID];
//                                                                  system.assertEquals(2,mtgSummaryToAssert.size());
                                                                 
//                                                                  accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                                                                                      FROM Account 
//                                                                                      WHERE Id IN: accountsList order by ID];	
//                                                                  system.assertEquals(2,accountsToAssert.size());									 												
                                                                 
//                                                                  //	system.assertEquals(date.today() + 1, mtgSummaryToAssert[0].CreatedDate/*CreateDate__c,*/ ,'Create Date was not correctly.');
//                                                                  //	system.assertEquals(date.today() + 150, mtgSummaryToAssert[1].CreatedDate/*CreateDate__c,*/ ,'Create Date was not correctly.');
//                                                                  system.assertEquals(mtgSummaryToAssert[1].CreatedDate.dateGMT()/*CreateDate__c,*/ , (accountsToAssert[0].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//                                                                  system.assertEquals(mtgSummaryToAssert[1].CreatedDate.dateGMT()/*CreateDate__c,*/ , (accountsToAssert[1].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
                                                                 
//                                                                  //RUN TEST
//                                                                  //system.debug(GOVERNOR_LIMITS);
//                                                                  system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//                                                                  system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
//                                                                  system.Test.startTest();
                                                                 
//                                                                  /*	// 3. UPDATE MEETING SUMMARY 
// meetingSummariesList[1].CreateDate__c  = date.today() - 2;
// V2SA_Util_Variables.resetAllVariables();
// update meetingSummariesList; 
// */	
//                                                                  system.Test.stopTest();	
//                                                                  //system.debug(GOVERNOR_LIMITS);
//                                                                  system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//                                                                  system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
                                                                 
//                                                                  //ASSERTS
//                                                                  mtgSummaryToAssert = [SELECT CreatedDate/*CreateDate__c,*/, Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                                                        FROM Meeting_Summary__c
//                                                                                        WHERE Id IN: meetingSummariesList order by ID];
//                                                                  system.assertEquals(2,mtgSummaryToAssert.size());
                                                                 
//                                                                  accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                                                                                      FROM Account 
//                                                                                      WHERE Id IN: accountsList order by ID];	
//                                                                  system.assertEquals(2,accountsToAssert.size());									 												
                                                                 
//                                                                  //	system.assertEquals(date.today() + 1, mtgSummaryToAssert[0].CreatedDate/*CreateDate__c,*/ ,'Create Date was not correctly.');
//                                                                  //	system.assertEquals(date.today() - 2, mtgSummaryToAssert[1].CreatedDate/*CreateDate__c,*/ ,'Create Date was not correctly.');
//                                                                  system.assertEquals(mtgSummaryToAssert[0].CreatedDate.dateGMT()/*CreateDate__c,*/ , (accountsToAssert[0].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//                                                                  system.assertEquals(mtgSummaryToAssert[0].CreatedDate.dateGMT()/*CreateDate__c,*/ , (accountsToAssert[1].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
                                                                 
//                                                                  // 4. UPDATE MEETING SUMMARY 
//                                                                  //	meetingSummariesList[1].CreateDate__c  = date.today() + 356;
//                                                                  V2SA_Util_Variables.resetAllVariables();
//                                                                  update meetingSummariesList; 
                                                                 
//                                                                  //ASSERTS
//                                                                  mtgSummaryToAssert = [SELECT CreatedDate/*CreateDate__c,*/ , Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                                                        FROM Meeting_Summary__c
//                                                                                        WHERE Id IN: meetingSummariesList order by ID];
//                                                                  system.assertEquals(2,mtgSummaryToAssert.size());
                                                                 
//                                                                  accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                                                                                      FROM Account 
//                                                                                      WHERE Id IN: accountsList order by ID];	
//                                                                  system.assertEquals(2,accountsToAssert.size());									 												
                                                                 
//                                                                  //	system.assertEquals(date.today() + 1, mtgSummaryToAssert[0].CreatedDate/*CreateDate__c,*/ ,'Create Date was not correctly.');
//                                                                  //	system.assertEquals(date.today() + 356, mtgSummaryToAssert[1].CreatedDate/*CreateDate__c,*/ ,'Create Date was not correctly.');
//                                                                  system.assertEquals(mtgSummaryToAssert[1].CreatedDate.dateGMT()/*CreateDate__c,*/ , (accountsToAssert[0].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//                                                                  system.assertEquals(mtgSummaryToAssert[1].CreatedDate.dateGMT()/*CreateDate__c,*/ , (accountsToAssert[1].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
                                                                 
//                                                                  //system.debug(GOVERNOR_LIMITS);
//                                                                  system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//                                                                  system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
                                                                 
//                                                                 }// testPositiveInsertUpdateMtgSummary() 
//     /**
// * The purpose of this unit test is to test the bulk behavior,
// * and verify that bulk records produce the correct, expected result.
// * Scenario: Business Story + Configuration + invoke/call to run test: Insert.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 1. Insert 201 Meeting Summary: 
// * 		Expectations: 	a) On related Account/s will be populate field Last_Meeting_Summary_Date__c with Date when was Meeting Summary create.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// */
//     static testMethod void testPositiveInserBulkOfMtgSummary() {
//         String testingMethodName = 'testPositiveInserBulkOfMtgSummary';
        
//         numOfAgencyAccts = 1;
//         numOfAdertiserAccts = 1;
//         numOfAdertiserConts = 1;
//         numOfAgencyConts = 1;
//         numOfMtg = 201;
        
//         // CREATE TEST DATA
//         createTestData();
        
//         //RUN TEST
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
//         system.Test.startTest();
        
//         // INSERT 201 MEETING SUMMARIES
//         V2SA_Util_Variables.resetAllVariables();
//         insert meetingSummariesList;
        
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
//         system.Test.stopTest();
        
//         //ASSERTS
//         list<Meeting_Summary__c> mtgSummaryToAssert = [SELECT CreatedDate/*CreateDate__c,*/ , Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                        FROM Meeting_Summary__c
//                                                        WHERE Id IN: meetingSummariesList order by ID];
//         system.assertEquals(numOfMtg,mtgSummaryToAssert.size());
        
//         list<Account> accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                                           FROM Account 
//                                           WHERE Id IN: accountsList order by ID];	
//         system.assertEquals(2,accountsToAssert.size());									 												
        
//         if(isMeetingSummaryTriggerActive){
//             for(Meeting_Summary__c mtgSummObject : mtgSummaryToAssert){
//                 system.assertEquals(mtgSummObject.CreatedDate.dateGMT()/*CreateDate__c,*/ , (accountsToAssert[0].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//                 system.assertEquals(mtgSummObject.CreatedDate.dateGMT()/*CreateDate__c,*/ , (accountsToAssert[1].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//             } 		
//         }											
        
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        
//     }  // testPositiveInserBulkOfMtgSummary 
//     /**
// * The purpose of this unit test is to test the bulk behavior,
// * and verify that bulk records produce the correct, expected result.
// * Scenario: Business Story + Configuration + invoke/call to run test: Insert/Delete
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 1. Insert 201 Meeting Summaries:
// * 		Expectations: 	1) On related Account/s will be updated field Last_Meeting_Summary_Date__c with Date which is older in CreateDate on Meeting Summary.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 2. Delete 201 Meeting Summaries:
// * 		Expectations: 	3) On related Account/s will be updated field Last_Meeting_Summary_Date__c with Date equals NULL.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// */
//     static testMethod void testPositiveDeleteBulkOfMtgSummary() {
//         String testingMethodName = 'testPositiveDeleteBulkOfMtgSummary';
        
//         numOfAgencyAccts = 1;
//         numOfAdertiserAccts = 1;
//         numOfAdertiserConts = 1;
//         numOfAgencyConts = 1;
//         numOfMtg = 201;
        
//         // CREATE TEST DATA
//         createTestData();
        
//         // 1. INSERT MEETING SUMMARY			
//         V2SA_Util_Variables.resetAllVariables();
//         insert meetingSummariesList;
        
//         //ASSERTS
//         list<Meeting_Summary__c> mtgSummaryToAssert = [SELECT CreatedDate/*CreateDate__c,*/ , Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                        FROM Meeting_Summary__c
//                                                        WHERE Id IN: meetingSummariesList order by ID];
//         system.assertEquals(numOfMtg,mtgSummaryToAssert.size());
        
//         list<Account> accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                                           FROM Account 
//                                           WHERE Id IN: accountsList order by ID];	
//         system.assertEquals(2,accountsToAssert.size());									 												
        
//         if(isMeetingSummaryTriggerActive){
//             for (Meeting_Summary__c meetSummObjet : mtgSummaryToAssert){
//                 system.assertEquals(meetSummObjet.CreatedDate.dateGMT()/*CreateDate__c,*/ , (accountsToAssert[0].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//                 system.assertEquals(meetSummObjet.CreatedDate.dateGMT()/*CreateDate__c,*/ , (accountsToAssert[1].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//             }
//         }
//         //RUN TEST
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
//         system.Test.startTest();
        
//         // 2. DELETE MEETING SUMMARIES
//         V2SA_Util_Variables.resetAllVariables();
//         delete meetingSummariesList;
        
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
//         system.Test.stopTest();
        
//         //ASSERTS
//         mtgSummaryToAssert = [SELECT CreatedDate/*CreateDate__c,*/ , Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                               FROM Meeting_Summary__c
//                               WHERE Id IN: meetingSummariesList order by ID];
//         system.assertEquals(0,mtgSummaryToAssert.size());
        
//         accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                             FROM Account 
//                             WHERE Id IN: accountsList order by ID];	
//         system.assertEquals(2,accountsToAssert.size());									 												
//         if(isMeetingSummaryTriggerActive){
//             system.assertEquals(null, accountsToAssert[0].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
//             system.assertEquals(null, accountsToAssert[1].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
//         }
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
//     }  // testPositiveDeleteBulkOfMtgSummary 
    
//     /**
// * The purpose of this unit test is to test the bulk behavior,
// * and verify that bulk records produce the correct, expected result.
// * Scenario: Business Story + Configuration + invoke/call to run test: Insert/Delete
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 1. Insert 201 Meeting Summaries.
// * 		Expectations: 	1) On related Account/s will be updated field Last_Meeting_Summary_Date__c with Date which is older in CreateDate on Meeting Summary.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 2. Delete 50 Meeting Summaries: Where CreateDate__c = date.today() + 3
// * 		Expectations: 	2) On related Account/s will be updated field Last_Meeting_Summary_Date__c with Date which is older in CreateDate on Meeting Summary.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 3. Delete 50 Meeting Summaries: Where CreateDate__c = date.today() + 2
// * 		Expectations: 	3) On related Account/s will be updated field Last_Meeting_Summary_Date__c with Date which is older in CreateDate on Meeting Summary.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 4. Update Meeting Summaries: Where CreateDate__c = date.today() + 1 change to CreateDate__c = null
// * 		Expectations: 	4) On related Account/s will be updated field Last_Meeting_Summary_Date__c with NULL.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// */
//     static testMethod void testPositiveMix() { return;
//                                               String testingMethodName = 'testPositiveMix';
                                              
//                                               numOfAgencyAccts = 1;
//                                               numOfAdertiserAccts = 1;
//                                               numOfAdertiserConts = 1;
//                                               numOfAgencyConts = 1;
//                                               numOfMtg = 201;
                                              
//                                               createTestData();
                                              
//                                               // Set Meeting Summary
//                                               for(Integer i = 0; i < 50; i++){
//                                                   //	meetingSummariesList[i].CreatedDate/*CreateDate__c,*/  = date.today() + 1;
//                                               }
//                                               for(Integer i = 100; i < 150; i++){
//                                                   //	meetingSummariesList[i].CreatedDate/*CreateDate__c,*/  =	date.today() + 2;
//                                               }
//                                               for(Integer i = 150; i < 200; i++){
//                                                   //	meetingSummariesList[i].CreateDate__cCreatedDate/*CreateDate__c,*/  =  date.today() + 3;
//                                               }
//                                               //	meetingSummariesList[200].CreatedDate/*CreateDate__c,*/  =  date.today();
                                              
//                                               // 1. INSERT MEETING SUMMARY	
//                                               V2SA_Util_Variables.resetAllVariables();
//                                               insert meetingSummariesList;
                                              
//                                               //ASSERTS
//                                               list<Meeting_Summary__c> mtgSummaryToAssert = [SELECT CreatedDate/*CreateDate__c,*/ , Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                                                              FROM Meeting_Summary__c
//                                                                                              WHERE Id IN: meetingSummariesList order by ID];
//                                               system.assertEquals(numOfMtg,mtgSummaryToAssert.size());
                                              
//                                               list<Account> accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                                                                                 FROM Account 
//                                                                                 WHERE Id IN: accountsList order by ID];	
//                                               system.assertEquals(2,accountsToAssert.size());									 												
                                              
                                              
//                                               system.assertEquals(date.today() + 3, accountsToAssert[0].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
//                                               system.assertEquals(date.today() + 3, accountsToAssert[1].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
                                              
//                                               //RUN TEST
//                                               //system.debug(GOVERNOR_LIMITS);
//                                               system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//                                               system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
//                                               system.Test.startTest();
                                              
//                                               // 2. DELETE MEETING SUMMARY
//                                               V2SA_Util_Variables.resetAllVariables();
//                                               set<Id> meetingSummariesToDelete = new set<Id>();
//                                               for(integer i=150;i< 200 ;i++){
//                                                   meetingSummariesToDelete.add(meetingSummariesList[i].Id);
//                                               }
//                                               delete [SELECT Id FROM Meeting_Summary__c WHERE Id = :meetingSummariesToDelete];
                                              
//                                               //system.debug(GOVERNOR_LIMITS);
//                                               system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//                                               system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
//                                               system.Test.stopTest();
                                              
//                                               //ASSERTS
//                                               mtgSummaryToAssert = [SELECT CreatedDate/*CreateDate__c,*/ , Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                                     FROM Meeting_Summary__c
//                                                                     WHERE Id IN: meetingSummariesList order by ID];
//                                               system.assertEquals(numOfMtg - 50, mtgSummaryToAssert.size());
                                              
//                                               accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                                                                   FROM Account 
//                                                                   WHERE Id IN: accountsList order by ID];	
//                                               system.assertEquals(2,accountsToAssert.size());									 												
                                              
//                                               system.assertEquals(date.today() + 2, accountsToAssert[0].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
//                                               system.assertEquals(date.today() + 2, accountsToAssert[1].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
                                              
//                                               // 3. DELETE MEETING SUMMARY
//                                               V2SA_Util_Variables.resetAllVariables();
//                                               meetingSummariesToDelete = new set<Id>();
//                                               for(integer i=100;i< 150 ;i++){
//                                                   meetingSummariesToDelete.add(meetingSummariesList[i].Id);
//                                               }
//                                               delete [SELECT Id FROM Meeting_Summary__c WHERE Id = :meetingSummariesToDelete];
                                              
//                                               //ASSERTS
//                                               mtgSummaryToAssert = [SELECT CreatedDate/*CreateDate__c,*/ , Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                                     FROM Meeting_Summary__c
//                                                                     WHERE Id IN: meetingSummariesList order by ID];
//                                               system.assertEquals(numOfMtg - 100, mtgSummaryToAssert.size());
                                              
//                                               accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                                                                   FROM Account 
//                                                                   WHERE Id IN: accountsList order by ID];	
//                                               system.assertEquals(2,accountsToAssert.size());									 												
                                              
//                                               system.assertEquals(date.today() + 1, accountsToAssert[0].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
//                                               system.assertEquals(date.today() + 1, accountsToAssert[1].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
                                              
//                                               // 4. UPDATE MEETING SUMMARIES
//                                               V2SA_Util_Variables.resetAllVariables();
//                                               for(Integer i = 0; i < mtgSummaryToAssert.size()-1; i++){
//                                                   //	mtgSummaryToAssert[i].CreateDate__c  =	null;
//                                               }
//                                               update mtgSummaryToAssert;
                                              
//                                               //ASSERTS
//                                               mtgSummaryToAssert = [SELECT CreatedDate/*CreateDate__c,*/ , Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                                     FROM Meeting_Summary__c
//                                                                     WHERE Id IN: mtgSummaryToAssert order by ID];
//                                               system.assertEquals(numOfMtg - 100, mtgSummaryToAssert.size());
                                              
//                                               accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                                                                   FROM Account 
//                                                                   WHERE Id IN: accountsList order by ID];	
//                                               system.assertEquals(2,accountsToAssert.size());									 												
                                              
//                                               system.assertEquals(date.today(), accountsToAssert[0].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
//                                               system.assertEquals(date.today(), accountsToAssert[1].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
                                              
//                                               //system.debug(GOVERNOR_LIMITS);
//                                               system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//                                               system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
//                                              }  //testPositiveMix 
    
//     /**
// * The purpose of this unit test is to test the bulk behavior,
// * and verify that bulk records produce the correct, expected result.
// * Scenario: Business Story + Configuration + invoke/call to run test: Insert/Delete
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 1. Insert 201 Meeting Summaries:
// * 		Expectations: 	1) On related Account/s will be updated field Last_Meeting_Summary_Date__c with Date which is older in CreateDate on Meeting Summary.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// */
//     static testMethod void testPositiveInserMtgSummaryOnUltimateAccount() {return;
//                                                                            String testingMethodName = 'testPositiveInserMtgSummaryOnUltimateAccount';
//                                                                            list <Account> listOfAccount = new list <Account>();
//                                                                            // Create Advertiser Account 0
//                                                                            Account acc = new Account (
//                                                                                Name = 'TestAdvertiserAccount',
//                                                                                RecordTypeId = advertiserAcctRecordTypeId,
//                                                                                BillingStreet = 'Test Street',
//                                                                                BillingCountry = 'Slovakia',
//                                                                                Type = 'Advertiser');
                                                                           
//                                                                            // Create Ultimate - Advertisert Parent Account 1
//                                                                            Account acc1 =  new Account (
//                                                                                Name = 'TestUltimateAdvertisertAccount',
//                                                                                RecordTypeId = ultimateParentAcctRecordTypeId,
//                                                                                BillingStreet = 'Test Street',
//                                                                                BillingCountry = 'Slovakia',
//                                                                                Type = 'Advertiser Ultimate Parent');
                                                                           
//                                                                            V2SA_Util_Variables.resetAllVariables();
//                                                                            listOfAccount.add(acc);
//                                                                            listOfAccount.add(acc1);
//                                                                            insert listOfAccount;
                                                                           
//                                                                            // Create Ultimate - Agency Account 2
//                                                                            Account ultimateAccount = new Account (
//                                                                                Name = 'TestUltimateAgencyAccount',
//                                                                                RecordTypeId = ultimateParentAcctRecordTypeId,
//                                                                                BillingStreet = 'Test Street',
//                                                                                BillingCountry = 'Slovakia',
//                                                                                Type = 'Agency Holding Company',
//                                                                                ParentId = listOfAccount[1].id ); 
//                                                                            listOfAccount.add(ultimateAccount);
//                                                                            V2SA_Util_Variables.resetAllVariables();
//                                                                            insert ultimateAccount;
                                                                           
//                                                                            /*    // Create Agency Account 3
// Account agencyAccount = new Account (
// Name = 'TestUltimateAgencyAccount',
// RecordTypeId = agencyAcctRecordTypeId,
// BillingStreet = 'Test Street',
// BillingCountry = 'Slovakia',
// Type = 'Agency',
// ParentId = listOfAccount[1].id ); 
// listOfAccount.add(agencyAccount);
// V2SA_Util_Variables.resetAllVariables();
// insert agencyAccount;
// */	
//                                                                            system.debug(logginglevel.error, 'listOfAccount' + listOfAccount);
//                                                                            system.debug(logginglevel.error, 'listOfAccount' + listOfAccount.size());
                                                                           
//                                                                            list<Contact> listOfContacts = new list<Contact>();
//                                                                            listOfContacts.add( new Contact (
//                                                                                FirstName = 'Test',
//                                                                                LastName = 'Contact',
//                                                                                RecordTypeId = advertiserContRecordTypeId,
//                                                                                AccountId = listOfAccount[0].id,
//                                                                                Role__c = 'Owner')
//                                                                                              );
//                                                                            V2SA_Util_Variables.resetAllVariables();
//                                                                            insert listOfContacts;
                                                                           
//                                                                            // Create Meeting Summary
//                                                                            list<Meeting_Summary__c> ultimateMtgSummList = new list<Meeting_Summary__c>();
//                                                                            for (Integer i = 0; i < numOfMtg; i++) {
//                                                                                ultimateMtgSummList.add(new Meeting_Summary__c (
//                                                                                    Name = 'Test Meeting' + i,
//                                                                                    Advertiser__c = listOfAccount[2].Id,
//                                                                                    Agency__c = listOfAccount[3].Id,
//                                                                                    Notes_Next_Steps__c = 'TestNotes',
//                                                                                    Primary_Advertiser_Contact__c = listOfContacts[0].Id
//                                                                                )
//                                                                                                       );
                                                                               
//                                                                            }   
                                                                           
//                                                                            // INSERT MEETING SUMMARY	
//                                                                            V2SA_Util_Variables.resetAllVariables();
//                                                                            insert ultimateMtgSummList;
//                                                                            system.debug(logginglevel.error, 'ultimateMtgSummList' + ultimateMtgSummList.size());
                                                                           
//                                                                            //ASSERTS
//                                                                            list<Meeting_Summary__c> meetingSummToAssert = [SELECT CreatedDate/*CreateDate__c,*/ , Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                                                                                            FROM Meeting_Summary__c
//                                                                                                                            WHERE Id IN: ultimateMtgSummList order by ID];
//                                                                            system.assertEquals(1,meetingSummToAssert.size());															
                                                                           
//                                                                            list<Account> accountToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                                                                                                             FROM Account 
//                                                                                                             WHERE Id IN: listOfAccount order by ID];	
                                                                           
//                                                                            system.assertEquals(date.today(), meetingSummToAssert[0].CreatedDate.dateGMT()/*CreateDate__c,*/ ,'Last Meeting Summary Date was not populated correctly.');
//                                                                            system.assertEquals(null, accountToAssert[0].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
//                                                                            system.assertEquals(null, accountToAssert[1].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
//                                                                            system.assertEquals(meetingSummToAssert[0].CreatedDate.dateGMT()/*CreateDate__c,*/ , accountToAssert[2].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
                                                                           
//                                                                            // Set Accounts
//                                                                            V2SA_Util_Variables.resetAllVariables();
//                                                                            listOfAccount[2].Type = 'Advertiser Ultimate Parent';
//                                                                            update listOfAccount;
                                                                           
//                                                                            // Create Meeting Summary
//                                                                            Meeting_Summary__c newMeetingSummary = new Meeting_Summary__c (
//                                                                                Name = 'Test Meeting',
//                                                                                Advertiser__c = listOfAccount[2].Id,
//                                                                                Agency__c = listOfAccount[3].Id,
//                                                                                Notes_Next_Steps__c = 'TestNotes',
//                                                                                Primary_Advertiser_Contact__c = listOfContacts[0].Id);
//                                                                            ///						CreatedDate/*CreateDate__c,*/  = date.today() + 120);
//                                                                            ultimateMtgSummList.add(newMeetingSummary);
                                                                           
//                                                                            //RUN TEST
//                                                                            //system.debug(GOVERNOR_LIMITS);
//                                                                            system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//                                                                            system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
//                                                                            system.Test.startTest();
                                                                           
//                                                                            // Insert Meeting Summary	
//                                                                            V2SA_Util_Variables.resetAllVariables();
//                                                                            insert newMeetingSummary;
                                                                           
//                                                                            //system.debug(GOVERNOR_LIMITS);
//                                                                            system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//                                                                            system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
//                                                                            system.Test.stopTest();	
                                                                           
//                                                                            //ASSERTS
//                                                                            meetingSummToAssert = [SELECT CreatedDate/*CreateDate__c,*/ , Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                                                                   FROM Meeting_Summary__c
//                                                                                                   WHERE Id IN: ultimateMtgSummList order by ID];
                                                                           
//                                                                            accountToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                                                                                               FROM Account 
//                                                                                               WHERE Id IN: listOfAccount order by ID];	
                                                                           
//                                                                            system.assertEquals(null, accountToAssert[0].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
//                                                                            system.assertEquals(null, accountToAssert[1].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
//                                                                            system.assertEquals(meetingSummToAssert[1].CreatedDate.dateGMT()/*CreateDate__c,*/ , accountToAssert[2].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
                                                                           
//                                                                            // UPDATE MEETING SUMMARY
//                                                                            /*	ultimateMtgSummList[1].CreateDate__c  = date.today() - 200;
// V2SA_Util_Variables.resetAllVariables();
// update ultimateMtgSummList;   

// //ASSERTS
// meetingSummToAssert = [SELECT CreateDate__c, Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
// FROM Meeting_Summary__c
// WHERE Id IN: ultimateMtgSummList order by ID];

// accountToAssert = [SELECT id, Last_Meeting_Summary_Date__c
// FROM Account 
// WHERE Id IN: listOfAccount order by ID];	

// system.assertEquals(date.today(), meetingSummToAssert[0].CreateDate__c );
// system.assertEquals(date.today() - 200, meetingSummToAssert[1].CreateDate__c );
// system.assertEquals(null, accountToAssert[0].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
// system.assertEquals(null, accountToAssert[1].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
// system.assertEquals(meetingSummToAssert[0].CreateDate__c , accountToAssert[2].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
// */	
//                                                                            // DELETE MEETING SUMMARY
//                                                                            V2SA_Util_Variables.resetAllVariables();
//                                                                            delete ultimateMtgSummList;
                                                                           
//                                                                            //ASSERTS
//                                                                            meetingSummToAssert = [SELECT CreatedDate/*CreateDate__c,*/, Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                                                                   FROM Meeting_Summary__c
//                                                                                                   WHERE Id IN: ultimateMtgSummList order by ID];
//                                                                            system.assertEquals(0, meetingSummToAssert.size());
                                                                           
//                                                                            accountToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                                                                                               FROM Account 
//                                                                                               WHERE Id IN: listOfAccount order by ID];	
                                                                           
//                                                                            system.assertEquals(null, accountToAssert[0].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
//                                                                            system.assertEquals(null, accountToAssert[1].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
//                                                                            system.assertEquals(null, accountToAssert[2].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly.');
                                                                           
//                                                                            //system.debug(GOVERNOR_LIMITS);
//                                                                            system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//                                                                            system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
//                                                                           }  // testPositiveInserMtgSummaryOnUltimateAccount 
    
//     /**
// * The purpose of this unit test is to test the 1 RECORD behavior,
// * and verify that a single record produces the correct, expected result.
// * Scenario: Business Story + Configuration + invoke/call to run test: Insert.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 1. Insert one Lead with related Advertiser and Agency Account: 
// * 2. On Lead Insert one Meeting Summary and than convert Lead with create Opportunity: 
// * 		Expectations: 	a) On related Account/s will be populate field Last_Meeting_Summary_Date__c with Date when was Meeting Summary create.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// */
//     static testMethod void testPositiveConvertWithOpportunity() {
//         String testingMethodName = 'testPositiveConvertWithOpportunity';
//         numOfLeads = 1;
//         numOfAgencyAccts = 1;
//         numOfAdertiserAccts = 1;
//         numOfAdertiserConts = 1;
//         numOfAgencyConts = 1;
//         numOfMtg = 1;
        
//         // CREATE TEST DATA
//         createTestData();
        
//         meetingSummariesList[0].Lead__c = listLeads[0].id;
//         // INSERT MEETING SUMMARY
//         V2SA_Util_Variables.resetAllVariables();
//         insert meetingSummariesList;
        
        
        
//         //ASSERTS
//         list<Meeting_Summary__c> mtgSummaryToAssert = [SELECT Lead__c, CreatedDate,/*CreateDate__c,*/ Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                        FROM Meeting_Summary__c
//                                                        WHERE Lead__c =:listLeads[0].id];
//         system.assertEquals(1,mtgSummaryToAssert.size());
        
//         list <Account>accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c, recordtype.name, recordtypeid FROM Account WHERE createdDate = TODAY order by ID];	
//         system.assertEquals(2,accountsToAssert.size());	
        
//         if(isMeetingSummaryTriggerActive){
//             system.assertEquals((mtgSummaryToAssert[0].CreatedDate).dateGMT(),(accountsToAssert[0].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//             system.assertEquals((mtgSummaryToAssert[0].CreatedDate).dateGMT(),(accountsToAssert[1].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//         }
//         //RUN TEST
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
//         system.Test.startTest();
        
//         V2SA_Util_Variables.resetAllVariables();
//         Database.LeadConvert leadConvert = new Database.LeadConvert();
//         leadConvert.setLeadId(listLeads[0].id);
//         leadConvert.setOpportunityName('(Auto-filled)');
//         leadConvert.setConvertedStatus(convertStatus);
//         Database.LeadConvertResult objConvertResult = Database.convertLead(leadConvert);
        
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
//         system.Test.stopTest();
        
//         //ASSERTS
//         accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c, recordtype.name, recordtypeid 
//                             FROM Account WHERE createdDate = TODAY ];	
//         system.assertEquals(3,accountsToAssert.size());	
        
//         mtgSummaryToAssert = [SELECT Lead__c, CreatedDate,/*CreateDate__c,*/ Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                               FROM Meeting_Summary__c
//                               WHERE createdDate = TODAY order by ID];
        
//         if(isMeetingSummaryTriggerActive){
//             system.assertEquals(1,mtgSummaryToAssert.size());		
//             system.assertEquals(null,/*CreateDate__c,*/ accountsToAssert[0].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly because it not related to any meeting summary.');
//             system.assertEquals((mtgSummaryToAssert[0].CreatedDate).dateGMT(),/*CreateDate__c,*/ (accountsToAssert[1].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//             system.assertEquals((mtgSummaryToAssert[0].CreatedDate).dateGMT(),/*CreateDate__c,*/ (accountsToAssert[2].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//         }
//         list<Opportunity> opportunityToAssert = [SELECT id FROM Opportunity ];	
//         system.assertEquals(1,opportunityToAssert.size(),'Opportunity was not created correctly.');	
        
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
//     }  // testPositiveConvertWithOpportunity() 
//     /**
// * The purpose of this unit test is to test the 1 RECORD behavior,
// * and verify that a single record produces the correct, expected result.
// * Scenario: Business Story + Configuration + invoke/call to run test: Insert.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// * 1. Insert one Lead with related Advertiser and Agency Account: 
// * 2. On Lead Insert one Meeting Summary and than convert Lead without create Opportunity: 
// * 		Expectations: 	a) On related Account/s will be populate field Last_Meeting_Summary_Date__c with Date when was Meeting Summary create.
// * --------------------------------------------------------------------------------------------------------------------------------------------------------------
// */
//     static testMethod void testPositiveConvertWithoutOpportunity() {
//         String testingMethodName = 'testPositiveConvertWithoutOpportunity';
//         numOfLeads = 1;
//         numOfAgencyAccts = 1;
//         numOfAdertiserAccts = 1;
//         numOfAdertiserConts = 1;
//         numOfAgencyConts = 1;
//         numOfMtg = 1;
        
//         // CREATE TEST DATA
//         createTestData();
        
//         meetingSummariesList[0].Lead__c = listLeads[0].id;
//         // INSERT MEETING SUMMARY
//         V2SA_Util_Variables.resetAllVariables();
//         insert meetingSummariesList;
        
//         //ASSERTS
//         list<Meeting_Summary__c> mtgSummaryToAssert = [SELECT Lead__c, CreatedDate,/*CreateDate__c,*/ Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                        FROM Meeting_Summary__c
//                                                        WHERE Lead__c =:listLeads[0].id];
//         system.assertEquals(1,mtgSummaryToAssert.size());
        
//         list <Account>accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c FROM Account order by ID];	
//         if(isMeetingSummaryTriggerActive){
//             system.assertEquals(2,accountsToAssert.size());	
//             system.assertNotEquals(null,accountsToAssert[0].Last_Meeting_Summary_Date__c);	
//             system.assertNotEquals(null,accountsToAssert[1].Last_Meeting_Summary_Date__c);	
//         }
        
//         //RUN TEST
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
//         system.Test.startTest();
        
//         V2SA_Util_Variables.resetAllVariables();
//         Database.LeadConvert leadConvert = new Database.LeadConvert();
//         leadConvert.setLeadId(listLeads[0].id);
//         leadConvert.setDoNotCreateOpportunity(true);
//         leadConvert.setConvertedStatus(convertStatus);
//         Database.LeadConvertResult objConvertResult = Database.convertLead(leadConvert);
        
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
//         system.Test.stopTest();
        
//         //ASSERTS
//         mtgSummaryToAssert = [SELECT CreatedDate,/*CreateDate__c,*/ Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                               FROM Meeting_Summary__c
//                               WHERE Id IN: meetingSummariesList order by ID];
//         system.assertEquals(1,mtgSummaryToAssert.size());
        
//         accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                             FROM Account order by Id];	
//         if(isMeetingSummaryTriggerActive){
//             system.assertEquals(3,accountsToAssert.size());	
            
//             system.assertEquals(null,/*CreateDate__c,*/ accountsToAssert[0].Last_Meeting_Summary_Date__c,'Last Meeting Summary Date was not populated correctly because it not related to any meeting summary.');		
            
//             system.assertEquals((mtgSummaryToAssert[0].CreatedDate).dateGMT(),/*CreateDate__c,*/ (accountsToAssert[1].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//             system.assertEquals((mtgSummaryToAssert[0].CreatedDate).dateGMT(),/*CreateDate__c,*/ (accountsToAssert[2].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//         }
//         list<Opportunity> opportunityToAssert = [SELECT id FROM Opportunity ];		
//         system.assertEquals(0,opportunityToAssert.size(),'Opportunity was created uncorrectly.');	
        
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
//     }  // testPositiveConvertWithoutOpportunity() 
//     /**
// * 	@Description The purpose of this test method is to cover specific piece of code and assert some nuances in functionality.
// */
//     static testMethod void testPositiveCodeCoverage() {
//         String testingMethodName = 'testPositiveCodeCoverage';
        
//         numOfAgencyAccts = 1;
//         numOfAdertiserAccts = 1;
//         numOfAdertiserConts = 1;
//         numOfAgencyConts = 1;
//         numOfMtg = 1;
        
//         // CREATE TEST DATA
//         createTestData();
        
//         // INSERT MEETING SUMMARY
//         V2SA_Util_Variables.resetAllVariables();
//         insert meetingSummariesList;
        
//         //ASSERTS
//         list<Meeting_Summary__c> mtgSummaryToAssert = [SELECT CreatedDate,/*CreateDate__c,*/ Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                                                        FROM Meeting_Summary__c
//                                                        WHERE Id IN: meetingSummariesList order by ID];
//         system.assertEquals(1,mtgSummaryToAssert.size());
        
//         list<Account> accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                                           FROM Account 
//                                           WHERE Id IN: accountsList order by ID];	
//         system.assertEquals(2,accountsToAssert.size());									 												
        
//         if(isMeetingSummaryTriggerActive){
//             system.assertEquals((mtgSummaryToAssert[0].CreatedDate).dateGMT(),/*CreateDate__c,*/ (accountsToAssert[0].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//             system.assertEquals((mtgSummaryToAssert[0].CreatedDate).dateGMT(),/*CreateDate__c,*/ (accountsToAssert[1].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//         }
//         //RUN TEST
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
//         system.Test.startTest();
        
//         // UPDATE MEETING SUMMARY
//         V2SA_Util_Variables.resetAllVariables();
//         meetingSummariesList[0].Status__c = 'Planned';
//         update meetingSummariesList;
        
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
//         system.Test.stopTest();
        
//         //ASSERTS
//         mtgSummaryToAssert = [SELECT CreatedDate,/*CreateDate__c,*/ Advertiser__c, Primary_Advertiser_Contact__c, Agency__c, Primary_Agency_Contact__c
//                               FROM Meeting_Summary__c
//                               WHERE Id IN: meetingSummariesList order by ID];
//         system.assertEquals(1,mtgSummaryToAssert.size());
        
//         accountsToAssert = [SELECT id, Last_Meeting_Summary_Date__c
//                             FROM Account 
//                             WHERE Id IN: accountsList order by ID];	
//         system.assertEquals(2,accountsToAssert.size());									 												
        
//         if(isMeetingSummaryTriggerActive){
//             system.assertEquals((mtgSummaryToAssert[0].CreatedDate).dateGMT(),/*CreateDate__c,*/ (accountsToAssert[0].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//             system.assertEquals((mtgSummaryToAssert[0].CreatedDate).dateGMT(),/*CreateDate__c,*/ (accountsToAssert[1].Last_Meeting_Summary_Date__c).dateGMT(),'Last Meeting Summary Date was not populated correctly.');
//         }
//         //system.debug(GOVERNOR_LIMITS);
//         system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
//         system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
//     }  // testPositiveCodeCoverage() 
}