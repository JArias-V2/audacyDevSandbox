trigger V2SAAccountTrigger on Account (before update, after insert, before delete, after delete) {
    // Initialize a list to hold accounts that need further processing
    List<Account> accountsToProcess = new List<Account>();

    // Loop through each account record that is being updated
    
    if(Trigger.isUpdate && Trigger.isBefore) {
        for(Account newAcc : Trigger.new) {
            // Fetch the corresponding old record from the trigger context
            Account oldAcc = Trigger.oldMap.get(newAcc.Id);
    
            // Check if there are changes in the specified fields
            if (newAcc.WOT_Advertiser_ID__c != oldAcc.WOT_Advertiser_ID__c ||
                newAcc.WOT_Advertiser_ID_Additional__c != oldAcc.WOT_Advertiser_ID_Additional__c ||
                newAcc.WOT_Agency_ID__c != oldAcc.WOT_Agency_ID__c) {
                // Add the account to the list if any of the specified fields have changed
                accountsToProcess.add(newAcc);
            }
        }

        // If there are accounts to process, call the handler class's method with the list
        if (!accountsToProcess.isEmpty()) {
            V2SAAccountHandler.handleBeforeUpdate(accountsToProcess, Trigger.oldMap);
        }
    } else if(Trigger.isInsert && Trigger.isAfter) {

        for(Account newAcc : Trigger.new) {
            if (newAcc.WOT_Advertiser_ID__c != null ||  newAcc.WOT_Advertiser_ID_Additional__c != null  || newAcc.WOT_Agency_ID__c != null ) {
                accountsToProcess.add(newAcc);
            }
        }

        V2SAAccountHandler.handleAfterInsert(accountsToProcess);
    } else if (Trigger.isDelete && Trigger.isBefore) {
        V2SAAccountHandler.handleBeforeDelete(Trigger.old, Trigger.oldMap);
    }
    else if (Trigger.isDelete && Trigger.isAfter) {
        for(Account oldAcc : Trigger.old) {
            if (!String.isEmpty(oldAcc.WOT_Advertiser_ID__c) || 
                !String.isEmpty(oldAcc.WOT_Advertiser_ID_Additional__c) || 
                !String.isEmpty(oldAcc.WOT_Agency_ID__c)) {
                // Add the account to the list if any of the specified fields have changed
                accountsToProcess.add(oldAcc);
            }
        }

        // If there are accounts to process, call the handler class's method with the list
        if (!accountsToProcess.isEmpty()) {
            V2SAAccountHandler.handleAfterDelete(accountsToProcess, Trigger.oldMap);
        }
    }
}