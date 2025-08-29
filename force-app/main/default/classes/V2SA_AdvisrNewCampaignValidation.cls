public without sharing class V2SA_AdvisrNewCampaignValidation {
    public String validationMessage {get; set;}

    @TestVisible private final String NO_DIGITAL_ITEMS = 'No Digital Opportunity Line Items were found.';
    @TestVisible private final String NO_PARAMS = 'The page does not contain the the recordId parameter needed to run';
    @TestVisible private final String MALFORMED_ID = 'The recordId parameter sent is malformed or is not a valid Opportunity Id.';
    @TestVisible private final String OPP_NOT_FOUND = 'A Digital Product is required on the Opportunity to create an Advisr Campaign. Please add a Digital Product through the ‘Line Item Selector’ tab and re-select the "New Campaign" button.';

    public PageReference doValidation() {
        Boolean runningInASandbox = [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;
        Advisr_Integration_Settings__mdt settings = Advisr_Integration_Settings__mdt.getInstance('Main');
        String baseUrl = !runningInASandbox ? settings.Advisr_Production_URL__c :  settings.Advisr_Sandbox_URL__c;
        String crmId = settings.Advisr_CRM_Id__c;

        if(!ApexPages.currentPage().getParameters().containsKey('recordId')) {
            this.validationMessage = NO_PARAMS;
            return null;
        }

        Id oppId;

        try {
            oppId = ApexPages.currentPage().getParameters().get('recordId');
        } catch(Exception e) {
            this.validationMessage = MALFORMED_ID;
            return null;
        }

        Opportunity opp;

        try {
            opp = [SELECT Id, Name, Account.Name, AccountId, Digital_Campaign_Amount__c, Digital_Campaign_Start_Date__c, Digital_Campaign_End_Date__c FROM Opportunity WHERE Id = :oppId];
        } catch (Exception e) {
            this.validationMessage = OPP_NOT_FOUND;
            return null;
        }

        List<OpportunityLineItem> olis = [SELECT Id FROM OpportunityLineItem WHERE OpportunityId = :oppId AND (Product2.Family = 'Digital' OR Product2.Family = 'Podcast')];
        if(olis.size() > 0) {
            String url = baseUrl + '/external/create-campaign?' + 
            'crmId=' + crmId +
            '&id=' + opp.Id + 
            '&name=' + opp.Name + 
            '&accountName=' + opp.Account.Name + 
            '&accountId=' + opp.AccountId +
            '&budget=' + opp.Digital_Campaign_Amount__c +
            '&startDate=' + (opp.Digital_Campaign_Start_Date__c != null ? advisrDateFormat(opp.Digital_Campaign_Start_Date__c) : '') +
            '&endDate=' + (opp.Digital_Campaign_End_Date__c != null ? advisrDateFormat(opp.Digital_Campaign_End_Date__c) : '');
            

            return new PageReference(url);
        }

        this.validationMessage = NO_DIGITAL_ITEMS;
        return null;
    }

    @TestVisible
    private String advisrDateFormat(Date toFormat) {
        return String.valueOf(toFormat.year()) + '-'+ stringFill('0', String.valueOf(toFormat.month()), 2, true) + '-' + stringFill('0', String.valueOf(toFormat.day()), 2, true);
    }
    
    @TestVisible
    private String stringFill(String characterToFill, String stringToFill, Integer stringDesiredLength, Boolean fillLeft) {
        if(stringToFill.length() >= stringDesiredLength) {
            return stringToFill;
        }  

        String toReturn = stringToFill;
        for(Integer i = stringToFill.length(); i < stringDesiredLength;) {
            if(fillLeft) {
                toReturn = characterToFill + toReturn;
            } else {
                toReturn = toReturn + characterToFill;
            }
            
            i = i + characterToFill.length();
        }

        return toReturn;
    }
}