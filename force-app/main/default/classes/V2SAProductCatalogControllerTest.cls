@isTest(seeAllData = true)
public class V2SAProductCatalogControllerTest {
    
    @isTest
    static void getMarketTest(){
        List<Market__c> markets = V2SAProductCatalogController.getMarketNames();
        Assert.isNotNull(markets, 'Market where found');
    }
    
    @isTest
    static void getDefaultMarketTestWithHomeMarket(){
        
        
        Profile userProfile = [Select p.Id From Profile p where Name like 'Standard User' limit 1][0];
     	User standardUser = new User(
                            LastName = 'LastName',
                            Alias = 'xy86ec',
                            Email = 'LastName@example.com',
                            Username = 'LastName12309652@audacy.com',
                            CommunityNickname = 'xy86ec',
                            IsActive = true,
                            TimeZoneSidKey = 'America/New_York',
                            LocaleSidKey = 'en_US',
                            EmailEncodingKey = 'ISO-8859-1',
                            LanguageLocaleKey = 'en_US',
                            Department = 'Corporate Sales',
                            ProfileId = userProfile.Id,
            				Markets__c = 'Atlanta',
            				Home_Market__c = 'Atlanta'
                        );
        
        String marketId = [SELECT Id FROM Market__c WHERE Name = 'Atlanta' LIMIT 1][0].Id;
        
        System.runAs(standardUser) {
            String returnedDefaultMarket = V2SAProductCatalogController.getDefaultMarket();
            Assert.areEqual(marketId, returnedDefaultMarket, 'Markets are equals');
        }
    }
    
    @isTest
    static void getDefaultMarketTestWithoutHomeMarket(){
        
        
        Profile userProfile = [Select p.Id From Profile p where Name like 'Standard User' limit 1][0];
     	User standardUser = new User(
                            LastName = 'LastName',
                            Alias = 'xy86ec',
                            Email = 'LastName@example.com',
                            Username = 'LastName12309652@audacy.com',
                            CommunityNickname = 'xy86ec',
                            IsActive = true,
                            TimeZoneSidKey = 'America/New_York',
                            LocaleSidKey = 'en_US',
                            EmailEncodingKey = 'ISO-8859-1',
                            LanguageLocaleKey = 'en_US',
                            Department = 'Corporate Sales',
                            ProfileId = userProfile.Id,
            				Markets__c = 'All Markets',
            				Home_Market__c = 'All Markets'
                        );
        
        System.runAs(standardUser) {
            String returnedDefaultMarket = V2SAProductCatalogController.getDefaultMarket();
            Assert.isNull(returnedDefaultMarket, 'Market is default market');
        }
    }
    
    @isTest
    static void totalNumberOfRowstoLoadMaxTestData(){
        
        String OppId = [SELECT Id FROM Opportunity WHERE Pricebook2Id != null LIMIT 1][0].Id;
        String MarketId = [SELECT Id FROM Market__c WHERE Name = 'Atlanta' LIMIT 1][0].Id;
        String StationId = [SELECT Id FROM Station__c WHERE Market__c = :MarketId LIMIT 1][0].Id;
        String OLITypeId;
        String ProductName = 'xasfe';
        Schema.DescribeFieldResult objFieldDescribe = Product2.Family.getDescribe();
        List<Schema.PicklistEntry> lstPickListValues = objFieldDescribe.getPickListValues();
        
        for (Schema.PicklistEntry objPickList : lstPickListValues) {
            if (objPickList.getLabel() == 'Non Spot') {
                OLITypeId = objPickList.getLabel();
            }
        }

        Integer totalRows = V2SAProductCatalogController.totalNumberOfRowstoLoadMax(OppId, ProductName, StationId, MarketId, OLITypeId);
        System.debug('no data');
        System.debug(totalRows);
        Assert.isFalse(totalRows > 0, 'Rows were not found');
    }

    @isTest
    static void totalNumberOfRowstoLoadMaxTestNoData(){
        
        String OppId = [SELECT Id, Pricebook2Id FROM Opportunity WHERE Pricebook2Id = null LIMIT 1][0].Id;
        Integer totalRows = V2SAProductCatalogController.totalNumberOfRowstoLoadMax(OppId, null, null, null, null);
        Assert.isTrue(totalRows > 0, 'Rows were not found');
    }

    @isTest
    static void getStationCallLettersTestMarket() {

        Boolean listSize = false;
        Boolean listEqualsVal = true;
        
        String MarketId = [SELECT Id FROM Market__c WHERE Name = 'Atlanta' LIMIT 1][0].Id;
        List<Station__c> stationsExpecteds = [SELECT Id, Call_Letters__c FROM Station__c WHERE Market__c = :MarketId ORDER BY Call_Letters__c ASC];
        List<Station__c> stationsReturned = V2SAProductCatalogController.getStationCallLetters(MarketId);

        stationsExpecteds.sort();
        stationsReturned.sort();

        if(stationsExpecteds.size() == stationsReturned.size()){
            listSize = true;
            for (Integer i = 0; i < stationsExpecteds.size(); i++) {
                if(stationsExpecteds[i].Call_Letters__c != stationsReturned[i].Call_Letters__c){
                    listEqualsVal = false;
                }   
            }
        }

        if (listSize) {
            Assert.areEqual(true, listEqualsVal, 'List are Equals');
        } else {
            Assert.areEqual(true, listSize, 'List are Equals');
        }
    }

    @isTest
    static void getStationCallLettersTestNoMarket() {

        Boolean listSize = false;
        Boolean listEqualsVal = true;
        
        List<Station__c> stationsExpecteds = [SELECT Id, Call_Letters__c FROM Station__c ORDER BY Call_Letters__c ASC];
        List<Station__c> stationsReturned = V2SAProductCatalogController.getStationCallLetters(null);

        stationsExpecteds.sort();
        stationsReturned.sort();

        if(stationsExpecteds.size() == stationsReturned.size()){
            listSize = true;
            for (Integer i = 0; i < stationsExpecteds.size(); i++) {
                if(stationsExpecteds[i].Call_Letters__c != stationsReturned[i].Call_Letters__c){
                    listEqualsVal = false;
                }   
            }
        }

        if (listSize) {
            Assert.areEqual(true, listEqualsVal, 'List are Equals');
        } else {
            Assert.areEqual(true, listSize, 'List are Equals');
        }
    }

    @isTest
    static void getOLIsByMarketTest(){
        
        Boolean listSize = false;
        Boolean listEqualsVal = true;

        String OppId = [SELECT Id FROM Opportunity WHERE Pricebook2Id != null LIMIT 1][0].Id;
        Id MarketId = [SELECT Id FROM Market__c WHERE Name = 'Atlanta' LIMIT 1][0].Id;
        Id PricebookId = [SELECT PriceBook2Id FROM Opportunity WHERE Id = :OppId LIMIT 1].PriceBook2Id;
        List<PricebookEntry> peExpected = [SELECT Product2Id, Product2.Name, Product2.Market__c, Product2.Market__r.Name FROM PricebookEntry WHERE IsActive=true AND Pricebook2Id = :PricebookId AND Product2.Market__c = :MarketId];

        List<PricebookEntry> peReturned = V2SAProductCatalogController.getOLIsByMarket(MarketId, OppId);

        peExpected.sort();
        peReturned.sort();

        if(peExpected.size() == peReturned.size()){
            listSize = true;
            for (Integer i = 0; i < peExpected.size(); i++) {
                if(peExpected[i].Product2.Name != peReturned[i].Product2.Name){
                    listEqualsVal = false;
                }   
            }
        }

        if (listSize) {
            Assert.areEqual(true, listEqualsVal, 'List are Equals');
        } else {
            Assert.areEqual(true, listSize, 'List are Equals');
        }
    }

    @isTest
    static void getOLIsByMarketTestNoPB(){

        Boolean listSize = false;
        Boolean listEqualsVal = true;

        String OppId = [SELECT Id FROM Opportunity WHERE Pricebook2Id = null LIMIT 1][0].Id;
        Id MarketId = [SELECT Id FROM Market__c WHERE Name = 'Atlanta' LIMIT 1][0].Id;
        Id PricebookId = [SELECT Id FROM Pricebook2 WHERE isActive = true LIMIT 1].Id;
        List<PricebookEntry> peExpected = [SELECT Product2Id, Product2.Name, Product2.Market__c, Product2.Market__r.Name FROM PricebookEntry WHERE IsActive=true AND Pricebook2Id = :PricebookId AND Product2.Market__c = :MarketId];

        List<PricebookEntry> peReturned = V2SAProductCatalogController.getOLIsByMarket(MarketId, OppId);

        peExpected.sort();
        peReturned.sort();

        if(peExpected.size() == peReturned.size()){
            listSize = true;
            for (Integer i = 0; i < peExpected.size(); i++) {
                if(peExpected[i].Product2.Name != peReturned[i].Product2.Name){
                    listEqualsVal = false;
                }   
            }
        }

        if (listSize) {
            Assert.areEqual(true, listEqualsVal, 'List are Equals');
        } else {
            Assert.areEqual(true, listSize, 'List are Equals');
        }
    }

    @isTest
    static void findListPBEsBasedOnFiltersTestData() {

        Boolean listSize = false;
        Boolean listEqualsVal = true;

        String OppId = [SELECT Id FROM Opportunity WHERE Pricebook2Id != null LIMIT 1][0].Id;
        Id MarketId = [SELECT Id FROM Market__c WHERE Name = 'Atlanta' LIMIT 1][0].Id;
        Id StationId = [SELECT Id FROM Station__c WHERE Market__c = :MarketId LIMIT 1][0].Id;
        String OLIType;
        String ProductName = 'Dig';
        Id PricebookId = [SELECT PriceBook2Id FROM Opportunity WHERE Id = :OppId LIMIT 1].PriceBook2Id;

        Schema.DescribeFieldResult objFieldDescribe = Product2.Family.getDescribe();
        List<Schema.PicklistEntry> lstPickListValues = objFieldDescribe.getPickListValues();
        
        for (Schema.PicklistEntry objPickList : lstPickListValues) {
            if (objPickList.getLabel() == 'Non Spot') {
                OLIType = objPickList.getLabel();
            }
        }

        List<PricebookEntry> peExpected = [SELECT Id, Product2Id, Product2.Name FROM  PricebookEntry 
                                           WHERE IsActive=true AND Pricebook2Id = :PricebookId AND Product2.Name LIKE :ProductName
                                           AND Product2.Station__c = :StationId AND Product2.Market__c = :MarketId
                                           AND Product2.Family LIKE :OLIType ORDER BY Product2.Name LIMIT 20 OFFSET 0];
        List<PricebookEntry> peReturned = V2SAProductCatalogController.findListPBEsBasedOnFilters(OppId, ProductName, StationId, MarketId, OLIType, 0, 'Product2.Name', 'asc');
        
        peExpected.sort();
        peReturned.sort();

        if(peExpected.size() == peReturned.size()){
            listSize = true;
            for (Integer i = 0; i < peExpected.size(); i++) {
                if(peExpected[i].Product2.Name != peReturned[i].Product2.Name){
                    listEqualsVal = false;
                }   
            }
        }
        
        if (listSize) {
            Assert.areEqual(true, listEqualsVal, 'List are Equals');
        } else {
            Assert.areEqual(true, listSize, 'List are Equals');
        }
    }

    @isTest
    static void findListPBEsBasedOnFiltersTestNoData() {

        Boolean listSize = false;
        Boolean listEqualsVal = true;

        String OppId = [SELECT Id FROM Opportunity WHERE Pricebook2Id = null LIMIT 1][0].Id;
        Id PricebookId = [SELECT Id FROM Pricebook2 WHERE isActive = true LIMIT 1].Id;


        List<PricebookEntry> peExpected = [SELECT Id, Product2Id, Product2.Name FROM  PricebookEntry 
                                           WHERE IsActive=true AND Pricebook2Id = :PricebookId ORDER BY Product2.Name LIMIT 20 OFFSET 0];
        List<PricebookEntry> peReturned = V2SAProductCatalogController.findListPBEsBasedOnFilters(OppId, null, null, null, null, 0, null, null);
        
        peExpected.sort();
        peReturned.sort();

        if(peExpected.size() == peReturned.size()){
            listSize = true;
            for (Integer i = 0; i < peExpected.size(); i++) {
                if(peExpected[i].Product2.Name != peReturned[i].Product2.Name){
                    listEqualsVal = false;
                }   
            }
        }

        if (listSize) {
            Assert.areEqual(true, listEqualsVal, 'List are Equals');
        } else {
            Assert.areEqual(true, listSize, 'List are Equals');
        }
    }
}