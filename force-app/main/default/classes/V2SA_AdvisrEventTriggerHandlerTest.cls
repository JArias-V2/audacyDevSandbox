@isTest
public class V2SA_AdvisrEventTriggerHandlerTest {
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
        
        Opportunity tempOpp1 = new Opportunity(
            Name = 'Temp Opp v1', 
            StageName = 'Prospect',
            CloseDate=Date.Today(),
            Pricebook2Id = Test.getStandardPricebookId()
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
        
        Opportunity tempOpp2 = new Opportunity(
            Name = 'Temp Opp v2', 
            StageName = 'Prospect',
            CloseDate=Date.Today() + 1,
            Pricebook2Id = Test.getStandardPricebookId()
        );
        
        Insert tempOpp2;  
        
        Product2 p = new Product2();
        p.Name = 'Test Product';
        p.ProductCode = '123';          
        p.Family = 'Digital';     
        insert p;  
        
        Product2 p2 = new Product2();
        p2.Name = 'Test Product 2';
        p2.ProductCode = '1234';       
        p2.Family = 'Digital';
        insert p2;         
                
        Advisr_Product__c ap = new Advisr_Product__c(
            Advisr_Product_Id__c  = '123456',
            Advisr_Product_Name__c  = 'Product123456',
            Mapped_Product__c  = p.Id
        );
        Insert ap; 
        
        Advisr_Product__c ap2 = new Advisr_Product__c(
            Advisr_Product_Id__c  = '789',
            Advisr_Product_Name__c  = 'Product789',
            Mapped_Product__c  = p2.Id
        );
        Insert ap2; 
        
        Revenue_Code_Mapping__c revMapping = new Revenue_Code_Mapping__c(
            Mapping__c = 'Events',
            Revenue_Codes__c = 'Events',
            Name = 'Events'
        );        
        insert revMapping;
        
        Revenue_Code_Mapping__c revMapping2 = new Revenue_Code_Mapping__c(
            Mapping__c = 'Entitlement',
            Revenue_Codes__c = 'Entitlement',
            Name = 'Entitlement'
        );
        insert revMapping2;
        
        Line_Item_Revenue_Code_Mapping__c lineRevMapping = new Line_Item_Revenue_Code_Mapping__c(
            Line_Item__c = p.Id,
            Name = p.Name + revMapping.Name,
            Revenue_Code_Mapping__c  = revMapping.Id
        );
        insert lineRevMapping;
        
        Line_Item_Revenue_Code_Mapping__c lineRevMapping2 = new Line_Item_Revenue_Code_Mapping__c(
            Line_Item__c = p2.Id,
            Name = p2.Name + revMapping2.Name,
            Revenue_Code_Mapping__c  = revMapping2.Id
        );
        insert lineRevMapping2;
        
        PricebookEntry pbe = new PricebookEntry();
        pbe.Pricebook2Id = Test.getStandardPricebookId();
        pbe.Product2Id = p.Id;
        pbe.UnitPrice = 100;
        pbe.IsActive = true;
        
        insert pbe;
        
        PricebookEntry pbe2 = new PricebookEntry();
        pbe2.Pricebook2Id = Test.getStandardPricebookId();
        pbe2.Product2Id = p2.Id;
        pbe2.UnitPrice = 100;
        pbe2.IsActive = true;
        
        insert pbe2;
        
        OpportunityLineItem oli = new OpportunityLineItem();
        oli.OpportunityId = tempOpp2.Id;
        oli.Product2Id = p.Id;
        oli.PricebookEntryId = pbe.Id;
        oli.UnitPrice = 1;
        oli.Total_Budget__c = 1;
        oli.Quantity = 1;
        oli.Revenue_Code__c = 'Entitlement';
        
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
                
        Advisr_Revenue_Schedule__c revSche1 = new Advisr_Revenue_Schedule__c(
            Advisr_Product__c = ap.Id,
            Mapped_Product__c = p.Id,
            Advisr_Revenue_Schedule_Revenue__c = 100,
            Advisr_Revenue_Schedule_Start_Date__c = System.today(),
            Advisr_Revenue_Schedule_End_Date__c = System.today().addMonths(1),
            Advisr_Campaign__c = ac1.Id,
            Advisr_Revenue_Schedule_Month_Year__c = System.today().format()
        );
                
        Advisr_Revenue_Schedule__c revSche2 = new Advisr_Revenue_Schedule__c(
            Advisr_Product__c = ap.Id,
            Mapped_Product__c = p.Id,
            Advisr_Revenue_Schedule_Revenue__c = 100,
            Advisr_Revenue_Schedule_Start_Date__c = System.today().addMonths(1).addDays(1),
            Advisr_Revenue_Schedule_End_Date__c = System.today().addMonths(2),
            Advisr_Campaign__c = ac1.Id,
            Advisr_Revenue_Schedule_Month_Year__c = System.today().addMonths(1).addDays(1).format()
        );
                
        Advisr_Revenue_Schedule__c revSche3 = new Advisr_Revenue_Schedule__c(
            Advisr_Product__c = ap.Id,
            Mapped_Product__c = p.Id,
            Advisr_Revenue_Schedule_Revenue__c = 100,
            Advisr_Revenue_Schedule_Start_Date__c = System.today().addMonths(2).addDays(1),
            Advisr_Revenue_Schedule_End_Date__c = System.today().addMonths(3),
            Advisr_Campaign__c = ac1.Id,
            Advisr_Revenue_Schedule_Month_Year__c = System.today().addMonths(2).addDays(1).format()
        );
                
        Advisr_Revenue_Schedule__c revSche4 = new Advisr_Revenue_Schedule__c(
            Advisr_Product__c = ap2.Id,
            Mapped_Product__c = p2.Id,
            Advisr_Revenue_Schedule_Revenue__c = 100,
            Advisr_Revenue_Schedule_Start_Date__c = System.today().addMonths(3).addDays(1),
            Advisr_Revenue_Schedule_End_Date__c = System.today().addMonths(4),
            Advisr_Campaign__c = ac1.Id,
            Advisr_Revenue_Schedule_Month_Year__c = System.today().addMonths(3).addDays(1).format()            
        );
                
        Advisr_Revenue_Schedule__c revSche5 = new Advisr_Revenue_Schedule__c(
            Advisr_Product__c = ap.Id,
            Mapped_Product__c = p.Id,
            Advisr_Revenue_Schedule_Revenue__c = 100,
            Advisr_Revenue_Schedule_Start_Date__c = System.today().addMonths(3).addDays(1),
            Advisr_Revenue_Schedule_End_Date__c = System.today().addMonths(4),
            Advisr_Campaign__c = ac2.Id,
            Advisr_Revenue_Schedule_Month_Year__c = System.today().addMonths(3).addDays(1).format()            
        );
                
        Advisr_Revenue_Schedule__c revSche6 = new Advisr_Revenue_Schedule__c(
            Advisr_Product__c = ap.Id,
            Mapped_Product__c = p.Id,
            Advisr_Revenue_Schedule_Revenue__c = 100,
            Advisr_Revenue_Schedule_Start_Date__c = System.today().addMonths(3).addDays(15),
            Advisr_Revenue_Schedule_End_Date__c = System.today().addMonths(4),
            Advisr_Campaign__c = ac2.Id,
            Advisr_Revenue_Schedule_Month_Year__c = System.today().addMonths(3).addDays(1).format()            
        );
                
        Advisr_Revenue_Schedule__c revSche7 = new Advisr_Revenue_Schedule__c(
            Advisr_Product__c = ap.Id,
            Mapped_Product__c = p.Id,
            Advisr_Revenue_Schedule_Revenue__c = 100,
            Advisr_Revenue_Schedule_Start_Date__c = System.today().addMonths(3).addDays(15),
            Advisr_Revenue_Schedule_End_Date__c = System.today().addMonths(4).addDays(10),
            Advisr_Campaign__c = ac2.Id,
            Advisr_Revenue_Schedule_Month_Year__c = System.today().addMonths(3).addDays(1).format()            
        );
                
        Advisr_Revenue_Schedule__c revSche8 = new Advisr_Revenue_Schedule__c(
            Advisr_Product__c = ap.Id,
            Mapped_Product__c = p.Id,
            Advisr_Revenue_Schedule_Revenue__c = 100,
            Advisr_Revenue_Schedule_Start_Date__c = System.today().addMonths(2).addDays(15),
            Advisr_Revenue_Schedule_End_Date__c = System.today().addMonths(4).addDays(1),
            Advisr_Campaign__c = ac2.Id,
            Advisr_Revenue_Schedule_Month_Year__c = System.today().addMonths(2).addDays(1).format()            
        );
        
        insert new List<Advisr_Revenue_Schedule__c> {revSche1, revSche2, revSche3, revSche4, revSche5, revSche6, revSche7, revSche8};
    }
    
    @isTest
    static void testHandlerMethod_primaryCampaignOLIUpdatesSuccess() {
        List<Advisr_Campaign__c> campaignList = [SELECT Advisr_Campaign_Id__c, Opportunity__c FROM Advisr_Campaign__c];        
        Assert.areEqual(campaignList.size(), 2);        
        
        List<OpportunityLineItem> oppLines = [SELECT Id, Total_Budget__c FROM OpportunityLineItem WHERE OpportunityId = :campaignList.get(1).Opportunity__c ORDER BY Product2.Name];
        Assert.areEqual(1, oppLines.get(0).Total_Budget__c, 'The OLI created doesn\'t have the correct amount set');
        
        Id previousOppLineId = oppLines.get(0).Id;
        
        Advisr_Event__c event = new Advisr_Event__c();
        event.Advisr_Event_Object_Id__c = campaignList.get(0).Advisr_Campaign_Id__c;
        event.Advisr_Event_Object_Name__c  = 'Advisr_Campaign__c';
        event.Advisr_Event_Type__c = 'sync_opportunity_lines';
        
        Advisr_Event__c event2 = new Advisr_Event__c();
        event2.Advisr_Event_Object_Id__c = campaignList.get(1).Advisr_Campaign_Id__c;
        event2.Advisr_Event_Object_Name__c  = 'Advisr_Campaign__c';
        event2.Advisr_Event_Type__c = 'sync_opportunity_lines';
        
        insert new List<Advisr_Event__c> {event, event2};
            
        List<OpportunityLineItem> opp1Lines = [SELECT Id, Total_Budget__c FROM OpportunityLineItem WHERE OpportunityId = :campaignList.get(0).Opportunity__c ORDER BY Product2.Name];
        List<OpportunityLineItem> opp2Lines = [SELECT Id, Total_Budget__c FROM OpportunityLineItem WHERE OpportunityId = :campaignList.get(1).Opportunity__c ORDER BY Product2.Name];
        
        Assert.areEqual(300, opp1Lines.get(0).Total_Budget__c, 'The first Opportunity Line in the first Campaign was not correctly calculated');
        Assert.areEqual(100, opp1Lines.get(1).Total_Budget__c, 'The second Opportunity Line in the first Campaign was not correctly calculated');
            
		Assert.areNotEqual(previousOppLineId, opp2Lines.get(0).Id, 'The existing Opportunity Line in the second Campaign was not deleted');      
        Assert.areEqual(400, opp2Lines.get(0).Total_Budget__c, 'The first Opportunity Line in the second Campaign was not correctly calculated');
                    
        // Complete Code Coverage
        delete event2;
        undelete event2;
    }
    
    @isTest
    static void testHandlerMethod_primaryCampaignOLIUpdatesFailure() {
        List<Advisr_Campaign__c> campaignList = [SELECT Id, Advisr_Campaign_Id__c FROM Advisr_Campaign__c];
        
        Assert.areEqual(campaignList.size(), 2);    
        
        Product2 p = new Product2();
        p.Name = 'Test Product 3';
        p.ProductCode = '123567';          
        p.Family = 'Digital';     
        insert p;        
                
        Advisr_Product__c ap = new Advisr_Product__c(
            Advisr_Product_Id__c  = '12345678945',
            Advisr_Product_Name__c  = 'Product123456235235',
            Mapped_Product__c  = p.Id
        );
        Insert ap;     
                
        Advisr_Revenue_Schedule__c revSche = new Advisr_Revenue_Schedule__c(
            Advisr_Product__c = ap.Id,
            Mapped_Product__c = p.Id,
            Advisr_Revenue_Schedule_Revenue__c = 100,
            Advisr_Revenue_Schedule_Start_Date__c = System.today().addMonths(2).addDays(15),
            Advisr_Revenue_Schedule_End_Date__c = System.today().addMonths(4).addDays(1),
            Advisr_Campaign__c = campaignList.get(0).Id,
            Advisr_Revenue_Schedule_Month_Year__c = System.today().addMonths(2).addDays(1).format()            
        );
        
        insert revSche;
        
        Advisr_Event__c event = new Advisr_Event__c();
        event.Advisr_Event_Object_Id__c = campaignList.get(0).Advisr_Campaign_Id__c;
        event.Advisr_Event_Object_Name__c  = 'Advisr_Campaign__c';
        event.Advisr_Event_Type__c = 'sync_opportunity_lines';
        
        Advisr_Event__c event2 = new Advisr_Event__c();
        event2.Advisr_Event_Object_Id__c = campaignList.get(1).Advisr_Campaign_Id__c;
        event2.Advisr_Event_Object_Name__c  = 'Advisr_Campaign__c';
        event2.Advisr_Event_Type__c = 'sync_opportunity_lines';
        
        try {
            insert new List<Advisr_Event__c> {event, event2};
            Assert.fail('The insert should have failed for lacking a PriceBook Entry');
        } catch (Exception e) {
        }
    }

}