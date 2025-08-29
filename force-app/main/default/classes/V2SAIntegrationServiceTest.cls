@isTest
private class V2SAIntegrationServiceTest {

    // Mock class to simulate HTTP callouts
    class MockHttpResponseGenerator implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest request) {
            HttpResponse response = new HttpResponse();
            response.setHeader('Content-Type', 'application/json');
            if (request.getEndpoint().contains('token')) {
                response.setBody('{"access_token":"fake_access_token"}');
                response.setStatusCode(200);
            } else if (request.getEndpoint().contains('account_map')) {
                response.setBody('{"success":true, "message":"Integration successful"}');
                response.setStatusCode(200);
            } else {
                response.setBody('{"success":false, "message":"Integration failed"}');
                response.setStatusCode(400);
            }
            return response;
        }
    }

    @testSetup
    static void setup() {
        // Setup test data
        Account testAccount = new Account(
            Name = 'Test Account',
            BillingStreet = '123 Test Lane',
            BillingCity = 'Miami',
            BillingState = 'Florida',
            BillingPostalCode = '33132',
            BillingCountry = 'United States',
            WOT_Advertiser_ID__c = '524252',
            WOT_Agency_ID__c = '654321',
            WOT_Advertiser_ID_Additional__c = '123654'
        );
        insert testAccount;

        Advertiser_Direct_Agency_Account__c testCustomAccount = new Advertiser_Direct_Agency_Account__c(
            Name = 'Test Custom Account',
            Account__c = testAccount.Id,
            WideOrbit_Advertiser_Direct_ID__c = '234525'
        );
        insert testCustomAccount;
    }

    @isTest
    static void testSendAccountRecordsToIntegrationHub() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        // Include RecordTypeId in the SOQL query
        List<Account> accounts = [SELECT Id, Name, WOT_Advertiser_ID__c, WOT_Agency_ID__c, WOT_Advertiser_ID_Additional__c, RecordTypeId FROM Account];
        System.assertNotEquals(0, accounts.size(), 'Test data should include at least one Account record.');
        V2SAIntegrationService.sendRecordsToIntegrationHub(accounts);
        // Verify the async call was made
        System.assertEquals(1, Limits.getFutureCalls(), 'Expected one future call in the test execution');
        Test.stopTest();
    }

    @isTest
    static void testSendCustomAccountRecordsToIntegrationHub() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        // Retrieve test data with all necessary fields included in the SOQL query
        List<Advertiser_Direct_Agency_Account__c> customAccounts = [SELECT Id, Account__c, WideOrbit_Advertiser_Direct_ID__c FROM Advertiser_Direct_Agency_Account__c];
        System.assertNotEquals(0, customAccounts.size(), 'Test data should include at least one Custom Account record.');
        // Call the method under test
        V2SAIntegrationService.sendRecordsToIntegrationHub(customAccounts);
        // Verify the async call was made
        System.assertEquals(1, Limits.getFutureCalls(), 'Expected one future call in the test execution');
        Test.stopTest();
    }

    @isTest
    static void testBatchProcessing() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // Generate a list of test records greater than the batch size
        List<Account> accounts = new List<Account>();
        for(Integer i = 0; i < 50; i++) { 
            accounts.add(new Account(
                Name = 'Test Account ' + i,
                BillingStreet = '123 Test Lane',
                BillingCity = 'Miami',
                BillingState = 'Florida',
                BillingPostalCode = '33132',
                BillingCountry = 'United States'
                // Ensure to include any other fields your methods will access
            ));
        }
        insert accounts;
        // Call the method under test with a number of records that comply with the governor limits
        V2SAIntegrationService.sendRecordsToIntegrationHub(accounts);
        System.assertEquals(50, Limits.getFutureCalls(), 'Expected 50 future call in the test execution'); 
        Test.stopTest();
    }
}