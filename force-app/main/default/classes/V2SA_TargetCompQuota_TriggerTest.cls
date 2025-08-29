@isTest
public class V2SA_TargetCompQuota_TriggerTest {
    @testSetup
    public static void insertData() {
        User u1 = [SELECT Id FROM USER LIMIT 1];
        
        Market__c m1 = new Market__c();
        m1.Name = 'East Coast';
        m1.Status__c = 'Active';
        m1.Market_Manager__c = u1.Id;
        m1.Regional_Controller__c = u1.Id;
        insert m1;   
        
        Market__c m2 = new Market__c();
        m2.Name = 'Midwest';
        m2.Status__c = 'Active';
        m2.Market_Manager__c = u1.Id;
        m2.Regional_Controller__c = u1.Id;
        insert m2; 
        
        Market__c m3 = new Market__c();
        m3.Name = 'West Coast';
        m3.Status__c = 'Active';
        m3.Market_Manager__c = u1.Id;
        m3.Regional_Controller__c = u1.Id;
        insert m3;
    }
    
    @isTest
    public static void TargetCompQuota_MonthlyRate_SingleInsert() { 
        User u1 = [SELECT Id FROM USER LIMIT 1];
        List<Market__c> marketList = [SELECT Id FROM Market__c];
        Integer marketSize = marketList.size();
        
        Compensation_Target_Comp_And_Quota__c c1 = new Compensation_Target_Comp_And_Quota__c();
        c1.Account_Executive__c = u1.Id;
        c1.Market__c = marketList.get(marketSize > 1 ? marketSize - 1 : 0).Id;
        c1.Month_Of_Quota__c = 'September';
        c1.Year_Of_Quota__c = '2022';
        c1.Self_Generated_New_Business_Quota__c = 20;
        c1.New_Business_Quota__c = 20;
        c1.Renewal_Business_Quota__c = 20;
		c1.Monthly_Commission_Rate__c = 3.25;   
        
        insert c1; 
        
        Compensation_Target_Comp_And_Quota__c c2 = new Compensation_Target_Comp_And_Quota__c();
        c2.Account_Executive__c = u1.Id;
        c2.Market__c = marketList.get(marketSize > 2 ? marketSize - 2 : 0).Id;
        c2.Month_Of_Quota__c = 'September';
        c2.Year_Of_Quota__c = '2022';
        c2.Self_Generated_New_Business_Quota__c = 20;
        c2.New_Business_Quota__c = 20;
        c2.Renewal_Business_Quota__c = 20;
		c2.Monthly_Commission_Rate__c = 5;   
        
        insert c2;
        
        Compensation_Target_Comp_And_Quota__c result = [SELECT Monthly_Commission_Rate__c FROM Compensation_Target_Comp_And_Quota__c WHERE Id = :c1.Id];
        System.assertEquals(5, result.Monthly_Commission_Rate__c, 'Monthly Commission Rate wasn\'t updated correctly');
    }
        
    @isTest
    public static void TargetCompQuota_SingleUpdate() { 
        User u1 = [SELECT Id FROM USER LIMIT 1];
        List<Market__c> marketList = [SELECT Id FROM Market__c];
        Integer marketSize = marketList.size();
        
        Compensation_Target_Comp_And_Quota__c c1 = new Compensation_Target_Comp_And_Quota__c();
        c1.Account_Executive__c = u1.Id;
        c1.Market__c = marketList.get(marketSize > 1 ? marketSize - 1 : 0).Id;
        c1.Month_Of_Quota__c = 'September';
        c1.Year_Of_Quota__c = '2022';
        c1.Self_Generated_New_Business_Quota__c = 20;
        c1.New_Business_Quota__c = 20;
        c1.Renewal_Business_Quota__c = 20;
		c1.Monthly_Commission_Rate__c = 3.25;
        c1.Hire_Date__c = Date.newInstance(2022,9,9);
        c1.Termination_Date__c = Date.newInstance(2022,9,16);
        
        insert c1; 
        
        Compensation_Target_Comp_And_Quota__c c2 = new Compensation_Target_Comp_And_Quota__c();
        c2.Account_Executive__c = u1.Id;
        c2.Market__c = marketList.get(marketSize > 2 ? marketSize - 2 : 0).Id;
        c2.Month_Of_Quota__c = 'September';
        c2.Year_Of_Quota__c = '2022';
        c2.Self_Generated_New_Business_Quota__c = 20;
        c2.New_Business_Quota__c = 20;
        c2.Renewal_Business_Quota__c = 20;
		c2.Monthly_Commission_Rate__c = 3.25;
        c2.Hire_Date__c = Date.newInstance(2022,9,9);
        c2.Termination_Date__c = Date.newInstance(2022,9,16);
        
        insert c2;
        
        c2.Monthly_Commission_Rate__c = 5;
        c2.Hire_Date__c = Date.newInstance(2022,9,23);
        c2.Termination_Date__c = Date.newInstance(2022,9,24);
        update c2;
        
        Compensation_Target_Comp_And_Quota__c result = [SELECT Monthly_Commission_Rate__c, Hire_Date__c, Termination_Date__c FROM Compensation_Target_Comp_And_Quota__c WHERE Id = :c1.Id];
        System.assertEquals(5, result.Monthly_Commission_Rate__c, 'Monthly Commission Rate was not updated correctly');
        System.assertEquals(Date.newInstance(2022,9,23), result.Hire_Date__c, 'Hire Date was not updated correctly');
        System.assertEquals(Date.newInstance(2022,9,24), result.Termination_Date__c, 'Termination Date was not updated correctly');
    }
    
    @isTest
    public static void TargetCompQuota_MonthlyRate_BulkInsert() { 
        User u1 = [SELECT Id FROM USER LIMIT 1];
        List<Market__c> marketList = [SELECT Id FROM Market__c];
        List<String> monthList = new List<String>{'January', 'February', 'March', 'April','May', 'June', 'July', 'August', 'October', 'November', 'December'};
        List<Compensation_Target_Comp_And_Quota__c> quotaList = new List<Compensation_Target_Comp_And_Quota__c>();
        
		Schema.DescribeFieldResult fieldResult = Compensation_Target_Comp_And_Quota__c.Year_Of_Quota__c .getDescribe();
		List<Schema.PicklistEntry> yearList = fieldResult.getPicklistValues();
        
        for(Integer marketIndex = 0; marketIndex < marketList.size(); marketIndex++) {
            for(Integer monthIndex = 0; monthIndex < monthList.size(); monthIndex++) {
                for(Integer yearIndex = 0; yearIndex < yearList.size(); yearIndex++) {
                    Compensation_Target_Comp_And_Quota__c c1 = new Compensation_Target_Comp_And_Quota__c();
                    c1.Account_Executive__c = u1.Id;
                    c1.Market__c = marketList.get(marketIndex).Id;
                    c1.Month_Of_Quota__c = monthList.get(monthIndex);
                    c1.Year_Of_Quota__c = yearList.get(yearIndex).getLabel();
                    c1.Self_Generated_New_Business_Quota__c = 20;
                    c1.New_Business_Quota__c = 20;
                    c1.Renewal_Business_Quota__c = 20;
                    c1.Monthly_Commission_Rate__c = 3.25 + marketIndex;
                    
                    quotaList.add(c1);
                }
            }
        }
        
        insert quotaList;
        
        Map<String, Decimal> previousMonthlyRate = new Map<String, Decimal>();
        List<Compensation_Target_Comp_And_Quota__c> result = [SELECT Account_Executive__c, Month_Of_Quota__c, Year_Of_Quota__c, Monthly_Commission_Rate__c FROM Compensation_Target_Comp_And_Quota__c];
        for(Compensation_Target_Comp_And_Quota__c target : result) {
            String uniqueId = String.valueOf(target.Account_Executive__c) + String.valueOf(target.Month_Of_Quota__c) + String.valueOf(target.Year_Of_Quota__c);
            if(previousMonthlyRate.containsKey(uniqueId)) {
                System.assertEquals(previousMonthlyRate.get(uniqueId), target.Monthly_Commission_Rate__c, 'Monthly Commission Rate wasn\'t updated correctly');
            } else
                previousMonthlyRate.put(uniqueId, target.Monthly_Commission_Rate__c);
        }
        
    }
    
    @isTest
    public static void TargetCompQuota_MonthlyRate_BulkUpdate() { 
        User u1 = [SELECT Id FROM USER LIMIT 1];
        List<Market__c> marketList = [SELECT Id FROM Market__c];
        List<String> monthList = new List<String>{'January', 'February', 'March', 'April','May', 'June', 'July', 'August', 'October', 'November', 'December'};
        List<Compensation_Target_Comp_And_Quota__c> quotaList = new List<Compensation_Target_Comp_And_Quota__c>();
        
		Schema.DescribeFieldResult fieldResult = Compensation_Target_Comp_And_Quota__c.Year_Of_Quota__c .getDescribe();
		List<Schema.PicklistEntry> yearList = fieldResult.getPicklistValues();
        
        for(Integer marketIndex = 0; marketIndex < marketList.size(); marketIndex++) {
            for(Integer monthIndex = 0; monthIndex < monthList.size(); monthIndex++) {
                for(Integer yearIndex = 0; yearIndex < yearList.size(); yearIndex++) {
                    Compensation_Target_Comp_And_Quota__c c1 = new Compensation_Target_Comp_And_Quota__c();
                    c1.Account_Executive__c = u1.Id;
                    c1.Market__c = marketList.get(marketIndex).Id;
                    c1.Month_Of_Quota__c = monthList.get(monthIndex);
                    c1.Year_Of_Quota__c = yearList.get(yearIndex).getLabel();
                    c1.Self_Generated_New_Business_Quota__c = 20;
                    c1.New_Business_Quota__c = 20;
                    c1.Renewal_Business_Quota__c = 20;
                    c1.Monthly_Commission_Rate__c = 3.25 + marketIndex;
                    
                    quotaList.add(c1);
                }
            }
        }
        
        insert quotaList;
        for(Compensation_Target_Comp_And_Quota__c target : quotaList) {
            target.Monthly_Commission_Rate__c = (Decimal) ((1/target.Monthly_Commission_Rate__c) + Math.random());
        }
        
        update quotaList;
        
        Map<String, Decimal> previousMonthlyRate = new Map<String, Decimal>();
        List<Compensation_Target_Comp_And_Quota__c> result = [SELECT Account_Executive__c, Month_Of_Quota__c, Year_Of_Quota__c, Monthly_Commission_Rate__c FROM Compensation_Target_Comp_And_Quota__c];
        for(Compensation_Target_Comp_And_Quota__c target : result) {
            String uniqueId = String.valueOf(target.Account_Executive__c) + String.valueOf(target.Month_Of_Quota__c) + String.valueOf(target.Year_Of_Quota__c);
            if(previousMonthlyRate.containsKey(uniqueId)) {
                System.assertEquals(previousMonthlyRate.get(uniqueId), target.Monthly_Commission_Rate__c, 'Monthly Commission Rate wasn\'t updated correctly');
            } else
                previousMonthlyRate.put(uniqueId, target.Monthly_Commission_Rate__c);
        }
        
    }
    
    @isTest
    public static void TargetCompQuota_QuotaDate_SingleInsert() {
        User u1 = [SELECT Id FROM USER LIMIT 1];
        List<Market__c> marketList = [SELECT Id FROM Market__c];
        Integer marketSize = marketList.size();
        
        Compensation_Target_Comp_And_Quota__c c1 = new Compensation_Target_Comp_And_Quota__c();
        c1.Account_Executive__c = u1.Id;
        c1.Market__c = marketList.get(marketSize > 1 ? marketSize - 1 : 0).Id;
        c1.Month_Of_Quota__c = 'September';
        c1.Year_Of_Quota__c = '2022';
        c1.Self_Generated_New_Business_Quota__c = 20;
        c1.New_Business_Quota__c = 20;
        c1.Renewal_Business_Quota__c = 20;
		c1.Monthly_Commission_Rate__c = 3.25;   
        
        insert c1; 
        
        Compensation_Target_Comp_And_Quota__c result = [SELECT Quota_Date__c FROM Compensation_Target_Comp_And_Quota__c WHERE Id = :c1.Id];
        System.assertEquals(Date.newInstance(2022, 9, 1), result.Quota_Date__c, 'Quota Date wasn\'t set properly');        
    }
    
    @isTest
    public static void TargetCompQuota_QuotaDate_SingleUpdate() {
        User u1 = [SELECT Id FROM USER LIMIT 1];
        List<Market__c> marketList = [SELECT Id FROM Market__c];
        Integer marketSize = marketList.size();
        
        Compensation_Target_Comp_And_Quota__c c1 = new Compensation_Target_Comp_And_Quota__c();
        c1.Account_Executive__c = u1.Id;
        c1.Market__c = marketList.get(marketSize > 1 ? marketSize - 1 : 0).Id;
        c1.Month_Of_Quota__c = 'September';
        c1.Year_Of_Quota__c = '2022';
        c1.Self_Generated_New_Business_Quota__c = 20;
        c1.New_Business_Quota__c = 20;
        c1.Renewal_Business_Quota__c = 20;
		c1.Monthly_Commission_Rate__c = 3.25;   
        
        insert c1; 
        
        c1.Month_Of_Quota__c = 'July';
        update c1;
        
        Compensation_Target_Comp_And_Quota__c result = [SELECT Quota_Date__c FROM Compensation_Target_Comp_And_Quota__c WHERE Id = :c1.Id];
        System.assertEquals(Date.newInstance(2022, 7, 1), result.Quota_Date__c, 'Quota Date wasn\'t set properly');        
    }

	@isTest
    public static void TargetCompQuota_Duplicate_SingleInsert() {
        User u1 = [SELECT Id FROM USER LIMIT 1];
        List<Market__c> marketList = [SELECT Id FROM Market__c];
        Integer marketSize = marketList.size();
        
        Compensation_Target_Comp_And_Quota__c c1 = new Compensation_Target_Comp_And_Quota__c();
        c1.Account_Executive__c = u1.Id;
        c1.Market__c = marketList.get(0).Id;
        c1.Month_Of_Quota__c = 'September';
        c1.Year_Of_Quota__c = '2022';
        c1.Self_Generated_New_Business_Quota__c = 20;
        c1.New_Business_Quota__c = 20;
        c1.Renewal_Business_Quota__c = 20;
		c1.Monthly_Commission_Rate__c = 3.25;   
        
        insert c1; 
        
        Compensation_Target_Comp_And_Quota__c c2 = new Compensation_Target_Comp_And_Quota__c();
        c2.Account_Executive__c = u1.Id;
        c2.Market__c = marketList.get(0).Id;
        c2.Month_Of_Quota__c = 'September';
        c2.Year_Of_Quota__c = '2022';
        c2.Self_Generated_New_Business_Quota__c = 20;
        c2.New_Business_Quota__c = 20;
        c2.Renewal_Business_Quota__c = 20;
		c2.Monthly_Commission_Rate__c = 5;   
        
        Database.SaveResult saveResult = Database.insert(c2, false);
        System.assert(saveResult.getErrors().size() > 0, 'Duplication Check is not working properly');        
    }
    
    @isTest
    public static void TargetCompQuota_Duplicate_SingleUpdate() {
        User u1 = [SELECT Id FROM USER LIMIT 1];
        List<Market__c> marketList = [SELECT Id FROM Market__c];
        Integer marketSize = marketList.size();
        
        Compensation_Target_Comp_And_Quota__c c1 = new Compensation_Target_Comp_And_Quota__c();
        c1.Account_Executive__c = u1.Id;
        c1.Market__c = marketList.get(0).Id;
        c1.Month_Of_Quota__c = 'September';
        c1.Year_Of_Quota__c = '2022';
        c1.Self_Generated_New_Business_Quota__c = 20;
        c1.New_Business_Quota__c = 20;
        c1.Renewal_Business_Quota__c = 20;
		c1.Monthly_Commission_Rate__c = 3.25;   
        
        insert c1; 
        
        Compensation_Target_Comp_And_Quota__c c2 = new Compensation_Target_Comp_And_Quota__c();
        c2.Account_Executive__c = u1.Id;
        c2.Market__c = marketList.get(0).Id;
        c2.Month_Of_Quota__c = 'August';
        c2.Year_Of_Quota__c = '2022';
        c2.Self_Generated_New_Business_Quota__c = 20;
        c2.New_Business_Quota__c = 20;
        c2.Renewal_Business_Quota__c = 20;
		c2.Monthly_Commission_Rate__c = 5;  
        
        insert c2; 
        c2.Month_Of_Quota__c = 'September';
        
        Database.SaveResult saveResult = Database.update(c2, false);
        System.assert(saveResult.getErrors().size() > 0, 'Duplication Check is not working properly');        
    }
    
    @isTest
    public static void TargetCompQuota_Duplicate_BulkInsert() {
        
        User u1 = [SELECT Id FROM USER LIMIT 1];
        List<Market__c> marketList = [SELECT Id FROM Market__c];
        List<String> monthList = new List<String>{'January', 'February', 'March', 'April','May', 'June', 'July', 'August', 'October', 'November', 'December'};
        List<Compensation_Target_Comp_And_Quota__c> quotaList = new List<Compensation_Target_Comp_And_Quota__c>();
        
		Schema.DescribeFieldResult fieldResult = Compensation_Target_Comp_And_Quota__c.Year_Of_Quota__c .getDescribe();
		List<Schema.PicklistEntry> yearList = fieldResult.getPicklistValues();
        
        for(Integer marketIndex = 0; marketIndex < marketList.size(); marketIndex++) {
            for(Integer monthIndex = 0; monthIndex < monthList.size(); monthIndex++) {
                for(Integer quotaCopy = 0; quotaCopy < 6; quotaCopy++) {
                    Compensation_Target_Comp_And_Quota__c c1 = new Compensation_Target_Comp_And_Quota__c();
                    c1.Account_Executive__c = u1.Id;
                    c1.Market__c = marketList.get(marketIndex).Id;
                    c1.Month_Of_Quota__c = monthList.get(monthIndex);
                    c1.Year_Of_Quota__c = yearList.get(0).getLabel();
                    c1.Self_Generated_New_Business_Quota__c = 20;
                    c1.New_Business_Quota__c = 20;
                    c1.Renewal_Business_Quota__c = 20;
                    c1.Monthly_Commission_Rate__c = 3.25 + marketIndex;
                    
                    quotaList.add(c1);
                }
            }
        }
        
        Database.SaveResult[] saveResult = Database.insert(quotaList, false);
        Integer errors = 0;
        for(Database.SaveResult save : saveResult) {
            errors += save.getErrors().size();
            
        }
        
        System.assert(errors > 0, 'Duplication Check is not working properly'); 
    }
    
    @isTest
    public static void TargetCompQuota_Duplicate_BulkUpdate() {
        
        User u1 = [SELECT Id FROM USER LIMIT 1];
        List<Market__c> marketList = [SELECT Id FROM Market__c];
        List<String> monthList = new List<String>{'January', 'February', 'March', 'April','May', 'June', 'July', 'August', 'October', 'November', 'December'};
        List<Compensation_Target_Comp_And_Quota__c> quotaList = new List<Compensation_Target_Comp_And_Quota__c>();
        
		Schema.DescribeFieldResult fieldResult = Compensation_Target_Comp_And_Quota__c.Year_Of_Quota__c .getDescribe();
		List<Schema.PicklistEntry> yearList = fieldResult.getPicklistValues();
        
        for(Integer marketIndex = 0; marketIndex < marketList.size(); marketIndex++) {
            for(Integer monthIndex = 0; monthIndex < monthList.size(); monthIndex++) {
                for(Integer yearIndex = 0; yearIndex < yearList.size(); yearIndex++) {
                    Compensation_Target_Comp_And_Quota__c c1 = new Compensation_Target_Comp_And_Quota__c();
                    c1.Account_Executive__c = u1.Id;
                    c1.Market__c = marketList.get(marketIndex).Id;
                    c1.Month_Of_Quota__c = monthList.get(monthIndex);
                    c1.Year_Of_Quota__c = yearList.get(yearIndex).getLabel();
                    c1.Self_Generated_New_Business_Quota__c = 20;
                    c1.New_Business_Quota__c = 20;
                    c1.Renewal_Business_Quota__c = 20;
                    c1.Monthly_Commission_Rate__c = 3.25 + marketIndex;
                    
                    quotaList.add(c1);
                }
            }
        }
        
        insert quotaList;
        for(Compensation_Target_Comp_And_Quota__c target : quotaList)
            target.Month_Of_Quota__c = 'January';        
        
        Database.SaveResult[] saveResult = Database.update(quotaList, false);
        Integer errors = 0;
        for(Database.SaveResult save : saveResult) {
            errors += save.getErrors().size();
            
        }
        
        System.assert(errors > 0, 'Duplication Check is not working properly'); 
    }
}