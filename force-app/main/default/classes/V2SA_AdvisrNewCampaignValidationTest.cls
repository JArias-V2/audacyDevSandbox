@isTest
public class V2SA_AdvisrNewCampaignValidationTest {
    @TestSetup
    static void makeData() {
        Account a = new Account();
        a.Name = 'Test Account';
        a.BillingStreet = 'BillingStreet';
        a.BillingCity = 'BillingCity';
        a.BillingState = 'California';
        a.BillingCountry = 'United States';
        a.BillingPostalCode = 'BillingPostalCode';
        
        insert a;
        
        Opportunity o = new Opportunity();
        o.Name = 'Test Opportunity';
        o.StageName = 'Prospect';
        o.CloseDate=Date.Today() + 1;
        
        Insert o;  
    }

    @isTest
    static void testNewCampaignClickSuccess() {
        Opportunity o = [SELECT Id FROM Opportunity LIMIT 1];
        
        Product2 p = new Product2();
        p.Name = 'Test Product';
        p.ProductCode = '123';          
        p.Family = 'Digital';     
        insert p;  
        
        
        PricebookEntry pbe = new PricebookEntry();
        pbe.Pricebook2Id = Test.getStandardPricebookId();
        pbe.Product2Id = p.Id;
        pbe.UnitPrice = 100;
        pbe.IsActive = true;
        
        insert pbe;
                
        OpportunityLineItem oli = new OpportunityLineItem();
        oli.OpportunityId = o.Id;
        oli.Product2Id = p.Id;
        oli.PricebookEntryId = pbe.Id;
        oli.UnitPrice = 1;
        oli.Quantity = 1;
        oli.Revenue_Code__c = 'Entitlement';
        oli.Total_Budget__c = 1;
        oli.Flight_Start_Date__c = System.today();
        oli.Flight_End_Date__c = System.today();
        oli.Line_Item_Type__c = 'Digital';
        insert oli;
        
        Test.startTest();
        
        PageReference advisrNewCampaignValidationPage = Page.AdvisrNewCampaignValidation;
        Test.setCurrentPage(advisrNewCampaignValidationPage);
        
        ApexPages.currentPage().getParameters().put('recordId', o.Id);
        
        V2SA_AdvisrNewCampaignValidation controller = new V2SA_AdvisrNewCampaignValidation();
        PageReference result = controller.doValidation();
        
        Assert.areNotEqual(null, result, 'The page should have redirected to Advisr');
            
        Test.stopTest();
    }

    @isTest
    static void testNewCampaignClickFail_NoParam() {
        Test.startTest();
        
        PageReference advisrNewCampaignValidationPage = Page.AdvisrNewCampaignValidation;
        Test.setCurrentPage(advisrNewCampaignValidationPage);
        
        V2SA_AdvisrNewCampaignValidation controller = new V2SA_AdvisrNewCampaignValidation();
        PageReference result = controller.doValidation();
        
        Assert.areEqual(null, result, 'The page should have not redirected anywhere');
        Assert.areEqual(controller.NO_PARAMS, controller.validationMessage, 'The validation error given does not match');
            
        Test.stopTest();
    }

    @isTest
    static void testNewCampaignClickFail_MalformedParam() {        
        Test.startTest();
        
        PageReference advisrNewCampaignValidationPage = Page.AdvisrNewCampaignValidation;
        Test.setCurrentPage(advisrNewCampaignValidationPage);      
        
        ApexPages.currentPage().getParameters().put('recordId', 'wrongIdFormat');
        
        V2SA_AdvisrNewCampaignValidation controller = new V2SA_AdvisrNewCampaignValidation();
        PageReference result = controller.doValidation();
        
        Assert.areEqual(null, result, 'The page should have not redirected anywhere');
        Assert.areEqual(controller.MALFORMED_ID, controller.validationMessage, 'The validation error given does not match');
            
        Test.stopTest();
    }

    @isTest
    static void testNewCampaignClickFail_NonExistingOpp() {
        Opportunity o = [SELECT Id FROM Opportunity LIMIT 1];
        String oppId = o.Id;
        
        delete o;
        
        Test.startTest();
        
        PageReference advisrNewCampaignValidationPage = Page.AdvisrNewCampaignValidation;
        Test.setCurrentPage(advisrNewCampaignValidationPage);      
        
        ApexPages.currentPage().getParameters().put('recordId', oppId);
        
        V2SA_AdvisrNewCampaignValidation controller = new V2SA_AdvisrNewCampaignValidation();
        PageReference result = controller.doValidation();
        
        Assert.areEqual(null, result, 'The page should have not redirected anywhere');
        Assert.areEqual(controller.OPP_NOT_FOUND, controller.validationMessage, 'The validation error given does not match');
            
        Test.stopTest();
    }
    
    @isTest
    static void testNewCampaignClickFail_NoDigitalItems() {
        Opportunity o = [SELECT Id FROM Opportunity LIMIT 1];
        
        Test.startTest();
        
        PageReference advisrNewCampaignValidationPage = Page.AdvisrNewCampaignValidation;
        Test.setCurrentPage(advisrNewCampaignValidationPage);      
        
        ApexPages.currentPage().getParameters().put('recordId', o.Id);
        
        V2SA_AdvisrNewCampaignValidation controller = new V2SA_AdvisrNewCampaignValidation();
        PageReference result = controller.doValidation();
        
        Assert.areEqual(null, result, 'The page should have not redirected anywhere');
        Assert.areEqual(controller.NO_DIGITAL_ITEMS, controller.validationMessage, 'The validation error given does not match');
            
        Test.stopTest();
    }
    
    @isTest
    static void testDateFormatter() {
        V2SA_AdvisrNewCampaignValidation controller = new V2SA_AdvisrNewCampaignValidation();

        Date dateWithSingleDigitMonth = Date.newInstance(2024, 2, 13);        
        Assert.areEqual('2024-02-13', controller.advisrDateFormat(dateWithSingleDigitMonth), 'Single Digit Month Date Format is Wrong');

        Date dateWithSingleDigitDay = Date.newInstance(2024, 11, 7);        
        Assert.areEqual('2024-11-07', controller.advisrDateFormat(dateWithSingleDigitDay), 'Single Digit Day Date Format is Wrong');

        Date dateWithSingleDigits = Date.newInstance(2024, 2, 5);        
        Assert.areEqual('2024-02-05', controller.advisrDateFormat(dateWithSingleDigits), 'Single Digit Date Format is Wrong');

        Date dateWithDoubleDigit = Date.newInstance(2024, 12, 15);        
        Assert.areEqual('2024-12-15', controller.advisrDateFormat(dateWithDoubleDigit), 'Double Digit Date Format is Wrong');

        String fillRightTest = '1';
        Assert.areEqual('100', controller.stringFill('0', fillRightTest, 3, false), 'Fill Right Test is Wrong');
    }
    
}