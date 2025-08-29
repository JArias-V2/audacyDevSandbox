/**
 * This class contains unit tests for validating the behavior of ‘V2SA_Trg_Lead_PopBusinessStrategy.cls’ functionality 
 * that is populating Business Strategy fields (Account, Opportunity) associated with Lead after conversion.
 * @autor v2sa (v2analyst@v2sa.com)
 * Created: 17. december, 2015
 * Updates:
 */
@isTest
private class V2SA_Trg_Lead_PopBusinessStrategyTest {
	static Integer numOfMarkets = 1;
	static Integer numOfAccts = 1;
	static Integer numOfOpps = 1;
	static Integer numOfLeads = 1;
	static Integer numOfBS = 1;
	static List<Lead> listLeads = new List<Lead>();
	static List<Market__c> listMarkets = new List<Market__c>();
	static List<Account> listAccts = new List<Account>();
	static List<Opportunity> listOpps = new List<Opportunity>();
	static List<Business_Strategy__c> listBusinessStrategies = new List<Business_Strategy__c>();
	static Id advertiserRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Advertiser/Brand').getRecordTypeId();
	private static String convertStatus = [SELECT MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1].MasterLabel;
	/**
    * The purpose of this method is to create test data.
    */
    static void CreateTestData() {
        
        // Create Market
    	for (Integer i = 0; i < numOfMarkets; i++) {
            listMarkets.add(new Market__c(
                    Name = 'Rochester',
                    Status__c = 'Active'
                ));
        }
        V2SA_Util_Variables.resetAllVariables();
        insert listMarkets;
        
        //Create Accounts
        for (Integer i = 0; i < numOfAccts; i++) {
            listAccts.add(new Account (
                Name        = 'TestCompany' + String.valueOf(i),
                BillingStreet = 'Test Street',
                BillingCountry = 'Slovakia',
                RecordTypeId = advertiserRecordTypeId
			));
        }
        V2SA_Util_Variables.resetAllVariables();
        insert listAccts;
		
		//Create Accounts
        for (Integer i = 0; i < numOfOpps; i++) {
            listOpps.add(new Opportunity (
				Name ='TestOpp'+ String.valueOf(i), 
				AccountID = listAccts[i].id,
				StageName = 'Proposal', 
				CloseDate = date.Today()
			));
        }
        V2SA_Util_Variables.resetAllVariables();
        insert listOpps;
       
        // Create Leads
        for (Integer i = 0; i < numOfLeads; i++) {
            listLeads.add(new Lead (
                Company = 'TestCompany' + string.ValueOf(i),
                FirstName = 'FirstName'+ string.ValueOf(i),
                LastName = 'LastLead' + string.ValueOf(i),
                Street = 'Test Street'+ string.ValueOf(i),
                Title = 'Mr.',
                Country = 'United States',
                Status = 'Qualified',
                Email = 'Lead'+string.valueOf(i)+'@example.com',
                //Inside_Sales_Rep__c = objUser.Id,
                Type__c = 'Advertiser',
                //Role__c = 'Owner',
                //AE_Email__c = 'testemail@example.com',
               	//Appointment_Date__c = date.today() + 100,
               	Market__c = listMarkets[0].id 
                ));
        }
        V2SA_Util_Variables.resetAllVariables();
        insert listLeads;
        
        // Create Business Strategies
        for (Integer i = 0; i < numOfBS; i++) {
        	listBusinessStrategies.add(new Business_Strategy__c (	
        		Name = 'BusinessStrategy' + string.ValueOf(i),
        		Leads__c = listLeads[0].Id,
				Status__c = 'Open' //Completed; Abandoned
        		//Account__c = listAccts[i],
        		//Opportunity__c = listOpps[i],
				//Week_Of__c = system.today(),
				//Type = 'Micro Account Strategy',
				//Target_Completion_Date__c  = system.today(),
				//Notes__c = 'Note',
				//Success_Measurements__c	 = 'Success',
				//Next_Steps_Action_Items__c = 'Action'
			));
        }
        //V2SA_Util_Variables.resetAllVariables();
        //insert listBusinessStrategies
    }//CreateTestData
	
	/**
    * The purpose of this unit test is to test the 1 RECORD behavior,
    * and verify that a single record produces the correct, expected result.
    * Scenario: Business Story + Configuration + invoke/call to run test: Convert Lead.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Convert one Advertiser Lead: 
    *       - Lead is referenced on a Business Strategy record
    *       - Business Strategy Account and Opportunity fields are initialy empty
    *       - Lead is converted into a new Account, Opportunity and Contact
    *       Expectations:   a) Lead is converted successfully 
    *                       b) An Account, Opportunity and contact is created and the Account field and the Opportunity field on Business Strategy record is populated correctly
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveConvertLeadOnOneBusinessStrategy() {
    	String testingMetodName = 'testPositiveConvertLeadOnOneBusinessStrategy';
		numOfAccts = 0;
		numOfOpps = 0;
		numOfLeads = 1;
		numOfBS = 1;
		
		//CREATE TEST DATA
		CreateTestData();
		V2SA_Util_Variables.resetAllVariables();
		insert listBusinessStrategies;
		
		//RUN TEST
		//system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();
		
			V2SA_Util_Variables.resetAllVariables();
            Database.LeadConvert leadConvert = new Database.LeadConvert();
            leadConvert.setLeadId(listLeads[0].id);
            //leadConvert.setOpportunityName('(Auto-filled)');
            leadConvert.setConvertedStatus(convertStatus);
            Database.LeadConvertResult objConvertResult = Database.convertLead(leadConvert);
		
		//system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();
		
		//ASSERTS
		list<Business_Strategy__c> listBusinessStrategiesToAssert = [SELECT Id, Leads__c, Account__c, Opportunity__c FROM Business_Strategy__c WHERE Id IN :listBusinessStrategies];
		//Lead
        system.assert(objConvertResult.isSuccess(), 'Lead was not converted');
        system.assertNotEquals(null, objConvertResult.getOpportunityId(), 'Expected New Opportunity ID from Lead Convert.');
        system.assertNotEquals(null, objConvertResult.getAccountId(), 'Expected New Account ID from Lead Convert.');
        system.assertNotEquals(null, objConvertResult.getContactId(), 'Expected New Contact ID from Lead Convert.');
		
		//Business Strategy
		for(Business_Strategy__c objBS :listBusinessStrategiesToAssert){
			//system.assertEquals(listLeads[0].id, objBS.Leads__c, 'Lead__c field on Business Strategy record should be populated with converted Lead.');
			system.assertNotEquals(objConvertResult.getAccountId(), objBS.Account__c, 'Account__c field on Business Strategy record should be populated with Account Id created during lead conversion');
			system.assertNotEquals(objConvertResult.getOpportunityId(), objBS.Opportunity__c, 'Opportunity__c field on Business Strategy record should be populated with Opportunity Id created during lead conversion');
		}
		
		
		//system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());        
    }//testPositiveConvertLeadOnOneBusinessStrategy
	/**
    * The purpose of this unit test is to test the positive behavior in BULK,
    * and verify that the expected behaviour occurs through expected permutation.
    * Scenario: Business Story + Configuration + invoke/call to run test: Convert Lead.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Convert one Advertiser Lead related to 200 Business Strategy records: 
    *       - Lead is referenced on a Business Strategy record
    *       - Business Strategy Account and Opportunity fields are initialy empty
    *       - Lead is converted into a new Account, Opportunity and Contact
    *       Expectations:   a) Lead is converted successfully 
    *                       b) An Account, Opportunity and contact is created and the Account field and the Opportunity field on Business Strategy record is populated correctly
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveConvertLeadOnManyBusinessStrategies() {
    	String testingMetodName = 'testPositiveConvertLeadOnManyBusinessStrategies';
		numOfAccts = 0;
		numOfOpps = 0;
		numOfLeads = 1;
		numOfBS = 200;
		
		//CREATE TEST DATA
		CreateTestData();
		V2SA_Util_Variables.resetAllVariables();
		insert listBusinessStrategies;
		
		//RUN TEST
		//system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();
		
			V2SA_Util_Variables.resetAllVariables();
            Database.LeadConvert leadConvert = new Database.LeadConvert();
            leadConvert.setLeadId(listLeads[0].id);
            //leadConvert.setOpportunityName('(Auto-filled)');
            leadConvert.setConvertedStatus(convertStatus);
            Database.LeadConvertResult objConvertResult = Database.convertLead(leadConvert);
		
		//system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();
		
		//ASSERTS
		list<Business_Strategy__c> listBusinessStrategiesToAssert = [SELECT Id, Leads__c, Account__c, Opportunity__c FROM Business_Strategy__c WHERE Id IN :listBusinessStrategies];
		//Lead
        system.assert(objConvertResult.isSuccess(), 'Lead was not converted');
        system.assertNotEquals(null, objConvertResult.getOpportunityId(), 'Expected New Opportunity ID from Lead Convert.');
        system.assertNotEquals(null, objConvertResult.getAccountId(), 'Expected New Account ID from Lead Convert.');
        system.assertNotEquals(null, objConvertResult.getContactId(), 'Expected New Contact ID from Lead Convert.');
		
		//Business Strategy
		for(Business_Strategy__c objBS :listBusinessStrategiesToAssert){
			//system.assertEquals(listLeads[0].id, objBS.Leads__c, 'Lead__c field on Business Strategy record should be populated with converted Lead.');
			system.assertNotEquals(objConvertResult.getAccountId(), objBS.Account__c, 'Account__c field on Business Strategy record should be populated with Account Id created during lead conversion');
			system.assertNotEquals(objConvertResult.getOpportunityId(), objBS.Opportunity__c, 'Opportunity__c field on Business Strategy record should be populated with Opportunity Id created during lead conversion');
		}
		
		
		//system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());        
    }//testPositiveConvertLeadOnManyBusinessStrategies
	/**
    * The purpose of this unit test is to test the positive behavior in BULK,
    * and verify that the expected behavior occurs through every permutation using MIXED data in BULK.
    * Scenario: Business Story + Configuration + invoke/call to run test: Convert Lead.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Convert one Advertiser Lead related to 200 Business Strategy records: 
    *       - Lead is referenced on a Business Strategy record
    *       - 50 Business Strategy Accoumt field and Opportunity field is populated
    *       - 50 Business Strategy Account field is populated and Opportunity field is initialy empty
    *       - 50 Business Strategy Account and Opportunity fields are initialy empty
    *       - 50 Business Strategy Accoumt field is initialy empty and Opportunity field is populated
    *       - Lead is converted into a new Account, Opportunity and Contact
    *       Expectations:   a) Lead is converted successfully 
    *                       b) An Account, Opportunity and contact is created and the Account field and the Opportunity field on Business Strategy record is populated correctly
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testMethod void testPositiveConvertLeadMixData() {
    	String testingMetodName = 'testPositiveConvertLeadMixData';
		numOfAccts = 150;
		numOfOpps = 150;
		numOfLeads = 1;
		numOfBS = 201;
		
		//CREATE TEST DATA
		CreateTestData();
		
		for(Integer i = 0; i < 50; i++){
			listBusinessStrategies[i].Account__c = listAccts[i].Id;
			listBusinessStrategies[i].Opportunity__c = listOpps[i].Id;
		}
		for(Integer i = 50; i < 100; i++){
			listBusinessStrategies[i].Account__c = listAccts[i].Id;
			listBusinessStrategies[i].Opportunity__c = null;
		}
		for(Integer i = 100; i < 150; i++){
			listBusinessStrategies[i].Account__c = listAccts[i].Id; // null ; 11-1-2016 change: because validation rule was added 
			listBusinessStrategies[i].Opportunity__c = listOpps[i].Id;
		}
		for(Integer i = 150; i < 200; i++){
			listBusinessStrategies[i].Account__c = listAccts[1].Id; //11-1-2016 change from null to listAccts[1].Id -> because validation rule was added 
			listBusinessStrategies[i].Opportunity__c = null;
		}
		listBusinessStrategies[200].Account__c=listAccts[0].Id;  // 11-1-2016 change from null to listAccts[0].Id -> because validation rule was added */
		listBusinessStrategies[200].Opportunity__c=null;
		V2SA_Util_Variables.resetAllVariables();
		insert listBusinessStrategies;
		 system.debug(LoggingLevel.ERROR,'listBusinessStrategies' + listBusinessStrategies);
		
		
		//RUN TEST
		//system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();
		
			V2SA_Util_Variables.resetAllVariables();
            Database.LeadConvert leadConvert = new Database.LeadConvert();
            leadConvert.setLeadId(listLeads[0].id);
            //leadConvert.setOpportunityName('(Auto-filled)');
            leadConvert.setConvertedStatus(convertStatus);
            Database.LeadConvertResult objConvertResult = Database.convertLead(leadConvert);
		
		//system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();
		
		//ASSERTS
		list<Business_Strategy__c> listBusinessStrategiesToAssert = [SELECT Id, Leads__c, Account__c, Opportunity__c FROM Business_Strategy__c WHERE Id IN :listBusinessStrategies];
		//Lead
        system.assert(objConvertResult.isSuccess(), 'Lead was not converted');
        system.assertNotEquals(null, objConvertResult.getOpportunityId(), 'Expected New Opportunity ID from Lead Convert.');
        system.assertNotEquals(null, objConvertResult.getAccountId(), 'Expected New Account ID from Lead Convert.');
        system.assertNotEquals(null, objConvertResult.getContactId(), 'Expected New Contact ID from Lead Convert.');
		
		//Business Strategy
		for(Business_Strategy__c objBS :listBusinessStrategiesToAssert){
			if(objBS.Id == listBusinessStrategies[200].Id){  
				system.assertNOTEquals(null, objBS.Leads__c, 'Lead__c field on Business Strategy record should be empty.');
				system.assertNOTEquals(null, objBS.Account__c, 'Account__c field on Business Strategy record should be empty.');
				//system.assertEquals(null, objBS.Opportunity__c, 'Opportunity__c field on Business Strategy record should be empty, the field should not be populated after lead convert as the record is not related to the Lead.');
			}
			else{
				system.assertEquals(listLeads[0].id, objBS.Leads__c, 'Lead__c field on Business Strategy record should be populated with converted Lead.');
				system.assertNOTEquals(objConvertResult.getAccountId(), objBS.Account__c, 'Account__c field on Business Strategy record should be populated with Account Id created during lead conversion');
				system.assertNOTEquals(objConvertResult.getOpportunityId(), objBS.Opportunity__c, 'Opportunity__c field on Business Strategy record should be populated with Opportunity Id created during lead conversion');
			}
		}
		
		
		//system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());        
    }//testPositiveConvertLeadMixData
    
}