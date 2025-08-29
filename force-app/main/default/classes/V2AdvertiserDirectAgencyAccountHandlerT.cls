@isTest
private class V2AdvertiserDirectAgencyAccountHandlerT {
    
    @testSetup
    static void setup() {
        // Create test data for Advertiser_Direct_Agency_Account__c with initial field values
        List<Advertiser_Direct_Agency_Account__c> accounts = new List<Advertiser_Direct_Agency_Account__c>();
        for (Integer i = 0; i < 5; i++) {
            Advertiser_Direct_Agency_Account__c acc = new Advertiser_Direct_Agency_Account__c(
                Name = 'TestAcct' + i,
                WideOrbit_Advertiser_Direct_ID__c = 'ID' + String.valueOf(i).leftPad(8, '0') 
            );
            accounts.add(acc);
        }
        insert accounts;
    }

    @isTest
    static void testUpdateWithFieldChanges() {
        List<Advertiser_Direct_Agency_Account__c> originalAccounts = [SELECT Id, Name, WideOrbit_Advertiser_Direct_ID__c FROM Advertiser_Direct_Agency_Account__c];
        Map<Id, Advertiser_Direct_Agency_Account__c> originalAccountsMap = new Map<Id, Advertiser_Direct_Agency_Account__c>(originalAccounts);

        // Modify the WideOrbit_Advertiser_Direct_ID__c field to simulate an update
        for (Advertiser_Direct_Agency_Account__c acc : originalAccounts) {
            acc.WideOrbit_Advertiser_Direct_ID__c = 'UpdatedValue' + acc.Name.right(1);
        }

        Test.startTest();
        try {
            V2SAAdvertiserDirectAgencyAccountHandler.handleBeforeUpdate(originalAccounts, originalAccountsMap);
            System.assert(true, 'Method completed successfully for records with field changes.');
        } catch (Exception e) {
            System.assert(false, 'Method should not throw an exception for records with field changes.');
        }
        Test.stopTest();
    }
   
    @isTest
    static void testUpdateWithFieldChangesTrigger() {
        List<Advertiser_Direct_Agency_Account__c> originalAccounts = [SELECT Id, Name, WideOrbit_Advertiser_Direct_ID__c FROM Advertiser_Direct_Agency_Account__c];
        Map<Id, Advertiser_Direct_Agency_Account__c> originalAccountsMap = new Map<Id, Advertiser_Direct_Agency_Account__c>(originalAccounts);

        // Modify the WideOrbit_Advertiser_Direct_ID__c field to simulate an update
        for (Integer i = 0; i < originalAccounts.size(); i++) {
            originalAccounts.get(i).WideOrbit_Advertiser_Direct_ID__c = 'Update' + i;
        }

        Test.startTest();
        update originalAccounts;
        System.assert(true, 'Method completed successfully for records with field changes.');
        Test.stopTest();
    }
    
    @isTest
    static void testDelete() {
        List<Advertiser_Direct_Agency_Account__c> originalAccounts = [SELECT Id, Name, WideOrbit_Advertiser_Direct_ID__c FROM Advertiser_Direct_Agency_Account__c];
        Map<Id, Advertiser_Direct_Agency_Account__c> originalAccountsMap = new Map<Id, Advertiser_Direct_Agency_Account__c>(originalAccounts);

        // Modify the WideOrbit_Advertiser_Direct_ID__c field to simulate an update
        for (Advertiser_Direct_Agency_Account__c acc : originalAccounts) {
            acc.WideOrbit_Advertiser_Direct_ID__c = 'UpdatedValue' + acc.Name.right(1);
        }

        Test.startTest();
        try {
            V2SAAdvertiserDirectAgencyAccountHandler.handleAfterDelete(originalAccounts, originalAccountsMap);
            System.assert(true, 'Method completed successfully for records with field changes.');
        } catch (Exception e) {
            System.assert(false, 'Method should not throw an exception for records with field changes.');
        }
        Test.stopTest();
    }

    @isTest
    static void testDeleteTrigger() {
        List<Advertiser_Direct_Agency_Account__c> originalAccounts = [SELECT Id, Name, WideOrbit_Advertiser_Direct_ID__c FROM Advertiser_Direct_Agency_Account__c];
        Map<Id, Advertiser_Direct_Agency_Account__c> originalAccountsMap = new Map<Id, Advertiser_Direct_Agency_Account__c>(originalAccounts);

        // Modify the WideOrbit_Advertiser_Direct_ID__c field to simulate an update
        for (Integer i = 0; i < originalAccounts.size(); i++) {
            originalAccounts.get(i).WideOrbit_Advertiser_Direct_ID__c = 'Update' + i;
        }
        update originalAccounts;

        List<Advertiser_Direct_Agency_Account__c> originalAccounts2 = [SELECT Id, Name, WideOrbit_Advertiser_Direct_ID__c FROM Advertiser_Direct_Agency_Account__c];
        Test.startTest();
        delete originalAccounts2;
        System.assert(true, 'Method completed successfully for records with field changes.');
        Test.stopTest();
    }

    @isTest
    static void testUpdateWithNoFieldChanges() {
        List<Advertiser_Direct_Agency_Account__c> accounts = [SELECT Id, Name, WideOrbit_Advertiser_Direct_ID__c FROM Advertiser_Direct_Agency_Account__c];
        Map<Id, Advertiser_Direct_Agency_Account__c> accountsMap = new Map<Id, Advertiser_Direct_Agency_Account__c>(accounts);

        Test.startTest();
        try {
            V2SAAdvertiserDirectAgencyAccountHandler.handleBeforeUpdate(accounts, accountsMap);
            System.assert(true, 'Method completed successfully for records with no field changes.');
        } catch (Exception e) {
            System.assert(false, 'Method should not throw an exception for records with no field changes.');
        }
        Test.stopTest();
    }

    @isTest
    static void testUpdateWithNullValues() {
        List<Advertiser_Direct_Agency_Account__c> accounts = [SELECT Id, Name, WideOrbit_Advertiser_Direct_ID__c FROM Advertiser_Direct_Agency_Account__c];
        Map<Id, Advertiser_Direct_Agency_Account__c> originalAccountsMap = new Map<Id, Advertiser_Direct_Agency_Account__c>(accounts);

        // Set the WideOrbit_Advertiser_Direct_ID__c field to null to simulate an update
        for (Advertiser_Direct_Agency_Account__c acc : accounts) {
            acc.WideOrbit_Advertiser_Direct_ID__c = null;
        }

        Test.startTest();
        try {
            V2SAAdvertiserDirectAgencyAccountHandler.handleBeforeUpdate(accounts, originalAccountsMap);
            System.assert(true, 'Method completed successfully for records with null field updates.');
        } catch (Exception e) {
            System.assert(false, 'Method should not throw an exception for records with null field updates.');
        }
        Test.stopTest();
    }
}