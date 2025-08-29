public class V2SAAdvertiserDirectAgencyAccountHandler {
    private static final Map<String, Schema.SObjectField> fieldMap = Schema.SObjectType.Advertiser_Direct_Agency_Account__c.fields.getMap();
    private static final Set<String> updateableFields = getUpdateableFields();

    // Method to be called from the trigger before update
    public static void handleBeforeUpdate(List<Advertiser_Direct_Agency_Account__c> newList, Map<Id, Advertiser_Direct_Agency_Account__c> oldMap) {
        for (Advertiser_Direct_Agency_Account__c newAccount : newList) {
            Advertiser_Direct_Agency_Account__c oldAccount = oldMap.get(newAccount.Id);

            // Check if the WideOrbit_Advertiser_Direct_ID__c field has changed and is not null
            if (isFieldChanged(newAccount.WideOrbit_Advertiser_Direct_ID__c, oldAccount.WideOrbit_Advertiser_Direct_ID__c)) {
                // Send the record to the integration service
                V2SAIntegrationService.sendRecordsToIntegrationHub(new List<Advertiser_Direct_Agency_Account__c>{newAccount});
            }
        }
    }

    // Method to be called from the trigger after insert
    public static void handleAfterInsert(List<Advertiser_Direct_Agency_Account__c> newList) {
        for (Advertiser_Direct_Agency_Account__c newAccount : newList) {
            // Check if the WideOrbit_Advertiser_Direct_ID__c is not null
            if (String.isNotEmpty(newAccount.WideOrbit_Advertiser_Direct_ID__c)) {
                // Send the record to the integration service
                V2SAIntegrationService.sendRecordsToIntegrationHub(new List<Advertiser_Direct_Agency_Account__c>{newAccount});
            }
        }
    }

    public static void handleAfterDelete(List<Advertiser_Direct_Agency_Account__c> oldList, Map<Id, Advertiser_Direct_Agency_Account__c> oldMap) {
        for (Advertiser_Direct_Agency_Account__c oldADA : oldList) {
            Advertiser_Direct_Agency_Account__c newADA = cloneADA(oldADA);
            newADA.WideOrbit_Advertiser_Direct_ID__c = '';

            V2SAIntegrationService.sendRecordsToIntegrationHub(new List<Advertiser_Direct_Agency_Account__c>{newADA});
        }
    }

    // Helper method to check if a field has changed and the new value is not null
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
    
    public static Advertiser_Direct_Agency_Account__c cloneADA(Advertiser_Direct_Agency_Account__c originalADA) {
        Advertiser_Direct_Agency_Account__c clonedADA = new Advertiser_Direct_Agency_Account__c(Id=originalADA.Id);
        
        for (String fieldName : updateableFields) {
            Object fieldValue;

            try {
                fieldValue = originalADA.get(fieldName);
            } catch (SObjectException e) {
                fieldValue = null;
            }

            if (fieldValue != null) {
                clonedADA.put(fieldName, fieldValue);
            }
        }
        
        return clonedADA;
    }
}