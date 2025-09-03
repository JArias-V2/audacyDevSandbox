@isTest
private class V2SA_OpportunitySplitTriggerTest {

    @TestSetup
    static void makeData(){
        // Create Account
        Account acc = new Account(
            Name = 'Test Account',
            BillingStreet = '123 Test St',
            BillingCity = 'Testville',
            BillingState = 'California',
            BillingPostalCode = '90210'
        );
        insert acc;

        // Create Users for splits
        List<User> users = new List<User>();
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        for(Integer i=0; i<3; i++){
            users.add(new User(
                ProfileId = p.Id,
                LastName = 'testUser' + i,
                Email = 'testuser' + i + '@test.com',
                Username = 'testuser' + i + '@test.com' + System.currentTimeMillis(),
                CompanyName = 'test',
                Title = 'title',
                Alias = 'test' + i,
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US'
            ));
        }
        insert users;

        // Create Opportunity with Boostr Deal Id and two splits
        Opportunity oppWithBoostrId = new Opportunity(
            Name = 'Test Opp With Boostr',
            AccountId = acc.Id,
            StageName = 'Prospecting',
            CloseDate = Date.today().addMonths(1),
            Boostr_Deal_Id__c = 'DEAL-123'
        );
        insert oppWithBoostrId;
        
        // Add users to the Opportunity Team before creating splits.
        // All potential split owners must be on the team.
        List<OpportunityTeamMember> teamMembers1 = new List<OpportunityTeamMember>();
        teamMembers1.add(new OpportunityTeamMember(OpportunityId = oppWithBoostrId.Id, UserId = users[0].Id, TeamMemberRole = 'Account Manager'));
        teamMembers1.add(new OpportunityTeamMember(OpportunityId = oppWithBoostrId.Id, UserId = users[1].Id, TeamMemberRole = 'Account Manager'));
        insert teamMembers1;

        List<OpportunitySplit> splitsToInsert = new List<OpportunitySplit>();
        splitsToInsert.add(new OpportunitySplit(OpportunityId = oppWithBoostrId.Id, SplitOwnerId = users[0].Id, SplitPercentage = 50, SplitTypeId='1491G000000XZAWQA4'));
        splitsToInsert.add(new OpportunitySplit(OpportunityId = oppWithBoostrId.Id, SplitOwnerId = users[1].Id, SplitPercentage = 50, SplitTypeId='1491G000000XZAWQA4'));
        insert splitsToInsert;

        // Create another Opportunity without Boostr Deal Id
        Opportunity oppNoBoostrId = new Opportunity(
            Name = 'Test Opp No Boostr',
            AccountId = acc.Id,
            StageName = 'Prospecting',
            CloseDate = Date.today().addMonths(1)
        );
        insert oppNoBoostrId;

        // Add users to the Opportunity Team
        List<OpportunityTeamMember> teamMembers2 = new List<OpportunityTeamMember>();
        teamMembers2.add(new OpportunityTeamMember(OpportunityId = oppNoBoostrId.Id, UserId = users[0].Id, TeamMemberRole = 'Account Manager'));
        teamMembers2.add(new OpportunityTeamMember(OpportunityId = oppNoBoostrId.Id, UserId = users[1].Id, TeamMemberRole = 'Account Manager'));
        insert teamMembers2;

        insert new OpportunitySplit(OpportunityId = oppNoBoostrId.Id, SplitOwnerId = users[0].Id, SplitPercentage = 100, SplitTypeId='1491G000000XZAWQA4');
    }

    @isTest
    static void testSplitPercentageChangeSendsToBoostr() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Opportunity opp = [SELECT Id FROM Opportunity WHERE Boostr_Deal_Id__c != null LIMIT 1];
        List<OpportunitySplit> splitsToUpdate = [SELECT Id, SplitPercentage FROM OpportunitySplit WHERE OpportunityId = :opp.Id AND SplitPercentage != 0];
        
        Test.startTest();
        splitsToUpdate[0].SplitPercentage = 60;
        splitsToUpdate[1].SplitPercentage = 40;
        update splitsToUpdate;
        Test.stopTest();

        // Assert
        Integer queueableJobs = [SELECT count() FROM AsyncApexJob WHERE JobType = 'Queueable' AND ApexClass.Name = 'V2SA_SendDataToBoostrQueueable'];
        System.assertEquals(2, queueableJobs, 'Two queueable jobs should be enqueued for the two updated splits.');

        List<Integration_Log__c> logs = [SELECT Id, Succeeded__c, Output__c FROM Integration_Log__c WHERE Integration_Action__c = 'Send Opportunity Split'];
        System.assertEquals(2, logs.size(), 'Two integration logs should be created.');
        for(Integration_Log__c log : logs) {
            System.assertEquals(true, log.Succeeded__c, 'Integration log should be successful.');
        }
    }

    @isTest
    static void testNoRelevantChangeDoesNotSendToBoostr() {
        OpportunitySplit oppSplit = [SELECT Id FROM OpportunitySplit WHERE Opportunity.Boostr_Deal_Id__c != null LIMIT 1];
        
        Test.startTest();
        // This update does not change any of the monitored fields.
        // The V2SA_Util.needToRunTigger should prevent the handler from being called.
        update oppSplit;
        Test.stopTest();

        // Assert
        Integer queueableJobs = [SELECT count() FROM AsyncApexJob WHERE JobType = 'Queueable' AND ApexClass.Name = 'V2SA_SendDataToBoostrQueueable'];
        System.assertEquals(0, queueableJobs, 'No queueable jobs should be enqueued as no monitored fields were changed.');
    }

    @isTest
    static void testOppWithoutBoostrIdDoesNotSend() {
        List<OpportunitySplit> oppSplits = [SELECT Id, SplitPercentage FROM OpportunitySplit WHERE Opportunity.Boostr_Deal_Id__c = null];
        
        Test.startTest();
        oppSplits[0].SplitPercentage = 60;
        oppSplits[1].SplitPercentage = 40;
        update oppSplits;
        Test.stopTest();

        // Assert
        Integer queueableJobs = [SELECT count() FROM AsyncApexJob WHERE JobType = 'Queueable' AND ApexClass.Name = 'V2SA_SendDataToBoostrQueueable'];
        System.assertEquals(0, queueableJobs, 'No queueable job should have been enqueued for an Opp without a Boostr Deal ID.');
    }
    
    @isTest
    static void testBulkUpdate() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // Arrange
        Account acc = [SELECT Id FROM Account LIMIT 1];
        User u0 = [SELECT Id FROM User WHERE LastName = 'testUser0' LIMIT 1];
        User u1 = [SELECT Id FROM User WHERE LastName = 'testUser1' LIMIT 1];
        
        List<Opportunity> opps = new List<Opportunity>();
        for(Integer i=0; i<5; i++) {
            opps.add(new Opportunity(
                Name = 'Bulk Test Opp ' + i,
                AccountId = acc.Id,
                StageName = 'Prospecting',
                CloseDate = Date.today().addMonths(1),
                Boostr_Deal_Id__c = 'DEAL-BULK-' + i
            ));
        }
        insert opps;

        List<OpportunityTeamMember> teamMembers = new List<OpportunityTeamMember>();
        List<OpportunitySplit> splitsToInsert = new List<OpportunitySplit>();
        for(Opportunity o : opps) {
            // Add users who will be split owners to the opportunity team
            teamMembers.add(new OpportunityTeamMember(OpportunityId = o.Id, UserId = u0.Id, TeamMemberRole = 'Account Manager'));
            teamMembers.add(new OpportunityTeamMember(OpportunityId = o.Id, UserId = u1.Id, TeamMemberRole = 'Account Manager'));

            // Create two splits per opportunity to allow for percentage changes
            splitsToInsert.add(new OpportunitySplit(OpportunityId = o.Id, SplitOwnerId = u0.Id, SplitPercentage = 50, SplitTypeId='1491G000000XZAWQA4'));
            splitsToInsert.add(new OpportunitySplit(OpportunityId = o.Id, SplitOwnerId = u1.Id, SplitPercentage = 50, SplitTypeId='1491G000000XZAWQA4'));
        }
        insert teamMembers;
        insert splitsToInsert;

        // Query for the splits created in this test to make the test self-contained
        List<OpportunitySplit> splitsToUpdate = [SELECT Id, SplitPercentage, SplitOwnerId, OpportunityId FROM OpportunitySplit WHERE Id IN :splitsToInsert];
        // Change the percentages
        for(OpportunitySplit s : splitsToUpdate) {
            if (s.SplitOwnerId == u0.Id) {
                s.SplitPercentage = 60;
            } else if (s.SplitOwnerId == u1.Id) {
                s.SplitPercentage = 40;
            }
        }

        // Act
        Test.startTest();
        update splitsToUpdate;
        Test.stopTest();

        // Assert
        Integer queueableJobs = [SELECT count() FROM AsyncApexJob WHERE JobType = 'Queueable' AND ApexClass.Name = 'V2SA_SendDataToBoostrQueueable'];
        System.assertEquals(10, queueableJobs, 'A queueable job should be enqueued for each of the 10 updated splits.');
    }

    /**
     * @description Mock class for HTTP callouts. It returns a success response.
     */
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Create a fake response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"status":"success"}');
            res.setStatusCode(200);
            return res;
        }
    }
}