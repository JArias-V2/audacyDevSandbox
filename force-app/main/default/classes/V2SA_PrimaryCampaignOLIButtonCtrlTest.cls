@isTest
public class V2SA_PrimaryCampaignOLIButtonCtrlTest {
    @testSetup 
    static void makeData() {
        Advisr_Group__c ag = new Advisr_Group__c(
            Advisr_Group_Name__c = 'ag',
            Advisr_Group_Id__c = 'gid'
        );
        Insert ag; 
        
        Advisr_Client__c ac = new Advisr_Client__c(
            Advisr_Client_Name__c = 'ac',
            Advisr_Client_Id__c = 'cid',
            Advisr_Group__c = ag.Id
        );
        Insert ac; 
        
        //Initial state v1
        Opportunity tempOpp1 = new Opportunity(
            Name = 'Temp Opp v1', 
            StageName = 'Prospect',
            CloseDate=Date.Today()
        );
        
        insert tempOpp1;
        
        advisr_Campaign__c ac1 = new advisr_Campaign__c(
            Advisr_Campaign_Name__c = 'ac1',
            Advisr_Campaign_Id__c = 'acid1',
            Opportunity__c = tempOpp1.Id, 
            Advisr_Client__c = ac.id,
            Advisr_Campaign_Is_Primary__c = false,
            Advisr_Campaign_Is_Deleted__c = false
        );
        Insert ac1;
        
        //Initial state v2
        Opportunity tempOpp2 = new Opportunity(
            Name = 'Temp Opp v2', 
            StageName = 'Prospect',
            CloseDate=Date.Today() + 1
        );
        
        Insert tempOpp2;  
        
        Product2 p = new Product2();
        p.Name = 'Test Product';
        p.ProductCode = '123';
        
        insert p;
        
        PricebookEntry pbe = new PricebookEntry();
        pbe.Pricebook2Id = Test.getStandardPricebookId();
        pbe.Product2Id = p.Id;
        pbe.UnitPrice = 100;
        pbe.IsActive = true;
        
        insert pbe;
        
        OpportunityLineItem oli = new OpportunityLineItem();
        oli.OpportunityId = tempOpp2.Id;
        oli.Product2Id = p.Id;
        oli.PricebookEntryId = pbe.Id;
        oli.UnitPrice = 1;
        oli.Quantity = 1;
        oli.Revenue_Code__c = 'Entitlement ';
        
        insert oli;
        
        tempOpp2.StageName = 'Proposal';
        update tempOpp2;
        
        advisr_Campaign__c ac2 = new advisr_Campaign__c(
            Advisr_Campaign_Name__c = 'ac2',
            Advisr_Campaign_Id__c = 'acid2',
            Opportunity__c = tempOpp2.Id, 
            Advisr_Client__c = ac.id,
            Advisr_Campaign_Is_Primary__c = false,
            Advisr_Campaign_Is_Deleted__c = false
        );
        Insert ac2;        
        
        advisr_Campaign__c ac3 = new advisr_Campaign__c(
            Advisr_Campaign_Name__c = 'ac3',
            Advisr_Campaign_Id__c = 'acid3',
            Opportunity__c = tempOpp2.Id, 
            Advisr_Client__c = ac.id,
            Advisr_Campaign_Is_Primary__c = false,
            Advisr_Campaign_Is_Deleted__c = false
        );
        Insert ac3;     
    }
    
    @isTest
    static void testButtonLogic() {
        Opportunity opp = [SELECT Id From Opportunity LIMIT 1];
        
        String result = V2SA_PrimaryCampaignOLIButtonController.doLogic(opp.Id);
        Assert.isNull(result, 'Result should be null');
    }
    
    @isTest
    static void testButtonLogic_NoCampaign() {
        String result = V2SA_PrimaryCampaignOLIButtonController.doLogic('');
		Assert.areEqual(V2SA_PrimaryCampaignOLIButtonController.NO_CAMPAIGN_ERROR, result, 'Result is not correct');        
    }
}