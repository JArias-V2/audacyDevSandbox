/** @Class Name : V2SALineItemsTest
 * @Author : DV (v2analyst@v2sa.com)
 * @Description : Test class for the V2SALineItemsController and V2SALineItemsHandler classes.
 * @TestClass : V2SALineItemsTest
 * @ Trigger Name : -
 * @ChangeHistory:
 *
 * 03/8/23 - Created
 **/

@isTest
public class V2SALineItemsTest {
    @testSetup
    public static void createTestData() {
        Market__c market = new Market__c();
        market.Name = 'Market 1';
        market.Status__c = 'Active';
        market.Market_VP__c = UserInfo.getUserId();
        market.Market_Manager__c = UserInfo.getUserId();
        insert market;

        Account acc = new Account(
            name = 'Account 1',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName()
                .get('Advertiser/Brand')
                .getRecordTypeId(),
            Market__c = market.Id,
            BillingStreet = 'street abc'
        );
        insert (acc);

        Contact cont = new Contact(LastName = 'Contact 1', AccountId = acc.Id, Title = 'Owner');
        insert (cont);

        Opportunity opp = new Opportunity(
            Name = 'test opp' + Integer.valueOf(Math.random() * 100),
            Amount = 100,
            StageName = 'Prospect',
            Campaign_Name__c = 'Campaign 1',
            Probability = 10,
            CloseDate = System.today(),
            Pricebook2Id = Test.getStandardPricebookId(),
            AccountId = acc.Id,
            Agency__c = acc.Id,
            Primary_Contact__c = cont.Id,
            RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName()
                .get('Local Market Sales')
                .getRecordTypeId()
        );

        insert opp;

        Product2 prod = new Product2(Name = 'Product 1', IsActive = true, Market__c = market.Id);
        insert (prod);

        Pricebook2 pb = new Pricebook2();
        pb.Name = 'Standard Price Book';
        pb.IsActive = true;
        insert pb;

        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = Test.getStandardPricebookId(),
            Product2Id = prod.Id,
            IsActive = true,
            UnitPrice = 1
        );
        insert (pbe);

        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = opp.Id,
            PricebookEntryId = pbe.Id,
            Product2Id = prod.Id,
            Revenue_Code__c = 'Events',
            UnitPrice = 1,
            Total_Budget__c = 1,
            Quantity = 1
        );
        insert (oli);

        Revenue_Code_Mapping__c rcm = new Revenue_Code_Mapping__c();
        rcm.Name = 'Events';
        rcm.Mapping__c = 'Events';
        rcm.Revenue_Codes__c = 'Events';
        insert rcm;

        Line_Item_Revenue_Code_Mapping__c lircm = new Line_Item_Revenue_Code_Mapping__c();
        lircm.Name = 'Events - 8 Man Jam - Naming Rights';
        lircm.Line_Item__c = prod.Id;
        lircm.Revenue_Code_Mapping__c = rcm.Id;
        insert lircm;
    }
    @isTest
    public static void testgetLineItems() {
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        Test.startTest();
        List<V2SALineItemsWrapper> result = V2SALineItemsController.getLineItems(opp.Id);
        System.assertEquals(result.size(), 1);
        try {
            V2SALineItemsController.getLineItems(null);
        } catch (Exception e) {
        }
        Test.stopTest();
    }
    @isTest
    public static void testsaveLineItems() {
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        Test.startTest();
        List<V2SALineItemsWrapper> result = V2SALineItemsController.getLineItems(opp.Id);
        System.debug('testsaveLineItems_' + result);
        System.debug('testsaveLineItems1_' + JSON.serialize(result));
        V2SALineItemsController.saveLineItems(opp.Id, JSON.serialize(result));
        try {
            V2SALineItemsController.saveLineItems(opp.Id, null);
        } catch (Exception e) {
        }
        try {
            result[0].Budget = null;
            V2SALineItemsController.saveLineItems(opp.Id, JSON.serialize(result));
        } catch (Exception e) {
        }
        try {
            opp.Pricebook2Id = null;
            Database.SaveResult srTemp = Database.update(opp);
            if (srTemp.isSuccess()) {
                V2SALineItemsController.saveLineItems(opp.Id, JSON.serialize(result));
            }
        } catch (Exception e) {
        }
        Test.stopTest();
    }
    @isTest
    public static void testrecalculateRevenueCodeMapping() {
        Product2 prod = [SELECT Id FROM Product2 LIMIT 1];
        Test.startTest();
        try {
            V2SALineItemsController.recalculateRevenueCodeMapping(null);
        } catch (Exception e) {
        }
        try {
            V2SALineItemsController.recalculateRevenueCodeMapping('');
        } catch (Exception e) {
        }
        List<V2SALineItemsWrapper.PickListValues> result = V2SALineItemsController.recalculateRevenueCodeMapping(
            prod.Id
        );
        System.assertEquals(result.size(), 2);
        Test.stopTest();
    }
    @isTest
    public static void testequalsPickListValues() {
        Test.startTest();
        V2SALineItemsWrapper.PickListValues p1 = new V2SALineItemsWrapper.PickListValues('1', '1');
        V2SALineItemsWrapper.PickListValues p2 = new V2SALineItemsWrapper.PickListValues('1', '1');
        V2SALineItemsWrapper.PickListValues p3 = new V2SALineItemsWrapper.PickListValues('3', '3');
        System.assertEquals(p1.equals(p2), true);
        System.assertEquals(p1.equals(''), false);
        System.assertEquals(p1.hashCode(), p2.hashCode());
        Test.stopTest();
    }
}