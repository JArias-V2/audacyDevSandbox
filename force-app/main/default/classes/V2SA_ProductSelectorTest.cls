/**
 * This class contains unit tests for validating the behavior of
 * ‘ProductSelector.cls’ (VF page controller).
 * autor  (v2analyst@v2sa.com)
 * @autor v2sa (v2analyst@v2sa.com)
 * Created: 2015-Aug-24
 */
@isTest(seeAllData = false)
private class V2SA_ProductSelectorTest {
    //static Integer bulkSize = 200;
    //static Date thisDay = system.date.today();
    //static list<Pricebook2> activePBs = new list <Pricebook2>();
    static list<Market__c> listMarkets = new list<Market__c>();
    static list<Station__c> listStations = new list<Station__c>();
    static list<Product2> listProducts = new list<Product2>();
    static list<Pricebook2> listCustomPricebooks = new list<Pricebook2>();
    static list<PricebookEntry> listStandardPrices  = new list<PricebookEntry>();
    static list<PricebookEntry> listCustomPrices = new list<PricebookEntry>();
    static list<String> stringListProductFamilies = new list<String>();
    static Opportunity objOpp;
    static User adminUser;
    static Integer glbProductIterator = 0;
    /*Choose which method would you like to run*/
    static string runOnly = 'all';   // 'all'
    
    
    private static Integer getMarketIndex(List<SelectOption> listSO, String findingValue) {
        for(integer i = 0; i < listSO.size(); i++) {
            if(listSO[i].getLabel().contains(findingValue)){return i;}
        }
        return null;
    }

    static void createPriceBookEntries() {
        // One product with active standard pricebook and active custom pricebook
        createPriceBookEntries(1, true, true, true, true);
    }
        
    static void createPriceBookEntries(Integer numOfProducts) {
        // Custom number of products with active standard pricebook and inactive custom pricebook
        createPriceBookEntries(numOfProducts, true, true, true, true);
    }

    static void createPriceBookEntries(Integer numOfProducts,Boolean isProductActive,Boolean isPBEstandardActive,Boolean isPBEcustomActive, Boolean isCustomPBactive) {//TODO: Common Test Utility Classes for Test Data Creation when finished
        // Get standard price book ID
        Id standardPricebookId = Test.getStandardPricebookId();
        // This is available irrespective of the state of SeeAllData
        Integer numOfMarkets;
        Integer numOfStations;
        Integer j;
        Integer k;
        
        stringListProductFamilies.add('Radio');
        stringListProductFamilies.add('Core Digital');
        if (numOfProducts > 1) {
            numOfMarkets = 5;
            numOfStations = Integer.valueOf(Math.ceil(numOfProducts/stringListProductFamilies.size()));
        }
        else {
            numOfMarkets = 1;
            numOfStations = 1;
        }
        
        // Create a custom price books
        Pricebook2 customPricebook = new Pricebook2(Name = 'Custom Pricebook',
                                         isActive=isCustomPBactive
                                    );   
        listCustomPricebooks.add(customPricebook);
        insert listCustomPricebooks;
        
        //Create data for Market__c,
        for(integer i = 0; i < numOfMarkets; i++) {
            Market__c objMarket = new Market__c(
                                        Name = 'Test Market'+String.valueof(i)
                                    );
            listMarkets.add(objMarket); 
        }
        insert listMarkets; 
        
        // Create data for Station__c, product / Family picklist values
        List<String> listCallLetters = new List<String>{'WROC','KQLC','KYGO-HD2'};
        j = 0;
        k = 0;
        for(integer i = 0; i < numOfStations; i++) {
            if(j == numOfMarkets) {j = 0;}
            if(k == listCallLetters.size()){k = 0;}
            Station__c objStation = new Station__c(
                                        Name = 'Test Station'+String.valueof(i),
                                        Market__c = listMarkets[j].id,
                                        Call_Letters__c = listCallLetters[k]
                                    );
            listStations.add(objStation);
            k++;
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
        //system.debug(listProducts[0]);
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
            
            //2. Create a price book entry with a custom price. if createCustomPBE is true              
            PricebookEntry customPrice = new PricebookEntry(
                Pricebook2Id = customPricebook.Id, 
                Product2Id = objProduct.Id,
                UnitPrice = 1000, 
                IsActive = isPBEcustomActive
            );
            
            listCustomPrices.add(customPrice);
        }
        //system.debug(listStandardPrices[0]);
        //system.debug(listCustomPrices[0]);
        insert listStandardPrices;
        insert listCustomPrices;
        
    }//createPriceBookEntries
    
    /**
    * The purpose of this method is to create test data used in unit tests.
    * @return     void
    */
    static void createTestData() {//TODO: use Common Test Utility Classes for Test Data Creation when finished
        //Create neccessary custom settings
            
            adminUser = new User(
                                LastName = 'LastName',
                                Alias = 'xy86ec',
                                Email = 'LastName@example.com',
                                Username = 'LastName@example.com.audacy22rfhn',
                                CommunityNickname = 'xy86ec',
                                IsActive = true,
                                TimeZoneSidKey = 'America/New_York',
                                LocaleSidKey = 'en_US',
                                EmailEncodingKey = 'ISO-8859-1',
                                LanguageLocaleKey = 'en_US',
                                Department = 'Corporate Sales',
                                Markets__c = 'All Markets',
                                ProfileId = [Select p.Id From Profile p where Name like 'System Administrator' limit 1].Id
                            );
            insert adminUser;
            
            //Create 1 account with 1 Opportunity
            Account objAcct;
            objAcct = new Account(
                        Name = 'Account Name',
                        Description = 'Test account',
                        BillingStreet = 'Super Street 0'
                        //RecordTypeId = Account.sObjectType.getDescribe().getRecordTypeInfosByName().get('Advertiser/Brand').getRecordTypeId()
                    );
            insert objAcct;
            
            objOpp = new Opportunity(
                            Name ='TestBlaXY', 
                            AccountID = objAcct.id,
                            StageName = 'Proposal', 
                            CloseDate = date.Today(),
                            Pricebook2Id = (listCustomPricebooks.size() == 0)? null : listCustomPricebooks[0].id
                    );
            insert objOpp;
    }// createTestData
    
    /**
    * The purpose of this method is to create necessary cutom settings.
    * @return     void
    */
    static void createCustomSettings() {
        
        //create/generate custom settings if needed
        
    }// createCustomSettings()
    
    
    /** 
    *   This test method contains function test for validating the behavior of ProductSelector controller for ProductSelector (Station Line Item Selector) VF page,
    *   where configuration contains:
    *           - 1 Account
    *           - 1 Opportunity
    *           - 1 Products
    *           - 1 Standard Price Book
    *           - 1 Custom Price Book
    *   SCENARIO:
    *           1. testing of "Select" functionality (Select one product)
    *           2. testing of "Cancel" functionality
    *           3. testing of "Save" functionality for one record
    *           4. testing of "Clone" functionality
    *           5. testing of "Remove" functionality
    *           6. testing of "Cancel" functionality
    */ 
    static testMethod void testPositiveWithOneRecord() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testPositiveWithOneRecord') return;
        
        createPriceBookEntries();
        createTestData();
        
       //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testPositiveWithOneRecord() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testPositiveWithOneRecord() unit test: ' + Limits.getDMLRows());
        system.Test.StartTest();

            PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector; 
            Test.setCurrentPageReference(pageRefOnProductSelector);
            
            // Add parameters to page URL
            pageRefOnProductSelector.getParameters().put('id', objOpp.Id);
            
            // Instantiate a new controller with all parameters in the page
            ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
            V2SA_ProductSelector prodSelectorExtension;
            system.runAs(adminUser) {
                prodSelectorExtension = new V2SA_ProductSelector(standardController);
            }

            
            //add parameters which are needed
            prodSelectorExtension.selectedRowNumber = 0;//Setting select record for all operations
            
            system.assertEquals(1, prodSelectorExtension.listPBEToDisplay.size(),'We are expecting 1 Available Product in Selector');   
            INTEGER assertOLIpre = [SELECT count() FROM OpportunityLineItem WHERE OpportunityId = :objOpp.Id AND Product2.IsActive = true];
            
            //1. testing of "Select" functionality
            prodSelectorExtension.addtoOLIList();
            system.assertEquals(1, prodSelectorExtension.listPBEToDisplay.size(),'We are expecting 1 Available Product in Selector');
            system.assertEquals(1, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting 1 Selected Product in Selector');
            Integer assertOLIpost = [SELECT count() FROM OpportunityLineItem WHERE OpportunityId = :objOpp.Id AND Product2.IsActive = true];
            system.assertEquals(assertOLIpre, assertOLIpost,'We are expecting '+String.valueOf(assertOLIpre)+' Saved Product in OpportunityLineItem');
            
            //2. testing of "Cancel" functionality 
            system.runAs(adminUser) { 
                prodSelectorExtension.cancel();
            }
            system.assertEquals(1, prodSelectorExtension.listPBEToDisplay.size(),'We are expecting 1 Available Product in Selector');
            system.assertEquals(0, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting 0 Selected Product in Selector');
            assertOLIpost = [SELECT count() FROM OpportunityLineItem WHERE OpportunityId = :objOpp.Id AND Product2.IsActive = true];
            system.assertEquals(assertOLIpre, assertOLIpost,'We are expecting '+String.valueOf(assertOLIpre)+' Saved Product in OpportunityLineItem');
            
            //3. testing of "Save" functionality    
            prodSelectorExtension.addtoOLIList();
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Total_Budget__c = 1;
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Flight_Start_Date__c = Date.today();
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Flight_End_Date__c = Date.today().addDays(1);
        	prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Revenue_Code__c = 'Events';
            prodSelectorExtension.saveOLIs();
            system.assertEquals(1, prodSelectorExtension.listPBEToDisplay.size(),'We are expecting 1 Available Product in Selector');
            system.assertEquals(1, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting 1 Selected Product in Selector');
            system.assertEquals(1, prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Total_Budget__c,'We are expecting integer in Total Budget');
            assertOLIpost = [SELECT count() FROM OpportunityLineItem WHERE OpportunityId = :objOpp.Id AND Product2.IsActive = true];
            //system.assertEquals(assertOLIpre+1, assertOLIpost,'We are expecting '+String.valueOf(assertOLIpre+1)+' Saved Product in OpportunityLineItem');          
            //testing save message
            system.assertEquals('Product have been saved.', ApexPages.getMessages()[ApexPages.getMessages().size()-1].getSummary());
                        
            //4. testing of "Clone" functionality   
            prodSelectorExtension.cloneOLI();
            system.assertEquals(1, prodSelectorExtension.listPBEToDisplay.size(),'We are expecting 1 Available Product in Selector');
            system.assertEquals(2, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting 2 Selected Product in Selector');
            assertOLIpost = [SELECT count() FROM OpportunityLineItem WHERE OpportunityId = :objOpp.Id AND Product2.IsActive = true];
            system.assertEquals(assertOLIpre+1, assertOLIpost,'We are expecting '+String.valueOf(assertOLIpre+1)+' Saved Product in OpportunityLineItem');      
            
            //5. testing of "Remove" functionality  
            prodSelectorExtension.removeOLIFromList();
            system.assertEquals(1, prodSelectorExtension.listPBEToDisplay.size(),'We are expecting 1 Available Product in Selector');
            system.assertEquals(1, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting 1 Selected Product in Selector');
            assertOLIpost = [SELECT count() FROM OpportunityLineItem WHERE OpportunityId = :objOpp.Id AND Product2.IsActive = true];
            system.assertEquals(assertOLIpre+1, assertOLIpost,'We are expecting '+String.valueOf(assertOLIpre+1)+' Saved Product in OpportunityLineItem');  
            
            //6. testing of "Cancel" functionality  
            system.runAs(adminUser) { 
                prodSelectorExtension.cancel();
            }            system.assertEquals(1, prodSelectorExtension.listPBEToDisplay.size(),'We are expecting 1 Available Product in Selector');
            system.assertEquals(1, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting 1 Selected Product in Selector');
            assertOLIpost = [SELECT count() FROM OpportunityLineItem WHERE OpportunityId = :objOpp.Id AND Product2.IsActive = true];
            system.assertEquals(assertOLIpre+1, assertOLIpost,'We are expecting '+String.valueOf(assertOLIpre+1)+' Saved Product in OpportunityLineItem');
            
            // Test resetStringFailedIndexRows() functionality for code coverage  
            prodSelectorExtension.resetStringFailedIndexRows(); 
                          
            //system.debug(GOVERNOR_LIMITS);
            system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() testPositiveWithOneRecord() unit test: ' + Limits.getQueries());
            system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() testPositiveWithOneRecord() unit test: ' + Limits.getDMLRows());
        system.Test.StopTest();  
    }//testPositiveWithOneRecord
    
    /** 
    *   This test method contains function test for validating the behavior of ProductSelector controller for ProductSelector (Station Line Item Selector) VF page,
    *   where configuration contains:
    *           - 1 Account
    *           - 1 Opportunity
    *           - 200 Product
    *           - 150 Stations
    *           - 5 Markets
    *           - 2 Product Family
    *           - 1 Standard Price Book
    *           - 1 Custom Price Book
    *   SCENARIO:
    *           1. testing of "Select" functionality (Select one by one for 100 products)
    *           2. testing of "Cancel" functionality
    *           3. testing of "Save" functionality for 100 records
    *           4. testing of "Clone" functionality for 50 records
    *           5. testing of "Remove" functionality for 100 records
    *           6. testing of "Cancel" functionality
    *           7. testing of "Clone,Remove" "Save" functionality
    */ 
  
/**    
    static testMethod void testPositiveWithBulkRecord() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testPositiveWithBulkRecord') return;
        // set number of created products
        Integer numOfProducts = 50;
        
        createPriceBookEntries(numOfProducts);
        createTestData();
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testPositiveWithBulkRecord() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testPositiveWithBulkRecord() unit test: ' + Limits.getDMLRows());
        system.Test.StartTest();
            PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector; 
            Test.setCurrentPageReference(pageRefOnProductSelector);
            
            // Add parameters to page URL
            pageRefOnProductSelector.getParameters().put('id', objOpp.Id);
            
            // Instantiate a new controller with all parameters in the page
            ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
            V2SA_ProductSelector prodSelectorExtension;
            system.runAs(adminUser) {
                prodSelectorExtension = new V2SA_ProductSelector(standardController);
            }
            
            system.assertEquals(numOfProducts, prodSelectorExtension.listPBEToDisplay.size(),'We are expecting '+String.valueOf(numOfProducts)+' Available Product in Selector');   
            Integer assertOLIpre = [SELECT count() FROM OpportunityLineItem WHERE OpportunityId = :objOpp.Id AND Product2.IsActive = true];
            
            //1. testing of "Select" functionality
            Integer numOfAdding = Integer.valueOf(Math.ceil(numOfProducts/2));//Set 100 products for adding
            for(Integer i = 0; i < numOfAdding; i++){
                //prodSelectorExtension. add parameters which are needed
                prodSelectorExtension.selectedRowNumber = i;
                
                prodSelectorExtension.addtoOLIList();
                system.assertEquals(i+1, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting '+String.valueOf(i+1)+' Selected Product in Selector');
            }
            system.assertEquals(numOfProducts, prodSelectorExtension.listPBEToDisplay.size(),'We are expecting '+String.valueOf(numOfProducts)+' Available Product in Selector');
            system.assertEquals(numOfAdding, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting '+String.valueOf(numOfAdding)+' Selected Product in Selector');
            Integer assertOLIpost = [SELECT count() FROM OpportunityLineItem WHERE OpportunityId = :objOpp.Id AND Product2.IsActive = true];
            system.assertEquals(assertOLIpre, assertOLIpost,'We are expecting '+String.valueOf(assertOLIpre)+' Saved Product in OpportunityLineItem');
            
            //2. testing of "Cancel" functionality  
            system.runAs(adminUser) { 
                prodSelectorExtension.cancel();
            }
            system.assertEquals(numOfProducts, prodSelectorExtension.listPBEToDisplay.size(),'We are expecting '+String.valueOf(numOfProducts)+' Available Product in Selector');
            system.assertEquals(0, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting 0 Selected Product in Selector');
            assertOLIpost = [SELECT count() FROM OpportunityLineItem WHERE OpportunityId = :objOpp.Id AND Product2.IsActive = true];
            system.assertEquals(assertOLIpre, assertOLIpost,'We are expecting '+String.valueOf(assertOLIpre)+' Saved Product in OpportunityLineItem');
            
            //3. testing of "Save" functionality    
            for(Integer i=0;i<numOfAdding;i++){
                //prodSelectorExtension. add parameters which are needed
                prodSelectorExtension.selectedRowNumber = i;
                prodSelectorExtension.addtoOLIList();
                prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Total_Budget__c = 1;
                prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Flight_Start_Date__c = Date.today();
                prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Flight_End_Date__c = Date.today().addDays(1);
            }       
            prodSelectorExtension.saveOLIs();
            system.assertEquals(numOfProducts, prodSelectorExtension.listPBEToDisplay.size(),'We are expecting'+String.valueOf(numOfProducts)+' Available Product in Selector');
            system.assertEquals(numOfAdding, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting '+String.valueOf(numOfAdding)+' Selected Product in Selector');
            system.assertEquals(1, prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Total_Budget__c,'We are expecting integer in Total Budget');
            assertOLIpost = [SELECT count() FROM OpportunityLineItem WHERE OpportunityId = :objOpp.Id AND Product2.IsActive = true];
            system.assertEquals(assertOLIpre+numOfAdding, assertOLIpost,'We are expecting '+String.valueOf(assertOLIpre+numOfAdding)+' Saved Product in OpportunityLineItem');          
            //testing save message
            system.assertEquals('Products have been saved.', ApexPages.getMessages()[ApexPages.getMessages().size()-1].getSummary());
                        
            //4. testing of "Clone" functionality
            Integer numOfClonning = Integer.valueOf(Math.ceil(numOfAdding / 2));//Set 50 Cloning products
            for(Integer i = 0; i < numOfClonning; i++){
                //add parameters which are needed
                prodSelectorExtension.selectedRowNumber = i+1;
                    
                prodSelectorExtension.cloneOLI();
                system.assertEquals(i+1+numOfAdding, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting '+String.valueOf(i+1+numOfAdding)+' Selected Product in Selector');
            }
            system.assertEquals(numOfProducts, prodSelectorExtension.listPBEToDisplay.size(),'We are expecting '+String.valueOf(numOfProducts)+' Available Product in Selector');
            system.assertEquals(numOfAdding+numOfClonning, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting '+String.valueOf(numOfAdding+numOfClonning)+' Selected Product in Selector');
            assertOLIpost = [SELECT count() FROM OpportunityLineItem WHERE OpportunityId = :objOpp.Id AND Product2.IsActive = true];
            system.assertEquals(assertOLIpre+numOfAdding, assertOLIpost,'We are expecting '+String.valueOf(assertOLIpre+numOfAdding)+' Saved Product in OpportunityLineItem');      
            
            //5. testing of "Remove" functionality
            for(Integer i = numOfAdding; i > 0; i--){
                //add parameters which are needed
                prodSelectorExtension.selectedRowNumber = i;
                                
                prodSelectorExtension.removeOLIFromList();
                system.assertEquals(numOfAdding+numOfClonning-(numOfAdding-i)-1, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting '+String.valueOf(numOfAdding+numOfClonning-(numOfAdding-i)-1)+' Selected Product in Selector');
            }
            system.assertEquals(numOfProducts, prodSelectorExtension.listPBEToDisplay.size(),'We are expecting '+String.valueOf(numOfProducts)+' Available Product in Selector');
            system.assertEquals(numOfClonning, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting '+String.valueOf(numOfClonning)+' Selected Product in Selector');
            assertOLIpost = [SELECT count() FROM OpportunityLineItem WHERE OpportunityId = :objOpp.Id AND Product2.IsActive = true];
            system.assertEquals(assertOLIpre+numOfAdding, assertOLIpost,'We are expecting '+String.valueOf(assertOLIpre+numOfAdding)+' Saved Product in OpportunityLineItem');  

            //6. testing of "Cancel" functionality
            system.runAs(adminUser) { 
                prodSelectorExtension.cancel();
            }
            system.assertEquals(numOfAdding, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting '+String.valueOf(numOfAdding)+' Selected Product in Selector');
            assertOLIpost = [SELECT count() FROM OpportunityLineItem WHERE OpportunityId = :objOpp.Id AND Product2.IsActive = true];
            system.assertEquals(assertOLIpre+numOfAdding, assertOLIpost,'We are expecting '+String.valueOf(assertOLIpre+numOfAdding)+' Saved Product in OpportunityLineItem');
            
            //7. testing of "Clone,Remove" "Save" functionality
            //Cloning 50 products
            Integer numOfHalfClonning = Integer.valueOf(Math.ceil(numOfClonning / 2));
            for(Integer i = 0; i < numOfClonning; i++){
                //add parameters which are needed
                //half cloning Product is cloned from saved record
                if(i == 0) {
                    prodSelectorExtension.selectedRowNumber = i;
                }
                else if(i <= numOfHalfClonning) {
                    prodSelectorExtension.selectedRowNumber = i+1;//determine cloning only products saved in SF
                } 
                else {
                    prodSelectorExtension.selectedRowNumber = i;//determine cloning only products when isn't save in SF
                }   
                prodSelectorExtension.cloneOLI();
            }
            //remove 100 product from 150
            for(Integer i = numOfAdding; i > 0; i--){
                //add parameters which are needed
                prodSelectorExtension.selectedRowNumber = i;
                //prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Total_Budget__c = 1;
                prodSelectorExtension.removeOLIFromList();
            }
            
            prodSelectorExtension.saveOLIs();
            system.assertEquals(assertOLIpre+numOfClonning,
                                 [SELECT count() FROM OpportunityLineItem WHERE OpportunityId = :objOpp.Id AND Product2.IsActive = true],'We are expecting '+String.valueOf(assertOLIpre+numOfClonning)+' Saved Product in OpportunityLineItem');               
                            
            //system.debug(GOVERNOR_LIMITS);
            system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() testPositiveWithBulkRecord() unit test: ' + Limits.getQueries());
            system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() testPositiveWithBulkRecord() unit test: ' + Limits.getDMLRows());
        system.Test.StopTest();
        
    }//testPositiveWithBulkRecord **/
    
    /** 
    *   This test method verifies, that correct Pricebook2Id will be set on the opportunity after saving Opportunity Product.
    *
    static testMethod void testPositiveOppPricebook2IdIsNull() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testPositiveOppPricebook2IdIsNull') return;   
        createTestData();
        
        
    }//testPositiveOppPricebook2IdIsNull*/
    
    /** 
    *   This test method verifies, that method PageReference add() shows error message: '....',
    *   where configuration contains:
    *           - opportunity Pricebook2Id = null
    *           - 
    *       Expectations:
    *           - Page will show error message: '......'
    */
    static testMethod void testNegativeOppPricebook2IdIsNull() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testNegativeOppPricebook2IdIsNull') return;
        
        createPriceBookEntries();
        createTestData();
        
        PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector;
        pageRefOnProductSelector.getParameters().put('id', objOpp.Id);
        Test.setCurrentPageReference(pageRefOnProductSelector);

        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testNegativeOppPricebook2IdIsNull() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testNegativeOppPricebook2IdIsNull() unit test: ' + Limits.getDMLRows());                
        system.Test.startTest();
            
            ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
            V2SA_ProductSelector prodSelectorExtension;
            system.runAs(adminUser) {
                prodSelectorExtension = new V2SA_ProductSelector(standardController);
            }

            system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() testNegativeOppPricebook2IdIsNull() unit test: ' + Limits.getQueries());
            system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() testNegativeOppPricebook2IdIsNull() unit test: ' + Limits.getDMLRows());    
        system.Test.stopTest();
        
    }//testNegativeOppPricebook2IdIsNull
    
    /** This test verifies, that VP select method shows correct date and corresponds with data in SF.
    *       1. Testing Select any value from 'Market'
    *       2. Testing Select any value from 'Station'
    *       3. Testing Select any value from 'Product Family'
    *       4. Testing Select with 'Market', 'Station' and 'Product Family'
    *       5. Testing Finding 
    *       -  
    **/
    static testMethod void testPositiveSearchFilters() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testPositiveSearchFilters') return;
        
        Integer numOfProduct = 30;
        createPriceBookEntries(numOfProduct);//creating 30 Products 5 markets 15 Stations and 2 Product Family
        createTestData();

        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testPositiveSearchFilters() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testPositiveSearchFilters() unit test: ' + Limits.getDMLRows());
        system.Test.StartTest();
            PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector; 
            Test.setCurrentPageReference(pageRefOnProductSelector);
            
            // Add parameters to page URL
            pageRefOnProductSelector.getParameters().put('id', objOpp.Id);
            
            // Instantiate a new controller with all parameters in the page
            ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
            V2SA_ProductSelector prodSelectorExtension;
            system.runAs(adminUser) {
                prodSelectorExtension = new V2SA_ProductSelector(standardController);
            }
            
            //Variable for selected second value in selected lists
            integer index = 1;
            
            /*prodSelectorExtension.listStationSO;*/
            
            //1. Testing Select any value from 'Market'
            prodSelectorExtension.selectedMarket = prodSelectorExtension.listMarketSO[index].getValue();
            prodSelectorExtension.selectStationsListAndPBE();
            prodSelectorExtension.selectedStation = prodSelectorExtension.listStationSO[0].getValue();
            prodSelectorExtension.selectedProductFamily = prodSelectorExtension.listProductFamilySO[0].getValue();

            prodSelectorExtension.selectPBEToDisplay();
           
            
            List<Product2> numOfProductsToAssert = [SELECT Market__r.Name FROM Product2 WHERE Market__c = :listMarkets[0].id AND IsActive = true];
            system.assertEquals(numOfProductsToAssert.size(), prodSelectorExtension.listPBEToDisplay.size(),'We are expecting '+String.valueOf(numOfProductsToAssert.size())+' Available Product in Selector');
            for(integer i = 0; i < numOfProductsToAssert.size(); i++) {
                system.assertEquals(prodSelectorExtension.listMarketSO[index].getLabel(), numOfProductsToAssert[i].Market__r.Name,'We are expecting only product with market '+String.valueOf(listMarkets[0].Name)+' in Available Product in Selector');
            }
            
            //2. Testing Select any value from 'Station'
            prodSelectorExtension.selectedMarket = prodSelectorExtension.listMarketSO[0].getValue();
            prodSelectorExtension.selectStationsListAndPBE();
            prodSelectorExtension.selectedStation = prodSelectorExtension.listStationSO[index].getValue();
            prodSelectorExtension.selectedProductFamily = prodSelectorExtension.listProductFamilySO[0].getValue();

            prodSelectorExtension.selectPBEToDisplay();
            
            numOfProductsToAssert = [SELECT Station__r.Call_Letters__c FROM Product2 WHERE Station__r.Call_Letters__c = :prodSelectorExtension.selectedStation AND IsActive = true];
            system.assertEquals(numOfProductsToAssert.size(), prodSelectorExtension.listPBEToDisplay.size(),'We are expecting '+String.valueOf(numOfProductsToAssert.size())+' Available Product in Selector');
            for(integer i = 0; i < numOfProductsToAssert.size(); i++) {
                system.assertEquals(prodSelectorExtension.listStationSO[index].getLabel(), numOfProductsToAssert[i].Station__r.Call_Letters__c,'We are expecting only product with Station Call Letters '+String.valueOf(listStations[0].Call_Letters__c)+' in Available Product in Selector');
            }
            
            //3. Testing Select any value from 'Product Family'
            prodSelectorExtension.selectedMarket = prodSelectorExtension.listMarketSO[0].getValue();
            prodSelectorExtension.selectedStation = prodSelectorExtension.listStationSO[0].getValue();
            prodSelectorExtension.selectedProductFamily = prodSelectorExtension.listProductFamilySO[index].getValue();
            
            prodSelectorExtension.selectPBEToDisplay();
            
            numOfProductsToAssert = [SELECT Family FROM Product2 WHERE Family = :prodSelectorExtension.selectedProductFamily AND IsActive = true];
            system.assertEquals(numOfProductsToAssert.size(), prodSelectorExtension.listPBEToDisplay.size(),'We are expecting '+String.valueOf(numOfProductsToAssert.size())+' Available Product in Selector');
            for(integer i = 0; i < numOfProductsToAssert.size(); i++) {
                system.assertEquals(prodSelectorExtension.listProductFamilySO[index].getLabel(), numOfProductsToAssert[i].Family,'We are expecting only product with Product Family '+prodSelectorExtension.selectedProductFamily+' in Available Product in Selector');
            }

            
            //4. Testing Select with 'Market', 'Station' and 'Product Family'
            prodSelectorExtension.selectedMarket = prodSelectorExtension.listMarketSO[1].getValue();
            prodSelectorExtension.selectStationsListAndPBE();
            prodSelectorExtension.selectedStation = prodSelectorExtension.listStationSO[1].getValue();
            prodSelectorExtension.selectedProductFamily = prodSelectorExtension.listProductFamilySO[1].getValue();
            
            prodSelectorExtension.selectPBEToDisplay();
            
            numOfProductsToAssert = [SELECT Name 
                                                FROM Product2
                                                WHERE Market__c = :prodSelectorExtension.selectedMarket
                                                AND  Station__r.Call_Letters__c = :prodSelectorExtension.selectedStation
                                                AND Family = :prodSelectorExtension.selectedProductFamily
                                                AND isActive = true];
            system.assertEquals(numOfProductsToAssert.size(), prodSelectorExtension.listPBEToDisplay.size(),'We are expecting '+String.valueOf(numOfProductsToAssert.size())+' Available Product in Selector');

            //5. Testing Finding
            //Reset filters 
            prodSelectorExtension.selectedMarket = prodSelectorExtension.listMarketSO[0].getValue();
            prodSelectorExtension.selectStationsListAndPBE();
            prodSelectorExtension.selectedStation = prodSelectorExtension.listStationSO[0].getValue();
            prodSelectorExtension.selectedProductFamily = prodSelectorExtension.listProductFamilySO[0].getValue();
            prodSelectorExtension.selectPBEToDisplay();
            //prepare search string from last record because last record in listProducts has guaranteed unique number
            String strSearchValue = listProducts[listProducts.size()-1].Name.replaceAll('[a-zA-Z ]', '');
            //Set search string into VF
            prodSelectorExtension.searchPrd = strSearchValue;
            prodSelectorExtension.findPBEByPrdName();
            
            system.assertEquals(1, prodSelectorExtension.listPBEToDisplay.size(),'We are expecting 1 Available Product in Selector with name contains '+strSearchValue);
            system.assertEquals(true,
                    prodSelectorExtension.listPBEToDisplay[0].Product2.Name.contains(strSearchValue),
                    'We are expecting Available Product in Selector with name contains '+strSearchValue+' in '+ prodSelectorExtension.listPBEToDisplay[0].Product2.Name);
           
            system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() testPositiveSearchFilters() unit test: ' + Limits.getQueries());
            system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() testPositiveSearchFilters() unit test: ' + Limits.getDMLRows());    
        system.Test.stopTest();
    }//testPositiveSearchFilters    
    
     /**    This test method verifies, that VP controller shows error message: 'You can not clone Inactive Product.', where configuration contains:
    *           - Add Product 
    *           - Populate populate mandatory fields
    *           - Save Product
    *           - Set isActive from TRUE to FALSE on product2
    *           - Select existing Opportunity Product which has Inactive Product
    *           - Clone Opportunity Product
    *       Expectations:
    *           - Page will show error message: 'You can not clone Inactive Product.'
    **/
    static testMethod void testNegativeCloneInactiveItem() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testNegativeCloneInactiveItem') return;
        
        createPriceBookEntries();
        createTestData();
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testNegativeCloneInactiveItem() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testNegativeCloneInactiveItem() unit test: ' + Limits.getDMLRows());
        system.Test.StartTest();
            PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector; 
            Test.setCurrentPageReference(pageRefOnProductSelector);
            
            // Add parameters to page URL
            pageRefOnProductSelector.getParameters().put('id', objOpp.Id);
            
            // Instantiate a new controller with all parameters in the page
            ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
            V2SA_ProductSelector prodSelectorExtension;
            system.runAs(adminUser) {
                prodSelectorExtension = new V2SA_ProductSelector(standardController);
            }
            
            //Create Data for cloninig
            prodSelectorExtension.selectedRowNumber = 0;
            prodSelectorExtension.addtoOLIList();
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Total_Budget__c = 1;
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Flight_Start_Date__c = Date.today();
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Flight_End_Date__c = Date.today().addDays(1);
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Revenue_Code__c = 'Events';
            prodSelectorExtension.saveOLIs();
            
            system.assertEquals(1, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting 1 Product in OpportunityLineItem');
            system.assertEquals(listProducts[0].Id, prodSelectorExtension.listOLIRowsToDisplay[0].OLI.PriceBookEntry.Product2ID,'We are expecting '+listProducts[0].Name+' in opportunity products');
            
            //change Product to inactive
            listProducts[0].IsActive = false;
            update listProducts;
            //refresh page
            prodSelectorExtension = new V2SA_ProductSelector(standardController);
            
            prodSelectorExtension.selectedRowNumber = 0;
            prodSelectorExtension.cloneOLI();
            
            //testing Negative clone message if in product isActive = false and in PricebookEntry isActive = true
            system.assertEquals('You can not clone InActive Product.', ApexPages.getMessages()[ApexPages.getMessages().size()-1].getSummary());
            system.assertEquals(1, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting 1 Product in OpportunityLineItem');
            
            
            //testing Negative clone message if product is active and its PricebookEntry is inactive
            listProducts[0].IsActive = true;
            listStandardPrices[0].IsActive = false;
            listCustomPrices[0].IsActive = false;
            update listProducts;
            update listStandardPrices;
            update listCustomPrices;
            //refresh page
            prodSelectorExtension = new V2SA_ProductSelector(standardController);
            prodSelectorExtension.selectedRowNumber = 0;

            prodSelectorExtension.cloneOLI();
            
            system.assertEquals('You can not clone InActive Product.', ApexPages.getMessages()[ApexPages.getMessages().size()-1].getSummary());
            system.assertEquals(1, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting 1 Product in OpportunityLineItem');
                        
            system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() testNegativeCloneInactiveItem() unit test: ' + Limits.getQueries());
            system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() testNegativeCloneInactiveItem() unit test: ' + Limits.getDMLRows());
        system.Test.StopTest();     
    }//testNegativeCloneInactiveItem
    
    /** 
    *   This test method verifies, that method PageReference saveOLIs() shows error message
    *   Expectations:
    *           - Page will show error message: 'Please select ...'.
    */
    static testMethod void testNegativeSaveItem() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testNegativeSaveItem') return;
        
        createPriceBookEntries();
        createTestData();
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testNegativeSaveItem() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testNegativeSaveItem() unit test: ' + Limits.getDMLRows());
        system.Test.StartTest();
            PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector; 
            Test.setCurrentPageReference(pageRefOnProductSelector);
            
            // Add parameters to page URL
            pageRefOnProductSelector.getParameters().put('id', objOpp.Id);
            
            // Instantiate a new controller with all parameters in the page
            ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
            V2SA_ProductSelector prodSelectorExtension;
            system.runAs(adminUser) {
                prodSelectorExtension = new V2SA_ProductSelector(standardController);
            }
            
            //Add select products into OLI
            prodSelectorExtension.selectedRowNumber = 0;
            prodSelectorExtension.addtoOLIList();
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Total_Budget__c = 1;
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Flight_Start_Date__c = Date.today();
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Flight_End_Date__c = Date.today().addDays(1);
            
            system.assertEquals(1, prodSelectorExtension.listOLIRowsToDisplay.size(),'We are expecting 1 Product in OpportunityLineItem');
            system.assertEquals(listProducts[0].Id, prodSelectorExtension.listOLIRowsToDisplay[0].OLI.PriceBookEntry.Product2ID,'We are expecting '+listProducts[0].Name+' in opportunity products');
                        
            //change Product to inactive
            listProducts[0].IsActive = false;
            update listProducts;
                            
            prodSelectorExtension.saveOLIs();
            system.assertEquals(true, ApexPages.hasMessages(ApexPages.Severity.ERROR));
            
            //change Product to active and its PricebookEntry is inactive
            listProducts[0].IsActive = true;
            listStandardPrices[0].IsActive = false;
            listCustomPrices[0].IsActive = false;
            update listProducts;
            update listStandardPrices;
            update listCustomPrices;
            
            prodSelectorExtension.saveOLIs();           
            system.assertEquals(true, ApexPages.hasMessages(ApexPages.Severity.ERROR));
                        
            system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() testNegativeSaveItem() unit test: ' + Limits.getQueries());
            system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() testNegativeSaveItem() unit test: ' + Limits.getDMLRows());
        system.Test.StopTest();
        
    }//testNegativeSaveItem

    /** 
    *   This test method verifies, that method PageReference without active Pricebook and Null pricebokID on Opportunity shows error message
    *   Expectations:
    *           1. testing if page automaticaly add opportunity id
    *           2. Page will show error message: 'Price Book related to this opportunity is not Active. Please contact your administrator.'
    *           3. Page will load 1. active pricebook if pricebookID on Opportunity is null
    */
    static testMethod void testNegativeAppexPageWithoutParameters() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testNegativeAppexPageWithoutParameters') return;
        
        //data created before PriceBookEntries becose opportunity must have PricebookID null
        createTestData();
        //create 1 product, 1 non active pricebook associated wit 1 opportunity
        createPriceBookEntries(1, true, true, true, false);
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testNegativeAppexPageWithoutParameters() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testNegativeAppexPageWithoutParameters() unit test: ' + Limits.getDMLRows());
        system.Test.StartTest();
            PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector; 
            Test.setCurrentPageReference(pageRefOnProductSelector);
            
            // Instantiate a new controller with all parameters in the page
            ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
            V2SA_ProductSelector prodSelectorExtension;
            system.runAs(adminUser) {
                prodSelectorExtension = new V2SA_ProductSelector(standardController);
            }
            
            //1. testing if page automaticaly add opportunity id
            system.assertEquals(objOpp.Id,standardController.getRecord().Id);
            
            //2. Page will show error message: 'Price Book related to this opportunity is not Active. Please contact your administrator.'
            system.assertEquals(true, ApexPages.hasMessages(ApexPages.Severity.ERROR));
            system.assertEquals('Price Book related to this opportunity is not Active. Please contact your administrator.', ApexPages.getMessages()[ApexPages.getMessages().size()-1].getSummary());

            //3. Page will load 1. active pricebook if pricebookID on Opportunity is null
            listCustomPricebooks[0].IsActive = True;
            update  listCustomPricebooks;
            prodSelectorExtension = new V2SA_ProductSelector(standardController);
            
            system.assertEquals(1, prodSelectorExtension.listActivePBs.size(),'We are expecting 1 Pricebook on OpportunityPage');
            system.assertEquals(listCustomPricebooks[0].Id, prodSelectorExtension.listActivePBs[0].Id);
                        
            system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() testNegativeAppexPageWithoutParameters() unit test: ' + Limits.getQueries());
            system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() testNegativeAppexPageWithoutParameters() unit test: ' + Limits.getDMLRows());
        system.Test.StopTest();
        
    }//testNegativeAppexPageWithoutParameters
    
    
    static testMethod void testOverflowProducts() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testOverflowProducts') return;
        
        V2SA_Util_Variables.LIMIT_FOR_NUMBER_OF_PRODUCTS_DISPLAYED = 10;
        createPriceBookEntries(11);//creating 11 Products 5 markets 6 Stations and 2 Product Family
        createTestData();
        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testOverflowProducts() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testOverflowProducts() unit test: ' + Limits.getDMLRows());
        system.Test.StartTest();
            PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector; 
            Test.setCurrentPageReference(pageRefOnProductSelector);
            
            // Add parameters to page URL
            pageRefOnProductSelector.getParameters().put('id', objOpp.Id);
            
            // Instantiate a new controller with all parameters in the page
            ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
            V2SA_ProductSelector prodSelectorExtension;
            system.runAs(adminUser) {
                prodSelectorExtension = new V2SA_ProductSelector(standardController);
            }
               
            //testing error message
            system.assertEquals('You reached limit to display. Use more restrictive filters.', ApexPages.getMessages()[ApexPages.getMessages().size()-1].getSummary());
        
            system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() testOverflowProducts() unit test: ' + Limits.getQueries());
            system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() testOverflowProducts() unit test: ' + Limits.getDMLRows());    
        system.Test.stopTest();
    }//testOverflowProducts
    
    /** 
    *   This test method verifies, that method PageReference saveIt() shows error message: 'Please enter a valid date in the Flight End Date fields', where configuration contains:
    *       SCENARIO:
    *           - User does not populated mandatory fields and try save select product
    *
    */
    static testMethod void testNegativeWithoutDateFields() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testNegativeWithoutDateFields') return;
        
        createPriceBookEntries();
        createTestData();
        
       //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testNegativeWithoutDateFields() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testNegativeWithoutDateFields() unit test: ' + Limits.getDMLRows());
        system.Test.StartTest();
            PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector; 
            Test.setCurrentPageReference(pageRefOnProductSelector);
            
            // Add parameters to page URL
            pageRefOnProductSelector.getParameters().put('id', objOpp.Id);
            
            // Instantiate a new controller with all parameters in the page
            ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
            V2SA_ProductSelector prodSelectorExtension;
            system.runAs(adminUser) {
                prodSelectorExtension = new V2SA_ProductSelector(standardController);
            }
            
            //add parameters which are needed
            prodSelectorExtension.selectedRowNumber = 0;//Setting select record for all operations
            
            //1. testing of "Save" functionality without populating mandatory fields
            prodSelectorExtension.addtoOLIList();
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Total_Budget__c = 1;
            prodSelectorExtension.saveOLIs();
            
        system.Test.StopTest();            
            //testing save message
            system.assertEquals('Please enter a valid date in the Flight End Date field.', ApexPages.getMessages()[ApexPages.getMessages().size()-1].getSummary());
    }//testNegativeWithoutDateFields

    /** 
     *   This test method verifies, that method PageReference saveIt() shows error message: 'Please enter a Total Budget for each Opportunity Line Item.', where configuration contains:
     *       SCENARIO:
     *           - User does not populated mandatory fields and try save select product
     *
     */
    static testMethod void testNegativeWithoutTotalBudget() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testNegativeWithoutTotalBudget') return;
        
        createPriceBookEntries();
        createTestData();
        
       //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testNegativeWithoutTotalBudget() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testNegativeWithoutTotalBudget() unit test: ' + Limits.getDMLRows());
        system.Test.StartTest();
            PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector; 
            Test.setCurrentPageReference(pageRefOnProductSelector);
            
            // Add parameters to page URL
            pageRefOnProductSelector.getParameters().put('id', objOpp.Id);
            
            // Instantiate a new controller with all parameters in the page
            ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
            V2SA_ProductSelector prodSelectorExtension;
            system.runAs(adminUser) {
                prodSelectorExtension = new V2SA_ProductSelector(standardController);
            }
            
            //add parameters which are needed
            prodSelectorExtension.selectedRowNumber = 0;//Setting select record for all operations
            
            //1. testing of "Save" functionality without Total Budget mandatory fields
            prodSelectorExtension.addtoOLIList();
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Flight_Start_Date__c = Date.today();
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Flight_End_Date__c = Date.today().addDays(1);
            prodSelectorExtension.saveOLIs();
            
        system.Test.StopTest();               
            //testing save message
            system.assertEquals('Please enter a Total Budget for each Opportunity Line Item.', ApexPages.getMessages()[ApexPages.getMessages().size()-1].getSummary());
    }//testNegativeWithoutTotalBudget

    /** 
     *   This test method verifies, that method PageReference saveIt() shows error message: 'Please enter a valid date in the Flight Start Date fields', where configuration contains:
     *       SCENARIO:
     *           - User populated Flight_Start_Date__c fields by wron type of value and try save select product.
     *
     */
    static testMethod void testNegativeValidStartDate() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testNegativeValidStartDate') return;
        
        createPriceBookEntries();
        createTestData();
        
       //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testNegativeValidStartDate() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testNegativeValidStartDate() unit test: ' + Limits.getDMLRows());
        system.Test.StartTest();
            PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector; 
            Test.setCurrentPageReference(pageRefOnProductSelector);
            
            // Add parameters to page URL
            pageRefOnProductSelector.getParameters().put('id', objOpp.Id);
            
            // Instantiate a new controller with all parameters in the page
            ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
            V2SA_ProductSelector prodSelectorExtension;
            system.runAs(adminUser) {
                prodSelectorExtension = new V2SA_ProductSelector(standardController);
            }
            
            //add parameters which are needed
            prodSelectorExtension.selectedRowNumber = 0;//Setting select record for all operations
            
            //1. testing of "Save" functionality without Total Budget mandatory fields
            prodSelectorExtension.addtoOLIList();
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Flight_Start_Date__c = null;
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Flight_End_Date__c = Date.today().addDays(1);
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Total_Budget__c = 1;
            prodSelectorExtension.saveOLIs();
            
        system.Test.StopTest();               
            //testing save message
            system.assertEquals('Please enter a valid date in the Flight Start Date field.', ApexPages.getMessages()[ApexPages.getMessages().size()-1].getSummary());
    }//testNegativeValidStartDate

    /** 
     *   This test method verifies, that method PageReference saveIt() shows error message: 'Please enter a valid date in the Flight End Date fields', where configuration contains:
     *       SCENARIO:
     *           - User populated Flight_End_Date__c fields by wron type of value and try save select product.
     *
     */
    static testMethod void testNegativeValidEndDate() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testNegativeValidEndDate') return;
        
        createPriceBookEntries();
        createTestData();
        
       //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testNegativeValidEndDate() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testNegativeValidEndDate() unit test: ' + Limits.getDMLRows());
        system.Test.StartTest();
            PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector; 
            Test.setCurrentPageReference(pageRefOnProductSelector);
            
            // Add parameters to page URL
            pageRefOnProductSelector.getParameters().put('id', objOpp.Id);
            
            // Instantiate a new controller with all parameters in the page
            ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
            V2SA_ProductSelector prodSelectorExtension;
            system.runAs(adminUser) {
                prodSelectorExtension = new V2SA_ProductSelector(standardController);
            }
            
            //add parameters which are needed
            prodSelectorExtension.selectedRowNumber = 0;//Setting select record for all operations
            
            //1. testing of "Save" functionality without Total Budget mandatory fields
            prodSelectorExtension.addtoOLIList();
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Flight_Start_Date__c = Date.today();
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Flight_End_Date__c = null;
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Total_Budget__c = 1;
            prodSelectorExtension.saveOLIs();
            
        system.Test.StopTest();               
            //testing save message
            system.assertEquals('Please enter a valid date in the Flight End Date field.', ApexPages.getMessages()[ApexPages.getMessages().size()-1].getSummary());
    }//testNegativeValidEndDate

    /** 
    *   This test method verifies, that method PageReference saveIt() shows error message: ' Flight End Date cannot be earlier than Flight Start Date. Please adjust the dates highlighted below.', where configuration contains:
    *       SCENARIO:
    *           - User does populated date fields with bad date and try save select product
    *
    */
    static testMethod void testNegativeDateFields() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testNegativeDateFields') return;
        
        createPriceBookEntries();
        createTestData();
        
       //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testNegativeDateFields() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testNegativeDateFields() unit test: ' + Limits.getDMLRows());
        system.Test.StartTest();
            PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector; 
            Test.setCurrentPageReference(pageRefOnProductSelector);
            
            // Add parameters to page URL
            pageRefOnProductSelector.getParameters().put('id', objOpp.Id);
            
            // Instantiate a new controller with all parameters in the page
            ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
            V2SA_ProductSelector prodSelectorExtension;
            system.runAs(adminUser) {
                prodSelectorExtension = new V2SA_ProductSelector(standardController);
            }
            
            //add parameters which are needed
            prodSelectorExtension.selectedRowNumber = 0;//Setting select record for all operations
            
            //1. testing of "Save" functionality without populating mandatory fields
            prodSelectorExtension.addtoOLIList();
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Flight_Start_Date__c = Date.today().addDays(1);
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Flight_End_Date__c = Date.today();
            prodSelectorExtension.listOLIRowsToDisplay[prodSelectorExtension.selectedRowNumber].OLI.Total_Budget__c = 1;
            prodSelectorExtension.saveOLIs();
            
        system.Test.StopTest();               
            //testing save message
            system.assertEquals(' Flight End Date cannot be earlier than Flight Start Date. Please adjust the dates highlighted below.', ApexPages.getMessages()[ApexPages.getMessages().size()-1].getSummary());
    }//testNegativeDateFields

    /** 
    *   This test method verifies, that Page run with 'Bad Market' value on Markets__c on User object.
    *       SCENARIO:
    *           - User does populated Market__c with 'Bad Market'.
    *
    */
    static testMethod void testNegativeBadMarket() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testNegativeBadMarket') return;
        
        createPriceBookEntries();
        createTestData();

        adminUser.Markets__c = 'Bad Market';
        update adminUser;
        
       //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testNegativeBadMarket() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testNegativeBadMarket() unit test: ' + Limits.getDMLRows());
        system.Test.StartTest();
            PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector; 
            Test.setCurrentPageReference(pageRefOnProductSelector);
            
            // Add parameters to page URL
            pageRefOnProductSelector.getParameters().put('id', objOpp.Id);
            
            // Instantiate a new controller with all parameters in the page
            ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
            V2SA_ProductSelector prodSelectorExtension;
            system.runAs(adminUser) {
                prodSelectorExtension = new V2SA_ProductSelector(standardController);
            }    
            
        system.Test.StopTest();
            system.assertEquals(1, listProducts.size(),'We are expecting 1 existing Product in listProducts');       
            system.assertEquals(0, prodSelectorExtension.listPBEToDisplay.size(),'We are expecting non Product in Selector');

    }//testNegativeBadMarket

    /** 
    *   This test method verifies, that Page run with null value on Markets__c on User object.
    *       SCENARIO:
    *           - User does populated Market__c with null.
    *
    */
    static testMethod void testNegativeNullMarket() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testNegativeNullMarket') return;
        
        createPriceBookEntries();
        createTestData();

        adminUser.Markets__c = null;
        update adminUser;
        
       //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testNegativeNullMarket() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testNegativeNullMarket() unit test: ' + Limits.getDMLRows());
        system.Test.StartTest();
            PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector; 
            Test.setCurrentPageReference(pageRefOnProductSelector);
            
            // Add parameters to page URL
            pageRefOnProductSelector.getParameters().put('id', objOpp.Id);
            
            // Instantiate a new controller with all parameters in the page
            ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
            V2SA_ProductSelector prodSelectorExtension;
            system.runAs(adminUser) {
                prodSelectorExtension = new V2SA_ProductSelector(standardController);
            }    
            
        system.Test.StopTest();
            system.assertEquals(1, listProducts.size(),'We are expecting 1 existing Product in listProducts');       
            system.assertEquals(0, prodSelectorExtension.listPBEToDisplay.size(),'We are expecting non Product in Selector');

    }//testNegativeNullMarket


   /** 
    *   This test method verifies, that Page run with two instanc each under User with diferrent Markets.
    *       SCENARIO:
    *           - Users does populated Market__c with dofferent Markets must have diferent number of product in Product Selector.
    *
    */
    static testMethod void testPositiveMarketSelect() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testPositiveMarketSelect') return;
        
        Integer numOfProducts = 10;
        createPriceBookEntries(numOfProducts);
        createTestData();

        User oneMarketUser = new User(
                                LastName = 'LastName2',
                                Alias = 'xy86ec2',
                                Email = 'LastName2@example.com',
                                Username = 'LastName2@example.com.audacy22apqy',
                                CommunityNickname = 'xy86ec2',
                                IsActive = true,
                                TimeZoneSidKey = 'America/New_York',
                                LocaleSidKey = 'en_US',
                                EmailEncodingKey = 'ISO-8859-1',
                                LanguageLocaleKey = 'en_US',
                                Department = 'Corporate Sales',
                                Markets__c = listMarkets[0].Name,
                                ProfileId = [Select p.Id From Profile p where Name like 'System Administrator' LIMIT 1].Id
                            );
        insert oneMarketUser;
        
        User twoMarketUser = new User(
                                LastName = 'LastName3',
                                Alias = 'xy86ec3',
                                Email = 'LastName3@example.com',
                                Username = 'LastName3@example.com.audacy22kybd',
                                CommunityNickname = 'xy86ec3',
                                IsActive = true,
                                TimeZoneSidKey = 'America/New_York',
                                LocaleSidKey = 'en_US',
                                EmailEncodingKey = 'ISO-8859-1',
                                LanguageLocaleKey = 'en_US',
                                Department = 'Corporate Sales',
                                Markets__c = listMarkets[0].Name + ';' + listMarkets[1].Name,
                                ProfileId = [Select p.Id From Profile p where Name like 'System Administrator' LIMIT 1].Id
                            );
        insert twoMarketUser;

       //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testPositiveMarketSelect() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testPositiveMarketSelect() unit test: ' + Limits.getDMLRows());
        system.Test.StartTest();
            PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector; 
            Test.setCurrentPageReference(pageRefOnProductSelector);
            
            // Add parameters to page URL
            pageRefOnProductSelector.getParameters().put('id', objOpp.Id);
            
            // Instantiate a new controller with all parameters in the page
            ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
            V2SA_ProductSelector prodSelectorExtensionAdminUser;
            system.runAs(adminUser) {
                prodSelectorExtensionAdminUser = new V2SA_ProductSelector(standardController);
            }
            V2SA_ProductSelector prodSelectorExtensionOneMarketUser;
            system.runAs(oneMarketUser) {
                prodSelectorExtensionOneMarketUser = new V2SA_ProductSelector(standardController);
            }
            V2SA_ProductSelector prodSelectorExtensionTwoMarketUser;
            system.runAs(twoMarketUser) {
                prodSelectorExtensionTwoMarketUser = new V2SA_ProductSelector(standardController);
            }

            
        system.Test.StopTest();     
            system.assertEquals(10, prodSelectorExtensionAdminUser.listPBEToDisplay.size(),'We are expecting 10 Product in Selector');
            system.assertEquals(2, prodSelectorExtensionOneMarketUser.listPBEToDisplay.size(),'We are expecting 2 Product in Selector');
            system.assertEquals(4, prodSelectorExtensionTwoMarketUser.listPBEToDisplay.size(),'We are expecting 2 Product in Selector');
    }//testPositiveMarketSelect


    static testMethod void testNegativePageWithoutProduct() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testNegativePageWithoutProduct') return;
           
        createTestData();
        
       //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testNegativePageWithoutProduct() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testNegativePageWithoutProduct() unit test: ' + Limits.getDMLRows());
        system.Test.StartTest();
            PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector; 
            Test.setCurrentPageReference(pageRefOnProductSelector);
            
            // Add parameters to page URL
            pageRefOnProductSelector.getParameters().put('id', objOpp.Id);
            
            // Instantiate a new controller with all parameters in the page
            ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
            V2SA_ProductSelector prodSelectorExtension;
            system.runAs(adminUser) {
                prodSelectorExtension = new V2SA_ProductSelector(standardController);
            }    
            
        system.Test.StopTest();
            system.assertEquals(0, listProducts.size(),'We are expecting 1 existing Product in listProducts');       
            //testing save message
            system.assertEquals('Price Book related to this opportunity is not Active. Please contact your administrator.', ApexPages.getMessages()[ApexPages.getMessages().size()-1].getSummary());

    }//testNegativePageWithoutProduct

    /** 
    *   This test method contains function test for validating the behavior of ProductSelector controller for ProductSelector (Station Line Item Selector) VF page,
    *   where configuration contains:
    *   SCENARIO:
    */ 
/*    static testMethod void testBulkCloneStressTest() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testBulkCloneStressTest') return;
        
        Integer numOfProduct = 10;

        createPriceBookEntries(numOfProduct);
        createTestData();
        
       //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testBulkCloneStressTest() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testBulkCloneStressTest() unit test: ' + Limits.getDMLRows());

        PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector; 
        Test.setCurrentPageReference(pageRefOnProductSelector);
            
        // Add parameters to page URL
        pageRefOnProductSelector.getParameters().put('id', objOpp.Id);
            
        // Instantiate a new controller with all parameters in the page
        ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
        V2SA_ProductSelector prodSelectorExtension;
        system.runAs(adminUser) {
            prodSelectorExtension = new V2SA_ProductSelector(standardController);
        }

        system.Test.StartTest();

            Integer numOfTotalOLI = 1;
            Integer numOfIterations;
            Integer k;
            prodSelectorExtension.selectedRowNumber = 0;
            prodSelectorExtension.addtoOLIList();

            for (Integer i = 0; i < 9; i++) {
                //clone with random parameters
                numOfIterations = randomWithLimit(100);
                numOfTotalOLI += numOfIterations;
                for (Integer j = 0; j < numOfIterations ;j++) {
                    k = randomWithLimit(numOfProduct-1);
                    if (j >= k) {
                        k = prodSelectorExtension.listOLIRowsToDisplay.size()-1;
                        prodSelectorExtension.selectedRowNumber = (k == 0)? 0 : randomWithLimit(k);
                        prodSelectorExtension.cloneOLI();
                    } else {
                        prodSelectorExtension.selectedRowNumber = k;
                        prodSelectorExtension.addtoOLIList();
                    }
                }

                //add random parameters which are needed for save
                for (Integer j = 0; j < numOfTotalOLI ;j++) {

                    if (prodSelectorExtension.listOLIRowsToDisplay[j].OLI.Total_Budget__c == null) {
                        prodSelectorExtension.listOLIRowsToDisplay[j].OLI.Total_Budget__c = randomWithLimit(1000000);
                    }
                    if (prodSelectorExtension.listOLIRowsToDisplay[j].OLI.Flight_Start_Date__c == null) {
                        prodSelectorExtension.listOLIRowsToDisplay[j].OLI.Flight_Start_Date__c = Date.today().addDays(randomWithLimit(300)*-1);
                    }
                    if (prodSelectorExtension.listOLIRowsToDisplay[j].OLI.Flight_End_Date__c == null) {
                        prodSelectorExtension.listOLIRowsToDisplay[j].OLI.Flight_End_Date__c = Date.today().addDays(randomWithLimit(300));
                    } else {
                        //random change values in non null values
                        k = randomWithLimit(numOfTotalOLI-1);
                        if (j >= k) prodSelectorExtension.listOLIRowsToDisplay[j].OLI.Total_Budget__c = randomWithLimit(1000000);
                        k = randomWithLimit(numOfTotalOLI-1);
                        if (j <= k) prodSelectorExtension.listOLIRowsToDisplay[j].OLI.Flight_Start_Date__c = Date.today().addDays(randomWithLimit(10)*-1);
                        k = randomWithLimit(numOfTotalOLI-1);
                        if (j >= k) prodSelectorExtension.listOLIRowsToDisplay[j].OLI.Flight_End_Date__c = Date.today().addDays(randomWithLimit(10));
                    }
                }

                system.assertEquals(numOfTotalOLI, prodSelectorExtension.listOLIRowsToDisplay.size(),'Wron number products in Selector on test number :' + i);

                prodSelectorExtension.saveOLIs();
                
                system.assertEquals(numOfTotalOLI, [SELECT count() FROM OpportunityLineItem WHERE OpportunityId = :objOpp.Id], 'Wrong number of saved products on test number :' + i);
                system.runAs(adminUser) {
                    prodSelectorExtension = new V2SA_ProductSelector(standardController);
                }
            }
        system.Test.StopTest();  

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() testBulkCloneStressTest() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() testBulkCloneStressTest() unit test: ' + Limits.getDMLRows());
    }//testBulkCloneStressTest*/

    /** 
    *   This test method contains function test for validating the behavior of ProductSelector controller for ProductSelector (Station Line Item Selector) VF page,
    *   where configuration contains:
    *   SCENARIO:
    */ 
/*    static testMethod void testBulkCloneRemoveStressTest() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testBulkCloneRemoveStressTest') return;
        
        Integer numOfProduct = 300;

        createPriceBookEntries(numOfProduct);
        createTestData();
        
       //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() testBulkCloneRemoveStressTest() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() testBulkCloneRemoveStressTest() unit test: ' + Limits.getDMLRows());

        PageReference pageRefOnProductSelector = Page.V2SA_ProductSelector; 
        Test.setCurrentPageReference(pageRefOnProductSelector);
            
        // Add parameters to page URL
        pageRefOnProductSelector.getParameters().put('id', objOpp.Id);
            
        // Instantiate a new controller with all parameters in the page
        ApexPages.StandardController standardController = new ApexPages.standardController(objOpp);
        V2SA_ProductSelector prodSelectorExtension;
        system.runAs(adminUser) {
            prodSelectorExtension = new V2SA_ProductSelector(standardController);
        }

        for (Integer i = 0; i < 201 ;i++) {

            prodSelectorExtension.selectedRowNumber = randomWithLimit(numOfProduct-1);
            prodSelectorExtension.addtoOLIList();
            prodSelectorExtension.listOLIRowsToDisplay[i].OLI.Total_Budget__c = randomWithLimit(1000000);
            prodSelectorExtension.listOLIRowsToDisplay[i].OLI.Flight_Start_Date__c = Date.today().addDays(randomWithLimit(300)*-1);
            prodSelectorExtension.listOLIRowsToDisplay[i].OLI.Flight_End_Date__c = Date.today().addDays(randomWithLimit(300));
        }

        prodSelectorExtension.saveOLIs();

        system.Test.StartTest();            

        Integer k;
        Integer numOfIterations;
        Integer numOfOLI;

            for (Integer i = 0; i < 9; i++) {
                //clone with random parameters
                numOfIterations = randomWithLimit(prodSelectorExtension.listOLIRowsToDisplay.size()-1);
                numOfOLI = prodSelectorExtension.listOLIRowsToDisplay.size();
                for (Integer j = 0; j < numOfIterations ;j++) {
                    k = prodSelectorExtension.listOLIRowsToDisplay.size()-1;
                    prodSelectorExtension.selectedRowNumber = (k == 0)? 0 : randomWithLimit(k);
                    if (j >= k) {
                        prodSelectorExtension.cloneOLI();
                         numOfOLI += 1;
                    } 
                    else if (j < k) {
                        prodSelectorExtension.removeOLIFromList();
                        numOfOLI -= 1;
                    }
                    k = prodSelectorExtension.listOLIRowsToDisplay.size()-2;
                    prodSelectorExtension.selectedRowNumber = (k == 0)? 0 : randomWithLimit(k);
                    prodSelectorExtension.removeOLIFromList();
                    prodSelectorExtension.cloneOLI();
                }

                //add random parameters which are needed for save
                for (Integer j = 0; j < numOfOLI ;j++) {

                    k = randomWithLimit(numOfOLI-1);
                    if (j >= k) {
                        k = randomWithLimit(1000);
                        prodSelectorExtension.listOLIRowsToDisplay[j].OLI.Total_Budget__c = (k>0)? k : 1;
                    }
                    k = randomWithLimit(numOfOLI-1);
                    if (j <= k) prodSelectorExtension.listOLIRowsToDisplay[j].OLI.Flight_Start_Date__c = Date.today().addDays(randomWithLimit(10)*-1);
                    k = randomWithLimit(numOfOLI-1);
                    if (j >= k) prodSelectorExtension.listOLIRowsToDisplay[j].OLI.Flight_End_Date__c = Date.today().addDays(randomWithLimit(10));

                }

                system.assertEquals(numOfOLI, prodSelectorExtension.listOLIRowsToDisplay.size(),'Wron number products in Selector on test number :' + i);

                prodSelectorExtension.saveOLIs();
                
                system.debug(LoggingLevel.ERROR, prodSelectorExtension.listOLIRowsToDisplay);
                system.debug(LoggingLevel.ERROR, ApexPages.getMessages());
                system.debug(LoggingLevel.ERROR, numOfOLI);
                system.debug(LoggingLevel.ERROR, i);
                system.assertEquals(numOfOLI, [SELECT count() FROM OpportunityLineItem WHERE OpportunityId = :objOpp.Id], 'Wrong number of saved products on test number :' + i);
                system.runAs(adminUser) {
                    prodSelectorExtension = new V2SA_ProductSelector(standardController);
                }
            }

        system.Test.StopTest();
                        
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() testBulkCloneRemoveStressTest() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() testBulkCloneRemoveStressTest() unit test: ' + Limits.getDMLRows());
    }//testBulkCloneRemoveStressTest

    private static Integer randomWithLimit(Integer upperLimit){
        Integer rand = Math.round(Math.random()*1000);
        return Math.mod(rand, upperLimit);
    }
    */


    /** 
    *   This test method verifies, that method PageReference add() shows error message: 'Please select...', where configuration contains:
    *           - Market is not selected
    *   Expectations:
    *           - Page will show error message: 'Please select ...'.
    
    static testMethod void testNegativeWithoutSelectedProductFamily() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testNegativeWithoutSelectedProductFamily') return;
        createTestData();
    }//testNegativeWithoutSelectedProductFamily*/
    
    /** 
    *   This test method verifies, that method "..." does not clone Oli which does not exist.
    *       SCENARIO:
    *           - Try clone to clone product which does not exist
    *
    
    static testMethod void testNegatoveCloneNotExistingItem() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testNegatoveCloneNotExistingItem') return;
        createTestData();
        
    }//testNegatoveCloneNotExistingItem*/
    
    /** 
    *   This test method verifies, that method "..." does not remove any OLI when removing OLI which does not exist.
    *       SCENARIO:
    *           - Try clone to clone product which does not exist
    *
    
    static testMethod void testNegativeRemoveNotExistingItem() {
        if(runOnly != null && runOnly != 'all' && runOnly != 'testNegativeRemoveNotExistingItem') return;
        createTestData();
        
    }//testNegativeRemoveNotExistingItem*/
    
}