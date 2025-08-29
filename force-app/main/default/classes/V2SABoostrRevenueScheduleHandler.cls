public class V2SABoostrRevenueScheduleHandler {
    private Map<String, PricebookEntry> pbeCache = new Map<String, PricebookEntry>();
    private Savepoint sp;

    private List<Boostr_Revenue_Schedule__c> triggerNew;
    private List<Boostr_Revenue_Schedule__c> triggerOld;
    private Map<Id, Boostr_Revenue_Schedule__c> triggerNewMap;
    private Map<Id, Boostr_Revenue_Schedule__c> triggerOldMap;
    private Boostr_Integration_Setting__mdt settings;

    public V2SABoostrRevenueScheduleHandler(List<Boostr_Revenue_Schedule__c> triggerNew, List<Boostr_Revenue_Schedule__c> triggerOld, Map<Id, Boostr_Revenue_Schedule__c> triggerNewMap, Map<Id, Boostr_Revenue_Schedule__c> triggerOldMap, Boostr_Integration_Setting__mdt settings) {
        this.triggerNew = triggerNew;
        this.triggerOld = triggerOld;
        this.triggerNewMap = triggerNewMap;
        this.triggerOldMap = triggerOldMap;
        this.settings = settings;
    }

    public void beforeInsert() {
    }
    
    public void beforeUpdate() {
    }
    
    public void beforeDelete() {
    }
    
    public void afterInsert() {
        // Create a savepoint before insertion
        sp = Database.setSavepoint();
        
        // Collect IDs for querying related opportunities and markets
        Set<Id> oppIds = new Set<Id>();
        Set<Id> marketIds = new Set<Id>();
        Set<Id> pricebookIds = new Set<Id>();
        Set<String> marketRevenueBuckets = new Set<String>();

        for (Boostr_Revenue_Schedule__c item : triggerNew) {
            if(item.Account_Market_Deployment_Date__c <= System.today()) {
                oppIds.add(item.Opportunity__c);
                marketIds.add(item.Account_Market__c);
                marketRevenueBuckets.add(item.Revenue_Bucket__c);                
            }
        }
        
        if(oppIds.size() == 0) {
            return; // All items were set to a Market not deployed.
        }

        // Query Opportunities and Markets related to the new Boostr items
        Map<Id, Opportunity> opportunities = getOpportunities(oppIds);
        Map<Id, Market__c> markets = getMarkets(marketIds);

        for(Opportunity o : opportunities.values()) {
            pricebookIds.add(o.Pricebook2Id);
        }

        // Cache PricebookEntry data for faster retrieval
        cachePBEs(marketRevenueBuckets, pricebookIds, marketIds);

        // Bulk collect related OLIs for opportunities
        Map<Id, List<OpportunityLineItem>> relatedOlis = bulkGetRelatedOLIs(oppIds);

        // Process new OLIs and handle deletions if all insertions are successful
        String triggerErrorMessage = insertNewOLIs(triggerNew, opportunities, markets, relatedOlis);
        System.debug('triggerErrorMessage1 ' + triggerErrorMessage);
        if (triggerErrorMessage == null) {
            triggerErrorMessage = deleteOLIs(relatedOlis);
            System.debug('triggerErrorMessage2 ' + triggerErrorMessage);
        } 

        if(triggerErrorMessage != null) {
            for (Boostr_Revenue_Schedule__c item : triggerNew) {
                item.addError(triggerErrorMessage);
            }
        }
    }
    
    public void afterUpdate() {
    }
    
    public void afterDelete() {
    }
    
    public void afterUndelete() {
    }

    // Cache PricebookEntries based on market ID and revenue bucket
    private void cachePBEs(Set<String> marketRevenueBuckets, Set<Id> pricebookIds, Set<Id> marketIds) {
        if (pbeCache.isEmpty()) {
            List<PricebookEntry> pbEntries = [
                SELECT Id, Product2.Revenue_Bucket__c, Product2.Market__c, Pricebook2Id, Product2.Family, Product2Id
                FROM PricebookEntry 
                WHERE Product2.IsActive = true 
                AND Pricebook2Id IN :pricebookIds
                AND Product2.Market__c IN :marketIds
                AND Product2.Revenue_Bucket__c IN :marketRevenueBuckets
                AND Product2.Family IN ('Digital', 'Podcast')
            ];

            for (PricebookEntry pbe : pbEntries) {
                String key = pbe.Pricebook2Id + '-' + pbe.Product2.Market__c + '-' + pbe.Product2.Revenue_Bucket__c;
                if (!pbeCache.containsKey(key)) {
                    pbeCache.put(key, pbe);
                }
            }
        }
    }

    private Map<Id, Opportunity> getOpportunities(Set<Id> oppIds) {
        return new Map<Id, Opportunity>([
            SELECT Id, Pricebook2Id 
            FROM Opportunity WHERE Id IN :oppIds
        ]);
    }

    private Map<Id, Market__c> getMarkets(Set<Id> marketIds) {
        return new Map<Id, Market__c>([
            SELECT Id, Name FROM Market__c WHERE Id IN :marketIds AND Status__c= 'Active'
        ]);
    }

    private String insertNewOLIs(List<Boostr_Revenue_Schedule__c> triggerNew, Map<Id, Opportunity> opportunities, Map<Id, Market__c> markets, Map<Id, List<OpportunityLineItem>> relatedOlis) {
        List<OpportunityLineItem> olisToInsert = new List<OpportunityLineItem>();
        Date currentDate = Date.today();

        Set<Id> productIds = new Set<Id>();
        for(PricebookEntry pbe : pbeCache.values()) {
            productIds.add(pbe.Product2Id);
        }

        Map<Id, String> revenueCodeMapping = new Map<Id, String>();
        List<Line_Item_Revenue_Code_Mapping__c> revenueCodeMappingList = [SELECT Revenue_Code_Mapping_Name__c, Line_Item__c FROM Line_Item_Revenue_Code_Mapping__c WHERE Line_Item__c IN :productIds];
        for(Line_Item_Revenue_Code_Mapping__c revMapping : revenueCodeMappingList) {
            revenueCodeMapping.put(revMapping.Line_Item__c, revMapping.Revenue_Code_Mapping_Name__c);
        }

        // Create OLIs from Boostr items
        for (Boostr_Revenue_Schedule__c item : triggerNew) {
            if (opportunities.containsKey(item.Opportunity__c) && markets.containsKey(item.Account_Market__c)) {
                Opportunity opp = opportunities.get(item.Opportunity__c);
                Market__c market = markets.get(item.Account_Market__c);
                String pbeKey = opp.Pricebook2Id + '-' + market.Id + '-' + item.Revenue_Bucket__c;                

                if (pbeCache.containsKey(pbeKey)) {
                    PricebookEntry pbe = pbeCache.get(pbeKey);
                    OpportunityLineItem oli = new OpportunityLineItem(
                        OpportunityId = item.Opportunity__c,
                        PriceBookEntryId = pbe.Id,
                        Product2Id = pbe.Product2Id,
                        Quantity = 1,
                        UnitPrice = item.Amount__c,
                        Total_Budget__c = item.Amount__c,
                        Line_Item_Type__c = pbe.Product2.Family,
                        Line_Item_Source__c = 'Boostr Media Plan',
                        Line_Item_Source_Change__c = true,
                        Flight_Start_Date__c = item.Start_Date__c,
                        Flight_End_Date__c = item.End_Date__c,
                        Revenue_Code__c = revenueCodeMapping.get(pbe.Product2Id),
                        Description = settings.Boostr_Line_Item_Description_Prefix__c + ' ' + currentDate.format()
                    );

                    olisToInsert.add(oli);
                } else {
                    Database.rollback(sp);
                    return market.Name + ' ' + item.Revenue_Bucket__c + ' has no valid Pricebook Entry for the Pricebook: ' + opp.Pricebook2Id;
                }
            } else {
                Database.rollback(sp);
                return !opportunities.containsKey(item.Opportunity__c) ? 'The Opportunity associated to ' + item.Name + ' was not found' : 'The Market associated to ' + item.Name + ' was not found';
            }
        }

        // Insert new OLIs and log the results
        if (olisToInsert.size() > 0) {
            try {                
                insert olisToInsert;
                updateBoostrSyncStatus(triggerNew);
            } catch (Exception e) {
                Database.rollback(sp);
                return e.getMessage();                 
            }
        } 

        return null;
    }

    // Handle old OLIs: Delete if required
    private String deleteOLIs(Map<Id, List<OpportunityLineItem>> relatedOlis) {
        List<OpportunityLineItem> olisToDelete = new List<OpportunityLineItem>();
        for (List<OpportunityLineItem> olis : relatedOlis.values()) {
            olisToDelete.addAll(olis);
        }

        System.debug('olisToDelete: ' + olisToDelete);

        if (olisToDelete.size() > 0) {
            try {
                delete olisToDelete;
            } catch (Exception e) {
                Database.rollback(sp);
                return e.getMessage();                
            }
        }

        return null;
    }

    // Bulk collect related OLIs for a given set of Opportunity IDs
    private Map<Id, List<OpportunityLineItem>> bulkGetRelatedOLIs(Set<Id> opportunityIds) {
        Map<Id, List<OpportunityLineItem>> oliMap = new Map<Id, List<OpportunityLineItem>>();
        for (OpportunityLineItem oli : [
            SELECT Id, OpportunityId, Line_Item_Type__c, UnitPrice 
            FROM OpportunityLineItem 
            WHERE OpportunityId IN :opportunityIds
            AND Line_Item_Type__c IN ('Digital', 'Podcast')
        ]) {
            if (!oliMap.containsKey(oli.OpportunityId)) {
                oliMap.put(oli.OpportunityId, new List<OpportunityLineItem>());
            }
            oliMap.get(oli.OpportunityId).add(oli);
        }
        return oliMap;
    }

    // Update Opportunity sync status based on the outcome of insertion operations
    private void updateBoostrSyncStatus(List<Boostr_Revenue_Schedule__c> triggerNew) {
        Map<Id, Opportunity> oppsToUpdate = new Map<Id, Opportunity>();
        Date currentDate = Date.today();

        for (Integer i = 0; i < triggerNew.size(); i++) {
            Id oppId = triggerNew.get(i).Opportunity__c;
            if (!oppsToUpdate.containsKey(oppId)) {
                oppsToUpdate.put(oppId, new Opportunity(
                    Id = oppId,
                    Boostr_Media_Plan_Sync_Status__c = 'Success',
                    Last_Boostr_Media_Plan_Date_Time_Sync__c = currentDate
                ));
            }
        }

        if (oppsToUpdate.values().size() > 0) {
            update oppsToUpdate.values();
        }
    }
}