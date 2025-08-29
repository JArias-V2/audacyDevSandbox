@isTest
private class V2SAAccountHandlerTest {
    // Mock class to simulate HTTP callouts
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest request) {
            HttpResponse response = new HttpResponse();
            response.setHeader('Content-Type', 'application/json');
            response.setBody('{"success":true}');
            response.setStatusCode(200);
            return response;
        }
    }

    @testSetup
    static void setup() {
        // Query for RecordType Ids
        RecordType advertiserRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Advertiser_Brand' LIMIT 1];
        
        // Create test data with initial field values
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < 5; i++) {
            Account acc = new Account(
                Name = 'Test Account ' + i,
                RecordTypeId = advertiserRecordType.Id,
                WOT_Advertiser_ID__c = '123456',
                WOT_Agency_ID__c = '654321',
                WOT_Advertiser_ID_Additional__c = '123654',
                BillingStreet = '123 Test Lane Suite ' + i,
                BillingCity = 'Miami',
                BillingState = 'Florida',
                BillingPostalCode = '33132',
                BillingCountry = 'United States'
            );
            accounts.add(acc);
        }
        insert accounts;
    }

    @isTest
    static void testHandleBeforeUpdate() {
        // Query for RecordType Ids (Optional based on your logic)
        RecordType advertiserRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Advertiser_Brand' LIMIT 1];

        // Create old map with initial data, including RecordTypeId
        Map<Id, Account> oldMap = new Map<Id, Account>();
        List<Account> initialAccounts = [SELECT Id, RecordTypeId, WOT_Advertiser_ID__c, WOT_Agency_ID__c, WOT_Advertiser_ID_Additional__c FROM Account];
        for (Account acc : initialAccounts) {
            oldMap.put(acc.Id, acc.clone());
        }

        // Modify some accounts in the newList
        List<Account> modifiedAccounts = [SELECT Id, RecordTypeId, WOT_Advertiser_ID__c, WOT_Agency_ID__c, WOT_Advertiser_ID_Additional__c FROM Account LIMIT 2];
        for (Account acc : modifiedAccounts) {
            acc.WOT_Advertiser_ID__c = '765343';
            acc.WOT_Agency_ID__c = '986745';
            acc.WOT_Advertiser_ID_Additional__c = '345876';
        }

        Test.startTest();
        V2SAAccountHandler.handleBeforeUpdate(modifiedAccounts, oldMap);
        System.assertEquals(2, Limits.getFutureCalls(), 'Two callout should be made if account fields are modified.');
        Test.stopTest();
    }

    @isTest
    static void testHandleBeforeUpdateTrigger() {

        // Modify some accounts in the newList
        List<Account> modifiedAccounts = [SELECT Id, RecordTypeId, WOT_Advertiser_ID__c, WOT_Agency_ID__c, WOT_Advertiser_ID_Additional__c FROM Account LIMIT 2];
        for (Integer i = 0; i < modifiedAccounts.size(); i++) {
            modifiedAccounts.get(i).WOT_Advertiser_ID__c = null;
            modifiedAccounts.get(i).WOT_Agency_ID__c = null;
            modifiedAccounts.get(i).WOT_Advertiser_ID_Additional__c = null;
        }
        update modifiedAccounts;
        
        List<Account> modifiedAccounts2 = [SELECT Id, RecordTypeId, WOT_Advertiser_ID__c, WOT_Agency_ID__c, WOT_Advertiser_ID_Additional__c FROM Account LIMIT 2];
        for (Integer i = 0; i < modifiedAccounts2.size(); i++) {
            modifiedAccounts2.get(i).WOT_Advertiser_ID__c = '1231432523';
            modifiedAccounts2.get(i).WOT_Agency_ID__c = '123124521';
            modifiedAccounts2.get(i).WOT_Advertiser_ID_Additional__c = '343535';
        }

        Test.startTest();
        update modifiedAccounts2;
        System.assertEquals(2, Limits.getFutureCalls(), 'Two callout should be made if account fields are modified.');
        Test.stopTest();
        
    }

    @isTest
    static void testHandleBeforeUpdate_NoChanges() {
        // Create old map with initial data
        Map<Id, Account> oldMap = new Map<Id, Account>();
        List<Account> initialAccounts = [SELECT Id, RecordTypeId, WOT_Advertiser_ID__c, WOT_Agency_ID__c, WOT_Advertiser_ID_Additional__c FROM Account];
        for (Account acc : initialAccounts) {
            oldMap.put(acc.Id, acc.clone());
        }

        // Pass same accounts in the newList (no changes)
        List<Account> accounts = [SELECT Id, RecordTypeId, WOT_Advertiser_ID__c, WOT_Agency_ID__c, WOT_Advertiser_ID_Additional__c FROM Account LIMIT 2];

        Test.startTest();
        V2SAAccountHandler.handleBeforeUpdate(accounts, oldMap);
        System.assertEquals(0, Limits.getFutureCalls(), 'No callout should be made if no account fields are modified.');
        Test.stopTest();

    }

    @isTest
    static void testHandleAfterDelete() {
        // Query for RecordType Ids (Optional based on your logic)
        RecordType advertiserRecordType = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'Advertiser_Brand' LIMIT 1];

        // Create old map with initial data, including RecordTypeId
        Map<Id, Account> oldMap = new Map<Id, Account>();
        List<Account> initialAccounts = [SELECT Id, RecordTypeId, WOT_Advertiser_ID__c, WOT_Agency_ID__c, WOT_Advertiser_ID_Additional__c FROM Account];
        for (Account acc : initialAccounts) {
            oldMap.put(acc.Id, acc.clone());
        }

        // Modify some accounts in the newList
        List<Account> modifiedAccounts = [SELECT Id, RecordTypeId, WOT_Advertiser_ID__c, WOT_Agency_ID__c, WOT_Advertiser_ID_Additional__c FROM Account LIMIT 2];
        for (Account acc : modifiedAccounts) {
            acc.WOT_Advertiser_ID__c = '765343';
            acc.WOT_Agency_ID__c = '986745';
            acc.WOT_Advertiser_ID_Additional__c = '345876';
        }

        Test.startTest();
        V2SAAccountHandler.handleAfterDelete(modifiedAccounts, oldMap);
        System.assertEquals(2, Limits.getFutureCalls(), 'Two callout should be made if account fields are modified.');
        Test.stopTest();
    }

    @isTest
    static void testHandleAfterDeleteTrigger() {

        // Modify some accounts in the newList
        List<Account> modifiedAccounts = [SELECT Id, RecordTypeId, WOT_Advertiser_ID__c, WOT_Agency_ID__c, WOT_Advertiser_ID_Additional__c FROM Account LIMIT 2];
        for (Integer i = 0; i < modifiedAccounts.size(); i++) {
            modifiedAccounts.get(i).WOT_Advertiser_ID__c = null;
            modifiedAccounts.get(i).WOT_Agency_ID__c = null;
            modifiedAccounts.get(i).WOT_Advertiser_ID_Additional__c = null;
        }
        update modifiedAccounts;
        
        List<Account> modifiedAccounts2 = [SELECT Id, RecordTypeId, WOT_Advertiser_ID__c, WOT_Agency_ID__c, WOT_Advertiser_ID_Additional__c FROM Account LIMIT 2];
        for (Integer i = 0; i < modifiedAccounts2.size(); i++) {
            modifiedAccounts2.get(i).WOT_Advertiser_ID__c = '1231432523';
            modifiedAccounts2.get(i).WOT_Agency_ID__c = '123124521';
            modifiedAccounts2.get(i).WOT_Advertiser_ID_Additional__c = '343535';
        }
        update modifiedAccounts2;

        List<Account> modifiedAccounts3 = [SELECT Id, RecordTypeId, WOT_Advertiser_ID__c, WOT_Agency_ID__c, WOT_Advertiser_ID_Additional__c FROM Account LIMIT 2];

        Test.startTest();
        delete modifiedAccounts3;
        System.assertEquals(2, Limits.getFutureCalls(), 'Three callout should be made if account fields are modified.');
        Test.stopTest();
        
    }

    @isTest
    static void testSendRecordsToIntegrationHub() {
        // Set mock callout
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // Create test data if needed
        List<Account> accounts = new List<Account>{
            new Account(Name = 'Test Account 1'),
            new Account(Name = 'Test Account 2')
        };

        Test.startTest();
        V2SAIntegrationService.sendRecordsToIntegrationHub(accounts);
        System.assertEquals(2, Limits.getFutureCalls(), 'Two callout should have been made.');
        Test.stopTest();

    }
}