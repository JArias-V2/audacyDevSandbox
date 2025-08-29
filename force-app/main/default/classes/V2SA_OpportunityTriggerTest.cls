/**
 * Covered code.
 * @trigger V2SA_OpportunityTrigger
 * @class V2SA_OpportunityTriggerHandler
 * @class V2SA_OpportunityTriggerHelper
 * @class V2SA_HttpCalloutMock
 * @class V2SA_SendDataToBoostrQueueable
 */
@isTest
private class V2SA_OpportunityTriggerTest {

    @TestSetup
    static void makeData(){
        RecordType advertiserAccountRecordType = [
            SELECT Id
            FROM RecordType
            WHERE 
                DeveloperName = 'Advertiser_Brand'
                AND SobjectType = 'Account'
            LIMIT 1
        ];

        RecordType agencyAccountRecordType = [
            SELECT Id
            FROM RecordType
            WHERE 
                DeveloperName = 'Agency'
                AND SobjectType = 'Account'
            LIMIT 1
        ];

        Market__c market = new Market__c(
            Name = 'Test Market',
            Status__c = 'Active'
        );
        insert market;

        Account advertiserAccount = new Account(
            Name = 'Account Advertiser',
            RecordTypeId = advertiserAccountRecordType.Id,
            Market__c = market.Id,
            BillingStreet = '123 Street',
            BillingPostalCode = '10033',
            BillingState = 'New York',
            BillingCity = 'NY',
            BillingCountry = 'United States'
        );
        insert advertiserAccount;

        Account agencyAccount = new Account(
            Name = 'Agency Account',
            RecordTypeId = agencyAccountRecordType.Id,
            Market__c = market.Id,
            BillingStreet = '123 Street',
            BillingPostalCode = '10033',
            BillingState = 'New York',
            BillingCity = 'NY',
            BillingCountry = 'United States'
        );
        insert agencyAccount;

        Account originalAgencyAccount = new Account(
            Name = 'Original Agency Account',
            RecordTypeId = agencyAccountRecordType.Id,
            Market__c = market.Id,
            BillingStreet = '124 Street',
            BillingPostalCode = '10032',
            BillingState = 'New York',
            BillingCity = 'NY',
            BillingCountry = 'United States'
        );
        insert originalAgencyAccount;

        Product2 objProduct = new Product2(
            Name = 'Test Product',
            isActive = true,
            Market__c =  market.Id
        );
        insert objProduct;

        PricebookEntry standardPrice = new PricebookEntry(
            Pricebook2Id = Test.getStandardPricebookId(),
            Product2Id = objProduct.Id,
            UnitPrice = 100,
            IsActive = true
        );
        insert standardPrice;

        Opportunity agencyOpportunity = new Opportunity(
            Name = 'Test Opportunity',
            StageName = 'Prospect',
            Boostr_Deal_Id__c = '123456',
            Boostr_Deal_Closed_Booked__c = false,
            Sync_to_Boostr__c = false,
            AccountId = agencyAccount.Id,
            Agency__c = agencyAccount.Id,
            CloseDate = System.today() + 20,
            Pricebook2Id = Test.getStandardPricebookId()
        );
        insert agencyOpportunity;

        OpportunityLineItem oli = new OpportunityLineItem(
            PricebookEntryId = standardPrice.Id,
            OpportunityId = agencyOpportunity.id,
            Flight_End_Date__c = Date.today() + 10,
            Flight_Start_Date__c = Date.today(),
            Total_Budget__c = 20,
            Quantity = 1, 
            Description = 'Test',
            Revenue_Code__c = 'Events'
        );
        insert oli;

        Advisr_Campaign__c advisorCampaign = new Advisr_Campaign__c();
        advisorCampaign.Advisr_Campaign_Id__c = 'Test';
		advisorCampaign.Opportunity__c = agencyOpportunity.Id;
        advisorCampaign.Advisr_Campaign_Is_Primary__c = true;
		insert advisorCampaign;
    }

    @isTest
    static void sendAccountToBoostrSuccessTest() {
        Opportunity opportunity = [
            SELECT 
                AccountId,
                Agency__c,
                Account.Name,
                Account.Id,
                Account.RecordTypeId,
                Account.Market__c,
                Account.Industry,
                Account.ParentId,
                Account.Phone,
                Account.Website,
                Account.BillingAddress,
                Account.BillingStreet,
                Account.BillingPostalCode,
                Account.BillingCity,
                Account.BillingState,
                Account.BillingCountry
            FROM Opportunity
            LIMIT 1
        ];

        NamedCredential namedCredential = [
			SELECT 
				DeveloperName, 
				Endpoint 
			FROM NamedCredential 
			WHERE DeveloperName = 'Boostr_Legacy'
			LIMIT 1];

        Test.setMock(HttpCalloutMock.class, new V2SA_HttpCalloutMock(200, ''));
        
        Test.startTest();

        V2SA_SendDataToBoostrQueueable sendAccountToBoostrJob = new V2SA_SendDataToBoostrQueueable(opportunity, null, namedCredential);
        sendAccountToBoostrJob.execute(null);
        
        Test.stopTest();

        List<Integration_Log__c> logs = [
            SELECT
                Succeeded__c
            FROM Integration_Log__c
        ];
        
        Assert.isTrue(logs.size() == 1 && logs[0].Succeeded__c, 'The callout failed');
    }

    @isTest
    static void sendAccountToBoostrFailTest() {
        Opportunity opportunity = [
            SELECT 
                AccountId,
                Agency__c,
                Account.Name,
                Account.Id,
                Account.RecordTypeId,
                Account.Market__c,
                Account.Industry,
                Account.ParentId,
                Account.Phone,
                Account.Website,
                Account.BillingAddress,
                Account.BillingStreet,
                Account.BillingPostalCode,
                Account.BillingCity,
                Account.BillingState,
                Account.BillingCountry
            FROM Opportunity
            LIMIT 1
        ];

        NamedCredential namedCredential = [
			SELECT 
				DeveloperName, 
				Endpoint 
			FROM NamedCredential 
			WHERE DeveloperName = 'Boostr_Legacy'
			LIMIT 1];

        Test.setMock(HttpCalloutMock.class, new V2SA_HttpCalloutMock(500, ''));
        
        Test.startTest();

        V2SA_SendDataToBoostrQueueable sendAccountToBoostrJob = new V2SA_SendDataToBoostrQueueable(opportunity, null, namedCredential);
        sendAccountToBoostrJob.execute(null);
        
        Test.stopTest();

        List<Integration_Log__c> logs = [
            SELECT
                Succeeded__c
            FROM Integration_Log__c
        ];
        
        Assert.isTrue(logs.size() == 1 && !logs[0].Succeeded__c, 'The callout was successful');
    }

    @isTest
    static void sendOpportunityToBoostrSuccessTest() {
        Opportunity opportunity = [
            SELECT 
                Id,
                StageName,
                Sync_to_Boostr__c,
            	Include_on_Strategy_Call__c,
                Boostr_Deal_Id__c,
                Boostr_Deal_Closed_Booked__c,
                Boostr_Link__c,
                Boostr_Sync_Status__c,
                Last_Boostr_Sync__c,
                Owner.Home_Market__c,
                Owner.Name,
                AccountId,
                Agency__c,
                Agency__r.Id,
                Agency__r.Name,
                Agency__r.RecordTypeId,
                Advertiser_Click_Through_Link__c,
                Apply_15_Agency_Commission__c,
                Date_of_Request__c,
                Digital_Campaign_Start_Date__c,
                Digital_Campaign_End_Date__c,
                Amount,
                CloseDate,
                Brand__c,
                Brand_Category__c,
                Plan_due_date__c,
                Primary_Goal_of_Campaign__c,
                Geo_Targeting_Requirements__c,
                Targeting_Demo_Behavioral_Content_etc__c,
                Sensitive_Client_Category__c,
            	Plan_Net_or_Gross__c,
                Attribution__c,
                Additional_Planning_Notes__c,
                Billing_Calendar__c,
                Account.Name,
                Account.Id,
                Account.RecordTypeId,
                Account.Market__c,
                Account.Industry,
                Account.ParentId,
                Account.Phone,
                Account.Website,
                Account.BillingAddress,
                Account.BillingStreet,
                Account.BillingPostalCode,
                Account.BillingCity,
                Account.BillingState,
                Account.BillingCountry
            FROM Opportunity
            LIMIT 1
        ];

        opportunity.Sync_to_Boostr__c = true;
        
        List<OpportunityLineItem> olis = [
            SELECT
                Id,
                Product2Id,
                Flight_Start_Date__c, 
                Flight_End_Date__c,
                TotalPrice,
                OpportunityId
            FROM OpportunityLineItem
            WHERE OpportunityId = :opportunity.Id
        ];

        NamedCredential namedCredential = [
			SELECT 
				DeveloperName, 
				Endpoint 
			FROM NamedCredential 
			WHERE DeveloperName = 'Boostr_Legacy'
			LIMIT 1];
        
        Assert.isTrue(namedCredential != null, 'The named credential was not found');

        Test.setMock(HttpCalloutMock.class, new V2SA_HttpCalloutMock(200, ''));
        
        Test.startTest();

        V2SA_SendDataToBoostrQueueable sendOpportunityToBoostrJob = new V2SA_SendDataToBoostrQueueable(opportunity, olis, null, '', namedCredential);
        sendOpportunityToBoostrJob.execute(null);
        
        Test.stopTest();

        List<Integration_Log__c> logs = [
            SELECT
                Succeeded__c
            FROM Integration_Log__c
        ];
        
        Assert.isTrue(logs.size() == 1, 'The callout failed and no log was created');
        Assert.isTrue(logs[0].Succeeded__c, 'The callout failed; the log was checkbox was false');
    }

    @isTest
    static void sendOpportunityToBoostrFailTest() {
        Opportunity opportunity = [
            SELECT 
                Id,
                StageName,
                Sync_to_Boostr__c,
                Boostr_Deal_Id__c,
                Boostr_Deal_Closed_Booked__c,
                Boostr_Link__c,
                Boostr_Sync_Status__c,
                Last_Boostr_Sync__c,
                Owner.Home_Market__c,
                Owner.Name,
                AccountId,
                Agency__c,
                Agency__r.Id,
                Agency__r.Name,
                Agency__r.RecordTypeId,
                Advertiser_Click_Through_Link__c,
                Apply_15_Agency_Commission__c,
                Date_of_Request__c,
                Digital_Campaign_Start_Date__c,
                Digital_Campaign_End_Date__c,
                Amount,
                CloseDate,
                Brand__c,
                Brand_Category__c,
                Plan_due_date__c,
                Primary_Goal_of_Campaign__c,
                Geo_Targeting_Requirements__c,
                Targeting_Demo_Behavioral_Content_etc__c,
                Sensitive_Client_Category__c,
                Attribution__c,
                Additional_Planning_Notes__c,
                Billing_Calendar__c,
                Account.Name,
                Account.Id,
                Account.RecordTypeId,
                Account.Market__c,
                Account.Industry,
                Account.ParentId,
                Account.Phone,
                Account.Website,
                Account.BillingAddress,
                Account.BillingStreet,
                Account.BillingPostalCode,
                Account.BillingCity,
                Account.BillingState,
                Account.BillingCountry
            FROM Opportunity
            LIMIT 1
        ];

        opportunity.Sync_to_Boostr__c = true;

        List<OpportunityLineItem> olis = [
            SELECT
                Id,
                Product2Id,
                Flight_Start_Date__c, 
                Flight_End_Date__c,
                TotalPrice,
                OpportunityId
            FROM OpportunityLineItem
            WHERE OpportunityId = :opportunity.Id
        ];

        NamedCredential namedCredential = [
			SELECT 
				DeveloperName, 
				Endpoint 
			FROM NamedCredential 
			WHERE DeveloperName = 'Boostr_Legacy'
			LIMIT 1];

        Test.setMock(HttpCalloutMock.class, new V2SA_HttpCalloutMock(500, ''));
        
        Test.startTest();

        V2SA_SendDataToBoostrQueueable sendOpportunityToBoostrJob = new V2SA_SendDataToBoostrQueueable(opportunity, olis, null, '', namedCredential);
        sendOpportunityToBoostrJob.execute(null);
        
        Test.stopTest();

        List<Integration_Log__c> logs = [
            SELECT
                Succeeded__c
            FROM Integration_Log__c
        ];
        
        Assert.isTrue(logs.size() == 1 && !logs[0].Succeeded__c, 'The callout was successful');
    }

    @isTest
    static void sendStageToBoostrSuccessTest() {
        Opportunity opportunity = [
            SELECT 
                Id, 
                StageName, 
                Boostr_Deal_Id__c,
                Boostr_Deal_Closed_Booked__c
            FROM Opportunity
            LIMIT 1
        ];

        NamedCredential namedCredential = [
			SELECT 
				DeveloperName, 
				Endpoint 
			FROM NamedCredential 
			WHERE DeveloperName = 'Boostr_Legacy'
			LIMIT 1];

        Test.setMock(HttpCalloutMock.class, new V2SA_HttpCalloutMock(200, ''));
        
        Test.startTest();

        V2SA_SendDataToBoostrQueueable sendStageToBoostrJob = new V2SA_SendDataToBoostrQueueable(opportunity, namedCredential);
        sendStageToBoostrJob.execute(null);
        
        Test.stopTest();

        List<Integration_Log__c> logs = [
            SELECT
                Id, 
                Succeeded__c
            FROM Integration_Log__c
        ];
        
        Assert.isTrue(logs.size() == 1 && logs[0].Succeeded__c, 'The callout failed');
    }

    @isTest
    static void sendStageToBoostrFailTest() {
        Opportunity opportunity = [
            SELECT 
                Id, 
                StageName, 
                Boostr_Deal_Id__c,
                Boostr_Deal_Closed_Booked__c
            FROM Opportunity
            LIMIT 1
        ];

        NamedCredential namedCredential = [
			SELECT 
				DeveloperName, 
				Endpoint 
			FROM NamedCredential 
			WHERE DeveloperName = 'Boostr_Legacy'
			LIMIT 1];

        Test.setMock(HttpCalloutMock.class, new V2SA_HttpCalloutMock(500, ''));
        
        Test.startTest();
       
        V2SA_SendDataToBoostrQueueable sendStageToBoostrJob = new V2SA_SendDataToBoostrQueueable(opportunity, namedCredential);
        sendStageToBoostrJob.execute(null);
       
        Test.stopTest();

        List<Integration_Log__c> logs = [
            SELECT
                Id, 
                Succeeded__c
            FROM Integration_Log__c
        ];
        
        Assert.isTrue(logs.size() == 1 && !logs[0].Succeeded__c, 'The callout was successful');
    }

    @isTest
    static void triggerOpptyStageUpdateSuccessTest() {
        String newStageName = 'Proposal';
        Test.setMock(HttpCalloutMock.class, new V2SA_HttpCalloutMock(200, ''));
        Opportunity opportunity = [
            SELECT 
                Id, 
                StageName
            FROM Opportunity
            LIMIT 1
        ];
        opportunity.StageName = newStageName;
        update opportunity;

        List<AsyncApexJob> queuedJobs = [
            SELECT
                Id
            FROM AsyncApexJob
            WHERE JobType = 'Queueable'
        ];

        Assert.isTrue(queuedJobs.size() == 1, 'The job was not queued');
    }

    @isTest
    static void triggerOpptyStageUpdateFailTest() {
        String newStageName = 'Proposal';
        Test.setMock(HttpCalloutMock.class, new V2SA_HttpCalloutMock(200, ''));
        Opportunity opportunity = [
            SELECT 
                Id, 
                StageName, 
                Boostr_Deal_Id__c,
                Boostr_Deal_Closed_Booked__c
            FROM Opportunity
            LIMIT 1
        ];
        opportunity.StageName = newStageName;
        opportunity.Boostr_Deal_Closed_Booked__c = true;
        update opportunity;

        List<AsyncApexJob> queuedJobs = [
            SELECT
                Id
            FROM AsyncApexJob
            WHERE JobType = 'Queueable'
        ];

        Assert.isTrue(queuedJobs.size() == 0, 'The job was queued');
    }

    @isTest
    static void triggerOpptySyncBoostrSuccessTest() {
        Test.setMock(HttpCalloutMock.class, new V2SA_HttpCalloutMock(200, ''));

        Opportunity opportunity = [
            SELECT 
                Boostr_Deal_Id__c,
                Sync_to_Boostr__c
            FROM Opportunity
            LIMIT 1
        ];

        opportunity.Sync_to_Boostr__c = true;
        opportunity.Boostr_Deal_Id__c = '';
        update opportunity;

        List<AsyncApexJob> queuedJobs = [
            SELECT
                Id
            FROM AsyncApexJob
            WHERE JobType = 'Queueable'
        ];

        Assert.isTrue(queuedJobs.size() == 1, 'The job was not queued');
    }

    @isTest
    static void triggerOpptySyncBoostrFailTest() {
        Test.setMock(HttpCalloutMock.class, new V2SA_HttpCalloutMock(200, ''));

        Opportunity opportunity = [
            SELECT 
                Sync_to_Boostr__c
            FROM Opportunity
            LIMIT 1
        ];

        opportunity.Sync_to_Boostr__c = false;
        update opportunity;

        List<AsyncApexJob> queuedJobs = [
            SELECT
                Id
            FROM AsyncApexJob
            WHERE JobType = 'Queueable'
        ];

        Assert.isTrue(queuedJobs.size() == 0, 'The job was queued');
    }

    @isTest
    static void triggerSendAgencyAccountDataToBoostrSuccessTest() {
        Test.setMock(HttpCalloutMock.class, new V2SA_HttpCalloutMock(200, ''));

        RecordType agencyAccountRecordType = [
            SELECT Id
            FROM RecordType
            WHERE 
                DeveloperName = 'Agency'
                AND SobjectType = 'Account'
            LIMIT 1
        ];
        
        Opportunity opportunity = [
            SELECT 
                Agency__c
            FROM Opportunity
            LIMIT 1
        ];

        Account nonAssignedAgencyAccount = [
            SELECT Id, Name
            FROM Account
            WHERE 
                RecordTypeId = :agencyAccountRecordType.Id
                AND Id != :opportunity.Agency__c 
            LIMIT 1
        ];

        Id oldOpportunityAgency = opportunity.Agency__c;
        opportunity.Agency__c = nonAssignedAgencyAccount.Id;
        update opportunity;

        Opportunity opportunityAfterUpdate = [
            SELECT
                Agency__c
            FROM Opportunity
            LIMIT 1
        ];
        Assert.areNotEqual(oldOpportunityAgency, opportunityAfterUpdate.Agency__c, 'The opportunity was not updated');
    }

    @isTest
    static void triggerSendAdvertiserAccountDataToBoostrSuccessTest() {
        Test.setMock(HttpCalloutMock.class, new V2SA_HttpCalloutMock(200, ''));

        RecordType advertiserAccountRecordType = [
            SELECT Id
            FROM RecordType
            WHERE 
                DeveloperName = 'Advertiser_Brand'
                AND SobjectType = 'Account'
            LIMIT 1
        ];

        Account advertiserAccount = [
            SELECT Id, Name
            FROM Account
            WHERE RecordTypeId = :advertiserAccountRecordType.Id
            LIMIT 1
        ];

        Opportunity opportunity = [
            SELECT 
                Agency__c
            FROM Opportunity
            LIMIT 1
        ];
        Id oldOpportunityAgency = opportunity.Agency__c;
        opportunity.Agency__c = advertiserAccount.Id;
        update opportunity;

        Opportunity opportunityAfterUpdate = [
            SELECT
                Agency__c
            FROM Opportunity
            LIMIT 1
        ];

        Assert.areNotEqual(oldOpportunityAgency, opportunityAfterUpdate.Agency__c, 'The opportunity was not updated');
        
        Advertiser_Direct_Agency_Account__c advertiserDirectAgency = [
            SELECT Id, Name
            FROM Advertiser_Direct_Agency_Account__c
            WHERE Account__c = :opportunityAfterUpdate.Agency__c
            LIMIT 1
        ];
        
        Assert.areEqual(advertiserAccount.Name + ' (Agency)', advertiserDirectAgency.Name, 'The agency name does not have the suffix');
    }

    @isTest
    static void testAdvertiserAccountLongNameTest() {
        Test.setMock(HttpCalloutMock.class, new V2SA_HttpCalloutMock(200, ''));

        RecordType advertiserAccountRecordType = [
            SELECT Id
            FROM RecordType
            WHERE 
                DeveloperName = 'Advertiser_Brand'
                AND SobjectType = 'Account'
            LIMIT 1
        ];

        Account advertiserAccount = [
            SELECT Id, Name
            FROM Account
            WHERE RecordTypeId = :advertiserAccountRecordType.Id
            LIMIT 1
        ];
        
        advertiserAccount.Name = 'Lorem ipsum dolor sit amet, consectetuer adipiscing elit. Aenean c - Test Market';
        update advertiserAccount;

        Opportunity opportunity = [
            SELECT 
                Agency__c
            FROM Opportunity
            LIMIT 1
        ];
        Id oldOpportunityAgency = opportunity.Agency__c;
        opportunity.Agency__c = advertiserAccount.Id;
        update opportunity;

        Opportunity opportunityAfterUpdate = [
            SELECT
                Agency__c
            FROM Opportunity
            LIMIT 1
        ];

        Assert.areNotEqual(oldOpportunityAgency, opportunityAfterUpdate.Agency__c, 'The opportunity was not updated');
        
        Advertiser_Direct_Agency_Account__c advertiserDirectAgency = [
            SELECT Id, Name
            FROM Advertiser_Direct_Agency_Account__c
            WHERE Account__c = :opportunityAfterUpdate.Agency__c
            LIMIT 1
        ];

        String newAccountName = advertiserAccount.Name;
        Assert.areEqual(80, newAccountName.length(), 'The advertiser name was not trimmed');
        Assert.areEqual('Lorem ipsum dolor sit amet, consectetuer adipiscing elit. Aenean c - Test Market', newAccountName, 'The advertiser name was not trimmed');
        Assert.areEqual(newAccountName.substring(0, 71) + ' (Agency)', advertiserDirectAgency.Name, 'The agency name does not have the suffix');
    }
}