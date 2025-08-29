trigger V2SAAdvertiserDirectAgencyAccountTrigger on Advertiser_Direct_Agency_Account__c (before update, after insert, after delete) {
    if (Trigger.isBefore && Trigger.isUpdate) {
        List<Advertiser_Direct_Agency_Account__c> adasToProcess = new List<Advertiser_Direct_Agency_Account__c>();
        for (Advertiser_Direct_Agency_Account__c newAda : Trigger.new) {
            Advertiser_Direct_Agency_Account__c oldAda = Trigger.oldMap.get(newAda.Id);
            if (newAda.WideOrbit_Advertiser_Direct_ID__c != oldAda.WideOrbit_Advertiser_Direct_ID__c) {
                adasToProcess.add(newAda);
            }
        }
        if (!adasToProcess.isEmpty()) {
            V2SAAdvertiserDirectAgencyAccountHandler.handleBeforeUpdate(adasToProcess, Trigger.oldMap);
        }
    } else if (Trigger.isAfter && Trigger.isInsert) {
        // Logic for after insert
        List<Advertiser_Direct_Agency_Account__c> adasToProcess = new List<Advertiser_Direct_Agency_Account__c>();
        for (Advertiser_Direct_Agency_Account__c newAda : Trigger.new) {
            if (newAda.WideOrbit_Advertiser_Direct_ID__c != null) {
                adasToProcess.add(newAda);
            }
        }
        if (!adasToProcess.isEmpty()) {
            V2SAAdvertiserDirectAgencyAccountHandler.handleAfterInsert(adasToProcess);
        }
    } else if (Trigger.isAfter && Trigger.isDelete) {
        List<Advertiser_Direct_Agency_Account__c> adasToProcess = new List<Advertiser_Direct_Agency_Account__c>();
        for (Advertiser_Direct_Agency_Account__c oldAda : Trigger.old) {
            if (!String.isEmpty(oldAda.WideOrbit_Advertiser_Direct_ID__c)) {
                adasToProcess.add(oldAda);
            }
        }
        if (!adasToProcess.isEmpty()) {
            V2SAAdvertiserDirectAgencyAccountHandler.handleAfterDelete(adasToProcess, Trigger.oldMap);
        }
    }
}