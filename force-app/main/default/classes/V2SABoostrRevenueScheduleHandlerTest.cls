@isTest
public class V2SABoostrRevenueScheduleHandlerTest {

    private static void createTestData(Integer accountCount, Integer oppCount, Integer boostrRevenueScheduleCount) {
        // Create test Markets
        List<Market__c> newMarkets = new List<Market__c>();
        for(Integer i = 0; i < accountCount; i++) {
            Market__c testMarket = new Market__c(Name = 'Test Market ' + i, Status__c = 'Active', Boostr_Deployment_Date__c = System.today().addDays(-10));
            newMarkets.add(testMarket);
        }

        insert newMarkets;

        // Create test Accounts
        List<Account> newAccounts = new List<Account>();
        for(Integer i = 0; i < accountCount; i++) {
            Account testAccount = new Account(
                Name = 'Test Account ' + i,
                BillingStreet = '123 Washington',
                BillingCity = 'Seattle',
                BillingState = 'Washington',
                BillingPostalCode = '12345',
                BillingCountry = 'United States',
                Market__c = newMarkets.get(i).Id
            );

            newAccounts.add(testAccount);            
        }
        insert newAccounts;

        // Create Opps
        List<Opportunity> newOpps = new List<Opportunity>();
        for(Integer i = 0; i < accountCount; i++) {
            for(Integer j = 0; j < oppCount; j++) {
                Opportunity testOpportunity = new Opportunity(
                    Name = 'Test Opportunity ' + j,
                    StageName = 'Prospecting',
                    CloseDate = Date.today().addDays(30),
                    AccountId = newAccounts.get(i).Id,
                    Pricebook2Id = Test.getStandardPricebookId(),
                    Boostr_Media_Plan_Sync_Status__c = 'Pending' 
                );

                newOpps.add(testOpportunity);
            }
        }
        insert newOpps;

        // Create test Products
        List<Revenue_Code_Mapping__c> newRecCodeMaps = new List<Revenue_Code_Mapping__c>();
        List<Product2> newProducts = new List<Product2>();
        for(Integer i = 0; i < accountCount; i++) {
            Product2 adanProduct = new Product2(
                Name = 'ADAN Product',
                Market__c = newMarkets.get(i).Id,
                IsActive = true,
                Revenue_Bucket__c = 'ADAN',
                Family = 'Digital'
            );

            Revenue_Code_Mapping__c recCodeMap1 = new Revenue_Code_Mapping__c(
                Mapping__c = 'Entitlement',
                Revenue_Codes__c = '1234' + i
            );

            Product2 oodisProduct = new Product2(
                Name = 'OODIS Product',
                Market__c = newMarkets.get(i).Id,
                IsActive = true,
                Revenue_Bucket__c = 'OODIS',
                Family = 'Digital'
            );

            Revenue_Code_Mapping__c recCodeMap2 = new Revenue_Code_Mapping__c(
                Mapping__c = 'Events',
                Revenue_Codes__c = '12345' + i
            );

            Product2 extseaProduct = new Product2(
                Name = 'EXTSEA Product',
                Market__c = newMarkets.get(i).Id,
                IsActive = true,
                Revenue_Bucket__c = 'EXTSEA',
                Family = 'Digital'
            );

            Revenue_Code_Mapping__c recCodeMap3 = new Revenue_Code_Mapping__c(
                Mapping__c = 'EAN',
                Revenue_Codes__c = '123' + i
            );

            Product2 radioProduct = new Product2(
                Name = 'Radio Product',
                Market__c = newMarkets.get(i).Id,
                IsActive = true,
                Family = 'Radio'
            );

            Revenue_Code_Mapping__c recCodeMap4 = new Revenue_Code_Mapping__c(
                Mapping__c = 'Extension',
                Revenue_Codes__c = '123456' + i
            );

            newProducts.add(adanProduct);
            newProducts.add(oodisProduct);
            newProducts.add(extseaProduct);
            newProducts.add(radioProduct);

            newRecCodeMaps.add(recCodeMap1);
            newRecCodeMaps.add(recCodeMap2);
            newRecCodeMaps.add(recCodeMap3);
            newRecCodeMaps.add(recCodeMap4);
        }
        insert newProducts;
        insert newRecCodeMaps;

        List<PricebookEntry> newPBEs = new List<PricebookEntry>();
        List<Line_Item_Revenue_Code_Mapping__c> newRevMappings = new List<Line_Item_Revenue_Code_Mapping__c>();
        for(Integer i = 0; i < newProducts.size(); i++) {
            PricebookEntry testPBE = new PricebookEntry(
                Product2Id = newProducts.get(i).Id,
                IsActive = true,
                UnitPrice = 1000,
                Pricebook2Id = Test.getStandardPricebookId()
            );
            newPBEs.add(testPBE);

            Line_Item_Revenue_Code_Mapping__c revMapping = new Line_Item_Revenue_Code_Mapping__c(
                Name = 'RevMapping ' + i,
                Line_Item__c = newProducts.get(i).Id,
                Revenue_Code_Mapping__c = newRecCodeMaps.get(i).Id
            );
            newRevMappings.add(revMapping);
        }
        insert newPBEs;
        insert newRevMappings;

        // Create test Boostr_Revenue_Schedule__c records
        List<String> revenueBucket = new List<String> {'ADAN', 'OODIS', 'EXTSEA'};
        List<Boostr_Revenue_Schedule__c> boostrItems = new List<Boostr_Revenue_Schedule__c>();
        for (Integer i = 0; i < newOpps.size(); i++) {
            for(Integer j = 0; j < boostrRevenueScheduleCount; j++) {
                Boostr_Revenue_Schedule__c brs = new Boostr_Revenue_Schedule__c(
                    Opportunity__c = newOpps.get(i).Id,
                    Start_Date__c = Date.today().addDays(30 * j),
                    End_Date__c = Date.today().addDays(30 * (j + 1)),
                    Amount__c = 1000,
                    Revenue_Bucket__c = revenueBucket.get(Math.mod(j, 3))
                );

                boostrItems.add(brs);
            }
        }

        insert boostrItems;
    }

    @isTest
    static void testAfterInsert_SingleSuccessNoTrigger_TestDelete() {
        createTestData(1, 1, 1);
        List<Boostr_Revenue_Schedule__c> boostrItems = [SELECT Id, Opportunity__c, Account_Market__c, Account_Market_Deployment_Date__c, Revenue_Bucket__c, Amount__c, Start_Date__c, End_Date__c FROM Boostr_Revenue_Schedule__c];
        System.assertEquals(1, boostrItems.size(), 'There should be one BRS record existing');
        
        List<PriceBookEntry> radioProducts = [SELECT Id, Product2.Family, Product2Id FROM PriceBookEntry WHERE Product2.Family = 'Radio'];
        System.assertEquals(1, radioProducts.size(), 'There should be one existing radio product');

        List<Line_Item_Revenue_Code_Mapping__c> revenueCodeMappingList = [SELECT Revenue_Code_Mapping_Name__c, Line_Item__c FROM Line_Item_Revenue_Code_Mapping__c WHERE Line_Item__c = :radioProducts.get(0).Product2Id];
        System.assertEquals(1, revenueCodeMappingList.size(), 'There should be one rev code mapping record');
        
        List<PriceBookEntry> digitalProducts = [SELECT Id, Product2.Family, Product2Id FROM PriceBookEntry WHERE Product2.Family = 'Digital'];
        System.assertEquals(3, digitalProducts.size(), 'There should be three existing digital products');

        List<Line_Item_Revenue_Code_Mapping__c> digitalRevenueCodeMappingList = [SELECT Revenue_Code_Mapping_Name__c, Line_Item__c FROM Line_Item_Revenue_Code_Mapping__c WHERE Line_Item__c IN (:digitalProducts.get(0).Product2Id, :digitalProducts.get(1).Product2Id)];
        System.assertEquals(2, digitalRevenueCodeMappingList.size(), 'There should be two rev code mapping records returned');
        
        Set<Id> oppIds = new Set<Id>();
        for(Boostr_Revenue_Schedule__c brs : boostrItems) {
            oppIds.add(brs.Opportunity__c);
        }

        // Clear the logic to before the trigger ran.
        delete [SELECT Id FROM OpportunityLineItem WHERE OpportunityId IN :oppIds];

        List<Opportunity> updateOpps = new List<Opportunity>();
        for (Id oppId: oppIds) {
            updateOpps.add(new Opportunity(Id=oppId, Boostr_Media_Plan_Sync_Status__c='Pending'));
        }
        update updateOpps;

        OpportunityLineItem newOLI = new OpportunityLineItem(
            OpportunityId = boostrItems.get(0).Opportunity__c,
            PriceBookEntryId = radioProducts.get(0).Id,
            Product2Id = radioProducts.get(0).Product2Id,
            Quantity = 1,
            UnitPrice = 1500,
            Total_Budget__c = 1500,
            Line_Item_Type__c = radioProducts.get(0).Product2.Family,
            Flight_Start_Date__c = Date.today(),
            Flight_End_Date__c = Date.today().addDays(7),
            Revenue_Code__c = revenueCodeMappingList.get(0).Id,
            Description = ''
        );

        OpportunityLineItem newOLIDigital = new OpportunityLineItem(
            OpportunityId = boostrItems.get(0).Opportunity__c,
            PriceBookEntryId = digitalProducts.get(0).Id,
            Product2Id = digitalProducts.get(0).Product2Id,
            Quantity = 1,
            UnitPrice = 1500,
            Total_Budget__c = 1500,
            Line_Item_Type__c = digitalProducts.get(0).Product2.Family,
            Flight_Start_Date__c = Date.today(),
            Flight_End_Date__c = Date.today().addDays(7),
            Revenue_Code__c = digitalRevenueCodeMappingList.get(0).Id,
            Description = ''
        );

        OpportunityLineItem newOLIDigital2 = new OpportunityLineItem(
            OpportunityId = boostrItems.get(0).Opportunity__c,
            PriceBookEntryId = digitalProducts.get(1).Id,
            Product2Id = digitalProducts.get(1).Product2Id,
            Quantity = 1,
            UnitPrice = 1500,
            Total_Budget__c = 1500,
            Line_Item_Type__c = digitalProducts.get(1).Product2.Family,
            Flight_Start_Date__c = Date.today(),
            Flight_End_Date__c = Date.today().addDays(7),
            Revenue_Code__c = digitalRevenueCodeMappingList.get(1).Id,
            Description = ''
        );

        insert new List<OpportunityLineItem>{newOLI, newOLIDigital, newOLIDigital2};

        List<OpportunityLineItem> existingOLIs = [
            SELECT Id, OpportunityId, PriceBookEntryId, Total_Budget__c
            FROM OpportunityLineItem
            WHERE OpportunityId IN :oppIds
        ];

        Decimal totalBudget = 0;
        for(OpportunityLineItem oli : existingOLIs) {
            totalBudget += oli.Total_Budget__c;
        }

        System.assertEquals(3, existingOLIs.size(), 'There should be three existing line items already');
        System.assertEquals(4500, totalBudget, 'Total budget should be 4500');

        Test.startTest();
        Boostr_Integration_Setting__mdt settings = Boostr_Integration_Setting__mdt.getInstance('Main');    
        V2SABoostrRevenueScheduleHandler handler = new V2SABoostrRevenueScheduleHandler(boostrItems, null, null, null, settings);
        handler.afterInsert();

        List<OpportunityLineItem> resultOLIs = [
            SELECT Id, OpportunityId, PriceBookEntryId, Total_Budget__c
            FROM OpportunityLineItem
            WHERE OpportunityId IN :oppIds
        ];

        Decimal resultBudget = 0;
        for(OpportunityLineItem oli : resultOLIs) {
            resultBudget += oli.Total_Budget__c;
        }

        System.assertEquals(2, resultOLIs.size(), 'There should be two line items after creating a new one and deleting the previous digital lines');
        System.assertEquals(2500, resultBudget, 'Total budget should be 2500 after the class');

        List<Opportunity> updatedOpportunity = [SELECT Id, Boostr_Media_Plan_Sync_Status__c FROM Opportunity WHERE Id IN :oppIds];
        System.assertEquals(1, updatedOpportunity.size(), 'There should be one existing Opportunity record');

        System.assertEquals('Success', updatedOpportunity.get(0).Boostr_Media_Plan_Sync_Status__c, 'Expected sync status to be "Success".');

        Test.stopTest();
    }

    @isTest
    static void testAfterInsert_SingleSuccessTrigger() {
        createTestData(1, 1, 1);      
        List<Boostr_Revenue_Schedule__c> boostrItems = [SELECT Id, Opportunity__c, Account_Market__c, Account_Market_Deployment_Date__c, Revenue_Bucket__c, Amount__c, Start_Date__c, End_Date__c FROM Boostr_Revenue_Schedule__c];
        System.assertEquals(1, boostrItems.size(), 'There should be one BRS record existing');

        Set<Id> oppIds = new Set<Id>();
        for(Boostr_Revenue_Schedule__c brs : boostrItems) {
            oppIds.add(brs.Opportunity__c);
        }

        List<OpportunityLineItem> existingOLIs = [
            SELECT Id, OpportunityId, PriceBookEntryId, Total_Budget__c
            FROM OpportunityLineItem
            WHERE OpportunityId IN :oppIds
        ];

        Decimal totalBudget = 0;
        for(OpportunityLineItem oli : existingOLIs) {
            totalBudget += oli.Total_Budget__c;
        }

        System.assertEquals(1, existingOLIs.size(), 'There should be one existing line item created from the Trigger');
        System.assertEquals(1000, totalBudget, 'Total budget should be 1000');

        List<Opportunity> updatedOpportunity = [SELECT Id, Boostr_Media_Plan_Sync_Status__c FROM Opportunity WHERE Id IN :oppIds ];
        System.assertEquals(1, updatedOpportunity.size(), 'There should be one existing Opportunity record');
        System.assertEquals('Success', updatedOpportunity.get(0).Boostr_Media_Plan_Sync_Status__c, 'Expected sync status to be "Success".');
    }

    @isTest
    static void testHandleAfterInsertOrUpdate_BulkSuccessTrigger() {  
        Integer accountCount = 4;
        Integer oppCount = 1;
        Integer brsCount = 50;
        Decimal pricePerBRS = 1000;

        Integer createdOpps = accountCount * oppCount; 
        Integer createdBRSs = accountCount * oppCount * brsCount;

        createTestData(accountCount, oppCount, brsCount);         

        List<Boostr_Revenue_Schedule__c> boostrItems = [SELECT Id, Opportunity__c, Account_Market__c, Revenue_Bucket__c, Account_Market_Deployment_Date__c, Amount__c, Start_Date__c, End_Date__c FROM Boostr_Revenue_Schedule__c];
        System.assertEquals(createdBRSs, boostrItems.size(), 'There should be 200 BRS record existing');

        List<Opportunity> updatedOpportunities = [SELECT Id, Boostr_Media_Plan_Sync_Status__c FROM Opportunity];
        System.assertEquals(createdOpps, updatedOpportunities.size(), 'There should be 4 Opportunity records');

        List<OpportunityLineItem> existingOLIs = [SELECT Id, OpportunityId, PriceBookEntryId, Total_Budget__c FROM OpportunityLineItem];
        System.assertEquals(createdBRSs, boostrItems.size(), 'There should be 200 OLIs record existing');

        Map<Id, List<OpportunityLineItem>> OLIsPerOpp = new Map<Id, List<OpportunityLineItem>>();
        for(OpportunityLineItem oli : existingOLIs) {
            if(!OLIsPerOpp.containsKey(oli.OpportunityId)) {
                OLIsPerOpp.put(oli.OpportunityId, new List<OpportunityLineItem>());
            }

            OLIsPerOpp.get(oli.OpportunityId).add(oli);
        }

        Map<Id, List<Boostr_Revenue_Schedule__c>> BRSsPerOpp = new Map<Id, List<Boostr_Revenue_Schedule__c>>();
        for(Boostr_Revenue_Schedule__c brs : boostrItems) {
            if(!BRSsPerOpp.containsKey(brs.Opportunity__c)) {
                BRSsPerOpp.put(brs.Opportunity__c, new List<Boostr_Revenue_Schedule__c>());
            }

            BRSsPerOpp.get(brs.Opportunity__c).add(brs);
        }

        for(Opportunity opp : updatedOpportunities) {
            System.assertEquals('Success', opp.Boostr_Media_Plan_Sync_Status__c, 'Expected sync status to be "Success".');

            Decimal totalBudget = 0;
            Integer brsCountForOpp = BRSsPerOpp.get(opp.Id).size();
            List<OpportunityLineItem> OLIsForOpp = OLIsPerOpp.get(opp.Id);

            for(OpportunityLineItem oli : OlIsForOpp) {
                totalBudget += oli.Total_Budget__c;
            }

            System.assertEquals(brsCountForOpp, OLIsForOpp.size(), 'There should be the same amount of BRS records as the OLIs for an Opportunity');
            System.assertEquals(pricePerBRS * brsCountForOpp, totalBudget, 'Total budget should be the same as the price per BRS times the count');
        }
    }

    @isTest
    static void testHandleAfterInsertOrUpdate_SingleFailureTrigger_NoPBEs() {
        createTestData(1, 1, 1);      
        
        List<Boostr_Revenue_Schedule__c> boostrItems = [SELECT Id, Name, Opportunity__c, Account_Market__c, Revenue_Bucket__c, Account_Market_Deployment_Date__c, Amount__c, Start_Date__c, End_Date__c, Opportunity__r.Account.Market__r.Name, Opportunity__r.Pricebook2Id FROM Boostr_Revenue_Schedule__c];
        System.assertEquals(1, boostrItems.size(), 'There should be one BRS record existing');

        Set<Id> oppIds = new Set<Id>();
        Set<String> revenueBuckets = new Set<String>();
        for(Boostr_Revenue_Schedule__c brs : boostrItems) {
            oppIds.add(brs.Opportunity__c);
            revenueBuckets.add(brs.Revenue_Bucket__c);
        }
        
        List<PriceBookEntry> radioProducts = [SELECT Id, Product2.Family, Product2Id FROM PriceBookEntry WHERE Product2.Family = 'Radio'];
        System.assertEquals(1, radioProducts.size(), 'There should be one existing radio product');

        List<Line_Item_Revenue_Code_Mapping__c> revenueCodeMappingList = [SELECT Revenue_Code_Mapping_Name__c, Line_Item__c FROM Line_Item_Revenue_Code_Mapping__c WHERE Line_Item__c = :radioProducts.get(0).Product2Id];
        System.assertEquals(1, revenueCodeMappingList.size(), 'There should be one rev code mapping record');
        
        List<PriceBookEntry> digitalProducts = [SELECT Id, Product2.Family, Product2Id FROM PriceBookEntry WHERE Product2.Family = 'Digital' AND Product2.Revenue_Bucket__c != :revenueBuckets];
        System.assertEquals(2, digitalProducts.size(), 'There should be two existing digital products');

        List<Line_Item_Revenue_Code_Mapping__c> digitalRevenueCodeMappingList = [SELECT Revenue_Code_Mapping_Name__c, Line_Item__c FROM Line_Item_Revenue_Code_Mapping__c WHERE Line_Item__c IN (:digitalProducts.get(0).Product2Id, :digitalProducts.get(1).Product2Id)];
        System.assertEquals(2, digitalRevenueCodeMappingList.size(), 'There should be two rev code mapping records returned');        

        // Clear the logic to before the trigger ran.
        delete [SELECT Id FROM OpportunityLineItem WHERE OpportunityId IN :oppIds];
        
        List<Opportunity> updateOpps = new List<Opportunity>();
        for (Id oppId: oppIds) {
            updateOpps.add(new Opportunity(Id=oppId, Boostr_Media_Plan_Sync_Status__c='Pending'));
        }
        update updateOpps;

        // Clear the PricebookEntry records to test the solution.
        delete [SELECT Id FROM PricebookEntry WHERE Product2.Revenue_Bucket__c IN :revenueBuckets];

        OpportunityLineItem newOLI = new OpportunityLineItem(
            OpportunityId = boostrItems.get(0).Opportunity__c,
            PriceBookEntryId = radioProducts.get(0).Id,
            Product2Id = radioProducts.get(0).Product2Id,
            Quantity = 1,
            UnitPrice = 1500,
            Total_Budget__c = 1500,
            Line_Item_Type__c = radioProducts.get(0).Product2.Family,
            Flight_Start_Date__c = Date.today(),
            Flight_End_Date__c = Date.today().addDays(7),
            Revenue_Code__c = revenueCodeMappingList.get(0).Id,
            Description = ''
        );

        OpportunityLineItem newOLIDigital = new OpportunityLineItem(
            OpportunityId = boostrItems.get(0).Opportunity__c,
            PriceBookEntryId = digitalProducts.get(0).Id,
            Product2Id = digitalProducts.get(0).Product2Id,
            Quantity = 1,
            UnitPrice = 1500,
            Total_Budget__c = 1500,
            Line_Item_Type__c = digitalProducts.get(0).Product2.Family,
            Flight_Start_Date__c = Date.today(),
            Flight_End_Date__c = Date.today().addDays(7),
            Revenue_Code__c = digitalRevenueCodeMappingList.get(0).Id,
            Description = ''
        );

        OpportunityLineItem newOLIDigital2 = new OpportunityLineItem(
            OpportunityId = boostrItems.get(0).Opportunity__c,
            PriceBookEntryId = digitalProducts.get(1).Id,
            Product2Id = digitalProducts.get(1).Product2Id,
            Quantity = 1,
            UnitPrice = 1500,
            Total_Budget__c = 1500,
            Line_Item_Type__c = digitalProducts.get(1).Product2.Family,
            Flight_Start_Date__c = Date.today(),
            Flight_End_Date__c = Date.today().addDays(7),
            Revenue_Code__c = digitalRevenueCodeMappingList.get(1).Id,
            Description = ''
        );

        insert new List<OpportunityLineItem>{newOLI, newOLIDigital, newOLIDigital2};

        List<OpportunityLineItem> existingOLIs = [
            SELECT Id, OpportunityId, PriceBookEntryId, Total_Budget__c
            FROM OpportunityLineItem
            WHERE OpportunityId IN :oppIds
        ];

        Decimal totalBudget = 0;
        for(OpportunityLineItem oli : existingOLIs) {
            totalBudget += oli.Total_Budget__c;
        }

        System.assertEquals(3, existingOLIs.size(), 'There should be three existing line items already');
        System.assertEquals(4500, totalBudget, 'Total budget should be 4500');

        Test.startTest();
        Boostr_Integration_Setting__mdt settings = Boostr_Integration_Setting__mdt.getInstance('Main');    
        V2SABoostrRevenueScheduleHandler handler = new V2SABoostrRevenueScheduleHandler(boostrItems, null, null, null, settings);
        handler.afterInsert();

        List<OpportunityLineItem> resultOLIs = [
            SELECT Id, OpportunityId, PriceBookEntryId, Total_Budget__c
            FROM OpportunityLineItem
            WHERE OpportunityId IN :oppIds
        ];

        Decimal resultBudget = 0;
        for(OpportunityLineItem oli : resultOLIs) {
            resultBudget += oli.Total_Budget__c;
        }

        for(Boostr_Revenue_Schedule__c brs : boostrItems) {
            String errorMessage = brs.Opportunity__r.Account.Market__r.Name + ' ' + brs.Revenue_Bucket__c + ' has no valid Pricebook Entry for the Pricebook: ' + brs.Opportunity__r.Pricebook2Id;
            List<Database.Error> errorList = brs.getErrors();
            
            System.assertEquals(1, errorList.size(), 'There should be an error on every BRS');
            System.assertEquals(errorMessage, errorList.get(0).getMessage(), 'The error returned by the trigger does not match');
        }

        System.assertEquals(existingOLIs.size(), resultOLIs.size(), 'There should be the same number of lines as before the trigger ran because of the error');
        System.assertEquals(totalBudget, resultBudget, 'Total budget should be the same it was before the trigger ran because of the error');

        List<Opportunity> updatedOpportunity = [SELECT Id, Boostr_Media_Plan_Sync_Status__c FROM Opportunity WHERE Id IN :oppIds ];
        System.assertEquals(1, updatedOpportunity.size(), 'There should be one existing Opportunity record');

        System.assertEquals('Pending', updatedOpportunity.get(0).Boostr_Media_Plan_Sync_Status__c, 'Expected sync status to be "Pending".');
        Test.stopTest();
    }

    @isTest
    static void testHandleAfterInsertOrUpdate_SingleFailureTrigger_NoMarket() {
        createTestData(1, 1, 1);     

        // Clear the Account Market to test the solution.
        List<Account> accountList = [SELECT Id, Market__c FROM Account];
        List<Account> updateAccounts = new List<Account>();
        for (Account acc : accountList) {
            updateAccounts.add(new Account(Id=acc.Id, Market__c=null));
        }
        update updateAccounts;
        
        List<Boostr_Revenue_Schedule__c> boostrItems = [SELECT Id, Name, Opportunity__c, Account_Market__c, Account_Market_Deployment_Date__c, Revenue_Bucket__c, Amount__c, Start_Date__c, End_Date__c, Opportunity__r.Account.Market__r.Name, Opportunity__r.Pricebook2Id FROM Boostr_Revenue_Schedule__c];
        System.assertEquals(1, boostrItems.size(), 'There should be one BRS record existing');

        Set<Id> oppIds = new Set<Id>();
        Set<String> revenueBuckets = new Set<String>();
        for(Boostr_Revenue_Schedule__c brs : boostrItems) {
            oppIds.add(brs.Opportunity__c);
            revenueBuckets.add(brs.Revenue_Bucket__c);
        }
        
        List<PriceBookEntry> radioProducts = [SELECT Id, Product2.Family, Product2Id FROM PriceBookEntry WHERE Product2.Family = 'Radio'];
        System.assertEquals(1, radioProducts.size(), 'There should be one existing radio product');

        List<Line_Item_Revenue_Code_Mapping__c> revenueCodeMappingList = [SELECT Revenue_Code_Mapping_Name__c, Line_Item__c FROM Line_Item_Revenue_Code_Mapping__c WHERE Line_Item__c = :radioProducts.get(0).Product2Id];
        System.assertEquals(1, revenueCodeMappingList.size(), 'There should be one rev code mapping record');
        
        List<PriceBookEntry> digitalProducts = [SELECT Id, Product2.Family, Product2Id FROM PriceBookEntry WHERE Product2.Family = 'Digital' AND Product2.Revenue_Bucket__c != :revenueBuckets];
        System.assertEquals(2, digitalProducts.size(), 'There should be two existing digital products');

        List<Line_Item_Revenue_Code_Mapping__c> digitalRevenueCodeMappingList = [SELECT Revenue_Code_Mapping_Name__c, Line_Item__c FROM Line_Item_Revenue_Code_Mapping__c WHERE Line_Item__c IN (:digitalProducts.get(0).Product2Id, :digitalProducts.get(1).Product2Id)];
        System.assertEquals(2, digitalRevenueCodeMappingList.size(), 'There should be two rev code mapping records returned');        

        // Clear the logic to before the trigger ran.
        delete [SELECT Id FROM OpportunityLineItem WHERE OpportunityId IN :oppIds];
        
        List<Opportunity> updateOpps = new List<Opportunity>();
        for (Id oppId : oppIds) {
            updateOpps.add(new Opportunity(Id=oppId, Boostr_Media_Plan_Sync_Status__c='Pending'));
        }
        update updateOpps;

        OpportunityLineItem newOLI = new OpportunityLineItem(
            OpportunityId = boostrItems.get(0).Opportunity__c,
            PriceBookEntryId = radioProducts.get(0).Id,
            Product2Id = radioProducts.get(0).Product2Id,
            Quantity = 1,
            UnitPrice = 1500,
            Total_Budget__c = 1500,
            Line_Item_Type__c = radioProducts.get(0).Product2.Family,
            Flight_Start_Date__c = Date.today(),
            Flight_End_Date__c = Date.today().addDays(7),
            Revenue_Code__c = revenueCodeMappingList.get(0).Id,
            Description = ''
        );

        OpportunityLineItem newOLIDigital = new OpportunityLineItem(
            OpportunityId = boostrItems.get(0).Opportunity__c,
            PriceBookEntryId = digitalProducts.get(0).Id,
            Product2Id = digitalProducts.get(0).Product2Id,
            Quantity = 1,
            UnitPrice = 1500,
            Total_Budget__c = 1500,
            Line_Item_Type__c = digitalProducts.get(0).Product2.Family,
            Flight_Start_Date__c = Date.today(),
            Flight_End_Date__c = Date.today().addDays(7),
            Revenue_Code__c = digitalRevenueCodeMappingList.get(0).Id,
            Description = ''
        );

        OpportunityLineItem newOLIDigital2 = new OpportunityLineItem(
            OpportunityId = boostrItems.get(0).Opportunity__c,
            PriceBookEntryId = digitalProducts.get(1).Id,
            Product2Id = digitalProducts.get(1).Product2Id,
            Quantity = 1,
            UnitPrice = 1500,
            Total_Budget__c = 1500,
            Line_Item_Type__c = digitalProducts.get(1).Product2.Family,
            Flight_Start_Date__c = Date.today(),
            Flight_End_Date__c = Date.today().addDays(7),
            Revenue_Code__c = digitalRevenueCodeMappingList.get(1).Id,
            Description = ''
        );

        insert new List<OpportunityLineItem>{newOLI, newOLIDigital, newOLIDigital2};

        List<OpportunityLineItem> existingOLIs = [
            SELECT Id, OpportunityId, PriceBookEntryId, Total_Budget__c
            FROM OpportunityLineItem
            WHERE OpportunityId IN :oppIds
        ];

        Decimal totalBudget = 0;
        for(OpportunityLineItem oli : existingOLIs) {
            totalBudget += oli.Total_Budget__c;
        }

        System.assertEquals(3, existingOLIs.size(), 'There should be three existing line items already');
        System.assertEquals(4500, totalBudget, 'Total budget should be 4500');

        Test.startTest();
        Boostr_Integration_Setting__mdt settings = Boostr_Integration_Setting__mdt.getInstance('Main');    
        V2SABoostrRevenueScheduleHandler handler = new V2SABoostrRevenueScheduleHandler(boostrItems, null, null, null, settings);
        handler.afterInsert();

        List<OpportunityLineItem> resultOLIs = [
            SELECT Id, OpportunityId, PriceBookEntryId, Total_Budget__c
            FROM OpportunityLineItem
            WHERE OpportunityId IN :oppIds
        ];

        Decimal resultBudget = 0;
        for(OpportunityLineItem oli : resultOLIs) {
            resultBudget += oli.Total_Budget__c;
        }

        System.assertEquals(existingOLIs.size(), resultOLIs.size(), 'There should be the same number of lines as before the trigger ran because of the error');
        System.assertEquals(totalBudget, resultBudget, 'Total budget should be the same it was before the trigger ran because of the error');

        List<Opportunity> updatedOpportunity = [SELECT Id, Boostr_Media_Plan_Sync_Status__c FROM Opportunity WHERE Id IN :oppIds ];
        System.assertEquals(1, updatedOpportunity.size(), 'There should be one existing Opportunity record');

        System.assertEquals('Pending', updatedOpportunity.get(0).Boostr_Media_Plan_Sync_Status__c, 'Expected sync status to be "Pending".');
        Test.stopTest();
    }

    @isTest
    static void testHandleAfterInsertOrUpdate_SingleFailureTrigger_NoOpportunity() {
        createTestData(1, 1, 1);     
            
        List<Boostr_Revenue_Schedule__c> boostrItems = [SELECT Id, Name, Opportunity__c, Account_Market__c, Account_Market_Deployment_Date__c, Revenue_Bucket__c, Amount__c, Start_Date__c, End_Date__c, Opportunity__r.Account.Market__r.Name, Opportunity__r.Pricebook2Id FROM Boostr_Revenue_Schedule__c];
        System.assertEquals(1, boostrItems.size(), 'There should be one BRS record existing');

        Set<Id> oppIds = new Set<Id>();
        Set<String> revenueBuckets = new Set<String>();
        for(Boostr_Revenue_Schedule__c brs : boostrItems) {
            oppIds.add(brs.Opportunity__c);
            revenueBuckets.add(brs.Revenue_Bucket__c);
        }

        // Clear the Opportunity from the BRS to test the solution    
        List<Boostr_Revenue_Schedule__c> boostrItems2 = new List<Boostr_Revenue_Schedule__c>();
        boostrItems2.add(new Boostr_Revenue_Schedule__c(
            Opportunity__c = null,
            Revenue_Bucket__c =  boostrItems.get(0).Revenue_Bucket__c,
            Amount__c =  boostrItems.get(0).Amount__c,
            Start_Date__c =  boostrItems.get(0).Start_Date__c,
            End_Date__c =  boostrItems.get(0).End_Date__c
        ));
        
        List<PriceBookEntry> radioProducts = [SELECT Id, Product2.Family, Product2Id FROM PriceBookEntry WHERE Product2.Family = 'Radio'];
        System.assertEquals(1, radioProducts.size(), 'There should be one existing radio product');

        List<Line_Item_Revenue_Code_Mapping__c> revenueCodeMappingList = [SELECT Revenue_Code_Mapping_Name__c, Line_Item__c FROM Line_Item_Revenue_Code_Mapping__c WHERE Line_Item__c = :radioProducts.get(0).Product2Id];
        System.assertEquals(1, revenueCodeMappingList.size(), 'There should be one rev code mapping record');
        
        List<PriceBookEntry> digitalProducts = [SELECT Id, Product2.Family, Product2Id FROM PriceBookEntry WHERE Product2.Family = 'Digital' AND Product2.Revenue_Bucket__c != :revenueBuckets];
        System.assertEquals(2, digitalProducts.size(), 'There should be two existing digital products');

        List<Line_Item_Revenue_Code_Mapping__c> digitalRevenueCodeMappingList = [SELECT Revenue_Code_Mapping_Name__c, Line_Item__c FROM Line_Item_Revenue_Code_Mapping__c WHERE Line_Item__c IN (:digitalProducts.get(0).Product2Id, :digitalProducts.get(1).Product2Id)];
        System.assertEquals(2, digitalRevenueCodeMappingList.size(), 'There should be two rev code mapping records returned');        

        // Clear the logic to before the trigger ran.
        delete [SELECT Id FROM OpportunityLineItem WHERE OpportunityId IN :oppIds];
        
        List<Opportunity> updateOpps = new List<Opportunity>();
        for (Id oppId : oppIds) {
            updateOpps.add(new Opportunity(Id=oppId, Boostr_Media_Plan_Sync_Status__c='Pending'));
        }
        update updateOpps;

        OpportunityLineItem newOLI = new OpportunityLineItem(
            OpportunityId = boostrItems.get(0).Opportunity__c,
            PriceBookEntryId = radioProducts.get(0).Id,
            Product2Id = radioProducts.get(0).Product2Id,
            Quantity = 1,
            UnitPrice = 1500,
            Total_Budget__c = 1500,
            Line_Item_Type__c = radioProducts.get(0).Product2.Family,
            Flight_Start_Date__c = Date.today(),
            Flight_End_Date__c = Date.today().addDays(7),
            Revenue_Code__c = revenueCodeMappingList.get(0).Id,
            Description = ''
        );

        OpportunityLineItem newOLIDigital = new OpportunityLineItem(
            OpportunityId = boostrItems.get(0).Opportunity__c,
            PriceBookEntryId = digitalProducts.get(0).Id,
            Product2Id = digitalProducts.get(0).Product2Id,
            Quantity = 1,
            UnitPrice = 1500,
            Total_Budget__c = 1500,
            Line_Item_Type__c = digitalProducts.get(0).Product2.Family,
            Flight_Start_Date__c = Date.today(),
            Flight_End_Date__c = Date.today().addDays(7),
            Revenue_Code__c = digitalRevenueCodeMappingList.get(0).Id,
            Description = ''
        );

        OpportunityLineItem newOLIDigital2 = new OpportunityLineItem(
            OpportunityId = boostrItems.get(0).Opportunity__c,
            PriceBookEntryId = digitalProducts.get(1).Id,
            Product2Id = digitalProducts.get(1).Product2Id,
            Quantity = 1,
            UnitPrice = 1500,
            Total_Budget__c = 1500,
            Line_Item_Type__c = digitalProducts.get(1).Product2.Family,
            Flight_Start_Date__c = Date.today(),
            Flight_End_Date__c = Date.today().addDays(7),
            Revenue_Code__c = digitalRevenueCodeMappingList.get(1).Id,
            Description = ''
        );

        insert new List<OpportunityLineItem>{newOLI, newOLIDigital, newOLIDigital2};

        List<OpportunityLineItem> existingOLIs = [
            SELECT Id, OpportunityId, PriceBookEntryId, Total_Budget__c
            FROM OpportunityLineItem
            WHERE OpportunityId IN :oppIds
        ];

        Decimal totalBudget = 0;
        for(OpportunityLineItem oli : existingOLIs) {
            totalBudget += oli.Total_Budget__c;
        }

        System.assertEquals(3, existingOLIs.size(), 'There should be three existing line items already');
        System.assertEquals(4500, totalBudget, 'Total budget should be 4500');

        Test.startTest();
        Boostr_Integration_Setting__mdt settings = Boostr_Integration_Setting__mdt.getInstance('Main');    
        V2SABoostrRevenueScheduleHandler handler = new V2SABoostrRevenueScheduleHandler(boostrItems2, null, null, null, settings);
        handler.afterInsert();

        List<OpportunityLineItem> resultOLIs = [
            SELECT Id, OpportunityId, PriceBookEntryId, Total_Budget__c
            FROM OpportunityLineItem
            WHERE OpportunityId IN :oppIds
        ];

        Decimal resultBudget = 0;
        for(OpportunityLineItem oli : resultOLIs) {
            resultBudget += oli.Total_Budget__c;
        }

        System.assertEquals(existingOLIs.size(), resultOLIs.size(), 'There should be the same number of lines as before the trigger ran because of the error');
        System.assertEquals(totalBudget, resultBudget, 'Total budget should be the same it was before the trigger ran because of the error');

        List<Opportunity> updatedOpportunity = [SELECT Id, Boostr_Media_Plan_Sync_Status__c FROM Opportunity WHERE Id IN :oppIds ];
        System.assertEquals(1, updatedOpportunity.size(), 'There should be one existing Opportunity record');

        System.assertEquals('Pending', updatedOpportunity.get(0).Boostr_Media_Plan_Sync_Status__c, 'Expected sync status to be "Pending".');
        Test.stopTest();
    }

    @isTest
    static void testHandleAfterInsertOrUpdate_SingleFailureTrigger_NoRevenueCode() {
        createTestData(1, 1, 1);      
        
        List<Boostr_Revenue_Schedule__c> boostrItems = [SELECT Id, Name, Opportunity__c, Account_Market__c, Revenue_Bucket__c, Account_Market_Deployment_Date__c, Amount__c, Start_Date__c, End_Date__c, Opportunity__r.Account.Market__r.Name, Opportunity__r.Pricebook2Id FROM Boostr_Revenue_Schedule__c];
        System.assertEquals(1, boostrItems.size(), 'There should be one BRS record existing');

        Set<Id> oppIds = new Set<Id>();
        Set<String> revenueBuckets = new Set<String>();
        for(Boostr_Revenue_Schedule__c brs : boostrItems) {
            oppIds.add(brs.Opportunity__c);
            revenueBuckets.add(brs.Revenue_Bucket__c);
        }
        
        List<PriceBookEntry> radioProducts = [SELECT Id, Product2.Family, Product2Id FROM PriceBookEntry WHERE Product2.Family = 'Radio'];
        System.assertEquals(1, radioProducts.size(), 'There should be one existing radio product');

        List<Line_Item_Revenue_Code_Mapping__c> revenueCodeMappingList = [SELECT Revenue_Code_Mapping_Name__c, Line_Item__c FROM Line_Item_Revenue_Code_Mapping__c WHERE Line_Item__c = :radioProducts.get(0).Product2Id];
        System.assertEquals(1, revenueCodeMappingList.size(), 'There should be one rev code mapping record');
        
        List<PriceBookEntry> digitalProducts = [SELECT Id, Product2.Family, Product2Id FROM PriceBookEntry WHERE Product2.Family = 'Digital' AND Product2.Revenue_Bucket__c != :revenueBuckets];
        System.assertEquals(2, digitalProducts.size(), 'There should be two existing digital products');

        List<Line_Item_Revenue_Code_Mapping__c> digitalRevenueCodeMappingList = [SELECT Revenue_Code_Mapping_Name__c, Line_Item__c FROM Line_Item_Revenue_Code_Mapping__c WHERE Line_Item__c IN (:digitalProducts.get(0).Product2Id, :digitalProducts.get(1).Product2Id)];
        System.assertEquals(2, digitalRevenueCodeMappingList.size(), 'There should be two rev code mapping records returned');        

        // Clear the logic to before the trigger ran.
        delete [SELECT Id FROM OpportunityLineItem WHERE OpportunityId IN :oppIds];
        
        List<Opportunity> updateOpps = new List<Opportunity>();
        for (Id oppId: oppIds) {
            updateOpps.add(new Opportunity(Id=oppId, Boostr_Media_Plan_Sync_Status__c='Pending'));
        }
        update updateOpps;

        // Clear the Line_Item_Revenue_Code_Mapping__c records to test the solution.
        delete [SELECT Id FROM Line_Item_Revenue_Code_Mapping__c WHERE Line_Item__r.Revenue_Bucket__c IN :revenueBuckets];

        OpportunityLineItem newOLI = new OpportunityLineItem(
            OpportunityId = boostrItems.get(0).Opportunity__c,
            PriceBookEntryId = radioProducts.get(0).Id,
            Product2Id = radioProducts.get(0).Product2Id,
            Quantity = 1,
            UnitPrice = 1500,
            Total_Budget__c = 1500,
            Line_Item_Type__c = radioProducts.get(0).Product2.Family,
            Flight_Start_Date__c = Date.today(),
            Flight_End_Date__c = Date.today().addDays(7),
            Revenue_Code__c = revenueCodeMappingList.get(0).Id,
            Description = ''
        );

        OpportunityLineItem newOLIDigital = new OpportunityLineItem(
            OpportunityId = boostrItems.get(0).Opportunity__c,
            PriceBookEntryId = digitalProducts.get(0).Id,
            Product2Id = digitalProducts.get(0).Product2Id,
            Quantity = 1,
            UnitPrice = 1500,
            Total_Budget__c = 1500,
            Line_Item_Type__c = digitalProducts.get(0).Product2.Family,
            Flight_Start_Date__c = Date.today(),
            Flight_End_Date__c = Date.today().addDays(7),
            Revenue_Code__c = digitalRevenueCodeMappingList.get(0).Id,
            Description = ''
        );

        OpportunityLineItem newOLIDigital2 = new OpportunityLineItem(
            OpportunityId = boostrItems.get(0).Opportunity__c,
            PriceBookEntryId = digitalProducts.get(1).Id,
            Product2Id = digitalProducts.get(1).Product2Id,
            Quantity = 1,
            UnitPrice = 1500,
            Total_Budget__c = 1500,
            Line_Item_Type__c = digitalProducts.get(1).Product2.Family,
            Flight_Start_Date__c = Date.today(),
            Flight_End_Date__c = Date.today().addDays(7),
            Revenue_Code__c = digitalRevenueCodeMappingList.get(1).Id,
            Description = ''
        );

        insert new List<OpportunityLineItem>{newOLI, newOLIDigital, newOLIDigital2};

        List<OpportunityLineItem> existingOLIs = [
            SELECT Id, OpportunityId, PriceBookEntryId, Total_Budget__c
            FROM OpportunityLineItem
            WHERE OpportunityId IN :oppIds
        ];

        Decimal totalBudget = 0;
        for(OpportunityLineItem oli : existingOLIs) {
            totalBudget += oli.Total_Budget__c;
        }

        System.assertEquals(3, existingOLIs.size(), 'There should be three existing line items already');
        System.assertEquals(4500, totalBudget, 'Total budget should be 4500');

        Test.startTest();
        Boostr_Integration_Setting__mdt settings = Boostr_Integration_Setting__mdt.getInstance('Main');    
        V2SABoostrRevenueScheduleHandler handler = new V2SABoostrRevenueScheduleHandler(boostrItems, null, null, null, settings);
        handler.afterInsert();

        List<OpportunityLineItem> resultOLIs = [
            SELECT Id, OpportunityId, PriceBookEntryId, Total_Budget__c
            FROM OpportunityLineItem
            WHERE OpportunityId IN :oppIds
        ];

        Decimal resultBudget = 0;
        for(OpportunityLineItem oli : resultOLIs) {
            resultBudget += oli.Total_Budget__c;
        }

        for(Boostr_Revenue_Schedule__c brs : boostrItems) {
            String errorMessage = 'Insert failed. First exception on row 0; first error: REQUIRED_FIELD_MISSING, Required fields are missing: [Revenue_Code__c]: [Revenue_Code__c]';
            List<Database.Error> errorList = brs.getErrors();
            
            System.assertEquals(1, errorList.size(), 'There should be an error on every BRS');
            System.assertEquals(errorMessage, errorList.get(0).getMessage().trim(), 'The error returned by the trigger does not match');
        }

        System.assertEquals(existingOLIs.size(), resultOLIs.size(), 'There should be the same number of lines as before the trigger ran because of the error');
        System.assertEquals(totalBudget, resultBudget, 'Total budget should be the same it was before the trigger ran because of the error');

        List<Opportunity> updatedOpportunity = [SELECT Id, Boostr_Media_Plan_Sync_Status__c FROM Opportunity WHERE Id IN :oppIds ];
        System.assertEquals(1, updatedOpportunity.size(), 'There should be one existing Opportunity record');

        System.assertEquals('Pending', updatedOpportunity.get(0).Boostr_Media_Plan_Sync_Status__c, 'Expected sync status to be "Pending".');
        Test.stopTest();
    }

    @isTest
    static void testHandleEmptyTriggerLogic() {
        createTestData(1, 1, 1);      
        
        List<Boostr_Revenue_Schedule__c> boostrItems = [SELECT Id, Name, Opportunity__c, Account_Market__c, Account_Market_Deployment_Date__c, Revenue_Bucket__c, Amount__c, Start_Date__c, End_Date__c, Opportunity__r.Account.Market__r.Name, Opportunity__r.Pricebook2Id FROM Boostr_Revenue_Schedule__c];
        System.assertEquals(1, boostrItems.size(), 'There should be one BRS record existing');
        
        boostrItems.get(0).Amount__c = 1;
        update boostrItems; // Cover Before and After Udpate
        delete boostrItems; // Cover Before and After Delete
        undelete boostrItems; // Cover After Undelete
    }
}