/**
 * This class contains unit tests for validating the behavior of ‘V2SA_Trg_AcctAssign_PopATM.cls’ functionality.
 * @autor v2sa (v2analyst@v2sa.com)
 * Created: 2. october, 2015
 */
@isTest
private class V2SA_Trg_AcctAssign_PopATMTest {

    //default settings for Create Test Data
    static Boolean doInsert = true;
    static Integer numOfAccts = 1;
    static Integer numOfUsers = 1;
    static Integer numOfMarkets = 1;
    static Integer numOfStations = 1;
    static String accountAssignmenStatus = 'Assigned';
    static String accountAssignmenRole = 'Radio Account Executive';
    static String userProfile = 'System Administrator';
    static Id accountAssignmentAdvertiser;
    static Id accountAssignmentAssignedTo;
    static Id accountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Advertiser/Brand').getRecordTypeId();
    static list<User> listUsers = new list<User>();
    static list<Account> listAccounts = new list<Account>();
    static list<Market__c> listMarkets = new list<Market__c>();
    static list<Station__c> listStations = new list<Station__c>();

    /**
        Helper method to generate Account Assignment.
        @param  Id acctId       Account.Id
        @param  Id userId       User.Id
        @param  String status   Picklist ('New Unassigned';'Assignment Requested';Assigned;'Existing Unassigned')
        @param  String  role    Picklist ('Radio Account Executive';'SmartReach Digital Account Executive')
        @return Account_Assignment__c
    */ 
    static Account_Assignment__c generateAccountAssignment(Id acctId, Id userId, String status, String role, ID station){
        return new Account_Assignment__c(
                Account_Assigned_To__c     = userId,//Lookup(User)
                Advertiser__c              = acctId,//lookup(Account)
                Status__c                  = status,
                Account_Assignment_Role__c = role,
                Station__c                 = station
            );
    }

    /**
        Helper method to generate Markets.      
        @return List<Market__c>
    */ 
    static List<Market__c> generateMarkets(){
        for (Integer i = 0; i < numOfMarkets; i++) {
            listMarkets.add(new Market__c(
                    Name = 'Market' + String.valueOf(i),
                    Status__c = 'Active'
                )
            );
        }

        if(doInsert) {
            V2SA_Util_Variables.resetAllVariables();
            insert listMarkets;
        }

        return listMarkets;   
    }

    /**
        Helper method to generate Stations.     
        @return List<Station__c>
    */ 
    static List<Station__c> generateStations(){
        if (listMarkets.size() > 0) {//Market is required
            for (Integer i = 0; i < numOfStations; i++) {
                listStations.add(new Station__c(
                        Name = 'Station' + String.valueOf(i),
                        Market__c = listMarkets[0].id
                    )
                );
            }

            if(doInsert) {
                V2SA_Util_Variables.resetAllVariables();
                insert listStations;
            }
        }
        return listStations;   
    }

    /**
        Helper method to get user profile Id based on Profile Name.
        @param  String profileName
        @return userProfile.Id
    */ 
    static Id getUserProfileId(){
        return [Select p.Id From Profile p where Name = :userProfile limit 1][0].Id;
    }//getUserProfileId(profileName)

    /**
        Helper method to generate User List i.e. user records with default field values.
        @param  String userProfile
        @param  boolean isActive
        @return listUsers
    */ 
    static list<User> generatelistUsers(boolean isActive){
        Id profileId = getUserProfileId();
        // generate User Object 
        for(Integer i=0;i<numOfUsers;i++) {
            listUsers.add(
                new User(
                    LastName            =   'T3stLastName' + userProfile +String.ValueOf(i),
                    Alias               =   'xy'+ String.ValueOf(i),
                    Email               =   userProfile.deleteWhitespace()+String.ValueOf(i)+'@example.com',
                    Username            =   userProfile.deleteWhitespace()+String.ValueOf(i)+'@example.com',
                    CommunityNickname   =   'xy'+ String.ValueOf(i),
                    //UserRoleId        =   Role.id,
                    IsActive            =   isActive,
                    TimeZoneSidKey      =   'America/New_York',
                    LocaleSidKey        =   'en_US',
                    EmailEncodingKey    =   'ISO-8859-1',
                    ProfileId           =   profileId,
                    LanguageLocaleKey   =   'en_US',
                    Department          =   'Corporate Sales'
                )
            );
        }
        
        if(doInsert) {
            V2SA_Util_Variables.resetAllVariables();
            insert listUsers;
        }
        
        return listUsers;
    }//generatelistUsers(numUsers, userProfile, isActive, doInsert)

    /**
    * The purpose of this method is to create test data.
    * @see              
    * @param     "here comes parameter"
    * @return     void
    */
    /*@testSetup*/ static void CreateTestData() {
        
        /*Create active Users */
        boolean isActive = true;
        generatelistUsers(isActive);

        generateMarkets();

        generateStations();

        /*Create Accounts*/
        
            for (Integer i = 0; i < numOfAccts; i++) {
                listAccounts.add(
                    new Account (
                        Name        = 'Account Name' + String.valueOf(i+10000),
                        BillingStreet = 'Test Street',
                        BillingCountry = 'Slovakia',
                        RecordTypeId = accountRecordTypeId
                    )
                );
            }
            V2SA_Util_Variables.resetAllVariables();
            insert listAccounts;
            
        } 
    
    /**
    * The purpose of this unit test is to test the 1 RECORD behavior,
    * and verify that a single record produces the correct, expected result.
    * Scenario: Business Story + Configuration + invoke/call to run test: Insert.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Insert one Account Assignment: 
    *       - Status is set to 'Assigned' by default. (Picklist value setup). When status is set to 'Assigned' the code should run and create Account Team and Account Share.
    *       - Advertiser__c is populated with an AccountId
    *       - Account_Assigned_To__c is set to a user listUsers[]
    *       - Account_Assignment_Role__c is set to 'Radio Account Executive' by default. (Picklist value setup)
    *       Expectations:   a) Account Team Member      should be created for an user (Account_Assigned_To__c) associated with the account assignment.
    *                       b) Account Team Member Role should map the value Account_Assignment_Role__c picklist.
    *                       c) Account Share            should be created for an user (Account_Assigned_To__c) associated with the account assignment.
    *                       d) AccountAccessLevel       should be set to 'Edit'
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testmethod void testOneRecordInsertAcctAssignAssigned() {
        String testingMetodName = 'testOneRecordInsertAcctAssignAssigned';

        //CREATE TEST DATA

        CreateTestData();

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            accountAssignmentAdvertiser = listAccounts[0].id;
            accountAssignmentAssignedTo = listUsers[0].id;
            V2SA_Util_Variables.resetAllVariables();
            insert generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id);

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        list<AccountTeamMember> accountTeamMembersToAssert  =   [SELECT AccountId, UserId, TeamMemberRole FROM AccountTeamMember WHERE  CreatedDate = today];
        list<AccountShare>      accountSharesToAssert       =   [SELECT AccountId, AccountAccessLevel FROM AccountShare WHERE RowCause != 'Owner' AND LastModifiedDate = today];

        //a)
        system.assertEquals(1,accountTeamMembersToAssert.size(),'Account Team Member were deleted or created unexpectedly after Seller Team Deactivation.');
        system.assertEquals(listAccounts[0].Id,accountTeamMembersToAssert[0].AccountId,'Account Team member not assigned');
        system.assertEquals(listUsers[0].id,accountTeamMembersToAssert[0].UserId,'User Account Team member not assigned');
        //b)
        system.assertEquals(accountAssignmenRole, accountTeamMembersToAssert[0].TeamMemberRole,'Account Team member Role not assigned');

        //c)
        system.assertEquals(2,accountSharesToAssert.size(),'Account Share were deleted or created unexpectedly after Seller Team Deactivation.');
        system.assertEquals(listAccounts[0].Id,accountSharesToAssert[0].AccountId,'Account share not assigned in to Account');
        //d)
        system.assertEquals('Edit',accountSharesToAssert[0].AccountAccessLevel,'Account access level is wrong');
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());  
    }//testOneRecordInsertAcctAssignAssigned
    
    
    
    /**
    * The purpose of this unit test is to test the 1 RECORD behavior,
    * and verify that a single record produces the correct, expected result.
    * Scenario: Business Story + Configuration + invoke/call to run test: Insert.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 2. Update one Account Assignment: 
    *       - Set status to 'Assignment Requested' from 'Assigned'. (Picklist value setup). When the status is updated to value other then 'Assigned' the code should run on update
    *           and Account Team and Account Share should be removed when there are no other assignments for that user.
    *       - Advertiser__c is populated with an AccountId
    *       - Account_Assigned_To__c is set to a user listUsers[]
    *       - Account_Assignment_Role__c is set to 'Radio Account Executive' by default. (Picklist value setup)
    *       Expectations:   After update Account Team Member and Account Share should be deleted.
    *                       a) Account Team Member      should be removed for an user (Account_Assigned_To__c) associated with the account assignment.
    *                       b) Account Share            should be removed for an user (Account_Assigned_To__c) associated with the account assignment.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testmethod void testOneRecordUpdateAcctAssignDeactivate() {
        String testingMetodName = 'testOneRecordUpdateAcctAssignDeactivate';

        //CREATE TEST DATA

        CreateTestData();

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            accountAssignmentAdvertiser = listAccounts[0].id;
            accountAssignmentAssignedTo = listUsers[0].id;
            Account_Assignment__c objAccountAssignment = generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id);
            V2SA_Util_Variables.resetAllVariables();
            insert objAccountAssignment;
            
            objAccountAssignment.Status__c = 'Assignment Requested';
            V2SA_Util_Variables.resetAllVariables();
            update objAccountAssignment;

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        list<AccountTeamMember> accountTeamMembersToAssert  =   [SELECT Id FROM AccountTeamMember WHERE  CreatedDate = today];
        list<AccountShare>      accountSharesToAssert       =   [SELECT Id FROM AccountShare WHERE RowCause != 'Owner' AND LastModifiedDate = today];

        //a)
        system.assertEquals(0,accountTeamMembersToAssert.size(),'Account Team Member were deleted or created unexpectedly after Seller Team Deactivation.');

        //b)
        system.assertEquals(1,accountSharesToAssert.size(),'Account Share were deleted or created unexpectedly after Seller Team Deactivation.');

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());  
    }//testOneRecordUpdateAcctAssignDeactivate
    
    /**
    * The purpose of this unit test is to test the 1 RECORD behavior,
    * and verify that a single record produces the correct, expected result.
    * Scenario: Business Story + Configuration + invoke/call to run test: Insert.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. There are 1 active and 1 inactive account assignments on an Account. 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 2. Delete one Active Account Assignment: When active account assignment is deleted the code should run 
    *    Account Team and Account Share should be removed when there are no other "ACTIVE" account assignments for that user.
    *       - Status  is set to 'Assigned'. (Picklist value setup). 
    *       - Advertiser__c is populated with an AccountId
    *       - Account_Assigned_To__c is set to a user listUsers[]
    *       - Account_Assignment_Role__c is set to 'Radio Account Executive' by default. (Picklist value setup)
    *       Expectations:   After update Account Team Member and Account Share should be deleted.
    *                       a) Account Team Member      should be removed for an user (Account_Assigned_To__c) associated with the account assignment.
    *                       b) Account Share            should be removed for an user (Account_Assigned_To__c) associated with the account assignment.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testmethod void testOneRecordDeleteActiveAcctAssign() {
        String testingMetodName = 'testOneRecordDeleteActiveAcctAssign';

        //CREATE TEST DATA

        CreateTestData();

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            //Insert active Account Assignment
            accountAssignmentAdvertiser = listAccounts[0].id;
            accountAssignmentAssignedTo = listUsers[0].id;
            Account_Assignment__c objAccountAssignment = generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id);
            V2SA_Util_Variables.resetAllVariables();
            insert objAccountAssignment;
            
            //Insert inactive Account Assignment
            accountAssignmenStatus = 'Assignment Requested';
            accountAssignmentAdvertiser = listAccounts[0].id;
            accountAssignmentAssignedTo = listUsers[0].id;
            V2SA_Util_Variables.resetAllVariables();
            insert generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id);

            V2SA_Util_Variables.resetAllVariables();
            delete objAccountAssignment;

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        list<AccountTeamMember> accountTeamMembersToAssert  =   [SELECT Id FROM AccountTeamMember WHERE  CreatedDate = today];
        list<AccountShare>      accountSharesToAssert       =   [SELECT Id FROM AccountShare WHERE RowCause != 'Owner' AND LastModifiedDate = today];

        //a)
        system.assertEquals(0,accountTeamMembersToAssert.size(),'Account Team Member were deleted or created unexpectedly after Seller Team Deactivation.');

        //b)
        system.assertEquals(1,accountSharesToAssert.size(),'Account Share were deleted or created unexpectedly after Seller Team Deactivation.');

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());      
    }//testOneRecordDeleteActiveAcctAssign
    
    /**
    * The purpose of this unit test is to test the 1 RECORD behavior,
    * and verify that a single record produces the correct, expected result.
    * Scenario: Business Story + Configuration + invoke/call to run test: Insert.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. There are 1 active and 1 inactive account assignments on an Account. 
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 2. Delete one InActive Account Assignment: When inActive account assignment is deleted the code should not run and
    *    Account Team and Account Share should be NOT be removed when there are "ACTIVE" assignments for that user.
    *       - Status  is set to 'Assigned'. (Picklist value setup). 
    *       - Advertiser__c is populated with an AccountId
    *       - Account_Assigned_To__c is set to a user listUsers[]
    *       - Account_Assignment_Role__c is set to 'Radio Account Executive' by default. (Picklist value setup)
    *       Expectations:   After update Account Team Member and Account Share should be deleted.
    *                       a) Account Team Member      should NOT be removed for an user (Account_Assigned_To__c) associated with the account assignment.
    *                       b) Account Share            should NOT be removed for an user (Account_Assigned_To__c) associated with the account assignment.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testmethod void testOneRecordDeleteInActiveAcctAssign() {
        String testingMetodName = 'testOneRecordDeleteInActiveAcctAssign';

        //CREATE TEST DATA

        CreateTestData();

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            //Insert inactive Account Assignment
            accountAssignmenStatus = 'Assignment Requested';
            accountAssignmentAdvertiser = listAccounts[0].id;
            accountAssignmentAssignedTo = listUsers[0].id;
            Account_Assignment__c objAccountAssignment = generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id);
            V2SA_Util_Variables.resetAllVariables();
            insert objAccountAssignment;
            
            //Insert active Account Assignment
            accountAssignmentAdvertiser = listAccounts[0].id;
            accountAssignmentAssignedTo = listUsers[0].id;
            V2SA_Util_Variables.resetAllVariables();
            insert generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id);

            V2SA_Util_Variables.resetAllVariables();
            delete objAccountAssignment;

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        list<AccountTeamMember> accountTeamMembersToAssert  =   [SELECT Id FROM AccountTeamMember WHERE  CreatedDate = today];
        list<AccountShare>      accountSharesToAssert       =   [SELECT Id FROM AccountShare WHERE RowCause != 'Owner' AND LastModifiedDate = today];

        //a)
        system.assertEquals(0,accountTeamMembersToAssert.size(),'Account Team Member were deleted or created unexpectedly after Seller Team Deactivation.');

        //b)
        system.assertEquals(1,accountSharesToAssert.size(),'Account Share were deleted or created unexpectedly after Seller Team Deactivation.');

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());  
    }//testOneRecordDeleteInActiveAcctAssign
    
    
    /**
    * The purpose of this unit test is to test the 1 RECORD behavior,
    * and verify that a single record produces the correct, expected result.
    * Scenario: Business Story + Configuration + invoke/call to run test: Insert.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Insert one Account Assignment: 
    *       - Status is set to 'Assignment Requested'. (Picklist value setup). When the status is set to value other then 'Assigned' the code should NOT run on insert
    *           and Account Team and Account Share should NOT be created or removed respectively (after update).
    *       - Advertiser__c is populated with an AccountId
    *       - Account_Assigned_To__c is set to a user listUsers[]
    *       - Account_Assignment_Role__c is set to 'Radio Account Executive' by default. (Picklist value setup)
    *       Expectations:   a) Account Team Member      should NOT be created for an user (Account_Assigned_To__c) associated with the account assignment.
    *                       b) Account Share            should NOT be created for an user (Account_Assigned_To__c) associated with the account assignment.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testmethod void testOneRecordInsertAcctAssignRequested() {
        String testingMetodName = 'testOneRecordInsertAcctAssignRequested';

        //CREATE TEST DATA

        CreateTestData();

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            accountAssignmenStatus = 'Assignment Requested';
            accountAssignmentAdvertiser = listAccounts[0].id;
            accountAssignmentAssignedTo = listUsers[0].id;
            V2SA_Util_Variables.resetAllVariables();
            insert generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id);

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        list<AccountTeamMember> accountTeamMembersToAssert  =   [SELECT Id FROM AccountTeamMember WHERE  CreatedDate = today];
        list<AccountShare>      accountSharesToAssert       =   [SELECT Id FROM AccountShare WHERE RowCause != 'Owner' AND LastModifiedDate = today];

        //a)
        system.assertEquals(0,accountTeamMembersToAssert.size(),'Account Team Member were deleted or created unexpectedly after Seller Team Deactivation.');

        //b)
        system.assertEquals(1,accountSharesToAssert.size(),'Account Share were deleted or created unexpectedly after Seller Team Deactivation.');

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());      
    }//testOneRecordInsertAcctAssignRequested
    
    
            
    /**
    * The purpose of this unit test is to test the 1 RECORD behavior,
    * and verify that a single record produces the correct, expected result.
    * Scenario: Business Story + Configuration + invoke/call to run test: Insert.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 2. Update one Account Assignment: 
    *       - Set status to 'Assigned' from 'Assignment Requested'. (Picklist value setup). When status is set to 'Assigned' the code should run on updated 
    *           and Account Team and Account Share should be created.
    *       - Advertiser__c is populated with an AccountId
    *       - Account_Assigned_To__c is set to a user listUsers[]
    *       - Account_Assignment_Role__c is set to 'Radio Account Executive' by default. (Picklist value setup)
    *       Expectations:   a) Account Team Member      should be created for an user (Account_Assigned_To__c) associated with the account assignment.
    *                       b) Account Team Member Role should map the value Account_Assignment_Role__c picklist.
    *                       c) Account Share            should be created for an user (Account_Assigned_To__c) associated with the account assignment.
    *                       d) AccountAccessLevel       should be set to 'Edit'
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testmethod void testOneRecordUpdateAcctAssignActivate() {
        String testingMetodName = 'testOneRecordUpdateAcctAssignActivate';

        //CREATE TEST DATA

        CreateTestData();

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            //Insert inactive Account Assignment
            accountAssignmenStatus = 'Assignment Requested';
            accountAssignmentAdvertiser = listAccounts[0].id;
            accountAssignmentAssignedTo = listUsers[0].id;
            Account_Assignment__c objAccountAssignment = generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id);
            V2SA_Util_Variables.resetAllVariables();
            insert objAccountAssignment;
            
            //Update to active Account Assignment
            objAccountAssignment.Status__c = 'Assigned';
            V2SA_Util_Variables.resetAllVariables();
            update objAccountAssignment;

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        list<AccountTeamMember> accountTeamMembersToAssert  =   [SELECT AccountId, UserId, TeamMemberRole FROM AccountTeamMember WHERE  CreatedDate = today];
        list<AccountShare>      accountSharesToAssert       =   [SELECT AccountId, AccountAccessLevel FROM AccountShare WHERE RowCause != 'Owner' AND LastModifiedDate = today];

        //a)
        system.assertEquals(1,accountTeamMembersToAssert.size(),'Account Team Member were deleted or created unexpectedly after Seller Team Deactivation.');
        system.assertEquals(listAccounts[0].Id,accountTeamMembersToAssert[0].AccountId,'Account Team member not assigned');
        system.assertEquals(listUsers[0].id,accountTeamMembersToAssert[0].UserId,'User Account Team member not assigned');
        //b)
        system.assertEquals(accountAssignmenRole, accountTeamMembersToAssert[0].TeamMemberRole,'Account Team member Role not assigned');


        //c)
        system.assertEquals(2,accountSharesToAssert.size(),'Account Share were deleted or created unexpectedly after Seller Team Deactivation.');
        system.assertEquals(listAccounts[0].Id,accountSharesToAssert[0].AccountId,'Account share not assigned in to Account');
        //d)
        system.assertEquals('Edit',accountSharesToAssert[0].AccountAccessLevel,'Account access level is wrong');

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());  
    }//testOneRecordUpdateAcctAssignActivate
    
    
    
    /**
    * The purpose of this unit test is to test the 1 RECORD behavior,
    * and verify that a single record produces the correct, expected result.
    * Scenario: Business Story + Configuration + invoke/call to run test: Insert.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Insert one Account Assignment: 
    *       - Status is set to 'Assigned' by default. (Picklist value setup). When status is set to 'Assigned' the code should run and create Account Team and Account Share.
    *       - Advertiser__c is populated with an AccountId
    *       - Account_Assigned_To__c is set to a user listUsers[]
    *       - Account_Assignment_Role__c is set to 'Radio Account Executive' by default. (Picklist value setup)
    *       - Market__c is updated from 'listMarket[0].id' to 'listMarket[1].id'
    *       - Station__c is updated from 'listStation[0].id' to 'istStation[1].id'
    *       Expectations:   a) Marked__c                on Account Assignment was successfully updated
    *                       b) Station__c               on Account Assignment was successfully updated
    *                       c) Account Team Member      for an user (Account_Assigned_To__c) associated with the account assignment IS NOT REMOVED
    *                       d) Account Team Member Role should map the value Account_Assignment_Role__c picklist.
    *                       e) Account Share            for an user (Account_Assigned_To__c) associated with the account assignment IS NOT REMOVED
    *                       f) AccountAccessLevel       should be set to 'Edit'
    *                       
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testmethod void testOneRecordUpdatetAcctAssignMarketAndStation() {
        String testingMetodName = 'testOneRecordUpdatetAcctAssignMarketAndStation';

        //CREATE TEST DATA
        numOfMarkets = 2;
        numOfStations = 2;

        CreateTestData();

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            //Insert inactive Account Assignment
            accountAssignmentAdvertiser = listAccounts[0].id;
            accountAssignmentAssignedTo = listUsers[0].id;
            Account_Assignment__c objAccountAssignment = generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id);
            objAccountAssignment.Market__c = listMarkets[0].id;
            objAccountAssignment.Station__c = listStations[0].id;
            V2SA_Util_Variables.resetAllVariables();
            insert objAccountAssignment;

            objAccountAssignment.Market__c = listMarkets[1].id;
            objAccountAssignment.Station__c = listStations[1].id;
            V2SA_Util_Variables.resetAllVariables();
            update objAccountAssignment;        

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS

        list<Account_Assignment__c> accountAssignmentToAssert = [SELECT Market__c, Station__c FROM Account_Assignment__c WHERE Id = :objAccountAssignment.Id];
        list<AccountTeamMember> accountTeamMembersToAssert  =   [SELECT AccountId, UserId, TeamMemberRole FROM AccountTeamMember WHERE  CreatedDate = today];
        list<AccountShare>      accountSharesToAssert       =   [SELECT AccountId, AccountAccessLevel FROM AccountShare WHERE RowCause != 'Owner' AND LastModifiedDate = today];

        //a)
        system.assertEquals(listMarkets[1].Id,accountAssignmentToAssert[0].Market__c,'Market on Account Assignment was not change');
        //b)
        system.assertEquals(listStations[1].Id,accountAssignmentToAssert[0].Station__c,'Market on Account Assignment was not change');

        //c)
        system.assertEquals(1,accountTeamMembersToAssert.size(),'Account Team Member were deleted or created unexpectedly after Seller Team Deactivation.');
        system.assertEquals(listAccounts[0].Id,accountTeamMembersToAssert[0].AccountId,'Account Team member not assigned');
        system.assertEquals(listUsers[0].id,accountTeamMembersToAssert[0].UserId,'User Account Team member not assigned');
        //d)
        system.assertEquals(accountAssignmenRole, accountTeamMembersToAssert[0].TeamMemberRole,'Account Team member Role not assigned');


        //e)
        system.assertEquals(2,accountSharesToAssert.size(),'Account Share were deleted or created unexpectedly after Seller Team Deactivation.');
        system.assertEquals(listAccounts[0].Id,accountSharesToAssert[0].AccountId,'Account share not assigned in to Account');
        //f)
        system.assertEquals('Edit',accountSharesToAssert[0].AccountAccessLevel,'Account access level is wrong');

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());          
    }//testOneRecordUpdatetAcctAssignMarketAndStation
    
    
    
    
    static testMethod void myUnitTest() {
        // TO DO: implement unit test
        
    }
    
    
    /**
    * The purpose of this unit test is to test the 1 RECORD behavior,
    * and verify that a single record produces the correct, expected result.
    * Scenario: Business Story + Configuration + invoke/call to run test: Insert.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Insert 1 Account Assignments per 201 Accounts: 
    *       - Status is set to 'Assigned' by default. (Picklist value setup). When status is set to 'Assigned' the code should run and create Account Team and Account Share.
    *       - Advertiser__c is populated with an AccountId
    *       - Account_Assigned_To__c is set to a user listUsers[0].id
    *       - Account_Assignment_Role__c is set to 'Radio Account Executive' by default. (Picklist value setup)
    *       Expectations:   a) Account Team Member      should be created for an user (Account_Assigned_To__c) associated with the account assignment on each account.
    *                       b) Account Team Member Role should map the value Account_Assignment_Role__c picklist.
    *                       c) Account Share            should be created for an user (Account_Assigned_To__c) associated with the account assignment on each account.
    *                       d) AccountAccessLevel       should be set to 'Edit'
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testmethod void testBulkInsertAcctAssignAssigned() {
        String testingMetodName = 'testBulkInsertAcctAssignAssigned';

        //CREATE TEST DATA
        numOfAccts = 201;
        //CreateTestData();

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            //Insert inactive Account Assignment
            List<Account_Assignment__c> listAccountAssignments = new List<Account_Assignment__c>();
        	generatelistUsers(true);
            accountAssignmentAssignedTo = listUsers[0].id;
            for (Account objAcct : listAccounts){
                accountAssignmentAdvertiser = objAcct.id;
                listAccountAssignments.add(generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id));
            }
            V2SA_Util_Variables.resetAllVariables();
            insert listAccountAssignments;      

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        Map<ID, AccountTeamMember> mapAccountTeamMembersByAccountId = new Map<Id, AccountTeamMember>();
        for (AccountTeamMember objAcctTeamMember : [SELECT AccountId, UserId, TeamMemberRole FROM AccountTeamMember WHERE  CreatedDate = today]) {
            mapAccountTeamMembersByAccountId.put(objAcctTeamMember.AccountId, objAcctTeamMember);
        }

        Map<ID, AccountShare> mapAccountSharesByAccountId = new Map<Id, AccountShare>();
        for (AccountShare objAcctShare : [SELECT AccountId, AccountAccessLevel FROM AccountShare WHERE RowCause != 'Owner' AND LastModifiedDate = today]) {
            mapAccountSharesByAccountId.put(objAcctShare.AccountId, objAcctShare);
        }

        //a)
        system.assertEquals(0,mapAccountTeamMembersByAccountId.size(),'Account Team Member were deleted or created unexpectedly after Seller Team Deactivation.');
        for (Account objAcct : listAccounts) {
            system.assertEquals(objAcct.Id, mapAccountTeamMembersByAccountId.get(objAcct.Id).AccountId,'Account Team member not assigned');
            system.assertEquals(listUsers[0].id,mapAccountTeamMembersByAccountId.get(objAcct.Id).UserId,'User Account Team member not assigned');
            //b)
            system.assertEquals(accountAssignmenRole, mapAccountTeamMembersByAccountId.get(objAcct.Id).TeamMemberRole,'Account Team member Role not assigned');
        }

        //c)
        system.assertEquals(0,mapAccountSharesByAccountId.size(),'Account Share were deleted or created unexpectedly after Seller Team Deactivation.');
        for (Account objAcct : listAccounts) {
            system.assertEquals(objAcct.Id,mapAccountSharesByAccountId.get(objAcct.Id).AccountId,'Account share not assigned in to Account');
            //d)
            system.assertEquals('Edit',mapAccountSharesByAccountId.get(objAcct.Id).AccountAccessLevel,'Account access level is wrong');
        }

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());          
    }//testBulkInsertAcctAssignAssigned
    
    
    /**
    * The purpose of this unit test is to test the 1 RECORD behavior,
    * and verify that a single record produces the correct, expected result.
    * Scenario: Business Story + Configuration + invoke/call to run test: Insert.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Update 200 Account Assignments: 
    *       - Set status to 'Assignment Requested' from 'Assigned'. (Picklist value setup). When the status is updated to value other then 'Assigned' the code should run on update
    *           and Account Team and Account Share should be removed when there are no other assignments for that user.
    *       - Advertiser__c is populated with an AccountId
    *       - Account_Assigned_To__c is set to a user listUsers[]
    *       - Account_Assignment_Role__c is set to 'Radio Account Executive' by default. (Picklist value setup)
    *       Expectations:   After update Account Team Member and Account Share should be deleted.
    *                       a) Account Team Member      should be removed for an user (Account_Assigned_To__c) associated with the account assignment.
    *                       b) Account Share            should be removed for an user (Account_Assigned_To__c) associated with the account assignment.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testmethod void testBulkUpdateAcctAssignDeactivate() {
        String testingMetodName = 'testBulkUpdateAcctAssignDeactivate';

        //CREATE TEST DATA
        numOfAccts = 200;
        CreateTestData();

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            //Insert inactive Account Assignment
            List<Account_Assignment__c> listAccountAssignments = new List<Account_Assignment__c>();
            accountAssignmentAssignedTo = listUsers[0].id;
            for (Account objAcct : listAccounts){
                accountAssignmentAdvertiser = objAcct.id;
                listAccountAssignments.add(generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id));
            }
            V2SA_Util_Variables.resetAllVariables();
            insert listAccountAssignments;

            for (Integer i = 0; i < listAccountAssignments.size(); i++){
                listAccountAssignments[i].Status__c = 'Assignment Requested';
            }
            V2SA_Util_Variables.resetAllVariables();
            update listAccountAssignments;

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        list<AccountTeamMember> accountTeamMembersToAssert  =   [SELECT Id FROM AccountTeamMember WHERE  CreatedDate = today];
        list<AccountShare>      accountSharesToAssert       =   [SELECT Id FROM AccountShare WHERE RowCause != 'Owner' AND LastModifiedDate = today];

        //a)
        system.assertEquals(0,accountTeamMembersToAssert.size(),'Account Team Member were deleted or created unexpectedly after Seller Team Deactivation.');

        //b)
        system.assertEquals(200,accountSharesToAssert.size(),'Account Share were deleted or created unexpectedly after Seller Team Deactivation.');

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());          
    }//testBulkUpdateAcctAssignDeactivate
    
    
    /**
    * The purpose of this unit test is to test the 1 RECORD behavior,
    * and verify that a single record produces the correct, expected result.
    * Scenario: Business Story + Configuration + invoke/call to run test: Insert.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Insert one 1 Account Assignment per 200 Accounts: 
    *       - Status is set to 'Assignment Requested'. (Picklist value setup). When the status is set to value other then 'Assigned' the code should NOT run on insert
    *           and Account Team and Account Share should NOT be created or removed respectively (after update).
    *       - Advertiser__c is populated with an AccountId
    *       - Account_Assigned_To__c is set to a user listUsers[]
    *       - Account_Assignment_Role__c is set to 'Radio Account Executive' by default. (Picklist value setup)
    *       Expectations:   a) Account Team Member      should NOT be created for an user (Account_Assigned_To__c) associated with the account assignment.
    *                       b) Account Share            should NOT be created for an user (Account_Assigned_To__c) associated with the account assignment.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testmethod void testBulkInsertAcctAssignRequested() {
        String testingMetodName = 'testBulkInsertAcctAssignRequested';

        //CREATE TEST DATA
        numOfAccts = 200;
        CreateTestData();

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            //Insert inactive Account Assignment
            List<Account_Assignment__c> listAccountAssignments = new List<Account_Assignment__c>();
            accountAssignmentAssignedTo = listUsers[0].id;
            accountAssignmenStatus = 'Assignment Requested';
            for (Account objAcct : listAccounts){
                accountAssignmentAdvertiser = objAcct.id;
                listAccountAssignments.add(generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id));
            }
            V2SA_Util_Variables.resetAllVariables();
            insert listAccountAssignments;

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        list<AccountTeamMember> accountTeamMembersToAssert  =   [SELECT Id FROM AccountTeamMember WHERE  CreatedDate = today];
        list<AccountShare>      accountSharesToAssert       =   [SELECT Id FROM AccountShare WHERE RowCause != 'Owner' AND LastModifiedDate = today];

        //a)
        system.assertEquals(0,accountTeamMembersToAssert.size(),'Account Team Member were deleted or created unexpectedly after Seller Team Deactivation.');

        //b)
        system.assertEquals(200,accountSharesToAssert.size(),'Account Share were deleted or created unexpectedly after Seller Team Deactivation.');

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());      
    }//testBulkInsertAcctAssignRequested
    
    
    /**
    * The purpose of this unit test is to test the 1 RECORD behavior,
    * and verify that a single record produces the correct, expected result.
    * Scenario: Business Story + Configuration + invoke/call to run test: Insert.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Update 200 Account Assignments: 
    *       - Set status to 'Assigned' from 'Assignment Requested'. (Picklist value setup). When status is set to 'Assigned' the code should run on updated 
    *           and Account Team and Account Share should be created.
    *       - Advertiser__c is populated with an AccountId
    *       - Account_Assigned_To__c is set to a user listUsers[]
    *       - Account_Assignment_Role__c is set to 'Radio Account Executive' by default. (Picklist value setup)
    *       - Delete Account Assignemt nuber 
    *       Expectations:   1. a) Account Team Member       should be created for an user (Account_Assigned_To__c) associated with the account assignment on each account.
    *                       1. b) Account Team Member Role should map the value Account_Assignment_Role__c picklist.
    *                       1. c) Account Share             should be created for an user (Account_Assigned_To__c) associated with the account assignment on each account.
    *                       1. d) AccountAccessLevel        should be set to 'Edit'
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testmethod void testBulkUpdateAcctAssignActivate() {
        String testingMetodName = 'testBulkUpdateAcctAssignActivate';

        //CREATE TEST DATA
        numOfAccts = 200;
        CreateTestData();

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            //Insert inactive Account Assignment
            List<Account_Assignment__c> listAccountAssignments = new List<Account_Assignment__c>();
            accountAssignmentAssignedTo = listUsers[0].id;
            accountAssignmenStatus = 'Assignment Requested';
            for (Account objAcct : listAccounts){
                accountAssignmentAdvertiser = objAcct.id;
                listAccountAssignments.add(generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id));
            }
            V2SA_Util_Variables.resetAllVariables();
            insert listAccountAssignments;

            for (Integer i = 0; i < listAccountAssignments.size(); i++){
                listAccountAssignments[i].Status__c = 'Assigned';
            }
            V2SA_Util_Variables.resetAllVariables();
            update listAccountAssignments;

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        Map<ID, AccountTeamMember> mapAccountTeamMembersByAccountId = new Map<Id, AccountTeamMember>();
        for (AccountTeamMember objAcctTeamMember : [SELECT AccountId, UserId, TeamMemberRole FROM AccountTeamMember WHERE  CreatedDate = today]) {
            mapAccountTeamMembersByAccountId.put(objAcctTeamMember.AccountId, objAcctTeamMember);
        }

        Map<ID, AccountShare> mapAccountSharesByAccountId = new Map<Id, AccountShare>();
        for (AccountShare objAcctShare : [SELECT AccountId, AccountAccessLevel FROM AccountShare WHERE RowCause != 'Owner' AND LastModifiedDate = today]) {
            mapAccountSharesByAccountId.put(objAcctShare.AccountId, objAcctShare);
        }

        //a)
        system.assertEquals(200,mapAccountTeamMembersByAccountId.size(),'Account Team Member were deleted or created unexpectedly after Seller Team Deactivation.');
        for (Account objAcct : listAccounts) {
            system.assertEquals(objAcct.Id, mapAccountTeamMembersByAccountId.get(objAcct.Id).AccountId,'Account Team member not assigned');
            system.assertEquals(listUsers[0].id,mapAccountTeamMembersByAccountId.get(objAcct.Id).UserId,'User Account Team member not assigned');
            //b)
            system.assertEquals(accountAssignmenRole, mapAccountTeamMembersByAccountId.get(objAcct.Id).TeamMemberRole,'Account Team member Role not assigned');
        }

        //c)
        system.assertEquals(200,mapAccountSharesByAccountId.size(),'Account Share were deleted or created unexpectedly after Seller Team Deactivation.');
        for (Account objAcct : listAccounts) {
            system.assertEquals(objAcct.Id,mapAccountSharesByAccountId.get(objAcct.Id).AccountId,'Account share not assigned in to Account');
            //d)
            system.assertEquals('Edit',mapAccountSharesByAccountId.get(objAcct.Id).AccountAccessLevel,'Account access level is wrong');
        }

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
    }//testBulkUpdateAcctAssignActivate 

    /**
    * The purpose of this unit test is to test the 1 RECORD behavior,
    * and verify that a single record produces the correct, expected result.
    * Scenario: Business Story + Configuration + invoke/call to run test: Insert.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Update 6 Account Assignments on 4 Accounts:
    *       - listAccountAssignments[0] Set 'Assigned'
    *           Advertiser__c is populated with an listAccounts[0].Id
    *       - listAccountAssignments[1] Set 'Assigned'
    *           Advertiser__c is populated with an listAccounts[1].Id
    *       - listAccountAssignments[2] Set 'Assigned'
    *           Advertiser__c is populated with an listAccounts[1].Id
    *       - listAccountAssignments[3] Set 'Assignment Requested'
    *           Advertiser__c is populated with an listAccounts[2].Id
    *       - listAccountAssignments[4] Set 'Assignment Requested'
    *           Advertiser__c is populated with an listAccounts[3].Id
    *       - listAccountAssignments[5] Set 'Assignment Requested'
    *           Advertiser__c is populated with an listAccounts[3].Id
    *       - Set status to 'Assignment Requested' from 'Assigned' on counter 0. (Picklist value setup). When status is set to 'Assigned' the code should run on updated 
    *           and Account Team and Account Share should be created.
    *       - Set status to 'Assigned' from 'Assignment Requested' on counters 3-5. (Picklist value setup). When status is set to 'Assigned' the code should run on updated 
    *           and Account Team and Account Share should be created.
    *       - Account_Assigned_To__c is set to a user listUsers[]
    *       - Account_Assignment_Role__c is set to 'Radio Account Executive' by default. (Picklist value setup)
    * 2. Delete 3 Account Assignments:
    *       - Delete Account Assignemt nuber 2,4,5
    * 3. Update
    *       - Market__c is updated from 'listMarket[0].id' to 'listMarket[1].id' on 0,1
    *       - Station__c is updated from 'listStation[0].id' to 'istStation[1].id' on 0,1
    *       - Market__c is updated from null to 'listMarket[0].id' 2 or greater
    *       - Station__c is updated from null to 'istStation[0].id' 2 or greater
    * Expectations:     a) Account Team Member      should be created for an user (Account_Assigned_To__c) associated with the account assignment.
    *                   b) Account Team Member Role should map the value Account_Assignment_Role__c picklist.
    *                   c) Account Share            should be created for an user (Account_Assigned_To__c) associated with the account assignment.
    *                   d) AccountAccessLevel       should be set to 'Edit'
    *                   e) Account Team Member      should NOT be created for an user (Account_Assigned_To__c) associated with the account assignment.
    *                   f) Account Share            should NOT be created for an user (Account_Assigned_To__c) associated with the account assignment.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testmethod void testMixAcctAssign() {
        String testingMetodName = 'testMixAcctAssign';

        //CREATE TEST DATA
        numOfAccts = 4;
        numOfMarkets = 2;
        numOfStations = 2;
        CreateTestData();

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            //Insert inactive Account Assignment
            List<Account_Assignment__c> listAccountAssignments = new List<Account_Assignment__c>();
            accountAssignmentAssignedTo = listUsers[0].id;
            accountAssignmentAdvertiser = listAccounts[0].id;
            listAccountAssignments.add(generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id));
            accountAssignmentAdvertiser = listAccounts[1].id;
            listAccountAssignments.add(generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id));
            listAccountAssignments.add(generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id));
            accountAssignmenStatus = 'Assignment Requested';
            accountAssignmentAdvertiser = listAccounts[2].id;
            listAccountAssignments.add(generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id));
            accountAssignmentAdvertiser = listAccounts[3].id;
            listAccountAssignments.add(generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id));          
            listAccountAssignments.add(generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id));  
            listAccountAssignments[0].Market__c = listMarkets[0].id;
            listAccountAssignments[0].Station__c = listStations[0].id;
            listAccountAssignments[1].Market__c = listMarkets[0].id;
            listAccountAssignments[1].Station__c = listStations[0].id;          
            V2SA_Util_Variables.resetAllVariables();
            insert listAccountAssignments;

            List<AccountTeamMember> listAccountTeamMembersToAssert = [SELECT AccountId, UserId, TeamMemberRole FROM AccountTeamMember WHERE  CreatedDate = today];
            List<AccountShare> listAccountShareToAssert = [SELECT AccountId, AccountAccessLevel FROM AccountShare WHERE RowCause != 'Owner' AND LastModifiedDate = today];

            //1.
            listAccountAssignments[0].Status__c = 'Assignment Requested';
            listAccountAssignments[3].Status__c = 'Assigned';
            listAccountAssignments[4].Status__c = 'Assigned';
            listAccountAssignments[5].Status__c = 'Assigned';
            V2SA_Util_Variables.resetAllVariables();
            update listAccountAssignments;

            List<AccountTeamMember> listAccountTeamMembersToAssert1 = [SELECT AccountId, UserId, TeamMemberRole FROM AccountTeamMember WHERE  CreatedDate = today];
            List<AccountShare> listAccountShareToAssert1 = [SELECT AccountId, AccountAccessLevel FROM AccountShare WHERE RowCause != 'Owner' AND LastModifiedDate = today];

            //2.
            List<Account_Assignment__c> listAccountAssignmentsToDelete = new List<Account_Assignment__c>();
            listAccountAssignmentsToDelete.add(listAccountAssignments[2]);
            listAccountAssignmentsToDelete.add(listAccountAssignments[4]);
            listAccountAssignmentsToDelete.add(listAccountAssignments[5]);
            listAccountAssignments.remove(5);
            listAccountAssignments.remove(4);
            listAccountAssignments.remove(2);
            V2SA_Util_Variables.resetAllVariables();
            delete listAccountAssignmentsToDelete;

            List<AccountTeamMember> listAccountTeamMembersToAssert2 = [SELECT AccountId, UserId, TeamMemberRole FROM AccountTeamMember WHERE  CreatedDate = today];
            List<AccountShare> listAccountShareToAssert2 = [SELECT AccountId, AccountAccessLevel FROM AccountShare WHERE RowCause != 'Owner' AND LastModifiedDate = today];

            //3.
            for (Integer i = 0; i < listAccountAssignments.size(); i++){
                if (i < 2) {
                    listAccountAssignments[i].Market__c = listMarkets[1].id;
                    listAccountAssignments[i].Station__c = listStations[1].id;
                } else {
                    listAccountAssignments[i].Market__c = listMarkets[0].id;
                    listAccountAssignments[i].Station__c = listStations[0].id;
                }
            }
            V2SA_Util_Variables.resetAllVariables();
            update listAccountAssignments;

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        Map<ID, AccountTeamMember> mapAccountTeamMembersByAccountId = new Map<Id, AccountTeamMember>();
        for (AccountTeamMember objAcctTeamMember : listAccountTeamMembersToAssert) {
            mapAccountTeamMembersByAccountId.put(objAcctTeamMember.AccountId, objAcctTeamMember);
        }

        Map<ID, AccountShare> mapAccountSharesByAccountId = new Map<Id, AccountShare>();
        for (AccountShare objAcctShare : listAccountShareToAssert) {
            mapAccountSharesByAccountId.put(objAcctShare.AccountId, objAcctShare);
        }

        //a)
        system.assertEquals(2, mapAccountTeamMembersByAccountId.size(), 'Account Team Member were deleted or created unexpectedly after Seller Team Deactivation.');

        system.assertEquals(listAccounts[0].Id, mapAccountTeamMembersByAccountId.get(listAccountAssignments[0].Advertiser__c).AccountId, 'Account Team member not assigned');
            system.assertEquals(listUsers[0].id, mapAccountTeamMembersByAccountId.get(listAccountAssignments[0].Advertiser__c).UserId, 'User Account Team member not assigned');
        system.assertEquals(listAccounts[1].Id, mapAccountTeamMembersByAccountId.get(listAccountAssignments[1].Advertiser__c).AccountId, 'Account Team member not assigned');
            system.assertEquals(listUsers[0].id, mapAccountTeamMembersByAccountId.get(listAccountAssignments[1].Advertiser__c).UserId, 'User Account Team member not assigned');
        system.assertEquals(listAccounts[1].Id, mapAccountTeamMembersByAccountId.get(listAccountAssignmentsToDelete[0].Advertiser__c).AccountId, 'Account Team member not assigned');
            system.assertEquals(listUsers[0].id, mapAccountTeamMembersByAccountId.get(listAccountAssignmentsToDelete[0].Advertiser__c).UserId, 'User Account Team member not assigned');
        
        //b)
        system.assertEquals(accountAssignmenRole, mapAccountTeamMembersByAccountId.get(listAccountAssignments[0].Advertiser__c).TeamMemberRole, 'Account Team member Role not assigned');
        system.assertEquals(accountAssignmenRole, mapAccountTeamMembersByAccountId.get(listAccountAssignments[1].Advertiser__c).TeamMemberRole, 'Account Team member Role not assigned');
        system.assertEquals(accountAssignmenRole, mapAccountTeamMembersByAccountId.get(listAccountAssignmentsToDelete[0].Advertiser__c).TeamMemberRole, 'Account Team member Role not assigned');
        
        //c)
        system.assertEquals(4, mapAccountSharesByAccountId.size(), 'Account Share were deleted or created unexpectedly after Seller Team Deactivation.');
        system.assertEquals(listAccounts[0].Id, mapAccountSharesByAccountId.get(listAccountAssignments[0].Advertiser__c).AccountId, 'Account share not assigned in to Account');
        system.assertEquals(listAccounts[1].Id, mapAccountSharesByAccountId.get(listAccountAssignments[1].Advertiser__c).AccountId, 'Account share not assigned in to Account');
        
        //d)
        system.assertEquals('Read', mapAccountSharesByAccountId.get(listAccounts[0].Id).AccountAccessLevel, 'Account access level is wrong');
        system.assertEquals('Read', mapAccountSharesByAccountId.get(listAccounts[1].Id).AccountAccessLevel, 'Account access level is wrong');

        //e)
        system.assertEquals(null, mapAccountTeamMembersByAccountId.get(listAccounts[2].Id), 'Account share not assigned in to Account');
        system.assertEquals(null, mapAccountTeamMembersByAccountId.get(listAccounts[3].Id), 'Account share not assigned in to Account');
        //f)
        system.assertNotEquals(null, mapAccountSharesByAccountId.get(listAccounts[2].Id), 'Account share not assigned in to Account');
        system.assertNotEquals(null, mapAccountSharesByAccountId.get(listAccounts[3].Id), 'Account share not assigned in to Account');

        //1.
        mapAccountTeamMembersByAccountId = new Map<Id, AccountTeamMember>();
        for (AccountTeamMember objAcctTeamMember : listAccountTeamMembersToAssert1) {
            mapAccountTeamMembersByAccountId.put(objAcctTeamMember.AccountId, objAcctTeamMember);
        }

        mapAccountSharesByAccountId = new Map<Id, AccountShare>();
        for (AccountShare objAcctShare : listAccountShareToAssert1) {
            mapAccountSharesByAccountId.put(objAcctShare.AccountId, objAcctShare);
        }

        //a)
        system.assertEquals(3, mapAccountTeamMembersByAccountId.size(), 'Account Team Member were deleted or created unexpectedly after Seller Team Deactivation.');
        
        system.assertEquals(listAccounts[1].Id, mapAccountTeamMembersByAccountId.get(listAccountAssignments[1].Advertiser__c).AccountId, 'Account Team member not assigned');
            system.assertEquals(listUsers[0].id, mapAccountTeamMembersByAccountId.get(listAccountAssignments[1].Advertiser__c).UserId, 'User Account Team member not assigned');
        system.assertEquals(listAccounts[1].Id, mapAccountTeamMembersByAccountId.get(listAccountAssignmentsToDelete[0].Advertiser__c).AccountId, 'Account Team member not assigned');
            system.assertEquals(listUsers[0].id, mapAccountTeamMembersByAccountId.get(listAccountAssignmentsToDelete[0].Advertiser__c).UserId, 'User Account Team member not assigned');
        system.assertEquals(listAccounts[2].Id, mapAccountTeamMembersByAccountId.get(listAccountAssignments[2].Advertiser__c).AccountId, 'Account Team member not assigned');
            system.assertEquals(listUsers[0].id, mapAccountTeamMembersByAccountId.get(listAccountAssignments[2].Advertiser__c).UserId, 'User Account Team member not assigned');
        system.assertEquals(listAccounts[3].Id, mapAccountTeamMembersByAccountId.get(listAccountAssignmentsToDelete[1].Advertiser__c).AccountId, 'Account Team member not assigned');
            system.assertEquals(listUsers[0].id, mapAccountTeamMembersByAccountId.get(listAccountAssignmentsToDelete[1].Advertiser__c).UserId, 'User Account Team member not assigned');
        system.assertEquals(listAccounts[3].Id, mapAccountTeamMembersByAccountId.get(listAccountAssignmentsToDelete[2].Advertiser__c).AccountId, 'Account Team member not assigned');
            system.assertEquals(listUsers[0].id, mapAccountTeamMembersByAccountId.get(listAccountAssignmentsToDelete[2].Advertiser__c).UserId, 'User Account Team member not assigned');

        //b)
        system.assertEquals(accountAssignmenRole, mapAccountTeamMembersByAccountId.get(listAccountAssignments[1].Advertiser__c).TeamMemberRole, 'Account Team member Role not assigned');
        system.assertEquals(accountAssignmenRole, mapAccountTeamMembersByAccountId.get(listAccountAssignmentsToDelete[0].Advertiser__c).TeamMemberRole, 'Account Team member Role not assigned');
        system.assertEquals(accountAssignmenRole, mapAccountTeamMembersByAccountId.get(listAccountAssignments[2].Advertiser__c).TeamMemberRole, 'Account Team member Role not assigned');
        system.assertEquals(accountAssignmenRole, mapAccountTeamMembersByAccountId.get(listAccountAssignmentsToDelete[1].Advertiser__c).TeamMemberRole, 'Account Team member Role not assigned');
        system.assertEquals(accountAssignmenRole, mapAccountTeamMembersByAccountId.get(listAccountAssignmentsToDelete[2].Advertiser__c).TeamMemberRole, 'Account Team member Role not assigned');
        
        //c)
        system.assertEquals(4, mapAccountSharesByAccountId.size(), 'Account Share were deleted or created unexpectedly after Seller Team Deactivation.');
        
        system.assertEquals(listAccounts[1].Id, mapAccountSharesByAccountId.get(listAccountAssignments[1].Advertiser__c).AccountId, 'Account share not assigned in to Account');
        system.assertEquals(listAccounts[1].Id, mapAccountSharesByAccountId.get(listAccountAssignmentsToDelete[0].Advertiser__c).AccountId, 'Account share not assigned in to Account');
        system.assertEquals(listAccounts[2].Id, mapAccountSharesByAccountId.get(listAccountAssignments[2].Advertiser__c).AccountId, 'Account share not assigned in to Account');
        system.assertEquals(listAccounts[3].Id, mapAccountSharesByAccountId.get(listAccountAssignmentsToDelete[1].Advertiser__c).AccountId, 'Account share not assigned in to Account');
        system.assertEquals(listAccounts[3].Id, mapAccountSharesByAccountId.get(listAccountAssignmentsToDelete[2].Advertiser__c).AccountId, 'Account share not assigned in to Account');
        
        //d)
        system.assertEquals('Read', mapAccountSharesByAccountId.get(listAccounts[1].Id).AccountAccessLevel, 'Account access level is wrong');
        system.assertEquals('Read', mapAccountSharesByAccountId.get(listAccounts[2].Id).AccountAccessLevel, 'Account access level is wrong');
        system.assertEquals('Read', mapAccountSharesByAccountId.get(listAccounts[3].Id).AccountAccessLevel, 'Account access level is wrong');

        //e)
        system.assertEquals(null, mapAccountTeamMembersByAccountId.get(listAccounts[0].Id), 'Account share not assigned in to Account');

        //f)
        system.assertNotEquals(null, mapAccountSharesByAccountId.get(listAccounts[0].Id), 'Account share not assigned in to Account');

        //2
        mapAccountTeamMembersByAccountId = new Map<Id, AccountTeamMember>();
        for (AccountTeamMember objAcctTeamMember : listAccountTeamMembersToAssert2) {
            mapAccountTeamMembersByAccountId.put(objAcctTeamMember.AccountId, objAcctTeamMember);
        }

        mapAccountSharesByAccountId = new Map<Id, AccountShare>();
        for (AccountShare objAcctShare : listAccountShareToAssert2) {
            mapAccountSharesByAccountId.put(objAcctShare.AccountId, objAcctShare);
        }

        //a)
        system.assertEquals(2, mapAccountTeamMembersByAccountId.size(), 'Account Team Member were deleted or created unexpectedly after Seller Team Deactivation.');
        
        system.assertEquals(listAccounts[1].Id, mapAccountTeamMembersByAccountId.get(listAccountAssignments[1].Advertiser__c).AccountId, 'Account Team member not assigned');
            system.assertEquals(listUsers[0].id, mapAccountTeamMembersByAccountId.get(listAccountAssignments[1].Advertiser__c).UserId, 'User Account Team member not assigned');
        system.assertEquals(listAccounts[2].Id, mapAccountTeamMembersByAccountId.get(listAccountAssignments[2].Advertiser__c).AccountId, 'Account Team member not assigned');
            system.assertEquals(listUsers[0].id, mapAccountTeamMembersByAccountId.get(listAccountAssignments[2].Advertiser__c).UserId, 'User Account Team member not assigned');

        //b)
        system.assertEquals(accountAssignmenRole, mapAccountTeamMembersByAccountId.get(listAccountAssignments[1].Advertiser__c).TeamMemberRole, 'Account Team member Role not assigned');
        system.assertEquals(accountAssignmenRole, mapAccountTeamMembersByAccountId.get(listAccountAssignments[2].Advertiser__c).TeamMemberRole, 'Account Team member Role not assigned');
        
        //c)
        system.assertEquals(4, mapAccountSharesByAccountId.size(), 'Account Share were deleted or created unexpectedly after Seller Team Deactivation.');
        
        system.assertEquals(listAccounts[1].Id, mapAccountSharesByAccountId.get(listAccountAssignments[1].Advertiser__c).AccountId, 'Account share not assigned in to Account');
        system.assertEquals(listAccounts[2].Id, mapAccountSharesByAccountId.get(listAccountAssignments[2].Advertiser__c).AccountId, 'Account share not assigned in to Account');
        
        //d)
        system.assertEquals('Read', mapAccountSharesByAccountId.get(listAccounts[1].Id).AccountAccessLevel, 'Account access level is wrong');
        system.assertEquals('Read', mapAccountSharesByAccountId.get(listAccounts[2].Id).AccountAccessLevel, 'Account access level is wrong');

        //e)
        system.assertEquals(null, mapAccountTeamMembersByAccountId.get(listAccounts[0].Id), 'Account share not assigned in to Account');
        system.assertEquals(null, mapAccountTeamMembersByAccountId.get(listAccounts[3].Id), 'Account share not assigned in to Account');
        //f)
        system.assertNotEquals(null, mapAccountSharesByAccountId.get(listAccounts[0].Id), 'Account share not assigned in to Account');
        system.assertNotEquals(null, mapAccountSharesByAccountId.get(listAccounts[3].Id), 'Account share not assigned in to Account');
        
        //3
        mapAccountTeamMembersByAccountId = new Map<Id, AccountTeamMember>();
        for (AccountTeamMember objAcctTeamMember : [SELECT AccountId, UserId, TeamMemberRole FROM AccountTeamMember WHERE  CreatedDate = today]) {
            mapAccountTeamMembersByAccountId.put(objAcctTeamMember.AccountId, objAcctTeamMember);
        }

        mapAccountSharesByAccountId = new Map<Id, AccountShare>();
        for (AccountShare objAcctShare : [SELECT AccountId, AccountAccessLevel FROM AccountShare WHERE RowCause != 'Owner' AND LastModifiedDate = today]) {
            mapAccountSharesByAccountId.put(objAcctShare.AccountId, objAcctShare);
        }

        //a)
        system.assertEquals(2, mapAccountTeamMembersByAccountId.size(), 'Account Team Member were deleted or created unexpectedly after Seller Team Deactivation.');
        
        system.assertEquals(listAccounts[1].Id, mapAccountTeamMembersByAccountId.get(listAccountAssignments[1].Advertiser__c).AccountId, 'Account Team member not assigned');
            system.assertEquals(listUsers[0].id, mapAccountTeamMembersByAccountId.get(listAccountAssignments[1].Advertiser__c).UserId, 'User Account Team member not assigned');
        system.assertEquals(listAccounts[2].Id, mapAccountTeamMembersByAccountId.get(listAccountAssignments[2].Advertiser__c).AccountId, 'Account Team member not assigned');
            system.assertEquals(listUsers[0].id, mapAccountTeamMembersByAccountId.get(listAccountAssignments[2].Advertiser__c).UserId, 'User Account Team member not assigned');

        //b)
        system.assertEquals(accountAssignmenRole, mapAccountTeamMembersByAccountId.get(listAccountAssignments[1].Advertiser__c).TeamMemberRole, 'Account Team member Role not assigned');
        system.assertEquals(accountAssignmenRole, mapAccountTeamMembersByAccountId.get(listAccountAssignments[2].Advertiser__c).TeamMemberRole, 'Account Team member Role not assigned');
        
        //c)
        system.assertEquals(4, mapAccountSharesByAccountId.size(), 'Account Share were deleted or created unexpectedly after Seller Team Deactivation.');
        
        system.assertEquals(listAccounts[1].Id, mapAccountSharesByAccountId.get(listAccountAssignments[1].Advertiser__c).AccountId, 'Account share not assigned in to Account');
        system.assertEquals(listAccounts[2].Id, mapAccountSharesByAccountId.get(listAccountAssignments[2].Advertiser__c).AccountId, 'Account share not assigned in to Account');
        
        //d)
        system.assertEquals('Read', mapAccountSharesByAccountId.get(listAccounts[1].Id).AccountAccessLevel, 'Account access level is wrong');
        system.assertEquals('Read', mapAccountSharesByAccountId.get(listAccounts[2].Id).AccountAccessLevel, 'Account access level is wrong');

        //e)
        system.assertEquals(null, mapAccountTeamMembersByAccountId.get(listAccounts[0].Id), 'Account share not assigned in to Account');
        system.assertEquals(null, mapAccountTeamMembersByAccountId.get(listAccounts[3].Id), 'Account share not assigned in to Account');
        //f)
        system.assertNotEquals(null, mapAccountSharesByAccountId.get(listAccounts[0].Id), 'Account share not assigned in to Account');
        system.assertNotEquals(null, mapAccountSharesByAccountId.get(listAccounts[3].Id), 'Account share not assigned in to Account');

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
    }//testMixAcctAssign

    /**
    * The purpose of this unit test is to test the 1 RECORD behavior,
    * and verify that a single record produces the correct, expected result.
    * Scenario: Business Story + Configuration + invoke/call to run test: Insert.
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    * 1. Insert 1 Account Assignments: 
    *       - Set status to 'Assigned'. (Picklist value setup). Code should run on update
    *           and Account Team and Account Share should be removed when there are no other assignments for that user.
    *       - Advertiser__c is populated with an listAccounts[0].id
    *       - Account_Assigned_To__c is set to a listUsers[0].Id
    *       - Account_Assignment_Role__c is set to 'Test'. (Picklist value setup)
    * Expectations:   After update Account Team Member and Account Share should be deleted.
    *                 a) Account Team Member have one Account
    *                 b) Account Share for ListAccounts[0] and listUsers[0]
    *                        'None' on OpportunityAccessLevel
    *                        'Edit' on AccountAccessLevel
    *                        'Edit' on ContactAccessLevel        
    * --------------------------------------------------------------------------------------------------------------------------------------------------------------
    */
    static testmethod void testForCodeCoverage() {
        String testingMetodName = 'testForCodeCoverage';

        //CREATE TEST DATA
        numOfAccts = 1;
        CreateTestData();

        accountAssignmentAssignedTo = listUsers[0].id;
        accountAssignmentAdvertiser = listAccounts[0].id;
        Account_Assignment__c objAccountAssignment = generateAccountAssignment(accountAssignmentAdvertiser, accountAssignmentAssignedTo, accountAssignmenStatus, accountAssignmenRole, listStations[0].Id);
        objAccountAssignment.Account_Assignment_Role__c = 'Test';

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            insert objAccountAssignment;

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMetodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS
        list<AccountTeamMember> accountTeamMembersToAssert  =   [SELECT Id FROM AccountTeamMember WHERE  CreatedDate = today];
        AccountShare            accountSharesToAssert       =   [SELECT UserOrGroupId,
                                                                        OpportunityAccessLevel,
                                                                        AccountAccessLevel,
                                                                        ContactAccessLevel
                                                                 FROM AccountShare 
                                                                 WHERE AccountId = :listAccounts[0].id AND UserOrGroupId = :listUsers[0].Id LIMIT 1][0];
        //a)
        system.assertEquals(1,accountTeamMembersToAssert.size(),'Account Team Member were deleted or created unexpectedly after Seller Team Deactivation.');

        //b)
        system.assertEquals('None', accountSharesToAssert.OpportunityAccessLevel);
        system.assertEquals('Edit', accountSharesToAssert.AccountAccessLevel);
        system.assertEquals('Edit', accountSharesToAssert.ContactAccessLevel);

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMetodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMetodName + '() unit test: ' + Limits.getDMLRows());          
    }//testForCodeCoverage
}