public class V2SA_TargetCompQuota_TriggerHelper {

    public static void beforeInsert(List<Compensation_Target_Comp_And_Quota__c> objects) {
        // Initialize the Sets to have only the distinct values for each of the filters for the deduplication.
        Set<Id> aeList = new Set<Id>();
        Set<Id> marketList = new Set<Id>();
        Set<String> monthList = new Set<String>();
        Set<String> yearList = new Set<String>();
        
        // Create a Map to store the count of how many records will exist with the same combination of AE, Market, Month, and Year
        Map<String, Integer> uniqueIdTargetQuota = new Map<String, Integer>();
        
        // Populate the Sets with all the unique values from the records that were just inserted
        for(Compensation_Target_Comp_And_Quota__c target : objects) {
            String uniqueIdentifier = String.valueOf(target.Account_Executive__c) + String.valueOf(target.Market__c) 
                + String.valueOf(target.Month_Of_Quota__c) + String.valueOf(target.Year_Of_Quota__c);
            
            if(!aeList.contains(target.Account_Executive__c))
                aeList.add(target.Account_Executive__c);
            
            if(!marketList.contains(target.Market__c))
                marketList.add(target.Market__c);
            
            if(!monthList.contains(target.Month_Of_Quota__c))
                monthList.add(target.Month_Of_Quota__c);
            
            if(!yearList.contains(target.Year_Of_Quota__c))
                yearList.add(target.Year_Of_Quota__c);
            
            // Count every record by the uniqueIdentifier (AE, Market, Month, and Year)
            if(!uniqueIdTargetQuota.containsKey(uniqueIdentifier))
                uniqueIdTargetQuota.put(uniqueIdentifier, 1);
            else
                uniqueIdTargetQuota.put(uniqueIdentifier, uniqueIdTargetQuota.get(uniqueIdentifier) + 1);
        }
        
        // Obtain all the existing records with matching AEs, Markets, Months, and Years as the ones that were inserted
        List<Compensation_Target_Comp_And_Quota__c> compQuotaList = [SELECT Id, Account_Executive__c, Market__c, Month_Of_Quota__c, Year_Of_Quota__c 
                                                                     FROM Compensation_Target_Comp_And_Quota__c
                                                                     WHERE Account_Executive__c IN :aeList
                                                                     AND Market__c IN :marketList
                                                                     AND Month_Of_Quota__c IN :monthList
                                                                     AND Year_Of_Quota__c IN :yearList];
        
        // Go through all the found existing records
        for(Compensation_Target_Comp_And_Quota__c target : compQuotaList) {
            String uniqueIdentifier = String.valueOf(target.Account_Executive__c) + String.valueOf(target.Market__c) 
                + String.valueOf(target.Month_Of_Quota__c) + String.valueOf(target.Year_Of_Quota__c);
          
            // Count every record by the uniqueIdentifier (AE, Market, Month, and Year)
            if(!uniqueIdTargetQuota.containsKey(uniqueIdentifier))
                uniqueIdTargetQuota.put(uniqueIdentifier, 1);
            else
                uniqueIdTargetQuota.put(uniqueIdentifier, uniqueIdTargetQuota.get(uniqueIdentifier) + 1);
        }
        
        // Go through the Trigger.new list of records that were just inserted to validate duplications and perform field updates
        for(Compensation_Target_Comp_And_Quota__c target : objects) {
            target.Quota_Date__c = calculateQuotaDate(target.Month_Of_Quota__c, target.Year_Of_Quota__c);
           
             String uniqueIdentifier = String.valueOf(target.Account_Executive__c) + String.valueOf(target.Market__c) 
                + String.valueOf(target.Month_Of_Quota__c) + String.valueOf(target.Year_Of_Quota__c);
            
            if(uniqueIdTargetQuota.containsKey(uniqueIdentifier)) {
                Integer targetCount = uniqueIdTargetQuota.get(uniqueIdentifier);
                
                if(targetCount > 1)
                    target.addError('There is already a Compensation: Target Comp & Quota record having the same AE, Market, and Month of Quota, therefore cannot be saved.');
            }
        }
    }
    
    public static void beforeUpdate(List<Compensation_Target_Comp_And_Quota__c> objects) { 
        // Initialize the Sets to have only the distinct values for each of the filters for the deduplication.
        Set<Id> aeList = new Set<Id>();
        Set<Id> marketList = new Set<Id>();
        Set<String> monthList = new Set<String>();
        Set<String> yearList = new Set<String>();
        Set<Id> idList = new Set<Id>();
        
        // Create a Map to store the count of how many records will exist with the same combination of AE, Market, Month, and Year
        Map<String, Integer> uniqueIdTargetQuota = new Map<String, Integer>();

        // Populate the Sets with all the unique values from the records that were just updated        
        for(Compensation_Target_Comp_And_Quota__c target : objects) {
            String uniqueIdentifier = String.valueOf(target.Account_Executive__c) + String.valueOf(target.Market__c) 
                + String.valueOf(target.Month_Of_Quota__c) + String.valueOf(target.Year_Of_Quota__c);
            
            if(!aeList.contains(target.Account_Executive__c))
                aeList.add(target.Account_Executive__c);
            
            if(!marketList.contains(target.Market__c))
                marketList.add(target.Market__c);
            
            if(!monthList.contains(target.Month_Of_Quota__c))
                monthList.add(target.Month_Of_Quota__c);
            
            if(!yearList.contains(target.Year_Of_Quota__c))
                yearList.add(target.Year_Of_Quota__c);
            
            if(!idList.contains(target.Id))
                idList.add(target.Id);
            
            // Count every record by the uniqueIdentifier (AE, Market, Month, and Year)
            if(!uniqueIdTargetQuota.containsKey(uniqueIdentifier))
                uniqueIdTargetQuota.put(uniqueIdentifier, 1);
            else
                uniqueIdTargetQuota.put(uniqueIdentifier, uniqueIdTargetQuota.get(uniqueIdentifier) + 1);
        }
        
        // Obtain all the existing records with matching AEs, Markets, Months, and Years as the ones that were updated.
        // Excluding all the actual records that were updated.
        List<Compensation_Target_Comp_And_Quota__c> compQuotaList = [SELECT Id, Account_Executive__c, Market__c, Month_Of_Quota__c, Year_Of_Quota__c 
                                                                     FROM Compensation_Target_Comp_And_Quota__c
                                                                     WHERE Account_Executive__c IN :aeList
                                                                     AND Market__c IN :marketList
                                                                     AND Month_Of_Quota__c IN :monthList
                                                                     AND Year_Of_Quota__c IN :yearList
                                                                     AND Id NOT IN :idList];

        // Go through all the found existing records        
        for(Compensation_Target_Comp_And_Quota__c target : compQuotaList) {
            String uniqueIdentifier = String.valueOf(target.Account_Executive__c) + String.valueOf(target.Market__c) 
                + String.valueOf(target.Month_Of_Quota__c) + String.valueOf(target.Year_Of_Quota__c);
            
            // Count every record by the uniqueIdentifier (AE, Market, Month, and Year)
            if(!uniqueIdTargetQuota.containsKey(uniqueIdentifier))
                uniqueIdTargetQuota.put(uniqueIdentifier, 1);
            else
                uniqueIdTargetQuota.put(uniqueIdentifier, uniqueIdTargetQuota.get(uniqueIdentifier) + 1);
        }
        
        // Go through the Trigger.new list of records that were just inserted to validate duplications and perform field updates
        for(Compensation_Target_Comp_And_Quota__c target : objects) {            
            target.Quota_Date__c = calculateQuotaDate(target.Month_Of_Quota__c, target.Year_Of_Quota__c);
            
             String uniqueIdentifier = String.valueOf(target.Account_Executive__c) + String.valueOf(target.Market__c) 
                + String.valueOf(target.Month_Of_Quota__c) + String.valueOf(target.Year_Of_Quota__c);
            
            if(uniqueIdTargetQuota.containsKey(uniqueIdentifier)) {
                Integer targetCount = uniqueIdTargetQuota.get(uniqueIdentifier);
                
                if(targetCount > 1)
                    target.addError('There is already a Compensation: Target Comp & Quota record having the same AE, Market, and Month of Quota, therefore cannot be saved.');
            }
        }
    }
    
    public static void afterInsert(List<Compensation_Target_Comp_And_Quota__c> objects) {
        updateMonthlyRateAcrossQuotas(objects);
    }
    
    public static void afterUpdate(List<Compensation_Target_Comp_And_Quota__c> objects) {
        updateMonthlyRateAcrossQuotas(objects);
    }
    
    private static void updateMonthlyRateAcrossQuotas(List<Compensation_Target_Comp_And_Quota__c> objects) {
        // Initialize the Sets to have only the distinct values for each of the filters for the deduplication.
        Map<Id, Compensation_Target_Comp_And_Quota__c> toUpdate = new Map<Id, Compensation_Target_Comp_And_Quota__c>();
        Set<Id> aeList = new Set<Id>();
        Set<String> monthList = new Set<String>();
        Set<String> yearList = new Set<String>();
        Set<Id> idList = new Set<Id>();
        
        // Create a Map to house only one percentage per unique identifier in the records (AE, Month, and Year)
        Map<String, Decimal> uniqueIdTargetQuota = new Map<String, Decimal>();
        Map<String, Date> uniqueIdHireDate = new Map<String, Date>();
        Map<String, Date> uniqueIdTerminationDate = new Map<String, Date>();
        
        // Populate the Sets with all the unique values from the records that were just inserted or updated 
        for(Compensation_Target_Comp_And_Quota__c target : objects) {
            String uniqueIdentifier = String.valueOf(target.Account_Executive__c) + String.valueOf(target.Month_Of_Quota__c) 
                + String.valueOf(target.Year_Of_Quota__c);
            
            uniqueIdTargetQuota.put(uniqueIdentifier, target.Monthly_Commission_Rate__c);
            uniqueIdHireDate.put(uniqueIdentifier, target.Hire_Date__c);
            uniqueIdTerminationDate.put(uniqueIdentifier, target.Termination_Date__c);                        
            
            if(!aeList.contains(target.Account_Executive__c))
                aeList.add(target.Account_Executive__c);
            
            if(!monthList.contains(target.Month_Of_Quota__c))
                monthList.add(target.Month_Of_Quota__c);
            
            if(!yearList.contains(target.Year_Of_Quota__c))
                yearList.add(target.Year_Of_Quota__c);
            
            if(!idList.contains(target.Id))
                idList.add(target.Id);
        }
        
        // Obtain all other records with matching AE, Month, and Year to perform the update of the Commission Rate.
        List<Compensation_Target_Comp_And_Quota__c> compQuotaList = [SELECT Id, Account_Executive__c, Market__c, Month_Of_Quota__c, Year_Of_Quota__c, Monthly_Commission_Rate__c, Hire_Date__c,Termination_Date__c  
                                                                     FROM Compensation_Target_Comp_And_Quota__c
                                                                     WHERE Account_Executive__c IN :aeList
                                                                     AND Month_Of_Quota__c IN :monthList
                                                                     AND Year_Of_Quota__c IN :yearList
                                                                     AND Id NOT IN :idList];
        
        
        // Go through the Trigger.new list of records that were just inserted/updated to determine which records must be updated to match the rate
        for(Compensation_Target_Comp_And_Quota__c target : compQuotaList) {    
            String uniqueIdentifier = String.valueOf(target.Account_Executive__c) + String.valueOf(target.Month_Of_Quota__c) 
                + String.valueOf(target.Year_Of_Quota__c);
            
            if(uniqueIdTargetQuota.containsKey(uniqueIdentifier)) {
                // Check whether the target has a different Commission Rate before updating.
                if(target.Monthly_Commission_Rate__c != uniqueIdTargetQuota.get(uniqueIdentifier)) {
                    target.Monthly_Commission_Rate__c = uniqueIdTargetQuota.get(uniqueIdentifier);
                    toUpdate.put(target.Id, target);                    
                }
                // Check whether the target has a different Hire Date before updating.
                if(target.Hire_Date__c != uniqueIdHireDate.get(uniqueIdentifier)) {
                    target.Hire_Date__c = uniqueIdHireDate.get(uniqueIdentifier);
                    toUpdate.put(target.Id, target);                    
                }
                 // Check whether the target has a different Termination Date before updating.
                if(target.Termination_Date__c != uniqueIdTerminationDate.get(uniqueIdentifier)) {
                    target.Termination_Date__c = uniqueIdTerminationDate.get(uniqueIdentifier);
                    toUpdate.put(target.Id, target);                    
                }
            }
        }
        
        // Update all records together to match all Commission Rates with the same AE, Month, and Year
        if(toUpdate.values().size() > 0)
            update toUpdate.values();
    }
    
    private static Date calculateQuotaDate(String month, String year) {
        Date toReturn = null;
        switch on month {
                when 'January' {    
                    toReturn = Date.newInstance(Integer.valueOf(year), 1, 1);
                }   
                when 'February' {   
                    toReturn = Date.newInstance(Integer.valueOf(year), 2, 1);
                }
                when 'March' {  
                    toReturn = Date.newInstance(Integer.valueOf(year), 3, 1);
                }
                when 'April' {  
                    toReturn = Date.newInstance(Integer.valueOf(year), 4, 1);
                }
                when 'May' {    
                    toReturn = Date.newInstance(Integer.valueOf(year), 5, 1);
                }
                when 'June' {   
                    toReturn = Date.newInstance(Integer.valueOf(year), 6, 1);
                }
                when 'July' {   
                    toReturn = Date.newInstance(Integer.valueOf(year), 7, 1);
                }
                when 'August' { 
                    toReturn = Date.newInstance(Integer.valueOf(year), 8, 1);
                }
                when 'September' {  
                    toReturn = Date.newInstance(Integer.valueOf(year), 9, 1);
                }
                when 'October' {    
                    toReturn = Date.newInstance(Integer.valueOf(year), 10, 1);
                }
                when 'November' {   
                    toReturn = Date.newInstance(Integer.valueOf(year), 11, 1);
                }
                when 'December' {   
                    toReturn = Date.newInstance(Integer.valueOf(year), 12, 1);
                }
            }
        
        return toReturn;
    }
    
}