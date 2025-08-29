/**
 * This class contains unit tests for validating the behavior of ‘V2SA_Trg_AccAssign_StationTest.cls’ functionality.
 * @autor v2sa (v2analyst@v2sa.com)
 * Created: 22 october, 2015
 */ 
@isTest(seeAllData = false)
private class V2SA_Trg_AccAssign_StationTest {
	static Integer numOfUsers = 1;
	static Integer numOfAdertiserAccts = 1;
   	static Integer numOfMarkets = 1;
    static Integer numOfStations = 1;
    static Integer numOfAccountAssignment = 1;
    static list<User> listUsers = new list<User>();
    static list<Account> listAccounts = new list<Account>();
    static list<Market__c> listMarkets = new list<Market__c>();
    static list<Station__c> listStations = new list<Station__c>();
    static list<Account_Assignment__c> listAccountAssignments = new list<Account_Assignment__c>();
    static String accountAssignmenStatus = 'Assigned';
    static String accountAssignmenRole = 'Radio Account Executive'; 
	//Account with RecordType 'Advertiser/Brand'
	private static Id advertiserAcctRecordTypeId = V2SA_AccountRecordType.ADVERTISER;
	/* The purpose of this method is to create test data used in unit tests.
	* @return     void
	*/
    static void createTestData() {
    	//Generate standard user with Standard User Profile
       	Profile userProfile = [Select p.Id From Profile p where Name like 'Standard User' limit 1][0];
        
        // Create User	
		  for(Integer i=0;i<numOfUsers;i++) {
            listUsers.add(new User(
                    LastName            =   'T3stLastName' + userProfile +String.ValueOf(i),
                    Alias               =   'xy'+ String.ValueOf(i),
                    Email               =   'TestStandardUser'+String.ValueOf(i)+'@example.com',
                    Username            =   'TestStandardUser'+String.ValueOf(i)+'@example.com',
                    CommunityNickname   =   'xy'+ String.ValueOf(i),
                    //UserRoleId        =   Role.id,
                    IsActive            =   true,
                    TimeZoneSidKey      =   'America/New_York',
                    LocaleSidKey        =   'en_US',
                    EmailEncodingKey    =   'ISO-8859-1',
                    ProfileId           =   userProfile.id,
                    LanguageLocaleKey   =   'en_US',
                    Department          =   'Corporate Sales'
                )
            );
        }
        V2SA_Util_Variables.resetAllVariables();
	    insert listUsers;
	    
	    // Create Advertiser Account
		for (Integer i = 0; i < numOfAdertiserAccts; i++) {
			listAccounts.add(new Account (
					Name = 'Account' + i,
					RecordTypeId = advertiserAcctRecordTypeId,
					BillingStreet = 'Test Street',
					BillingCountry = 'Slovakia',
					Type = 'Advertiser'
					
				)
			);
		}
		V2SA_Util_Variables.resetAllVariables();
		insert listAccounts;
		
		// Create Market
		for (Integer i = 0; i < 3; i++) {
            listMarkets.add(new Market__c(
                    Name = 'Market' + String.valueOf(i),
                    Status__c = 'Active'
                )
            );
        }
        V2SA_Util_Variables.resetAllVariables();
        insert listMarkets; 
      
      	// Create Stations  
      	for (Integer i = 0; i < 50; i++) { // 50 Stations
                listStations.add(new Station__c(
                        Name = 'Station' + String.valueOf(i),
                        Market__c = listMarkets[0].id));
      	}
      	for (Integer i = 50; i < 100; i++) {
                listStations.add(new Station__c( // 50 Stations
                        Name = 'Station' + String.valueOf(i),
                        Market__c = listMarkets[1].id));
      	}
      	for (Integer i = 100; i < 302; i++) {
                listStations.add(new Station__c( // 201 Stations
                        Name = 'Station' + String.valueOf(i),
                        Market__c = listMarkets[2].id));
      	}
      	V2SA_Util_Variables.resetAllVariables();
	    insert listStations;
		
		// Create Account Assignment
		for (Integer i = 0; i < numOfAccountAssignment; i++) {
				listAccountAssignments.add(new Account_Assignment__c(
								Status__c                  				= 'Assignment Requested',
								Account_Assignment_Role__c 				= 'SmartReach Digital Account Executive',
								Market__c 								= listMarkets[0].id,	//Lookup(Market)
				                Advertiser__c             				= listAccounts[0].id,	//lookup(Account)
				                Account_Assigned_To__c     				= listUsers[0].id,	//Lookup(User)
				                Station__c                 				= listStations[0].id, // Lookup(Station),
				                Create_Assignments_for_All_Stations__c = false
				            	));
		} 
       
         
    } // createTestData()
    
    /**
 	* The purpose of this unit test is to test the 1 RECORD behavior,
 	* and verify that a single record produces the correct, expected result.
	* Scenario: Business Story + Configuration + invoke/call to run test: Insert.
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*	1. Insert one Account Assignment with selected Station and Create Assignments for All Stations = false. Related Market contains 50 Stations: 
	* 		Expectations: 	1) We are expecting create 1 Account Assignment with selected Station.
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*/
	static testMethod void testPositiveInsertOneAccountAssignment() {
		String testingMethodName = 'testPositiveInserOneAccAssignForOneStation';
		
		// CREATE TEST DATA
		createTestData();
		
		//RUN TEST
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
		system.Test.startTest();
			
			// INSERT ONE ACCOUNT ASSIGNMENT
			V2SA_Util_Variables.resetAllVariables();
			insert listAccountAssignments;
		
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
		system.Test.stopTest();
		
		// ASSERTS
		list<Account_Assignment__c> accountAssignmentToAssert = [SELECT id, Market__c, Station__c, Advertiser__c
																	FROM Account_Assignment__c
																		WHERE Advertiser__c =: listAccounts[0].id order by ID];
		system.assertEquals(1, accountAssignmentToAssert.size(),'Account Assignment was not created correctly.');																
		
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
	 
	}//testPositiveInserOneAccAssignForOneStation()
	/**
 	* The purpose of this unit test is to test the 1 RECORD behavior,
 	* and verify that a single record produces the correct, expected result.
	* Scenario: Business Story + Configuration + invoke/call to run test: Insert.
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*	1. Insert one Account Assignment with selected Station and Create Assignments for All Stations = true. Related Market contains 50 Stations: 
	* 		Expectations: 	1) We are expecting create 50 Account Assignment with selected Station not 51.
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*/
	static testMethod void testPositiveInsertOneAccountAssignment2() {
		String testingMethodName = 'testPositiveInsertOneAccountAssignment2';
		
		// CREATE TEST DATA
		createTestData();
		
		//RUN TEST
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
		system.Test.startTest();
			
			// INSERT ONE ACCOUNT ASSIGNMENT
			listAccountAssignments[0].Create_Assignments_for_All_Stations__c = true;
			V2SA_Util_Variables.resetAllVariables();
			insert listAccountAssignments;
		
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
		system.Test.stopTest();
		
		// ASSERTS
		list<Account_Assignment__c> accountAssignmentToAssert = [SELECT id, Market__c, Station__c, Advertiser__c
																	FROM Account_Assignment__c
																		WHERE Advertiser__c =: listAccounts[0].id order by ID];
		system.assertEquals(50, accountAssignmentToAssert.size(),'Account Assignment was not created correctly.');																
		
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
	 
	}//testPositiveInsertOneAccountAssignment2()
	
	/**
 	* The purpose of this unit test is to test the 1 RECORD behavior,
 	* and verify that a single record produces the correct, expected result.
	* Scenario: Business Story + Configuration + invoke/call to run test: Insert.
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*	1. Insert Account Assignment with related Station and Create Assignments for All Stations = false. Related Market contains 50 Stations: 
	* 		Expectations: 	1) We are expecting create 1 Account Assignment with related Station.
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*	2. Insert another Account Assignment with related Station and Create Assignments for All Stations = false. Related Market contains 50 Stations: 
	* 		Expectations: 	2) We are expecting create 1 Account Assignment with related Station.
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*	3. Insert another Account Assignment with related Station and Create Assignments for All Stations = false. Related Market contains 201 Stations: 
	* 		Expectations: 	3) We are expecting create 1 Account Assignment with related Station.
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*/
	static testMethod void testPositiveInsertOneAccountAssignmentFromDiffMarkets() {
		String testingMethodName = 'testPositiveInsertOneAccountAssignmentFromDiffMarkets';
		
		// CREATE TEST DATA
		createTestData();
			
			// 1. INSERT ONE ACCOUNT ASSIGNMENT
			V2SA_Util_Variables.resetAllVariables();
			insert listAccountAssignments;
		
		// ASSERTS
		list<Account_Assignment__c> accountAssignmentToAssert = [SELECT id, Market__c, Station__c, Advertiser__c
																	FROM Account_Assignment__c
																		WHERE Advertiser__c =: listAccounts[0].id order by ID];
		system.assertEquals(1, accountAssignmentToAssert.size(),'Account Assignment was not created correctly.');																
		
		// ADD NEW ACCOUNT ASSIGNMENT
		Account_Assignment__c newAccountAssignment = new Account_Assignment__c(
								Status__c                  				= 'Assignment Requested',
								Account_Assignment_Role__c 				= 'SmartReach Digital Account Executive',
								Market__c 								= listMarkets[1].id,	//Lookup(Market) ---> selected different Market
				                Advertiser__c             				= listAccounts[0].id,	//lookup(Account)
				                Account_Assigned_To__c     				= listUsers[0].id,	//Lookup(User)
				                Station__c                 				= listStations[77].id, // Lookup(Station),
				                Create_Assignments_for_All_Stations__c = false
				            	);
		
		listAccountAssignments.add(newAccountAssignment);
		
		// 2. INSERT ACCOUNT ASSIGNMENT
		V2SA_Util_Variables.resetAllVariables();
		insert newAccountAssignment;
		
		// ASSERTS
		accountAssignmentToAssert = [SELECT id, Market__c, Station__c, Advertiser__c
																	FROM Account_Assignment__c
																		WHERE Advertiser__c =: listAccounts[0].id order by ID];
		system.assertEquals(2, accountAssignmentToAssert.size(),'Account Assignment was not created correctly.');																
		
		
		// ADD NEW ACCOUNT ASSIGNMENT
		Account_Assignment__c newAccountAssignment2 = new Account_Assignment__c(
								Status__c                  				= 'Assignment Requested',
								Account_Assignment_Role__c 				= 'SmartReach Digital Account Executive',
								Market__c 								= listMarkets[2].id,	//Lookup(Market) ---> selected different Market
				                Advertiser__c             				= listAccounts[0].id,	//lookup(Account)
				                Account_Assigned_To__c     				= listUsers[0].id,	//Lookup(User)
				                Station__c                 				= listStations[250].id, // Lookup(Station),
				                Create_Assignments_for_All_Stations__c = false
				            	);
		listAccountAssignments.add(newAccountAssignment2);
		
		//RUN TEST
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
		system.Test.startTest();
			
			// 3. INSERT ACCOUNT ASSIGNMENT
			V2SA_Util_Variables.resetAllVariables();
			insert newAccountAssignment2;
		
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
		system.Test.stopTest();
		
		// ASSERTS
		accountAssignmentToAssert = [SELECT id, Market__c, Station__c, Advertiser__c
																	FROM Account_Assignment__c
																		WHERE Advertiser__c =: listAccounts[0].id order by ID];
		system.assertEquals(3, accountAssignmentToAssert.size(),'Account Assignment was not created correctly.');																
		
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
	 
	}//testPositiveInsertOneAccountAssignmentFromDiffMarkets()
	
	/**
 	* The purpose of this unit test is to test the 1 RECORD behavior,
 	* and verify that a single record produces the correct, expected result.
	* Scenario: Business Story + Configuration + invoke/call to run test: Insert/Delete.
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*	1. Insert one Account Assignment with related Station and Create Assignments for All Stations = false. Related Market contains 50 Stations: 
	* 		Expectations: 	1) We are expecting create 1 Account Assignment with related Station.
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*	2. Delete one Account Assignment with related Station: 
	* 		Expectations: 	2) Delete Account Assignment with related Station.
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*/
	static testMethod void testPositiveDeleteOneAccAssign() {
		String testingMethodName = 'testPositiveDeleteOneAccAssign';
		
		// CREATE TEST DATA
		createTestData();
			
		// 1. INSERT ONE ACCOUNT ASSIGNMENT
		V2SA_Util_Variables.resetAllVariables();
		insert listAccountAssignments;
		
		// ASSERTS
		list<Account_Assignment__c> accountAssignmentToAssert = [SELECT id, Market__c, Station__c, Advertiser__c
																	FROM Account_Assignment__c
																		WHERE Advertiser__c =: listAccounts[0].id order by ID];
		system.assertEquals(1, accountAssignmentToAssert.size(),'Account Assignment was not created correctly.');																
		
	 	//RUN TEST
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
		system.Test.startTest();
			
			// 2. INSERT ONE ACCOUNT ASSIGNMENT
			V2SA_Util_Variables.resetAllVariables();
			delete listAccountAssignments;
		
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
		system.Test.stopTest();
		
		// ASSERTS
		accountAssignmentToAssert = [SELECT id, Market__c, Station__c, Advertiser__c
										FROM Account_Assignment__c
											WHERE Advertiser__c =: listAccounts[0].id order by ID];
		system.assertEquals(0, accountAssignmentToAssert.size(),'Account Assignment was not deleted correctly.');																
		
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
		
	}//testPositiveDeleteOneAccAssign()
	
	/**
 	* The purpose of this unit test is to test the set of records behavior,
 	* and verify that the set of records produce the correct, expected result.
	* Scenario: Business Story + Configuration + invoke/call to run test: Insert.
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*	1. Insert Account Assignments with related Station and Create Assignments for All Stations = true. Related Market contains 50 Stations. 
	* 		Expectations: 	1) We are expecting create Assignments for all related Stations from selected Market.
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*/
	static testMethod void testPositiveInsertSetOfAccountAssignments1() {
		String testingMethodName = 'testPositiveInsertSetOfAccountAssignments1';
		
		// CREATE TEST DATA
		createTestData();
		
		// SET ACCOUNT ASSIGNMENT
		listAccountAssignments[0].Station__c = null;
		listAccountAssignments[0].Create_Assignments_for_All_Stations__c = true;
		
		//RUN TEST
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
		system.Test.startTest();
			
			// 1. INSERT ONE ACCOUNT ASSIGNMENT
			V2SA_Util_Variables.resetAllVariables();
			insert listAccountAssignments;
		
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
		system.Test.stopTest();
		
		// ASSERTS
		list<Account_Assignment__c> accountAssignmentToAssert = [SELECT id, Market__c, Station__c, Advertiser__c
																	FROM Account_Assignment__c
																		WHERE Advertiser__c =: listAccounts[0].id order by ID];
		system.assertEquals(50, accountAssignmentToAssert.size(),'Account Assignments were not created correcly.');																
		
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
	 
	}//testPositiveInsertSetOfAccountAssignments1()
    
    /**
 	* The purpose of this unit test is to test the set of records behavior,
 	* and verify that the set of records produce the correct, expected result.
	* Scenario: Business Story + Configuration + invoke/call to run test: Insert.
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*	1. Insert Account Assignment with all related Station which are related on selected Market (Create Assignments for All Stations = true): 
	* 		Expectations: 	1) We are expecting create Assignments for All Stations (50 Account Assignments because related Market has 50 related Stations).
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*	2. Insert another 50 Account Assignments with all selected Station which are related on another selected Market (Create Assignments for All Stations = true): 
	* 		Expectations: 	2) We are expecting create another Assignments for All Stations (50 Account Assignments because related Market has 50 related Stations).
	*/
	static testMethod void testPositiveInsertSetOfAccountAssignments2() {
		String testingMethodName = 'testPositiveInsertSetOfAccountAssignments2';
		
		// CREATE TEST DATA
		createTestData();
		
		// SET ACCOUNT ASSIGNMENT
		listAccountAssignments[0].Station__c = null;
		listAccountAssignments[0].Create_Assignments_for_All_Stations__c = true;
		
		// 1. INSERT ONE ACCOUNT ASSIGNMENT
		V2SA_Util_Variables.resetAllVariables();
		insert listAccountAssignments;
		
		// ASSERTS
		list<Account_Assignment__c> accountAssignmentToAssert = [SELECT id, Market__c, Station__c, Advertiser__c
																	FROM Account_Assignment__c
																		WHERE Advertiser__c =: listAccounts[0].id order by ID];
		system.assertEquals(50, accountAssignmentToAssert.size(),'Account Assignments were not created correcly.');																
		
		// ADD NEW ACCOUNT ASSIGNMENT
		Account_Assignment__c newAccountAssignment = new Account_Assignment__c(
									Status__c                  				= 'Assignment Requested',
									Account_Assignment_Role__c 				= 'SmartReach Digital Account Executive',
									Market__c 								= listMarkets[1].id,	//Lookup(Market) ---> selected different Market
					                Advertiser__c             				= listAccounts[0].id,	//lookup(Account)
					                Account_Assigned_To__c     				= listUsers[0].id,	//Lookup(User)
					                Station__c                 				= null, // Lookup(Station),
					                Create_Assignments_for_All_Stations__c = true
				            	);
		listAccountAssignments.add(newAccountAssignment);
		
		//RUN TEST
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
		system.Test.startTest();
		
			// 2. INSERT ANOTHER ACCOUNT ASSIGNMENT
			V2SA_Util_Variables.resetAllVariables();
			insert newAccountAssignment;
		
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
		system.Test.stopTest();
		
		// ASSERTS
		accountAssignmentToAssert = [SELECT id, Market__c, Station__c, Advertiser__c
										FROM Account_Assignment__c
											WHERE Advertiser__c =: listAccounts[0].id order by ID];
		system.assertEquals(50 + 50, accountAssignmentToAssert.size(),'Account Assignments were not created correcly.');																
		
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
		
	}//testPositiveInsertSetOfAccountAssignments2()
	
	/**
 	* The purpose of this unit test is to test the set of records behavior,
 	* and verify that the set of records produce the correct, expected result.
	* Scenario: Business Story + Configuration + invoke/call to run test: Insert.
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*	1. Insert Account Assignment with all related Station which are related on selected Market (Create Assignments for All Stations = true): 
	* 		Expectations: 	1) We are expecting create Assignments for All Stations (50 Account Assignments because related Market has 50 related Stations).
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*	2. Insert another Account Assignment with all selected Station which are related on another selected Market (Create Assignments for All Stations = true): 
	* 		Expectations: 	2) We are expecting create another Assignments for All Stations (50 Account Assignments because related Market has 50 related Stations).
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*	3. Insert another Account Assignment with all selected Station which are related on another selected Market (Create Assignments for All Stations = true): 
	* 		Expectations: 	3) We are expecting create another Assignments for All Stations (201 Account Assignments because related Market has 50 related Stations).
	*/
	static testMethod void testPositiveInsertSetOfAccountAssignments3() {
		String testingMethodName = 'testPositiveInsertSetOfAccountAssignments3';
		
		// CREATE TEST DATA
		createTestData();
		
		// SET ACCOUNT ASSIGNMENT
		listAccountAssignments[0].Station__c = null;
		listAccountAssignments[0].Create_Assignments_for_All_Stations__c = true;
		
		// 1. INSERT ACCOUNT ASSIGNMENT
		V2SA_Util_Variables.resetAllVariables();
		insert listAccountAssignments;
		
		// ASSERTS
		list<Account_Assignment__c> accountAssignmentToAssert = [SELECT id, Market__c, Station__c, Advertiser__c
																	FROM Account_Assignment__c
																		WHERE Advertiser__c =: listAccounts[0].id order by ID];
		system.assertEquals(50, accountAssignmentToAssert.size(),'Account Assignments were not created correcly.');																
		
		// ADD NEW ACCOUNT ASSIGNMENT
		Account_Assignment__c newAccountAssignment = new Account_Assignment__c(
								Status__c                  				= 'Assignment Requested',
								Account_Assignment_Role__c 				= 'SmartReach Digital Account Executive',
								Market__c 								= listMarkets[1].id,	//Lookup(Market) ---> selected different Market
				                Advertiser__c             				= listAccounts[0].id,	//lookup(Account)
				                Account_Assigned_To__c     				= listUsers[0].id,	//Lookup(User)
				                Station__c                 				= null, // Lookup(Station),
				                Create_Assignments_for_All_Stations__c = true
				            	);
		
		listAccountAssignments.add(newAccountAssignment);
		
		// 2. INSERT ACCOUNT ASSIGNMENT
		V2SA_Util_Variables.resetAllVariables();
		insert newAccountAssignment;
		
		// ASSERTS
		accountAssignmentToAssert = [SELECT id, Market__c, Station__c, Advertiser__c
																	FROM Account_Assignment__c
																		WHERE Advertiser__c =: listAccounts[0].id order by ID];
		system.assertEquals(50 + 50, accountAssignmentToAssert.size(),'Account Assignments were not created correcly.');																
		
		// ADD NEW ACCOUNT ASSIGNMENT
		Account_Assignment__c newAccountAssignment2 = new Account_Assignment__c(
								Status__c                  				= 'Assignment Requested',
								Account_Assignment_Role__c 				= 'SmartReach Digital Account Executive',
								Market__c 								= listMarkets[2].id,	//Lookup(Market) ---> selected different Market
				                Advertiser__c             				= listAccounts[0].id,	//lookup(Account)
				                Account_Assigned_To__c     				= listUsers[0].id,	//Lookup(User)
				                Station__c                 				= null, // Lookup(Station),
				                Create_Assignments_for_All_Stations__c = true
				            	);
		
		listAccountAssignments.add(newAccountAssignment2);
		
		//RUN TEST
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
		system.Test.startTest();
		
			// 3. INSERT ACCOUNT ASSIGNMENT
			V2SA_Util_Variables.resetAllVariables();
			insert newAccountAssignment2;
		
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
		system.Test.stopTest();
		
		// ASSERTS
		accountAssignmentToAssert = [SELECT id, Market__c, Station__c, Advertiser__c
										FROM Account_Assignment__c
											WHERE Advertiser__c =: listAccounts[0].id order by ID];
		system.assertEquals((50+50+202), accountAssignmentToAssert.size(),'Account Assignments were not created correcly.');																
		
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
		
	}//testPositiveInsertSetOfAccountAssignments3()
	
	/**
 	* The purpose of this unit test is to test the set of records behavior,
 	* and verify that the set of records produce the correct, expected result.
	* Scenario: Business Story + Configuration + invoke/call to run test: Insert/Delete.
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*	1. Insert Account Assignment with all related Station which are related on selected Market (Create Assignments for All Stations = true): 
	* 		Expectations: 	1) We are expecting create Assignments for All Stations (50 Account Assignments because related Market has 50 related Stations).
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*	2. Insert another Account Assignment with all selected Station which are related on another selected Market (Create Assignments for All Stations = true): 
	* 		Expectations: 	2) We are expecting create another Assignments for All Stations (50 Account Assignments because related Market has 50 related Stations).
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*	3. Delete set of Account Assignments with related Stations.
	* 		Expectations: 	3) Delete set of Account Assignments with Stations.
	* --------------------------------------------------------------------------------------------------------------------------------------------------------------
	*/
	static testMethod void testPositiveDeleteSetOfAccountAssignments() {
		String testingMethodName = 'testPositiveDeleteSetOfAccountAssignments';
		
		// CREATE TEST DATA
		createTestData();
		
		// SET ACCOUNT ASSIGNMENT
		listAccountAssignments[0].Station__c = null;
		listAccountAssignments[0].Create_Assignments_for_All_Stations__c = true;
		
		// 1. INSERT ACCOUNT ASSIGNMENT
		V2SA_Util_Variables.resetAllVariables();
		insert listAccountAssignments;
		
		// ASSERTS
		list<Account_Assignment__c> accountAssignmentToAssert = [SELECT id, Market__c, Station__c, Advertiser__c
																	FROM Account_Assignment__c
																		WHERE Advertiser__c =: listAccounts[0].id order by ID];
		system.assertEquals(50, accountAssignmentToAssert.size(),'Account Assignments were not created correcly.');																
		
		Account_Assignment__c newAccountAssignment = new Account_Assignment__c(
										Status__c                  				= 'Assignment Requested',
										Account_Assignment_Role__c 				= 'SmartReach Digital Account Executive',
										Market__c 								= listMarkets[0].id,	//Lookup(Market)
						                Advertiser__c             				= listAccounts[0].id,	//lookup(Account)
						                Account_Assigned_To__c     				= listUsers[0].id,	//Lookup(User)
						                Station__c                 				= null, // Lookup(Station),
						                Create_Assignments_for_All_Stations__c = true
						            	);
		listAccountAssignments.add(newAccountAssignment);
		
		// 2. INSERT ACCOUNT ASSIGNMENT
		V2SA_Util_Variables.resetAllVariables();
		insert newAccountAssignment;
		
		// ASSERTS
		accountAssignmentToAssert = [SELECT id, Market__c, Station__c, Advertiser__c
										FROM Account_Assignment__c
											WHERE Advertiser__c =: listAccounts[0].id order by ID];
		system.assertEquals((50+50), accountAssignmentToAssert.size(),'Account Assignments were not created correcly.');
		
		//RUN TEST
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
		system.Test.startTest();
			
			// 3. DELETE SET OF ACCOUNT ASSIGNMENT
	       	V2SA_Util_Variables.resetAllVariables();
	        set<Id> acctAssignListToDelete = new set<Id>();
	        // add 30 account assignment to the list of account assignment in order to delete them.
	        for(integer i=40;i< 70 ;i++){
	             acctAssignListToDelete.add(accountAssignmentToAssert[i].Id);
	        }
	        delete [SELECT Id FROM Account_Assignment__c WHERE Id = :acctAssignListToDelete];
		
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
		system.Test.stopTest();		
		
		// ASSERTS
		accountAssignmentToAssert = [SELECT id, Market__c, Station__c, Advertiser__c
										FROM Account_Assignment__c
											WHERE Advertiser__c =: listAccounts[0].id order by ID];
		system.assertEquals((50+50)-30, accountAssignmentToAssert.size(),'Account Assignments were not deleted correcly.');
		
		//system.debug(GOVERNOR_LIMITS);
		system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
		system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
		
	}//testPositiveDeleteSetOfAccountAssignments()
 }