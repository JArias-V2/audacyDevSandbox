public class V2SA_AdvisrEventTriggerHandler {
    private List<Advisr_Event__c> triggerNew;
    private List<Advisr_Event__c> triggerOld;
    private Map<Id, Advisr_Event__c> triggerNewMap;
    private Map<Id, Advisr_Event__c> triggerOldMap;
    private Advisr_Integration_Settings__mdt settings;

    public V2SA_AdvisrEventTriggerHandler() {
        this.triggerNew = new List<Advisr_Event__c>();
        this.triggerOld = new List<Advisr_Event__c>();
        this.triggerNewMap = new Map<Id, Advisr_Event__c>();
        this.triggerOldMap = new Map<Id, Advisr_Event__c>();
        this.settings = Advisr_Integration_Settings__mdt.getInstance('Main');
    }

    public V2SA_AdvisrEventTriggerHandler(List<Advisr_Event__c> triggerNew, List<Advisr_Event__c> triggerOld, Map<Id, Advisr_Event__c> triggerNewMap, Map<Id, Advisr_Event__c> triggerOldMap, Advisr_Integration_Settings__mdt settings) {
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
        Set<String> advisrCampaignIds = new Set<String>();

        for(Advisr_Event__c event : this.triggerNew) {
            if(event.Advisr_Event_Object_Name__c.toLowerCase() == 'Advisr_Campaign__c'.toLowerCase() && event.Advisr_Event_Type__c.toLowerCase() == 'sync_opportunity_lines'.toLowerCase() && !String.isEmpty(event.Advisr_Event_Object_Id__c)) {
                advisrCampaignIds.add(event.Advisr_Event_Object_Id__c);
            }
        }

        String errorMessage = primaryCampaignOLIUpdates(advisrCampaignIds);
        if(errorMessage != null) {
            for(Advisr_Event__c event : this.triggerNew) {
                event.addError(errorMessage);
            }
        } else {
            List<Advisr_Event__c> toUpdate = new List<Advisr_Event__c>();
            for(Advisr_Event__c event : this.triggerNew) {
                Advisr_Event__c updateEvent = new Advisr_Event__c();
                updateEvent.Id = event.Id;
                updateEvent.Executed__c = true;
                updateEvent.Advisr_Event_Processed_Time__c  = System.now();

                toUpdate.add(updateEvent);
            }

            if(toUpdate.size() > 0) {
                update toUpdate;
            }
        }
    }
    
    public void afterUpdate() {
    }
    
    public void afterDelete() {
    }
    
    public void afterUndelete() {
    }

    public String primaryCampaignOLIUpdates(Set<String> advisrCampaignExternalIds) {
        Savepoint sp = Database.setSavepoint(); 

        List<Advisr_Campaign__c> campaignList = [SELECT Id, Opportunity__c FROM Advisr_Campaign__c WHERE Advisr_Campaign_Id__c IN :advisrCampaignExternalIds];
        Set<Id> advisrCampaignIds = new Set<Id>();

        for(Advisr_Campaign__c c : campaignList) {
            advisrCampaignIds.add(c.Id);
        }

        Map<Id, List<AggregatedRevenueSchedules>> agregatedValuesPerOpportunity = aggreagteRevenueSchedules(advisrCampaignIds);
        Set<Id> productIds = new Set<Id>();
        Set<Id> pricebookIds = new Set<Id>();

        for(Id oppId : agregatedValuesPerOpportunity.keySet()) {
            for(AggregatedRevenueSchedules a : agregatedValuesPerOpportunity.get(oppId)) {
                productIds.add(a.productId);
                pricebookIds.add(a.pricebookId);
            }
        }

        Map<Id, Map<Id, PricebookEntry>> pricebookEntriesByPricebook = new Map<Id, Map<Id, PricebookEntry>>();
        List<PricebookEntry> pricebookEntries = [SELECT Id, UnitPrice, Product2Id, Product2.Family, Pricebook2Id FROM PricebookEntry WHERE Product2Id IN :productIds AND Pricebook2Id IN :pricebookIds];
        for(PricebookEntry pbe : pricebookEntries) {
            if(pricebookEntriesByPricebook.get(pbe.Pricebook2Id) == null) {
                pricebookEntriesByPricebook.put(pbe.Pricebook2Id, new Map<Id, PricebookEntry>());
            }

            Map<Id, PricebookEntry> pricebookEntriesMap = pricebookEntriesByPricebook.get(pbe.Pricebook2Id);
            pricebookEntriesMap.put(pbe.Product2Id, pbe);

            pricebookEntriesByPricebook.put(pbe.Pricebook2Id, pricebookEntriesMap);
        }

        Map<Id, String> revenueCodeMapping = new Map<Id, String>();
        List<Line_Item_Revenue_Code_Mapping__c> revenueCodeMappingList = [SELECT Revenue_Code_Mapping_Name__c, Line_Item__c FROM Line_Item_Revenue_Code_Mapping__c WHERE Line_Item__c IN :productIds];
        for(Line_Item_Revenue_Code_Mapping__c revMapping : revenueCodeMappingList) {
            revenueCodeMapping.put(revMapping.Line_Item__c, revMapping.Revenue_Code_Mapping_Name__c);
        }

        List<OpportunityLineItem> olisToCreate = new List<OpportunityLineItem>();
        for(Id oppId : agregatedValuesPerOpportunity.keySet()) {
            for(AggregatedRevenueSchedules a : agregatedValuesPerOpportunity.get(oppId)) {
                OpportunityLineItem oli = new OpportunityLineItem();
                oli.OpportunityId = oppId;
                oli.Description = settings.Advisr_Line_Item_Description_Prefix__c +  ' ' + a.advisrProductName;

                PricebookEntry pricebookEntry = pricebookEntriesByPricebook?.get(a.pricebookId)?.get(a.productId);
                if(pricebookEntry == null) {
                    Database.rollback(sp);
                    return oli.Description + ' has no valid Pricebook Entry for the Pricebook: ' + a.pricebookId;
                }

                oli.PricebookEntryId = pricebookEntry.Id;
                oli.Product2Id = a.productId;
                oli.UnitPrice = a.amount;
                oli.Total_Budget__c = a.amount;
                oli.Flight_Start_Date__c = a.startDate;
                oli.Flight_End_Date__c = a.endDate;
                oli.Revenue_Code__c = revenueCodeMapping.get(a.productId);
                oli.Quantity = 1;
                oli.Line_Item_Type__c = pricebookEntry.Product2.Family;
                oli.Line_Item_Source__c = 'Advisr Campaign';
                oli.Line_Item_Source_Change__c = true;

                olisToCreate.add(oli);
            }
        }

        List<OpportunityLineItem> olisToDelete = [SELECT Id FROM OpportunityLineItem WHERE OpportunityId IN :agregatedValuesPerOpportunity.keySet() AND (Product2.Family = 'Digital' OR Product2.Family = 'Podcast')];

        if(olisToCreate.size() > 0) {
            try {
                insert olisToCreate;
            } catch (Exception e) {
                Database.rollback(sp);
                return e.getMessage();
            }
        }

        if(olisToDelete.size() > 0) {
            try {
                delete olisToDelete;
            } catch (Exception e) {
                Database.rollback(sp);
                return e.getMessage();
            }
        }
        return null;
    }

    private Map<Id, List<AggregatedRevenueSchedules>> aggreagteRevenueSchedules(Set<Id> advisrCampaignIds) {
        List<Advisr_Revenue_Schedule__c> revenueSchedules = [SELECT Id, Advisr_Product__c, Advisr_Product__r.Advisr_Product_Name__c, Mapped_Product__c, Advisr_Revenue_Schedule_Revenue__c,
        Advisr_Revenue_Schedule_Start_Date__c, Advisr_Revenue_Schedule_End_Date__c, Advisr_Campaign__r.Opportunity__c, Advisr_Campaign__r.Opportunity__r.Pricebook2Id
        FROM Advisr_Revenue_Schedule__c WHERE Advisr_Campaign__c IN :advisrCampaignIds ORDER BY Advisr_Revenue_Schedule_Start_Date__c ASC];

        Map<Id, List<AggregatedRevenueSchedules>> agregatedValuesPerOpportunity = new Map<Id, List<AggregatedRevenueSchedules>>();

        for(Advisr_Revenue_Schedule__c revenueSchedule : revenueSchedules) {
            if(agregatedValuesPerOpportunity.get(revenueSchedule.Advisr_Campaign__r.Opportunity__c) == null) {
                agregatedValuesPerOpportunity.put(revenueSchedule.Advisr_Campaign__r.Opportunity__c, new List<AggregatedRevenueSchedules>());
            }

            Boolean foundMatch = false;
            List<AggregatedRevenueSchedules> aggregateValues = agregatedValuesPerOpportunity.get(revenueSchedule.Advisr_Campaign__r.Opportunity__c);
            for(Integer i = 0; i < aggregateValues.size(); i++) {
                AggregatedRevenueSchedules aggregateValue = aggregateValues.get(i);

                if(aggregateValue.advisrProductId == revenueSchedule.Advisr_Product__c) {
                    if(aggregateValue.startDate.daysBetween(revenueSchedule.Advisr_Revenue_Schedule_End_Date__c) == -1) {
                        // If Revenue Schedule ends the day before the range starts, then add to the same aggregate.
                        // Updating the range to now include the current Start Date as the expanded range.

                        AggregatedRevenueSchedules updatedAggregate = new AggregatedRevenueSchedules();
                        updatedAggregate.advisrProductId = aggregateValue.advisrProductId;
                        updatedAggregate.advisrProductName = aggregateValue.advisrProductName;
                        updatedAggregate.opportunityId = aggregateValue.opportunityId;
                        updatedAggregate.productId = aggregateValue.productId;
                        updatedAggregate.pricebookId = aggregateValue.pricebookId;
                        updatedAggregate.startDate = revenueSchedule.Advisr_Revenue_Schedule_Start_Date__c;
                        updatedAggregate.endDate = aggregateValue.endDate;
                        updatedAggregate.amount = aggregateValue.amount + revenueSchedule.Advisr_Revenue_Schedule_Revenue__c;

                        aggregateValues.remove(i);
                        aggregateValues.add(updatedAggregate);

                        foundMatch = true;
                        break;
                    } else if(aggregateValue.endDate.daysBetween(revenueSchedule.Advisr_Revenue_Schedule_Start_Date__c) == 1) {
                        // If Revenue Schedule starts the day after the range ends, then add to the same aggregate.
                        // Updating the range to now include the current End Date as the expanded range.

                        AggregatedRevenueSchedules updatedAggregate = new AggregatedRevenueSchedules();
                        updatedAggregate.advisrProductId = aggregateValue.advisrProductId;
                        updatedAggregate.advisrProductName = aggregateValue.advisrProductName;
                        updatedAggregate.opportunityId = aggregateValue.opportunityId;
                        updatedAggregate.productId = aggregateValue.productId;
                        updatedAggregate.pricebookId = aggregateValue.pricebookId;
                        updatedAggregate.startDate = aggregateValue.startDate;
                        updatedAggregate.endDate = revenueSchedule.Advisr_Revenue_Schedule_End_Date__c;
                        updatedAggregate.amount = aggregateValue.amount + revenueSchedule.Advisr_Revenue_Schedule_Revenue__c;

                        aggregateValues.remove(i);
                        aggregateValues.add(updatedAggregate);

                        foundMatch = true;
                        break;
                    } else if(dateIsBetween(revenueSchedule.Advisr_Revenue_Schedule_Start_Date__c, aggregateValue.startDate, aggregateValue.endDate) && dateIsBetween(revenueSchedule.Advisr_Revenue_Schedule_End_Date__c, aggregateValue.startDate, aggregateValue.endDate)) {
                        //If Revenue Schedule is between the dates in the range then add to the same aggregate.
                        // Updating only the amount in the aggregate leaving the range as is

                        AggregatedRevenueSchedules updatedAggregate = new AggregatedRevenueSchedules();
                        updatedAggregate.advisrProductId = aggregateValue.advisrProductId;
                        updatedAggregate.advisrProductName = aggregateValue.advisrProductName;
                        updatedAggregate.opportunityId = aggregateValue.opportunityId;
                        updatedAggregate.productId = aggregateValue.productId;
                        updatedAggregate.pricebookId = aggregateValue.pricebookId;
                        updatedAggregate.startDate = aggregateValue.startDate;
                        updatedAggregate.endDate = aggregateValue.endDate;
                        updatedAggregate.amount = aggregateValue.amount + revenueSchedule.Advisr_Revenue_Schedule_Revenue__c;

                        aggregateValues.remove(i);
                        aggregateValues.add(updatedAggregate);

                        foundMatch = true;
                        break;
                    } else if(dateIsBetween(revenueSchedule.Advisr_Revenue_Schedule_Start_Date__c, aggregateValue.startDate, aggregateValue.endDate)) {
                        //If Revenue Schedule Start Date is between the dates in the range then add to the same aggregate.
                        // Updating the range to now include the current End Date as the expanded range.

                        AggregatedRevenueSchedules updatedAggregate = new AggregatedRevenueSchedules();
                        updatedAggregate.advisrProductId = aggregateValue.advisrProductId;
                        updatedAggregate.advisrProductName = aggregateValue.advisrProductName;
                        updatedAggregate.opportunityId = aggregateValue.opportunityId;
                        updatedAggregate.productId = aggregateValue.productId;
                        updatedAggregate.pricebookId = aggregateValue.pricebookId;
                        updatedAggregate.startDate = aggregateValue.startDate;
                        updatedAggregate.endDate = revenueSchedule.Advisr_Revenue_Schedule_End_Date__c;
                        updatedAggregate.amount = aggregateValue.amount + revenueSchedule.Advisr_Revenue_Schedule_Revenue__c;

                        aggregateValues.remove(i);
                        aggregateValues.add(updatedAggregate);

                        foundMatch = true;
                        break;
                    } else if(dateIsBetween(revenueSchedule.Advisr_Revenue_Schedule_End_Date__c, aggregateValue.startDate, aggregateValue.endDate)) {
                        //If Revenue Schedule End Date is between the dates in the range then add to the same aggregate.
                        // Updating the range to now include the current Start Date as the expanded range.

                        AggregatedRevenueSchedules updatedAggregate = new AggregatedRevenueSchedules();
                        updatedAggregate.advisrProductId = aggregateValue.advisrProductId;
                        updatedAggregate.advisrProductName = aggregateValue.advisrProductName;
                        updatedAggregate.opportunityId = aggregateValue.opportunityId;
                        updatedAggregate.productId = aggregateValue.productId;
                        updatedAggregate.pricebookId = aggregateValue.pricebookId;
                        updatedAggregate.startDate = revenueSchedule.Advisr_Revenue_Schedule_Start_Date__c;
                        updatedAggregate.endDate = aggregateValue.endDate;
                        updatedAggregate.amount = aggregateValue.amount + revenueSchedule.Advisr_Revenue_Schedule_Revenue__c;

                        aggregateValues.remove(i);
                        aggregateValues.add(updatedAggregate);

                        foundMatch = true;
                        break;
                    }
                }
            }

            if(!foundMatch) {
                AggregatedRevenueSchedules aggregateValue = new AggregatedRevenueSchedules();
                aggregateValue.advisrProductId = revenueSchedule.Advisr_Product__c;
                aggregateValue.advisrProductName = revenueSchedule.Advisr_Product__r.Advisr_Product_Name__c;
                aggregateValue.opportunityId = revenueSchedule.Advisr_Campaign__r.Opportunity__c;
                aggregateValue.productId = revenueSchedule.Mapped_Product__c;
                aggregateValue.pricebookId = revenueSchedule.Advisr_Campaign__r.Opportunity__r.Pricebook2Id;
                aggregateValue.startDate = revenueSchedule.Advisr_Revenue_Schedule_Start_Date__c;
                aggregateValue.endDate = revenueSchedule.Advisr_Revenue_Schedule_End_Date__c;
                aggregateValue.amount = revenueSchedule.Advisr_Revenue_Schedule_Revenue__c;

                aggregateValues.add(aggregateValue);
            }

            agregatedValuesPerOpportunity.put(revenueSchedule.Advisr_Campaign__r.Opportunity__c, aggregateValues);
        }

        return agregatedValuesPerOpportunity;
    }

    private Boolean dateIsBetween(Date toCheck, Date startDate, Date endDate) {
        return toCheck >= startDate && toCheck <= endDate;
    }

    private class AggregatedRevenueSchedules {
        public Id advisrProductId;
        public String advisrProductName;
        public Id opportunityId;
        public Id productId;
        public Id pricebookId;
        public Date startDate;
        public Date endDate;
        public Decimal amount;
    }
}