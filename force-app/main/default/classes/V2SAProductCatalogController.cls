public without  sharing class V2SAProductCatalogController {

    @AuraEnabled(cacheable=true)
    public static List<Market__c> getMarketNames(){
        return [ SELECT Id, Name FROM Market__c ORDER BY Name ASC ];
    }

    @AuraEnabled
    public static string getDefaultMarket(){
        User currentUser = [SELECT Home_Market__c  FROM User WHERE Id = :UserInfo.getUserId()];
            if (currentUser.Home_Market__c == 'All Markets' || currentUser.Home_Market__c == null) {
                return null;
            } else {
                return [SELECT Id FROM Market__c WHERE Name = :currentUser.Home_Market__c LIMIT 1][0].Id;
            }
    }

    @AuraEnabled(cacheable=true)
    public static Integer totalNumberOfRowstoLoadMax(String OppId, String ProductName, String StationName, String MarketName, String ProductFamily){
        Id PricebookId;
            Id ActivePB = [SELECT PriceBook2Id FROM Opportunity WHERE Id = :OppId LIMIT 1].PriceBook2Id;
            if (ActivePB == null) {
                PricebookId = [SELECT Id FROM Pricebook2 WHERE isActive = true LIMIT 1].Id;
            } else {
                PricebookId = ActivePB;
            }
            String query = 'SELECT  COUNT() FROM  PricebookEntry WHERE IsActive=true AND Pricebook2Id =\'' + PricebookId + '\''; 
            String condition = (String.isNotBlank(ProductName)
                ? ' AND Product2.Name LIKE \'' + '%' + ProductName + '%\''
                : '');
            condition += (String.isNotBlank(StationName)
                ? ' AND Product2.Station__c = \''  +
                StationName +
                '\''
                : '');
            condition += (String.isNotBlank(MarketName)
                ? ' AND Product2.Market__c = \'' +
                MarketName +
                '\''
                : '');
            condition += (String.isNotBlank(ProductFamily)
                ? ' AND Product2.Family LIKE \'' +
                '%' +
                ProductFamily +
                '%\''
                : '');
            if (condition.length() > 0) {
                query = query + condition;
            } else {
                query = query;
            }
           Integer result = Database.countQuery(query);
            
            return result;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Station__c> getStationCallLetters(String MarketId){
        if(String.isNotBlank(MarketId)){
            return [ SELECT Id, Call_Letters__c FROM Station__c WHERE Market__c = :MarketId ORDER BY Call_Letters__c ASC];
        } else {
            return [ SELECT Id, Call_Letters__c FROM Station__c ORDER BY Call_Letters__c ASC ];
        }
    }

    @AuraEnabled
    public static List<PricebookEntry> getOLIsByMarket(String MarketId, String OppId){
        Id PricebookId;
            Id ActivePB = [SELECT PriceBook2Id FROM Opportunity WHERE Id = :OppId LIMIT 1].PriceBook2Id;
            if (ActivePB == null) {
                PricebookId = [SELECT Id FROM Pricebook2 WHERE isActive = true LIMIT 1].Id;
            } else {
                PricebookId = ActivePB;
            }
            return [SELECT Product2Id, Product2.Name, Product2.Market__c, Product2.Market__r.Name FROM PricebookEntry WHERE IsActive=true AND Pricebook2Id = :PricebookId AND Product2.Market__c = :MarketId];
    }

    @AuraEnabled
    public static List<PricebookEntry> findListPBEsBasedOnFilters(String OppId, String ProductName, String StationName, String MarketName, String ProductFamily, Integer OffSet, String FieldNameToOrder, String OrderDirection) {
        Id PricebookId;
        Id ActivePB = [SELECT PriceBook2Id FROM Opportunity WHERE Id = :OppId LIMIT 1].PriceBook2Id;
        if (ActivePB == null) {
            PricebookId = [SELECT Id FROM Pricebook2 WHERE isActive = true LIMIT 1].Id;
        } else {
            PricebookId = ActivePB;
        }
        String query = 'SELECT  Id,' + 
                        'Product2Id,' + 
                        'Product2.Name,' + 
                        'Product2.Description,' +
                        'Product2.Market__c,'+
                        'Product2.Station__c,' +
                        'Product2.Station__r.Call_Letters__c,' +
                        'Product2.Market__r.Name,' +
                        'Product2.Station__r.Name,' +
                        'Product2.Family,' +
                        'UnitPrice,' +
                        'isActive,' +
                        'Product2.isActive ' +
                        'FROM  PricebookEntry WHERE IsActive=true AND Pricebook2Id =\'' + PricebookId + '\''; 
        String condition = (String.isNotBlank(ProductName)
            ? ' AND Product2.Name LIKE \'' + '%' + ProductName + '%\''
            : '');
        condition += (String.isNotBlank(StationName)
            ? ' AND Product2.Station__c = \''  +
              StationName +
              '\''
            : '');
        condition += (String.isNotBlank(MarketName)
            ? ' AND Product2.Market__c = \'' +
              MarketName +
              '\''
            : '');
        condition += (String.isNotBlank(ProductFamily)
            ? ' AND Product2.Family LIKE \'' +
              '%' +
              ProductFamily +
              '%\''
            : '');

        if (condition.length() > 0) {
            if (String.isNotBlank(FieldNameToOrder)) {
                query = query + condition + 'ORDER BY '+ FieldNameToOrder +' ' + OrderDirection +' NULLS LAST LIMIT 20 OFFSET ' + OffSet;
            } else {
                query = query + condition + 'ORDER BY Product2.Name NULLS LAST LIMIT 20 OFFSET ' + OffSet;
            }
            
        } else {
            if (String.isNotBlank(FieldNameToOrder)) {
                query = query + 'ORDER BY '+ FieldNameToOrder +' '+ OrderDirection +' NULLS LAST LIMIT 20 OFFSET ' + OffSet;
            } else {
                query = query + 'ORDER BY Product2.Name NULLS LAST LIMIT 20 OFFSET ' + OffSet;
            }
        }
        List<PricebookEntry> result = (List<PricebookEntry>) Database.query(query);
		return result;
    }
}