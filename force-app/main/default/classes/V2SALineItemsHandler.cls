/** @Class Name : V2SALineItemsHandler
 * @Author : DV (v2analyst@v2sa.com)
 * @Description : Handler that contains the logics for the V2SALineItemsController
 * @TestClass : V2SALineItemsHandlerTest
 * @ Trigger Name : -
 * @ChangeHistory:
 *
 * 02/20/23 - Created
 **/
public with sharing class V2SALineItemsHandler {
    public static List<V2SALineItemsWrapper> getLineItems(Id recordId) {
        if (recordId == null)
            throw new CustomException(
                'Invalid Opportunity Id. Please, contact your administrator.'
            );

        List<OpportunityLineItem> olis = [
            SELECT
                Id,
                Revenue_Code__c,
                Flight_Start_Date__c,
                Flight_End_Date__c,
                OpportunityId,
                Description,
                Total_Budget__c,
                PriceBookEntry.Product2.Market__c,
                PriceBookEntry.Product2Id,
                PriceBookEntry.Product2.Name,
                Opportunity.Pricebook2Id,
                Line_Item_Type__c
            FROM OpportunityLineItem
            WHERE OpportunityId = :recordId
            ORDER BY CreatedDate ASC
        ];

        if (olis.size() == 0) {
            return new List<V2SALineItemsWrapper>();
        }
        string pbId = olis[0]?.Opportunity.Pricebook2Id;
        Set<string> marketsList = new Set<string>();
        Set<string> productIds = new Set<string>();
        for (OpportunityLineItem oli : olis) {
            marketsList.add(oli.PriceBookEntry.Product2.Market__c);
            productIds.add(oli.PriceBookEntry.Product2Id);
        }
        marketsList.remove(null);
        marketsList.remove('');
        productIds.remove(null);
        productIds.remove('');
        System.debug('V2SALineItemsHandler - ' + marketsList);

        Map<string, List<V2SALineItemsWrapper.PickListValues>> pbeByMarketIdMap = new Map<string, List<V2SALineItemsWrapper.PickListValues>>();
        Map<Id, String> mapFamilyByProductId = new Map<Id, String>();
        List<PricebookEntry> pbeList = [
            SELECT Id, Product2Id, Product2.Name, Product2.Market__c, Product2.Family
            FROM PricebookEntry
            WHERE IsActive = TRUE AND Pricebook2Id = :pbId AND Product2.Market__c IN :marketsList
            ORDER BY Product2.Name
        ];
        
        System.debug('V2SALineItemsHandler 2 - ' + pbeList);
        
        for (PricebookEntry pbe : pbeList) {
            List<V2SALineItemsWrapper.PickListValues> pbeGroup = new List<V2SALineItemsWrapper.PickListValues>();
            if (pbeByMarketIdMap.containsKey(pbe.Product2.Market__c)) {
                pbeGroup = pbeByMarketIdMap.get(pbe.Product2.Market__c);
            } else {
                pbeByMarketIdMap.put(pbe.Product2.Market__c, pbeGroup);
            }
            pbeGroup.add(
                new V2SALineItemsWrapper.PickListValues(pbe.Product2.Name, pbe.Product2Id)
            );
            mapFamilyByProductId.put(pbe.Product2Id, pbe.Product2.Family);
        }
        System.debug('V2SALineItemsHandler 3 - ' + pbeByMarketIdMap);

        Map<string, List<V2SALineItemsWrapper.PickListValues>> revenueCodeByProductIdMap = new Map<string, List<V2SALineItemsWrapper.PickListValues>>();
        List<Line_Item_Revenue_Code_Mapping__c> revenueCodeMappingList = [
            SELECT Revenue_Code_Mapping_Name__c, Line_Item__c
            FROM Line_Item_Revenue_Code_Mapping__c
            WHERE Line_Item__c IN :productIds
        ];

        for (Line_Item_Revenue_Code_Mapping__c rcm : revenueCodeMappingList) {
            List<V2SALineItemsWrapper.PickListValues> rcmGroup = new List<V2SALineItemsWrapper.PickListValues>();
            rcmGroup.add(new V2SALineItemsWrapper.PickListValues('--None--', ''));
            if (revenueCodeByProductIdMap.containsKey(rcm.Line_Item__c)) {
                rcmGroup = revenueCodeByProductIdMap.get(rcm.Line_Item__c);
            } else {
                revenueCodeByProductIdMap.put(rcm.Line_Item__c, rcmGroup);
            }
            rcmGroup.add(
                new V2SALineItemsWrapper.PickListValues(
                    rcm.Revenue_Code_Mapping_Name__c,
                    rcm.Revenue_Code_Mapping_Name__c
                )
            );
        }

        //START: Handle Products with no mapping
        List<V2SALineItemsWrapper.PickListValues> allRevenueCodes = recalculateRevenueCodeMapping(
            '',
            true
        );
        for (String pId : productIds) {
            List<V2SALineItemsWrapper.PickListValues> options = revenueCodeByProductIdMap.get(pId);
            if (options == null) {
                revenueCodeByProductIdMap.put(pId, allRevenueCodes);
            }
        }
        //END: Handle Products with no mapping

        List<V2SALineItemsWrapper> result = new List<V2SALineItemsWrapper>();
        for (OpportunityLineItem oli : olis) {
            V2SALineItemsWrapper r = new V2SALineItemsWrapper();
            r.Id = oli.Id;
            r.ProductId = oli.PriceBookEntry.Product2Id;
            r.ProductLabel = oli.PriceBookEntry.Product2.Name;
            r.ProductOptions = pbeByMarketIdMap.get(oli.PriceBookEntry.Product2.Market__c);
            r.RevenueCode = oli.Revenue_Code__c;
            r.RevenueCodeOptions = revenueCodeByProductIdMap.get(oli.PriceBookEntry.Product2Id);
            r.StartDate = oli.Flight_Start_Date__c;
            r.EndDate = oli.Flight_End_Date__c;
            r.Budget = oli.Total_Budget__c;
            r.Description = oli.Description;
            
            if(String.isEmpty(oli.Line_Item_Type__c) || oli.Line_Item_Type__c == null){
                r.LineItemType = mapFamilyByProductId.get(oli.PriceBookEntry.Product2Id);
            }else{
                r.LineItemType = oli.Line_Item_Type__c;
            }
            
            r.IsNew = false;
            result.add(r);
        }

        return result;
    }
    public static void saveLineItems(Id oppId, List<V2SALineItemsWrapper> data) {
        Opportunity opp = [
            SELECT Id, Pricebook2Id
            FROM Opportunity
            WHERE Id = :oppId
            LIMIT 1
        ];

        if (opp == null)
            throw new CustomException('Unable to find Opportunity');

        if (opp.Pricebook2Id == null) {
            List<Pricebook2> defaultPricebook = [
                SELECT Id
                FROM Pricebook2
                WHERE isActive = TRUE AND Name = 'Standard Price Book'
                LIMIT 1
            ];
            if (defaultPricebook.size() == 0)
                throw new CustomException(
                    'Unable to find an active Standard Price Book. Please contact your administrator.'
                );
            opp.Pricebook2Id = defaultPricebook[0].Id;
            string concatenatedError0 = '';
            Database.SaveResult srTemp = Database.update(opp);
            if (!srTemp.isSuccess()) {
                for (Database.Error err : srTemp.getErrors()) {
                    System.debug('The following error has occurred on the OPS Controller: ');
                    System.debug(err.getStatusCode() + ': ' + err.getMessage());
                    concatenatedError0 =
                        concatenatedError0 +
                        err.getStatusCode() +
                        ': ' +
                        err.getMessage() +
                        '\n';
                }
            }
            if (concatenatedError0 != '')
                throw new CustomException(concatenatedError0);
        }

        List<string> productIds = new List<string>();
        for (V2SALineItemsWrapper e : data) {
            if (e.IsNew == true)
                productIds.add(e.ProductId);
        }

        List<PricebookEntry> pbeList = [
            SELECT Id, Pricebook2Id, Product2Id, Product2.Family
            FROM PricebookEntry
            WHERE Pricebook2Id = :opp.Pricebook2Id AND Product2Id IN :productIds
        ];

        Map<string, string> pbeMap = new Map<string, string>();
        Map<Id, String> productByFamilyMap = new Map<Id, String>();
        
        for (PricebookEntry pbe : pbeList) {
            pbeMap.put(pbe.Product2Id, pbe.Id);
            productByFamilyMap.put(pbe.Product2Id, pbe.Product2.Family);
        }

        List<OpportunityLineItem> olisToUpsert = new List<OpportunityLineItem>();
        for (V2SALineItemsWrapper e : data) {
            OpportunityLineItem t = new OpportunityLineItem();
            t.Quantity = 1;
            t.Revenue_Code__c = e.RevenueCode;
            t.Flight_Start_Date__c = e.StartDate;
            t.Flight_End_Date__c = e.EndDate;
            t.OpportunityId = oppId;
            t.Description = e.Description;
            t.Total_Budget__c = e.Budget;
            t.UnitPrice = e.Budget;

            if (e.IsNew == true) {
                t.PricebookEntryId = pbeMap.get(e.ProductId);
                t.Line_Item_Type__c = productByFamilyMap.get(e.ProductId);
            } else {
                t.Line_Item_Type__c = e.LineItemType;
                t.Id = e.Id;
            }
            olisToUpsert.add(t);
        }
        string concatenatedError = '';
        if (olisToUpsert.size() > 0) {
            Database.UpsertResult[] srList = Database.upsert(olisToUpsert, false);
            for (Database.UpsertResult srTemp : srList) {
                if (!srTemp.isSuccess()) {
                    for (Database.Error err : srTemp.getErrors()) {
                        System.debug('The following error has occurred on the OPS Controller: ');
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        concatenatedError =
                            concatenatedError +
                            err.getStatusCode() +
                            ': ' +
                            err.getMessage() +
                            '\n';
                    }
                }
            }
            if (concatenatedError != '')
                throw new CustomException(concatenatedError);
        }

        List<OpportunityLineItem> olisToDelete = new List<OpportunityLineItem>();
        List<OpportunityLineItem> existingOlis = [
            SELECT Id
            FROM OpportunityLineItem
            WHERE OpportunityId = :oppId
        ];

        Set<string> existingOliIds = new Set<string>();
        for (OpportunityLineItem oliUpserted : olisToUpsert) {
            existingOliIds.add(oliUpserted.Id);
        }

        for (OpportunityLineItem eOli : existingOlis) {
            if (!existingOliIds.contains(eOli.Id)) {
                olisToDelete.add(eOli);
            }
        }

        string concatenatedError2 = '';
        if (olisToDelete.size() > 0) {
            Database.DeleteResult[] srList = Database.delete(olisToDelete, false);
            for (Database.DeleteResult srTemp : srList) {
                if (!srTemp.isSuccess()) {
                    for (Database.Error err : srTemp.getErrors()) {
                        System.debug('The following error has occurred on the OPS Controller: ');
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        concatenatedError2 =
                            concatenatedError2 +
                            err.getStatusCode() +
                            ': ' +
                            err.getMessage() +
                            '\n';
                    }
                }
            }
            if (concatenatedError2 != '')
                throw new CustomException(concatenatedError2);
        }
    }

    public static List<V2SALineItemsWrapper.PickListValues> recalculateRevenueCodeMapping(
        string productId
    ) {
        return recalculateRevenueCodeMapping(productId, false);
    }
    public static List<V2SALineItemsWrapper.PickListValues> recalculateRevenueCodeMapping(
        string productId,
        Boolean getAll
    ) {
        if (productId == null)
            throw new CustomException('Invalid Product Id');

        List<Line_Item_Revenue_Code_Mapping__c> rcmList = [
            SELECT Revenue_Code_Mapping_Name__c, Line_Item__c
            FROM Line_Item_Revenue_Code_Mapping__c
            WHERE Line_Item__c = :productId
        ];

        List<V2SALineItemsWrapper.PickListValues> result = new List<V2SALineItemsWrapper.PickListValues>();
        result.add(new V2SALineItemsWrapper.PickListValues('--None--', ''));

        if (rcmList.size() == 0 || getAll) {
            List<Revenue_Code_Mapping__c> rcList = [
                SELECT Revenue_Codes__c
                FROM Revenue_Code_Mapping__c
            ];
            for (Revenue_Code_Mapping__c rc : rcList) {
                result.add(
                    new V2SALineItemsWrapper.PickListValues(
                        rc.Revenue_Codes__c,
                        rc.Revenue_Codes__c
                    )
                );
            }
        } else {
            for (Line_Item_Revenue_Code_Mapping__c rcm : rcmList) {
                result.add(
                    new V2SALineItemsWrapper.PickListValues(
                        rcm.Revenue_Code_Mapping_Name__c,
                        rcm.Revenue_Code_Mapping_Name__c
                    )
                );
            }
        }

        return result;
    }

    public class CustomException extends Exception {
    }
}