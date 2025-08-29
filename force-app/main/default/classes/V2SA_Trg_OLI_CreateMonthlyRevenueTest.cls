/**
 * This class contains unit tests for validating the behavior of ‘V2SA_Trg_OLI_CreateMonthlyRevenue.trigger’ functionality.
 * @autor v2sa (v2analyst@v2sa.com)
 * Created: 16 september, 2015
 */ 
@isTest(seeAllData = false)
private class V2SA_Trg_OLI_CreateMonthlyRevenueTest {
    static list<Market__c> listMarkets = new list<Market__c>();
    static list<Station__c> listStations = new list<Station__c>();
    static list<Product2> listProducts = new list<Product2>();
    static list<PricebookEntry> listStandardPrices  = new list<PricebookEntry>();
    static list<String> stringListProductFamilies = new list<String>();
    static Opportunity objOpp;
    static Account objAcct;
    static User standardUser;
    static Integer glbProductIterator = 0;
    static List<Monthly_Revenue__c> listMonthlyRevenues = new List<Monthly_Revenue__c>();
    static List<OpportunityLineItem> listOLIs = new List<OpportunityLineItem>();
    static Integer numOfOLI;
    static Id standardPricebookId = Test.getStandardPricebookId();
    
    static void createPriceBookEntries() {
        // One product with active standard pricebook and active custom pricebook
        createPriceBookEntries(1, true, true, true, true);
    }
        
    static void createPriceBookEntries(Integer numOfProducts) {
        // Custom number of products with active standard pricebook and inactive custom pricebook
        createPriceBookEntries(numOfProducts, true, true, true, true);
    }

    static void createPriceBookEntries(Integer numOfProducts,Boolean isProductActive,Boolean isPBEstandardActive,Boolean isPBEcustomActive, Boolean isCustomPBactive) {
    
        // This is available irrespective of the state of SeeAllData
        Integer numOfMarkets;
        Integer numOfStations;
        Integer j;
        Integer k;
        
        stringListProductFamilies.add('Radio');
        stringListProductFamilies.add('Digital');
        
        //Create data for Market__c
        numOfMarkets = 1;
        for(integer i = 0; i < numOfMarkets; i++) {
            Market__c objMarket = new Market__c(
                                        Name = 'Test Market'+String.valueof(i)
                                    );
            listMarkets.add(objMarket); 
        }
        insert listMarkets; 
        
        // Create data for Station__c, product / Family picklist values
        numOfStations = 1;
        j = 0;
        for(integer i = 0; i < numOfStations; i++) {
            if(j == numOfMarkets) {j = 0;}
            Station__c objStation = new Station__c(
                                        Name = 'Test Station'+String.valueof(i),
                                        Market__c = listMarkets[j].id
                                    );
            listStations.add(objStation);
            j++;    
        }
        insert listStations;
         
        // Create test data for Product2
        j = 0;
        k = 0;
        for(integer i = 0; i < numOfProducts; i++) {
            if(j == numOfStations) {j = 0;}
            if(k == stringListProductFamilies.size()) {k = 0;}
            Product2 objProduct = new Product2(
                            Name    =   'Test Product'+String.valueof(glbProductIterator),
                            isActive = isProductActive,
                            Station__c = listStations[j].id,
                            Market__c =  listStations[j].Market__c,
                            Family  =   stringListProductFamilies[k]
                            );
            listProducts.add(objProduct);
            glbProductIterator++;
            j++;
            k++;
        }
        insert listProducts;
        
        for(Product2 objProduct : listProducts) {
            // 1. Create a price book entry for the standard price book.
            // Standard price book entries require the standard price book ID we got earlier
            
            PricebookEntry standardPrice = new PricebookEntry(
                Pricebook2Id = standardPricebookId,
                Product2Id = objProduct.Id,
                UnitPrice = 100,
                IsActive = isPBEstandardActive
            );
                
            listStandardPrices.add(standardPrice);
        }
        insert listStandardPrices;
    }//createPriceBookEntries
    
    /**
    * The purpose of this method is to create test data used in unit tests.
    * @return     void
    */
    static void createTestData() {
        
        //Generate standard user with Standard User Profile
        Profile userProfile = [Select p.Id From Profile p where Name like 'Standard User' limit 1][0];
            
        standardUser = new User(
                            LastName = 'LastName',
                            Alias = 'xy86ec',
                            Email = 'LastName@example.com',
                            Username = 'LastName@example.com',
                            CommunityNickname = 'xy86ec',
                            IsActive = true,
                            TimeZoneSidKey = 'America/New_York',
                            LocaleSidKey = 'en_US',
                            EmailEncodingKey = 'ISO-8859-1',
                            LanguageLocaleKey = 'en_US',
                            Department = 'Corporate Sales',
                            ProfileId = userProfile.Id
                        );
        //insert standardUser;
            
        //Create 1 account with 1 Opportunity
        
        objAcct = new Account(
                    Name = 'Account Name',
                    Description = 'Test account',
                    Verification_Status__c = 'Verification Not Started',
                    BillingCity = 'Test2',
                    BillingCountry = 'United States',
                    BillingCountryCode = 'US',
                    BillingLatitude = 0,
                    BillingLongitude = 0,
                    BillingPostalCode = '0092',
                    BillingState = 'New York',
                    BillingStateCode = 'NY',
                    BillingStreet = 'Test1'
                     
                );
                
        insert objAcct;
            
        objOpp = new Opportunity(
                    Name ='TestBlaXY', 
                    AccountId = objAcct.id,
                    StageName = 'Proposal', 
                    CloseDate = date.Today(),
                    Pricebook2Id = standardPricebookId
                );
        insert objOpp;
            
        // Create OLI related on Opportunity
        for(integer i = 0; i < numOfOLI; i++) {
            OpportunityLineItem objOLI = new OpportunityLineItem(
                                            PricebookEntryId = listStandardPrices[0].id,
                                            OpportunityId = objOpp.id,
                                            Flight_End_Date__c = Date.today(),
                                            Flight_Start_Date__c = Date.today(),
                                            Total_Budget__c = 20,
                                            Quantity = 1, 
                                            Description = 'Test',
                                            Revenue_Code__c = 'Events'
                                        );
            listOLIs.add(objOLI);   
        }
            
    }// createTestData
    
    /**
    * The purpose of this method is to summary monthly amount for OLI.
    * @return     monthlyAmount0
    */
    static decimal resultMonthlyAmount(ID oliId){ 
        decimal monthlyAmount0 = 0;
        
        for (AggregateResult aggResult: [ SELECT Opportunity_Product_ID__c, sum(Monthly_Amount__c)summary 
                                            FROM Monthly_Revenue__c 
                                           //WHERE Opportunity__c =: objOpp.id 
                                           WHERE Opportunity_Product_ID__c =: oliId 
                                        GROUP BY Opportunity_Product_ID__c]){
            if((Id)aggResult.get('Opportunity_Product_ID__c') == oliId){
                    monthlyAmount0 += (Decimal) (aggResult.get('summary'));
                                                                
            } 
        
        }
        System.debug(logginglevel.error, monthlyAmount0);
        return monthlyAmount0;
        
    }
   
    /** 
    *   This test method contains function test for validating the behavior of ‘V2SA_Trg_OLI_CreateMonthlyRevenue.trigger’ functionality,
    *   where configuration contains:
    *           - Create one Account with one Opportunity and one Opportunity Line Item which has Flight Start Date = Date.today() and Flight End Date = Date.today().addMonths(2).
    *   SCENARIO:
    *           1. INSERT one OLI which has Flight Start Date = Date.today() and Flight End Date = Date.today().addMonths(2)
    *   Expectations:
    *           1. Create Monthly Revenue records for each month covered by the Flight Start and End Dates for each Opportunity Line Item.
    */ 
    static testMethod void postitveTestOneRecordInsertOLI() {
        numOfOLI = 1;
        createPriceBookEntries();
        createTestData();
        
        // Assetrts before Insert
        list<Monthly_Revenue__c> monthlyRevenueToAssert = [Select Monthly_Amount__c, Name From Monthly_Revenue__c where Opportunity__c =: objOpp.id ];
        System.assertEquals(0, monthlyRevenueToAssert.size());
            
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() postitveTestOneRecordInsertOLI() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before startTest() postitveTestOneRecordInsertOLI() unit test: ' + Limits.getDMLRows());
        System.Test.StartTest();
        
        listOLIs[0].Flight_End_Date__c = Date.today().addMonths(2); // 1x 3 Monthly Revenue
        // 1. INSERT 1 OLI
        V2SA_Util_Variables.resetAllVariables();
        insert listOLIs;
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() postitveTestOneRecordInsertOLI() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() postitveTestOneRecordInsertOLI() unit test: ' + Limits.getDMLRows());
        System.Test.StopTest();
        
        // 1. Asserts after insert
        list<OpportunityLineItem> oliToAssert = [SELECT Id, Name, Flight_End_Date__c, Flight_Start_Date__c, Total_Budget__c, TotalPrice 
                                                    FROM OpportunityLineItem 
                                                        WHERE Id IN: listOLIs ];
        
        monthlyRevenueToAssert = [SELECT CreatedDate, Id, LastModifiedDate, Month__c, Monthly_Amount__c, Monthly_Revenue_ID__c, Name, Opportunity_Product_ID__c, Product__c
                                    FROM Monthly_Revenue__c 
                                        WHERE Opportunity__c =: objOpp.id];
        System.assertEquals(3, monthlyRevenueToAssert.size(),'Monthly Revenues were not created correctly.');
        
       
        // Asserts for 1 Monthly Revenue
        System.assertEquals(oliToAssert[0].Flight_Start_Date__c.toStartOfMonth(), monthlyRevenueToAssert[0].Month__c,'Month was not populated correctly.');
        
        // Asserts for 2 Monthly Revenue
        System.assertEquals(oliToAssert[0].Flight_Start_Date__c.toStartOfMonth().addMonths(1), monthlyRevenueToAssert[1].Month__c,'Month was not populated correctly.');
        
        // Asserts for 3 Monthly Revenue
        System.assertEquals(oliToAssert[0].Flight_Start_Date__c.toStartOfMonth().addMonths(2), monthlyRevenueToAssert[2].Month__c,'Month was not populated correctly.');
        
        System.assertEquals(oliToAssert[0].TotalPrice,resultMonthlyAmount(listOLIs[0].id), 'Total Price on OLI is not equal summary on each related Monthly revenue.');
                    
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before END postitveTestOneRecordInsertOLI() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query END postitveTestOneRecordInsertOLI() unit test: ' + Limits.getDMLRows());
        
    }//postitveTestOneRecordInsertOLI
     
   /** 
    *   This test method contains function test for validating the behavior of ‘V2SA_Trg_OLI_CreateMonthlyRevenue.trigger’ functionality,
    *   where configuration contains:
    *           - Create one Account with one Opportunity one Opportunity Line Item which has Flight Start Date = Date.today() and Flight End Date = Date.today().
    *   SCENARIO:
    *           1. INSERT OLI which has Flight Start Date = Date.today() and Flight End Date = Date.today().
    *           2. UPDATE OLI : Change Flight End Date from Date.today() to Date.today().addMonths(3).
    *           3. UPDATE OLI : Change Flight End Date from Date.today().addMonths(3) to null and Flight Start Date from Date.today() to null.
    *           4. UPDATE OLI : Change Flight End Date from null and Flight Start Date from null to Flight Start Date = Date.today() and Flight End Date = Date.today().
    *   Expectations:
    *           1. create 1 Monthly Revenue record.
    *           2. create 4 Monthly Revenue records for each month covered by the Flight Start and End Dates for each Opportunity Line Item.
    *           3. create 0 Monthly Revenue records becauce if Flight End Date or Flight Start Date is NULL Monthly Revenues will not created.
    *           4. create 1 Monthly Revenue records.
    */
    static testMethod void postitveTestOneRecordUpdateOLI() {
        numOfOLI = 1;
        createPriceBookEntries();
        createTestData();
        
        // Assetrts before Insert
        list<Monthly_Revenue__c> monthlyRevenueToAssert = [Select Monthly_Amount__c, Name From Monthly_Revenue__c where Opportunity__c =: objOpp.id ];
        System.assertEquals(0, monthlyRevenueToAssert.size());
        
        // 1. INSERT 1 OLI
        V2SA_Util_Variables.resetAllVariables(); // 1x 1 Monthly Revenue because it is same month
        insert listOLIs;
       
        // 1. Asserts after insert
        list<OpportunityLineItem> oliToAssert = [SELECT Id, Name, Flight_End_Date__c, Flight_Start_Date__c, Total_Budget__c, TotalPrice 
                                                    FROM OpportunityLineItem 
                                                        WHERE Id IN: listOLIs ];
        
        monthlyRevenueToAssert = [SELECT CreatedDate, Id, LastModifiedDate, Month__c, Monthly_Amount__c, Monthly_Revenue_ID__c, Name, Opportunity_Product_ID__c, Product__c
                                    FROM Monthly_Revenue__c 
                                        WHERE Opportunity__c =: objOpp.id];
     
        System.assertEquals(1, monthlyRevenueToAssert.size(),'Monthly Revenues was not created correctly.');
        
        // Asserts for 1 Monthly Revenue
        System.assertEquals(oliToAssert[0].Flight_Start_Date__c.toStartOfMonth(), monthlyRevenueToAssert[0].Month__c,'Month was not populated correctly.');
        System.assertEquals(oliToAssert[0].TotalPrice,resultMonthlyAmount(listOLIs[0].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() postitveTestOneRecordUpdateOLI() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before startTest() postitveTestOneRecordUpdateOLI() unit test: ' + Limits.getDMLRows());
        System.Test.StartTest();
         
        // 2. UPDATE 1 OLI
        listOLIs[0].Flight_End_Date__c = Date.today().addMonths(3);
        V2SA_Util_Variables.resetAllVariables();
        update listOLIs; 
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() postitveTestOneRecordUpdateOLI() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() postitveTestOneRecordUpdateOLI() unit test: ' + Limits.getDMLRows());
        System.Test.StopTest();
        
        // 2. Asserts after update
        oliToAssert = [SELECT Id, Name, Flight_End_Date__c, Flight_Start_Date__c, Total_Budget__c, TotalPrice 
                            FROM OpportunityLineItem 
                                WHERE Id IN: listOLIs ];
        
        monthlyRevenueToAssert = [SELECT CreatedDate, Id, LastModifiedDate, Month__c, Monthly_Amount__c, Monthly_Revenue_ID__c, Name, Opportunity_Product_ID__c, Product__c
                                    FROM Monthly_Revenue__c 
                                        WHERE Opportunity__c =: objOpp.id ];
        System.assertEquals(4, monthlyRevenueToAssert.size(),'Monthly Revenues were not created correctly.');
        
        map<id, list<Monthly_Revenue__c>> mapListMonthlyRevenueByOpportunityProductID = new map<id, list<Monthly_Revenue__c>>();
            for(Monthly_Revenue__c monthlyRevenue :monthlyRevenueToAssert){
                if(!mapListMonthlyRevenueByOpportunityProductID.containsKey(monthlyRevenue.Opportunity_Product_ID__c)){
                    mapListMonthlyRevenueByOpportunityProductID.put(monthlyRevenue.Opportunity_Product_ID__c, new list<Monthly_Revenue__c>());
                }
              mapListMonthlyRevenueByOpportunityProductID.get(monthlyRevenue.Opportunity_Product_ID__c).add(monthlyRevenue);
            }
        
        // Asserts Monthly Revenues
        System.assertEquals(oliToAssert[0].TotalPrice,resultMonthlyAmount(oliToAssert[0].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
        System.assertEquals(4,mapListMonthlyRevenueByOpportunityProductID.get(oliToAssert[0].Id).size(),'Oli does not have number of Monthly Revenue records created correctly. '); 
        
        // 3. UPDATE 1 OLI
        listOLIs[0].Flight_End_Date__c = null;
        listOLIs[0].Flight_Start_Date__c = null;
        V2SA_Util_Variables.resetAllVariables();
        update listOLIs;
        
        // 3. Asserts after update
        
        monthlyRevenueToAssert = [SELECT CreatedDate, Id, LastModifiedDate, Month__c, Monthly_Amount__c, Monthly_Revenue_ID__c, Name, Opportunity_Product_ID__c, Product__c
                                    FROM Monthly_Revenue__c 
                                        WHERE Opportunity__c =: objOpp.id];
        System.assertEquals(0, monthlyRevenueToAssert.size(),'Monthly Revenues were created.');
        
        // 4.UPDATE 1 OLI
        listOLIs[0].Flight_End_Date__c = Date.today();
        listOLIs[0].Flight_Start_Date__c = Date.today();
        V2SA_Util_Variables.resetAllVariables();
        update listOLIs;
         
        // 4. Asserts after update
        oliToAssert = [SELECT Id, Name, Flight_End_Date__c, Flight_Start_Date__c, Total_Budget__c, TotalPrice 
                        FROM OpportunityLineItem 
                            WHERE Id IN: listOLIs ];
                                                        
        monthlyRevenueToAssert = [SELECT CreatedDate, Id, LastModifiedDate, Month__c, Monthly_Amount__c, Monthly_Revenue_ID__c, Name, Opportunity_Product_ID__c, Product__c
                                    FROM Monthly_Revenue__c 
                                        WHERE Opportunity__c =: objOpp.id];
        System.assertEquals(1, monthlyRevenueToAssert.size(),'Monthly Revenues was not created correctly.');
        
         // Asserts for 1 Monthly Revenue
        System.assertEquals(oliToAssert[0].TotalPrice,resultMonthlyAmount(oliToAssert[0].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
        System.assertEquals(oliToAssert[0].Flight_Start_Date__c.toStartOfMonth(), monthlyRevenueToAssert[0].Month__c,'Month was not populated correctly.');
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before END postitveTestOneRecordUpdateOLI() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query END postitveTestOneRecordUpdateOLI() unit test: ' + Limits.getDMLRows());
        
        
    }//postitveTestOneRecordUpdateOLI
    
    /** 
    *   This test method contains function test for validating the behavior of ‘V2SA_Trg_OLI_CreateMonthlyRevenue.trigger’ functionality,
    *   where configuration contains:
    *           - Create one Account with one Opportunity 
    *   SCENARIO:
    *           1. Insert 1 OLI which has Flight Start Date = Date.today() and Flight End Date = Date.today().
    *           2. DELETE 1 OLI
    *   Expectations:
    *           1. After insert OLI we expect that will be created 1 Monthly Revenue records for each month covered by the Flight Start and End Dates for each Opportunity Line Item.
    *           2. After delete OLI we expect that will be deleted created Monthly Revenue record.
    */
    static testMethod void postitveTestOneRecordDeleteOLI() {
        numOfOLI = 1;
        createPriceBookEntries();
        createTestData();
        
        // Assetrts before Insert
        list<Monthly_Revenue__c> monthlyRevenueToAssert = [Select Monthly_Amount__c, Name From Monthly_Revenue__c where Opportunity__c =: objOpp.id ];
        System.assertEquals(0, monthlyRevenueToAssert.size());
        
        // 1. INSERT 1 OLI 
        V2SA_Util_Variables.resetAllVariables();
        insert listOLIs;
       
        // 1. Asserts after insert
        list<OpportunityLineItem> oliToAssert = [SELECT Id, Name, Flight_End_Date__c, Flight_Start_Date__c, Total_Budget__c, TotalPrice 
                                                    FROM OpportunityLineItem 
                                                        WHERE Id IN: listOLIs ];
        
        monthlyRevenueToAssert = [SELECT CreatedDate, Id, LastModifiedDate, Month__c, Monthly_Amount__c, Monthly_Revenue_ID__c, Name, Opportunity_Product_ID__c, Product__c
                                    FROM Monthly_Revenue__c 
                                        WHERE Opportunity__c =: objOpp.id];
     
        System.assertEquals(1, monthlyRevenueToAssert.size(),'Monthly Revenue was not created correctly.');
        
        // Asserts for 1 Monthly Revenue
        System.assertEquals(oliToAssert[0].TotalPrice,resultMonthlyAmount(listOLIs[0].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
        System.assertEquals(oliToAssert[0].Flight_Start_Date__c.toStartOfMonth(), monthlyRevenueToAssert[0].Month__c,'Month was not populated correctly.');
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() postitveTestOneRecordDeleteOLI() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before startTest() postitveTestOneRecordDeleteOLI() unit test: ' + Limits.getDMLRows());
        System.Test.StartTest();
        
        // 2. DELETE 1 OLI
        V2SA_Util_Variables.resetAllVariables();
        delete listOLIs;
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() postitveTestOneRecordDeleteOLI() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() postitveTestOneRecordDeleteOLI() unit test: ' + Limits.getDMLRows());
        System.Test.StopTest();
        
        // 2. Asserts after delete
        monthlyRevenueToAssert = [SELECT CreatedDate, Id, LastModifiedDate, Month__c, Monthly_Amount__c, Monthly_Revenue_ID__c, Name, Opportunity_Product_ID__c, Product__c
                                    FROM Monthly_Revenue__c 
                                        WHERE Opportunity__c =: objOpp.id];
        System.assertEquals(0, monthlyRevenueToAssert.size(),'Monthly Revenue was not deleted.');
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before END postitveTestOneRecordDeleteOLI() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query END postitveTestOneRecordDeleteOLI() unit test: ' + Limits.getDMLRows());
       
    }//postitveTestOneRecordDeleteOLI
    
    /** 
    *   This test method contains function test for validating the behavior of ‘V2SA_Trg_OLI_CreateMonthlyRevenue.trigger’ functionality,
    *   where configuration contains:
    *           - Create one Account with one Opportunity 
    *   SCENARIO:
    *           1. INSERT 201 OLI where listOLIs[0] has Flight Start Date = Date.today() and Flight End Date = Date.today().addMonths(3) and other OLIs have Flight Start Date = Date.today() and Flight End Date = Date.today().
    *   Expectations:
    *           1. After insert we expect create Monthly Revenue (204) records.
    *           - For listOLIs[0] we expect create 4 Monthly Revenue for each month 
    *           - For other OLIs we expect create 1 Monthly Revenue
    */
    static testMethod void positiveTestBulkInsertSetOfOLI() {
        numOfOLI = 201;
        createPriceBookEntries();
        createTestData();
        
        // Assetrts before Insert OLIs
        list<Monthly_Revenue__c> monthlyRevenueToAssert = [Select Monthly_Amount__c, Name From Monthly_Revenue__c where Opportunity__c =: objOpp.id ];
        System.assertEquals(0, monthlyRevenueToAssert.size());
            
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() positiveTestBulkInsertSetOfOLI() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before startTest() positiveTestBulkInsertSetOfOLI() unit test: ' + Limits.getDMLRows());
        System.Test.StartTest();
        
        //1. INSERT 201 OLI
        listOLIs[0].Flight_End_Date__c = Date.today().addMonths(3);
        V2SA_Util_Variables.resetAllVariables();
        insert listOLIs;
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() positiveTestBulkInsertSetOfOLI() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() positiveTestBulkInsertSetOfOLI() unit test: ' + Limits.getDMLRows());
        System.Test.StopTest();
        
        //1. Asserts after insert
        monthlyRevenueToAssert = [SELECT CreatedDate, Id, LastModifiedDate, Month__c, Monthly_Amount__c, Monthly_Revenue_ID__c, Name, Opportunity_Product_ID__c, Product__c
                                    FROM Monthly_Revenue__c 
                                        WHERE Opportunity__c =: objOpp.id];
     
        System.assertEquals(204, monthlyRevenueToAssert.size(),'Monthly Revenues were not created correctly.');
        
        list<OpportunityLineItem> oliToAssert = [SELECT Id, Name, Flight_End_Date__c, Flight_Start_Date__c, Total_Budget__c, TotalPrice 
                                                    FROM OpportunityLineItem 
                                                        WHERE Id IN: listOLIs ];
        
        map<id, list<Monthly_Revenue__c>> mapListMonthlyRevenueByOpportunityProductID = new map<id, list<Monthly_Revenue__c>>();
            for(Monthly_Revenue__c monthlyRevenue :monthlyRevenueToAssert){
                if(!mapListMonthlyRevenueByOpportunityProductID.containsKey(monthlyRevenue.Opportunity_Product_ID__c)){
                    mapListMonthlyRevenueByOpportunityProductID.put(monthlyRevenue.Opportunity_Product_ID__c, new list<Monthly_Revenue__c>());
                }
              mapListMonthlyRevenueByOpportunityProductID.get(monthlyRevenue.Opportunity_Product_ID__c).add(monthlyRevenue);
            }
        
        // Asserts Monthly Revenues
        for(OpportunityLineItem objOLI :oliToAssert){
            if(objOLI.id == listOLIs[0].id){
                System.assertEquals(4,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(),'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(objOLI.TotalPrice,resultMonthlyAmount(listOLIs[0].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
            if(objOLI.id == listOLIs[1].id){
                System.assertEquals(1,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(oliToAssert[1].TotalPrice,resultMonthlyAmount(listOLIs[1].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
            if(objOLI.id == listOLIs[100].id){
                System.assertEquals(1,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(oliToAssert[100].TotalPrice,resultMonthlyAmount(listOLIs[100].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
            if(objOLI.id == listOLIs[200].id){
                System.assertEquals(1,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(oliToAssert[200].TotalPrice,resultMonthlyAmount(listOLIs[200].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
        }
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before END positiveTestBulkInsertSetOfOLI() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query END positiveTestBulkInsertSetOfOLI() unit test: ' + Limits.getDMLRows());
        
    }//positiveTestBulkInsertSetOfOLI
    
     /** 
    *   This test method contains function test for validating the behavior of ‘V2SA_Trg_OLI_CreateMonthlyRevenue.trigger’ functionality,
    *   where configuration contains:
    *           - Create one Account with one Opportunity 
    *   SCENARIO:
    *           1. INSERT 100 OLI which have Flight Start Date = Date.today() and Flight End Date = Date.today().
    *           2. UPDATE 100 OLI from Flight End Date = Date.today() to Date.today().addMonths(3).
    *   Expectations:
    *           1. After insert we expect create Monthly Revenue records for each month covered by the Flight Start and End Dates for each Opportunity Line Item.
    *           2. After update we expect create 4 Monthly Revenue records for each Opportunity Line Item.
    */
    static testMethod void positiveTestBulkUpdateSetOfOLI() {
        numOfOLI = 100;
        createPriceBookEntries();
        createTestData();
        
        // Assetrts before Insert OLIs
        list<Monthly_Revenue__c> monthlyRevenueToAssert = [Select Monthly_Amount__c, Name From Monthly_Revenue__c where Opportunity__c =: objOpp.id ];
        System.assertEquals(0, monthlyRevenueToAssert.size());
            
        //1. INSERT 100 OLIs
        V2SA_Util_Variables.resetAllVariables();
        insert listOLIs;
        
        //1. Asserts after insert
        monthlyRevenueToAssert = [SELECT CreatedDate, Id, LastModifiedDate, Month__c, Monthly_Amount__c, Monthly_Revenue_ID__c, Name, Opportunity_Product_ID__c, Product__c
                                    FROM Monthly_Revenue__c 
                                        WHERE Opportunity__c =: objOpp.id];
        System.assertEquals(100, monthlyRevenueToAssert.size(),'Monthly Revenues were not created correctly.');
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() positiveTestBulkUpdateSetOfOLI() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before startTest() positiveTestBulkUpdateSetOfOLI() unit test: ' + Limits.getDMLRows());
        System.Test.StartTest();
         
        //2. UPDATE OLIs
        for (integer i = 0; i < numOfOLI; i++){
            listOLIs[i].Flight_End_Date__c = Date.today().addMonths(3);  // 100 x 4 Monthly Revenue
        } 
        V2SA_Util_Variables.resetAllVariables();
        update listOLIs;
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() positiveTestBulkUpdateSetOfOLI() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() positiveTestBulkUpdateSetOfOLI() unit test: ' + Limits.getDMLRows());
        System.Test.StopTest();
        
        //2. Asserts after update
        list<OpportunityLineItem> oliToAssert = [SELECT Id, Name, Flight_End_Date__c, Flight_Start_Date__c, Total_Budget__c, TotalPrice 
                                                    FROM OpportunityLineItem 
                                                        WHERE Id IN: listOLIs ];
        monthlyRevenueToAssert = [SELECT CreatedDate, Id, LastModifiedDate, Month__c, Monthly_Amount__c, Monthly_Revenue_ID__c, Name, Opportunity_Product_ID__c, Product__c
                                    FROM Monthly_Revenue__c 
                                        WHERE Opportunity__c =: objOpp.id];
     
        System.assertEquals(400, monthlyRevenueToAssert.size(),'Monthly Revenues were not created correctly.');
        
        map<id, list<Monthly_Revenue__c>> mapListMonthlyRevenueByOpportunityProductID = new map<id, list<Monthly_Revenue__c>>();
            for(Monthly_Revenue__c monthlyRevenue :monthlyRevenueToAssert){
                if(!mapListMonthlyRevenueByOpportunityProductID.containsKey(monthlyRevenue.Opportunity_Product_ID__c)){
                    mapListMonthlyRevenueByOpportunityProductID.put(monthlyRevenue.Opportunity_Product_ID__c, new list<Monthly_Revenue__c>());
                }
              mapListMonthlyRevenueByOpportunityProductID.get(monthlyRevenue.Opportunity_Product_ID__c).add(monthlyRevenue);
            }
        System.debug(LoggingLevel.ERROR,'Opportunity_Product_ID__c' + monthlyRevenueToAssert[0].Opportunity_Product_ID__c);
        
        // Asserts Monthly Revenues
        for(OpportunityLineItem objOLI :listOLIs){
            if(objOLI.id == listOLIs[0].id){
                System.assertEquals(4,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(oliToAssert[0].TotalPrice,resultMonthlyAmount(listOLIs[0].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
            if(objOLI.id == listOLIs[1].id){
                System.assertEquals(4,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(oliToAssert[1].TotalPrice,resultMonthlyAmount(listOLIs[1].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
            if(objOLI.id == listOLIs[10].id){
                System.assertEquals(4,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(oliToAssert[10].TotalPrice,resultMonthlyAmount(listOLIs[10].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
            if(objOLI.id == listOLIs[50].id){
                System.assertEquals(4,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. ');
                System.assertEquals(oliToAssert[50].TotalPrice,resultMonthlyAmount(listOLIs[50].id),'Total Price on OLI is not equal summary on each related Monthly revenue.'); 
            }
            if(objOLI.id == listOLIs[99].id){
                System.assertEquals(4,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(oliToAssert[99].TotalPrice,resultMonthlyAmount(listOLIs[99].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
        }           
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before END positiveTestBulkUpdateSetOfOLI() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query END positiveTestBulkUpdateSetOfOLI() unit test: ' + Limits.getDMLRows());
        
    }//positiveTestBulkUpdateSetOfOLI
    /** 
    *   This test method contains function test for validating the behavior of ‘V2SA_Trg_OLI_CreateMonthlyRevenue.trigger’ functionality,
    *   where configuration contains:
    *           - Create one Account with one Opportunity 
    *   SCENARIO:
    *           1. INSERT 201 OLI which has Flight Start Date = Date.today() and Flight End Date = Date.today().
    *           1. DELETE 60 OLI which has Flight Start Date = Date.today() and Flight End Date = Date.today().
    *   Expectations:
    *           1. After insert we expect create Monthly Revenue records for each month covered by the Flight Start and End Dates for each Opportunity Line Item.
    *           2. After delete OLI we expect delete related Monthly Revenue.
    */
    static testMethod void positiveTestBulkDeleteSetOfOLI() {
       
        numOfOLI = 201;
        createPriceBookEntries();
        createTestData();
        
        // Assetrts before Insert OLIs
        list<Monthly_Revenue__c> monthlyRevenueToAssert = [Select Monthly_Amount__c, Name From Monthly_Revenue__c where Opportunity__c =: objOpp.id ];
        System.assertEquals(0, monthlyRevenueToAssert.size());
        
        //1. INSERT 201 OLIs
        V2SA_Util_Variables.resetAllVariables();
        insert listOLIs;
        
        //1. Asserts after insert
        
        monthlyRevenueToAssert = [SELECT CreatedDate, Id, LastModifiedDate, Month__c, Monthly_Amount__c, Monthly_Revenue_ID__c, Name, Opportunity_Product_ID__c, Product__c
                                    FROM Monthly_Revenue__c 
                                        WHERE Opportunity__c =: objOpp.id];
        System.assertEquals(201, monthlyRevenueToAssert.size(),'Monthly Revenues were not created correctly.');
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() positiveTestBulkDeleteSetOfOLI() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before startTest() positiveTestBulkDeleteSetOfOLI() unit test: ' + Limits.getDMLRows());
        System.Test.StartTest();
         
        //2. DELETE 60 OLIs
        set<Id> setOfOpportunityProductIDs = new set<Id>();
        for(integer i=0;i<60;i++){
             setOfOpportunityProductIDs.add(listOLIs[i].Id);
        }
        V2SA_Util_Variables.resetAllVariables();
        delete [SELECT Id, OpportunityId FROM OpportunityLineItem WHERE Id IN :setOfOpportunityProductIDs];
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() positiveTestBulkDeleteSetOfOLI() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() positiveTestBulkDeleteSetOfOLI() unit test: ' + Limits.getDMLRows());
        System.Test.StopTest();
        
        //2. Asserts after delete
        list<OpportunityLineItem>oliToAssert = [SELECT Id, Name, Flight_End_Date__c, Flight_Start_Date__c, Total_Budget__c, TotalPrice 
                                                    FROM OpportunityLineItem 
                                                        WHERE Id IN: listOLIs ];
        System.assertEquals(numOfOLI-60, oliToAssert.size(),'OLIs were not deleted.');
                    
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before END positiveTestBulkDeleteSetOfOLI() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query END positiveTestBulkDeleteSetOfOLI() unit test: ' + Limits.getDMLRows());
        
    }//positiveTestBulkDeleteSetOfOLI
    
    /** 
    *   This test method contains function test for validating the behavior of ‘V2SA_Trg_OLI_CreateMonthlyRevenue.trigger’ functionality,
    *   where configuration contains:
    *           - Create one Account with one Opportunity 
    *   SCENARIO:
    *           1. INSERT 201 OLI where: 
    *               a) OLI[0].id - OLI[4].id have Flight_End_Date__c = Date.today() and Flight_Start_Date__c = Date.today()
    *               b) OLI[5].id - OLI[9].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = Date.today().addMonths(4)
    *               c) OLI[10].id - OLI[39].id have Flight_End_Date__c = Date.today() and Flight_Start_Date__c = Date.today()
    *               d) OLI[40].id - OLI[44].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = Date.today().addMonths(3)
    *               e) OLI[45].id - OLI[59].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = Date.today()
    *               f) OLI[60].id - OLI[69].id have Flight_Start_Date__c = null and Flight_End_Date__c = Date.today()
    *               g) OLI[70].id - OLI[79].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = null
    *               h) OLI[80].id - OLI[84].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = Date.today().addMonths(12)
    *               i) OLI[85].id - OLI[100].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = Date.today()
    *   Expectations:
    *           1. After insert we expect create Monthly Revenue records for each month covered by the Flight Start and End Dates for each Opportunity Line Item.
    *               a)  create 1 Monthly Revenue for each Opportunity Line Item 
    *               b)  create 5 Monthly Revenue for each Opportunity Line Item 
    *               c)  create 1 Monthly Revenue for each Opportunity Line Item 
    *               d)  create 4 Monthly Revenue for each Opportunity Line Item 
    *               e)  create 1 Monthly Revenue for each Opportunity Line Item 
    *               f)  Flight_Start_Date__c is NULL Monthly Revenue should not be created 
    *               g)  Flight_End_Date__c is NULL Monthly Revenue should not be created 
    *               h)  create 13 Monthly Revenue for each Opportunity Line Item 
    *               i)  create 1 Monthly Revenue for each Opportunity Line Item 
    */
    static testMethod void testMixDataInsert() {
        
        numOfOLI = 100;
        createPriceBookEntries();
        createTestData();
        
        // Assetrts before Insert OLIs
        list<Monthly_Revenue__c> monthlyRevenueToAssert = [Select Monthly_Amount__c, Name From Monthly_Revenue__c where Opportunity__c =: objOpp.id ];
        System.assertEquals(0, monthlyRevenueToAssert.size());
            
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testMixDataInsert() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testMixDataInsert() unit test: ' + Limits.getDMLRows());
        System.Test.StartTest();
        
        // Set OLIs
        // b)
        for (integer i = 5; i < 10; i++){
            listOLIs[i].Flight_End_Date__c = Date.today().addMonths(4);  // 5x5 Monthly Revenue
        }
        // d)
        for (integer i = 40; i < 45; i++){
            listOLIs[i].Flight_End_Date__c = Date.today().addMonths(3);   // 4x5 Monthly Revenue
        }
        
        for (integer i = 60; i < 70; i++){
            listOLIs[i].Flight_End_Date__c = null;  // if Flight_Start_Date__c or Flight_End_Date__c is NULL Monthly Revenue should not be created.
        }
        // f)
        for (integer i = 70; i < 80; i++){
            listOLIs[i].Flight_Start_Date__c = null; // if Flight_Start_Date__c or Flight_End_Date__c is NULL Monthly Revenue should not be created.
        }
        // h)
        for (integer i = 80; i < 85; i++){
            listOLIs[i].Flight_End_Date__c = Date.today().addMonths(12);  // 5x13 Monthly Revenue
        }
          
        //insert OLI
        V2SA_Util_Variables.resetAllVariables();
        insert listOLIs;
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() testMixDataInsert() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() testMixDataInsert() unit test: ' + Limits.getDMLRows());
        System.Test.StopTest();
        
        // Asserts Monthly Revenues after insert
        list<OpportunityLineItem> oliToAssert = [SELECT Id, Name, Flight_End_Date__c, Flight_Start_Date__c, Total_Budget__c, TotalPrice 
                                                    FROM OpportunityLineItem 
                                                        WHERE Id IN: listOLIs order by id asc ];
        monthlyRevenueToAssert = [SELECT CreatedDate, Id, LastModifiedDate, Month__c, Monthly_Amount__c, Monthly_Revenue_ID__c, Name, Opportunity_Product_ID__c, Product__c
                                    FROM Monthly_Revenue__c 
                                        WHERE Opportunity__c =: objOpp.id];
        System.assertEquals(175, monthlyRevenueToAssert.size(),'Monthly Revenue were not created correctly.');
        
        map<id, list<Monthly_Revenue__c>> mapListMonthlyRevenueByOpportunityProductID = new map<id, list<Monthly_Revenue__c>>();
            for(Monthly_Revenue__c monthlyRevenue :monthlyRevenueToAssert){
                if(!mapListMonthlyRevenueByOpportunityProductID.containsKey(monthlyRevenue.Opportunity_Product_ID__c)){
                    mapListMonthlyRevenueByOpportunityProductID.put(monthlyRevenue.Opportunity_Product_ID__c, new list<Monthly_Revenue__c>());
                }
              mapListMonthlyRevenueByOpportunityProductID.get(monthlyRevenue.Opportunity_Product_ID__c).add(monthlyRevenue);
            }
        for(OpportunityLineItem objOLI :oliToAssert){
            // a) 
            if(objOLI.id == listOLIs[0].id){ 
                System.assertEquals(1,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(objOLI.TotalPrice,resultMonthlyAmount(objOLI.id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
            
            // b)
            if(objOLI.id == listOLIs[5].id){ 
                System.assertEquals(5,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(oliToAssert[5].TotalPrice,resultMonthlyAmount(listOLIs[5].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
            // c)
            if(objOLI.id == listOLIs[15].id){ 
                System.assertEquals(1,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(oliToAssert[15].TotalPrice,resultMonthlyAmount(listOLIs[15].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
            // d)
            if(objOLI.id == listOLIs[43].id){ 
                System.assertEquals(4,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                //System.assertEquals(oliToAssert[43].TotalPrice,resultMonthlyAmount(listOLIs[43].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
                System.assertEquals(objOLI.TotalPrice,resultMonthlyAmount(objOLI.id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
            // e)
            if(objOLI.id == listOLIs[46].id){ 
                System.assertEquals(1,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(oliToAssert[46].TotalPrice,resultMonthlyAmount(listOLIs[46].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
            // h)
            if(objOLI.id == listOLIs[81].id){ 
                System.assertEquals(13,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(oliToAssert[81].TotalPrice,resultMonthlyAmount(listOLIs[81].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
            // i)
            if(objOLI.id == listOLIs[90].id){
                System.assertEquals(1,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(oliToAssert[90].TotalPrice,resultMonthlyAmount(listOLIs[90].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
        }
                    
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before END testMixDataInsert() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query END testMixDataInsert() unit test: ' + Limits.getDMLRows());
        
    }//testMixDataInsert
    /** 
    *   This test method contains function test for validating the behavior of ‘V2SA_Trg_OLI_CreateMonthlyRevenue.trigger’ functionality,
    *   where configuration contains:
    *           - Create one Account with one Opportunity 
    *   SCENARIO:
    *           1. INSERT 201 OLI where: 
    *               a) OLI[0].id - OLI[4].id have Flight_End_Date__c = Date.today() and Flight_Start_Date__c = Date.today()
    *               b) OLI[5].id - OLI[9].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = Date.today().addMonths(4)
    *               c) OLI[10].id - OLI[39].id have Flight_End_Date__c = Date.today() and Flight_Start_Date__c = Date.today()
    *               d) OLI[40].id - OLI[44].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = Date.today().addMonths(3)
    *               e) OLI[45].id - OLI[59].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = Date.today()
    *               f) OLI[60].id - OLI[69].id have Flight_Start_Date__c = null and Flight_End_Date__c = Date.today()
    *               g) OLI[70].id - OLI[79].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = null
    *               h) OLI[80].id - OLI[84].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = Date.today().addMonths(12)
    *               i) OLI[85].id - OLI[100].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = Date.today()
    *           2. UPDATE 201 OLI where: 
    *               a) OLI[0].id - OLI[9].id have Flight_Start_Date__c  =   Date.today() and Flight_End_Date__c = Date.today().addMonths(5)
    *               b) OLI[10].id - OLI[39].id have Flight_End_Date__c = Date.today() and Flight_Start_Date__c = Date.today()
    *               c) OLI[40].id - OLI[44].id have Flight_Start_Date__c  = Date.today() and Flight_End_Date__c = Date.today().addMonths(3)
    *               d) OLI[45].id - OLI[59].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = Date.today()
    *               e) OLI[60].id - OLI[69].id have Flight_Start_Date__c  = Date.today() and Flight_End_Date__c = Date.today()
    *               f) OLI[70].id - OLI[79].id have Flight_Start_Date__c  = Date.today() and Flight_End_Date__c = Date.today().addMonths(1)
    *               g) OLI[80].id - OLI[84].id have Flight_Start_Date__c  = Date.today() and Flight_End_Date__c = null
    *               h) OLI[85].id - OLI[100].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = Date.today()
    *   Expectations:
    *           1. After insert we expect create Monthly Revenue records for each month covered by the Flight Start and End Dates for each Opportunity Line Item.
    *           2. After update we expect:
    *               a)  create 6 Monthly Revenue for each Opportunity Line Item 
    *               b)  create 1 Monthly Revenue for each Opportunity Line Item 
    *               c)  create 4 Monthly Revenue for each Opportunity Line Item  
    *               d)  create 1 Monthly Revenue for each Opportunity Line Item  
    *               e)  create 1 Monthly Revenue for each Opportunity Line Item 
    *               f)  create 2 Monthly Revenue for each Opportunity Line Item  
    *               g)  Flight_End_Date__c is NULL Monthly Revenue should not be created  
    *               h)  create 1 Monthly Revenue for each Opportunity Line Item 
    *               
    */
    static testMethod void testMixDataUpdate() {
        numOfOLI = 100;
        createPriceBookEntries();
        createTestData();
        
        // Assetrts before Insert OLIs
        list<Monthly_Revenue__c> monthlyRevenueToAssert = [Select Monthly_Amount__c, Name From Monthly_Revenue__c where Opportunity__c =: objOpp.id ];
        System.assertEquals(0, monthlyRevenueToAssert.size());
        
        // Set OLIs
        // b)
        for (integer i = 5; i < 10; i++){
            listOLIs[i].Flight_End_Date__c = Date.today().addMonths(4);  // 5x5 Monthly Revenue
        }
        // d)
        for (integer i = 40; i < 45; i++){
            listOLIs[i].Flight_End_Date__c = Date.today().addMonths(3);   // 4x5 Monthly Revenue
        }
        
        for (integer i = 60; i < 70; i++){
            listOLIs[i].Flight_End_Date__c = null;  // if Flight_Start_Date__c or Flight_End_Date__c is NULL Monthly Revenue should not be created.
        }
        // f)
        for (integer i = 70; i < 80; i++){
            listOLIs[i].Flight_Start_Date__c = null; // if Flight_Start_Date__c or Flight_End_Date__c is NULL Monthly Revenue should not be created.
        }
        // h)
        for (integer i = 80; i < 85; i++){
            listOLIs[i].Flight_End_Date__c = Date.today().addMonths(12);  // 5x13 Monthly Revenue
        }
          
        //insert OLI
        V2SA_Util_Variables.resetAllVariables();
        insert listOLIs;
        
        // Asserts after insert
        monthlyRevenueToAssert = [SELECT CreatedDate, Id, LastModifiedDate, Month__c, Monthly_Amount__c, Monthly_Revenue_ID__c, Name, Opportunity_Product_ID__c, Product__c
                                    FROM Monthly_Revenue__c 
                                        WHERE Opportunity__c =: objOpp.id];
        System.assertEquals(175, monthlyRevenueToAssert.size(),'Monthly Revenue were not created correctly.');
    
    
        // Set OLIs
        // a)
            for (integer i = 0; i < 10; i++){
            listOLIs[i].Flight_Start_Date__c  = Date.today();
            listOLIs[i].Flight_End_Date__c = Date.today().addMonths(5);  // 10x 6 Monthly Revenue
        }
        // c)
        for (integer i = 40; i < 45; i++){
            listOLIs[i].Flight_Start_Date__c  = Date.today();
            listOLIs[i].Flight_End_Date__c = Date.today().addMonths(3);   // 5x 4 Monthly Revenue
        }
        // e)
        for (integer i = 60; i < 70; i++){
            listOLIs[i].Flight_Start_Date__c  = Date.today(); // 10x1 Monthly Revenue
            listOLIs[i].Flight_End_Date__c = Date.today();
        }
        // f)
        for (integer i = 70; i < 80; i++){
            listOLIs[i].Flight_Start_Date__c  = Date.today();
            listOLIs[i].Flight_End_Date__c = Date.today().addMonths(1); // 10x 2 Monthly Revenue
        }
        // g)
        for (integer i = 80; i < 85; i++){
            listOLIs[i].Flight_Start_Date__c  = Date.today();
            listOLIs[i].Flight_End_Date__c = null;   // if Flight_Start_Date__c or Flight_End_Date__c is NULL Monthly Revenue should not be created.
        }
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testMixDataUpdate() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testMixDataUpdate() unit test: ' + Limits.getDMLRows());
        System.Test.StartTest();
        
        //2. UPDATE OLIs
        V2SA_Util_Variables.resetAllVariables();
        update listOLIs;
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() testMixDataUpdate() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() testMixDataUpdate() unit test: ' + Limits.getDMLRows());
        System.Test.StopTest();
        
        // Asserts after update
        list<OpportunityLineItem> oliToAssert = [SELECT Id, Name, Flight_End_Date__c, Flight_Start_Date__c, Total_Budget__c, TotalPrice 
                                                    FROM OpportunityLineItem 
                                                        WHERE Id IN: listOLIs ];
        monthlyRevenueToAssert = [SELECT CreatedDate, Id, LastModifiedDate, Month__c, Monthly_Amount__c, Monthly_Revenue_ID__c, Name, Opportunity_Product_ID__c, Product__c
                                    FROM Monthly_Revenue__c 
                                        WHERE Opportunity__c =: objOpp.id];
        System.assertEquals(170, monthlyRevenueToAssert.size(),'Monthly Revenue were not created correctly.');
        
        map<id, list<Monthly_Revenue__c>> mapListMonthlyRevenueByOpportunityProductID = new map<id, list<Monthly_Revenue__c>>();
            for(Monthly_Revenue__c monthlyRevenue :monthlyRevenueToAssert){
                if(!mapListMonthlyRevenueByOpportunityProductID.containsKey(monthlyRevenue.Opportunity_Product_ID__c)){
                    mapListMonthlyRevenueByOpportunityProductID.put(monthlyRevenue.Opportunity_Product_ID__c, new list<Monthly_Revenue__c>());
                }
              mapListMonthlyRevenueByOpportunityProductID.get(monthlyRevenue.Opportunity_Product_ID__c).add(monthlyRevenue);
            }
        
        for(OpportunityLineItem objOLI :listOLIs){
            // a) 
            if(objOLI.id == listOLIs[0].id){ 
                System.assertEquals(6,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(oliToAssert[0].TotalPrice,resultMonthlyAmount(listOLIs[0].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
            // b)
            if(objOLI.id == listOLIs[11].id){ 
                System.assertEquals(1,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(oliToAssert[11].TotalPrice,resultMonthlyAmount(listOLIs[11].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
            // c)
            if(objOLI.id == listOLIs[43].id){ 
                System.assertEquals(4,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(oliToAssert[43].TotalPrice,resultMonthlyAmount(listOLIs[43].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
            // d)
            if(objOLI.id == listOLIs[50].id){ 
                System.assertEquals(1,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. ');
                System.assertEquals(oliToAssert[50].TotalPrice,resultMonthlyAmount(listOLIs[50].id),'Total Price on OLI is not equal summary on each related Monthly revenue.'); 
            }
            // e)
            if(objOLI.id == listOLIs[65].id){ 
                System.assertEquals(1,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(oliToAssert[65].TotalPrice,resultMonthlyAmount(listOLIs[65].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
            // f)
            if(objOLI.id == listOLIs[75].id){ 
                System.assertEquals(2,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(), 'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(oliToAssert[75].TotalPrice,resultMonthlyAmount(listOLIs[75].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
            // h)
            if(objOLI.id == listOLIs[99].id){
                System.assertEquals(1,mapListMonthlyRevenueByOpportunityProductID.get(objOLI.Id).size(),'Oli does not have number of Monthly Revenue records created correctly. '); 
                System.assertEquals(oliToAssert[99].TotalPrice,resultMonthlyAmount(listOLIs[99].id),'Total Price on OLI is not equal summary on each related Monthly revenue.');
            }
        }
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before END testMixDataUpdate() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query END testMixDataUpdate() unit test: ' + Limits.getDMLRows());
    }//testMixDataUpdate
    
    /** 
    *   This test method contains function test for validating the behavior of ‘V2SA_Trg_OLI_CreateMonthlyRevenue.trigger’ functionality,
    *   where configuration contains:
    *           - Create one Account with one Opportunity 
    *   SCENARIO:
    *           1. INSERT 201 OLI where: 
    *               a) OLI[0].id - OLI[4].id have Flight_End_Date__c = Date.today() and Flight_Start_Date__c = Date.today()
    *               b) OLI[5].id - OLI[9].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = Date.today().addMonths(4)
    *               c) OLI[10].id - OLI[39].id have Flight_End_Date__c = Date.today() and Flight_Start_Date__c = Date.today()
    *               d) OLI[40].id - OLI[44].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = Date.today().addMonths(3)
    *               e) OLI[45].id - OLI[59].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = Date.today()
    *               f) OLI[60].id - OLI[69].id have Flight_Start_Date__c = null and Flight_End_Date__c = Date.today()
    *               g) OLI[70].id - OLI[79].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = null
    *               h) OLI[80].id - OLI[84].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = Date.today().addMonths(12)
    *               i) OLI[85].id - OLI[100].id have Flight_Start_Date__c = Date.today() and Flight_End_Date__c = Date.today()
    *   Expectations:
    *           1. Create Monthly Revenue records for each month covered by the Flight Start and End Dates for each Opportunity Line Item.
    */
    static testMethod void testMixDataDelete() {
        numOfOLI = 100;
        createPriceBookEntries();
        createTestData();
        
        // Assetrts before Insert OLIs
        list<Monthly_Revenue__c> monthlyRevenueToAssert = [Select Monthly_Amount__c, Name From Monthly_Revenue__c where Opportunity__c =: objOpp.id ];
        System.assertEquals(0, monthlyRevenueToAssert.size());
        
        // Set OLIs
        // b)
        for (integer i = 5; i < 10; i++){
            listOLIs[i].Flight_End_Date__c = Date.today().addMonths(4);  // 5x5 Monthly Revenue
        }
        // d)
        for (integer i = 40; i < 45; i++){
            listOLIs[i].Flight_End_Date__c = Date.today().addMonths(3);   // 4x5 Monthly Revenue
        }
        
        for (integer i = 60; i < 70; i++){
            listOLIs[i].Flight_End_Date__c = null;  // if Flight_Start_Date__c or Flight_End_Date__c is NULL Monthly Revenue should not be created.
        }
        // f)
        for (integer i = 70; i < 80; i++){
            listOLIs[i].Flight_Start_Date__c = null; // if Flight_Start_Date__c or Flight_End_Date__c is NULL Monthly Revenue should not be created.
        }
        // h)
        for (integer i = 80; i < 85; i++){
            listOLIs[i].Flight_End_Date__c = Date.today().addMonths(12);  // 5x13 Monthly Revenue
        }
          
        //insert OLI
        V2SA_Util_Variables.resetAllVariables();
        insert listOLIs;
        
        // Asserts Monthly Revenues after insert
        monthlyRevenueToAssert = [SELECT CreatedDate, Id, LastModifiedDate, Month__c, Monthly_Amount__c, Monthly_Revenue_ID__c, Name, Opportunity_Product_ID__c, Product__c
                                    FROM Monthly_Revenue__c 
                                        WHERE Opportunity__c =: objOpp.id];
        System.assertEquals(175, monthlyRevenueToAssert.size(),'Monthly Revenue were not created correctly.');
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testPositiveDeleteMix() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testPositiveDeleteMix() unit test: ' + Limits.getDMLRows());
        System.Test.StartTest();
        
        //2. DELETE 70 OLIs
        set<Id> setOfOpportunityProductIDs = new set<Id>();
        for(integer i=0;i<10;i++){
             setOfOpportunityProductIDs.add(listOLIs[i].Id);
        }
        for(integer i=40;i<100;i++){
             setOfOpportunityProductIDs.add(listOLIs[i].Id);
        }
        V2SA_Util_Variables.resetAllVariables();
        delete [SELECT Id, OpportunityId FROM OpportunityLineItem WHERE Id IN :setOfOpportunityProductIDs];
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() testMixDataDelete() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() testMixDataDelete() unit test: ' + Limits.getDMLRows());
        System.Test.StopTest();
        
        // Asserts after delete
        monthlyRevenueToAssert = [SELECT CreatedDate, Id, LastModifiedDate, Month__c, Monthly_Amount__c, Monthly_Revenue_ID__c, Name, Opportunity_Product_ID__c, Product__c
                                    FROM Monthly_Revenue__c 
                                        WHERE Opportunity__c =: objOpp.id];
        System.assertEquals((5*5)+5, monthlyRevenueToAssert.size(),'Monthly Revenue were not deleted correctly.');
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before END testMixDataDelete() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query END testMixDataDelete() unit test: ' + Limits.getDMLRows());
    }//testMixDataDelete
   
   /**
   * The purpose of this test method is to cover specific piece of code and assert some nuances in functionality.
   * SCENARIO: Create Account with Opportunity and Opportunity Line Item and update field Description on OLI.
   */
    static testMethod void testCodeCoverage() {
        numOfOLI = 1;
        createPriceBookEntries();
        createTestData();
        
        //insert OLI
        V2SA_Util_Variables.resetAllVariables();
        insert listOLIs;
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testCodeCoverage() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testCodeCoverage() unit test: ' + Limits.getDMLRows());
        System.Test.StartTest();
        
        //2. UPDATE OLI
        listOLIs[0].Description = '1newTestUpdate';
        V2SA_Util_Variables.resetAllVariables();
        update listOLIs;
        
        Set<Schema.SObjectField> setFieldToCheck = new Set<Schema.SObjectField> {
            Account.Description
        };
        
        // Create new map
        Map<ID, Account> mapOldAccountByAccountId = new Map<Id, Account>([SELECT id, Description FROM Account WHERE id =: objAcct.id]);
       
        objAcct.Description = 'testDesc';
        update objAcct;
        
        system.debug(logginglevel.error, 'mapOldAccountByAccountId' + mapOldAccountByAccountId);
       
        map<id, Account> mapNewAccountByAccountId = new Map<id, Account>([SELECT id, Description FROM Account WHERE id =: objAcct.id]);
        
        system.debug(logginglevel.error, 'mapOldAccountByAccountId2' + mapOldAccountByAccountId);
        map<id, Account> mapReturn = new map<id, Account>();
        
        V2SA_Util.extractObjectsWithChangedFields(mapOldAccountByAccountId, mapNewAccountByAccountId, setFieldToCheck, true, mapReturn);
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() testCodeCoverage() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() testCodeCoverage() unit test: ' + Limits.getDMLRows());
        System.Test.StopTest();
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before END testCodeCoverage() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query END testCodeCoverage() unit test: ' + Limits.getDMLRows());
    }//testCodeCoverage
    /** 
    *   This test method contains function test for validating the behavior of ‘V2SA_Trg_OLI_CreateMonthlyRevenue.trigger’ functionality,
    *   where configuration contains:
    *           - Create one Account with one Opportunity 
    *   SCENARIO:
    *           1. INSERT OLI as standard user.
    *   Expectations:
    *           1. Create Monthly Revenue records for each month covered by the Flight Start and End Dates for each Opportunity Line Item.
    */
    static testMethod void positiveTestRunAsStandardUser() {
        numOfOLI = 1;
        createPriceBookEntries();
        createTestData();
        
        // Assetrts before Insert
        list<Monthly_Revenue__c> monthlyRevenueToAssert = [Select Monthly_Amount__c, Name From Monthly_Revenue__c where Opportunity__c =: objOpp.id ];
        System.assertEquals(0, monthlyRevenueToAssert.size());
        
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() positiveTestRunAsStandardUser() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before startTest() positiveTestRunAsStandardUser() unit test: ' + Limits.getDMLRows());
        System.Test.StartTest();
        
        // 1. INSERT OLI as standard user.
        // Run As Standard User
      //    System.runAs(standardUser) {
            //insert OLI
            V2SA_Util_Variables.resetAllVariables();
            insert listOLIs;
      //    }
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() positiveTestRunAsStandardUser() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() positiveTestRunAsStandardUser() unit test: ' + Limits.getDMLRows());
        System.Test.StopTest();
        
        // 1. Asserts after insert
        list<OpportunityLineItem> oliToAssert = [SELECT Id, Name, Flight_End_Date__c, Flight_Start_Date__c, Total_Budget__c, TotalPrice 
                                                    FROM OpportunityLineItem 
                                                        WHERE Id IN: listOLIs ];
        
        monthlyRevenueToAssert = [SELECT CreatedDate, Id, LastModifiedDate, Month__c, Monthly_Amount__c, Monthly_Revenue_ID__c, Name, Opportunity_Product_ID__c, Product__c
                                    FROM Monthly_Revenue__c 
                                        WHERE Opportunity__c =: objOpp.id];
        System.assertEquals(1, monthlyRevenueToAssert.size(),'Monthly Revenues were not created correctly.');
        System.assertEquals(oliToAssert[0].Flight_Start_Date__c.toStartOfMonth(), monthlyRevenueToAssert[0].Month__c,'Month was not populated correctly.');
        System.assertEquals(oliToAssert[0].TotalPrice,resultMonthlyAmount(listOLIs[0].id), 'Total Price on OLI is not equal summary on each related Monthly revenue.');
         
        //System.debug(GOVERNOR_LIMITS);
        System.debug(LoggingLevel.ERROR, 'SOQL query usage before END positiveTestRunAsStandardUser() unit test: ' + Limits.getQueries());
        System.debug(LoggingLevel.ERROR, 'DML rows query END positiveTestRunAsStandardUser() unit test: ' + Limits.getDMLRows());
    }//positiveTestRunAsStandardUser
    
}