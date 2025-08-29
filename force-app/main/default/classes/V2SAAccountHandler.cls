public class V2SAAccountHandler {
    private static final Map<String, Schema.SObjectField> fieldMap = Schema.SObjectType.Account.fields.getMap();
    private static final Set<String> updateableFields = getUpdateableFields();

    // Method to be called from the Account trigger after insert
    public static void handleAfterInsert(List<Account> newList) {
        for (Account newAccount : newList) {
            V2SAIntegrationService.sendRecordsToIntegrationHub(new List<Account>{newAccount});
        }
    }

    // Method to be called from the Account trigger before update
    public static void handleBeforeUpdate(List<Account> newList, Map<Id, Account> oldMap) {
        Set<Id> accountIds = new Set<Id>();

        // Loop through each account in the newList to check for changes in the specified fields
        for (Account newAccount : newList) {
            Account oldAccount = oldMap.get(newAccount.Id);

            // Check if any of the specified fields have changed
            if (hasRelevantFieldChanged(newAccount, oldAccount)) {
                // Process the account individually while maintaining bulkification
                V2SAIntegrationService.sendRecordsToIntegrationHub(new List<Account>{newAccount});

                if(haveAllFieldsBeenCleared(newAccount)){
                    accountIds.add(newAccount.Id);
                }
            }
        }

        List<Advertiser_Direct_Agency_Account__c> adaList = [SELECT Id, WideOrbit_Advertiser_Direct_ID__c FROM Advertiser_Direct_Agency_Account__c WHERE Account__c IN :accountIds];
        Map<Id, Advertiser_Direct_Agency_Account__c> adaMap = new Map<Id, Advertiser_Direct_Agency_Account__c>();

        for(Advertiser_Direct_Agency_Account__c ada : adaList) {
            Advertiser_Direct_Agency_Account__c updatedADA = new Advertiser_Direct_Agency_Account__c();
            updatedADA.Id = ada.Id;
            updatedADA.WideOrbit_Advertiser_Direct_ID__c = '';

            adaMap.put(updatedADA.Id, updatedADA);
        }

        if(adaMap.values().size() > 0) {
            update adaMap.values();
        }
    }

    private static Boolean haveAllFieldsBeenCleared(Account newAccount) {
        return String.isEmpty(newAccount.WOT_Advertiser_ID__c) && String.isEmpty(newAccount.WOT_Agency_ID__c);
    }

    // Method to check if any relevant field has changed
    private static Boolean hasRelevantFieldChanged(Account newAccount, Account oldAccount) {
        return isFieldChanged(newAccount.WOT_Advertiser_ID__c, oldAccount.WOT_Advertiser_ID__c) ||
               isFieldChanged(newAccount.WOT_Advertiser_ID_Additional__c, oldAccount.WOT_Advertiser_ID_Additional__c) ||
               isFieldChanged(newAccount.WOT_Agency_ID__c, oldAccount.WOT_Agency_ID__c);
    }

    public static void handleAfterDelete(List<Account> oldList, Map<Id, Account> oldMap) {
        for (Account oldAccount : oldList) {
            Account newAccount = cloneAccount(oldAccount);
            newAccount.WOT_Advertiser_ID__c = '';
            newAccount.WOT_Advertiser_ID_Additional__c = '';
            newAccount.WOT_Agency_ID__c = '';

            // Check if any of the specified fields have changed
            if (hasRelevantFieldChanged(newAccount, oldAccount)) {
                V2SAIntegrationService.sendRecordsToIntegrationHub(new List<Account>{newAccount});
            }
        }
    }

    public static void handleBeforeDelete(List<Account> oldList, Map<Id, Account> oldMap) {
        delete [SELECT Id FROM Advertiser_Direct_Agency_Account__c WHERE Account__c IN :oldMap.keySet()];
    }

    // Helper method to check if a field has changed
    private static Boolean isFieldChanged(String newValue, String oldValue) {
        return newValue != oldValue;
    }
    
    private static Set<String> getUpdateableFields() {
        Set<String> fields = new Set<String>();
        for (String fieldName : fieldMap.keySet()) {
            if (fieldMap.get(fieldName).getDescribe().isUpdateable()) {
                fields.add(fieldName);
            }
        }
        return fields;
    }
    
    public static Account cloneAccount(Account originalAccount) {
        Account clonedAccount = new Account(Id=originalAccount.Id);
        
        for (String fieldName : updateableFields) {
            Object fieldValue;

            try {
                fieldValue = originalAccount.get(fieldName);
            } catch (SObjectException e) {
                fieldValue = null;
            }

            if (fieldValue != null) {
                clonedAccount.put(fieldName, fieldValue);
            }
        }
        
        return clonedAccount;
    }
}