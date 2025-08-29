public class V2SAIntegrationService {
    private static IntegrationSetting__mdt settings;
    private static final String TOKEN_ENDPOINT;
    private static final String ACCOUNT_MAP_ENDPOINT;
    private static final String CLIENT_ID;
    private static final String CLIENT_SECRET;
    private static final String API_KEY;

    // Static initializer to load custom metadata settings
    static {
        List<IntegrationSetting__mdt> settingsList = [
            SELECT Token_Endpoint__c, Account_Map_Endpoint__c, Client_ID__c, Client_Secret__c, API_Key__c
            FROM IntegrationSetting__mdt
            WHERE DeveloperName = 'DefaultSettings'
            LIMIT 1
        ];
        if (!settingsList.isEmpty()) {
            settings = settingsList[0];
        }

        TOKEN_ENDPOINT = settings != null ? settings.Token_Endpoint__c : '';
        ACCOUNT_MAP_ENDPOINT = settings != null ? settings.Account_Map_Endpoint__c : '';
        CLIENT_ID = settings != null ? settings.Client_ID__c : '';
        CLIENT_SECRET = settings != null ? settings.Client_Secret__c : '';
        API_KEY = settings != null ? settings.API_Key__c : '';
    }

    // Main method to process records and prepare them for integration
    public static void sendRecordsToIntegrationHub(List<sObject> records) {
        for (sObject record : records) {
            System.debug('serializeRecord');
            String jsonPayload = JSON.serialize(serializeRecord(record));

            if (Blob.valueOf(jsonPayload).size() > 10485760) {
                System.debug('logIntegration');
                logIntegration(jsonPayload, 'Payload exceeds 10MB limit for record: ' + record.Id, false, TOKEN_ENDPOINT, 400);
                continue;
            }

            System.debug('sendRecordToIntegrationHubAsync');
            sendRecordToIntegrationHubAsync(jsonPayload);
        }
    }

    // Asynchronous method annotated with @future for callouts
    @future(callout=true)
    public static void sendRecordToIntegrationHubAsync(String jsonPayload) {
        System.debug('isEmpty');
        if (String.isEmpty(jsonPayload)) {
            logIntegration(jsonPayload, 'Empty Payload', false, TOKEN_ENDPOINT, null);
            return;
        }

        System.debug('getAccessToken');
        String accessToken = getAccessToken();
        if (String.isEmpty(accessToken)) {
            logIntegration(jsonPayload, 'Failed to obtain access token', false, TOKEN_ENDPOINT, null);
            return;
        }

        System.debug('setupHttpRequest');
        HttpRequest req = setupHttpRequest(ACCOUNT_MAP_ENDPOINT, accessToken, jsonPayload);

        System.debug('performHttpRequest');
        HttpResponse res = performHttpRequest(req);

        System.debug('processHttpResponse');
        processHttpResponse(res, jsonPayload);
    }

    // Serialize sObject records into a specific format for the integration
    private static List<Map<String, Object>> serializeRecord(sObject record) {
        Map<String, Object> recordMap = new Map<String, Object>{
            'systemCode' => 'SALESFORCE',
            'externalSystemCode' => 'WIDEORBIT',
            'accountId' => record.Id
        };
    
        List<Map<String, Object>> accounts = new List<Map<String, Object>>();
    
        if (record.getSObjectType() == Account.SObjectType) {
            Account acc = (Account)record;

            // Fetch RecordType IDs outside the method to avoid SOQL inside a loop
            Map<String, Id> recordTypeIds = fetchRecordTypeIds();
    
            // Check if RecordTypeId exists and compare with the fetched RecordType ID
            if (acc.RecordTypeId != null && recordTypeIds.containsKey('Advertiser_Brand') && acc.RecordTypeId == recordTypeIds.get('Advertiser_Brand')) {
                recordMap.put('accountType', 'ADVERTISER');

                // Provide a placeholder value if WOT_Advertiser_ID__c is null or empty
                recordMap.put('externalAccountId', String.isNotEmpty(acc.WOT_Advertiser_ID__c) ? acc.WOT_Advertiser_ID__c : 'N/A');

            } else if (acc.RecordTypeId != null && recordTypeIds.containsKey('Agency') && acc.RecordTypeId == recordTypeIds.get('Agency')) {
                recordMap.put('accountType', 'AGENCY');

                // Provide a placeholder value if WOT_Agency_ID__c is null or empty
                recordMap.put('externalAccountId', String.isNotEmpty(acc.WOT_Agency_ID__c) ? acc.WOT_Agency_ID__c : 'N/A');

            } else {
                recordMap.put('accountType', 'Unknown');
            }
       
            accounts.add(recordMap);
    
        } else if (record.getSObjectType() == Advertiser_Direct_Agency_Account__c.SObjectType) {
            Advertiser_Direct_Agency_Account__c customAcc = (Advertiser_Direct_Agency_Account__c)record;
            recordMap.put('accountType', 'ADVERTISER_DIRECT_AGENCY');
            
            // Provide a placeholder value if WideOrbit_Advertiser_Direct_ID__c is null or empty
            recordMap.put('externalAccountId', String.isNotEmpty(customAcc.WideOrbit_Advertiser_Direct_ID__c) ? customAcc.WideOrbit_Advertiser_Direct_ID__c : 'N/A');

            accounts.add(recordMap);
        }
    
        return accounts;
    }
    
    // Helper method to fetch RecordType IDs
    private static Map<String, Id> fetchRecordTypeIds() {
        Map<String, Id> recordTypeIds = new Map<String, Id>();
        for (RecordType rt : [SELECT Id, DeveloperName FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName IN ('Advertiser_Brand', 'Agency')]) {
            recordTypeIds.put(rt.DeveloperName, rt.Id);
        }
        return recordTypeIds;
    }

    // Setup HttpRequest with headers and endpoint
    private static HttpRequest setupHttpRequest(String endpoint, String accessToken, String payload) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Authorization', accessToken);
        req.setHeader('x-api-key', API_KEY);
        req.setBody(payload);
        return req;
    }

    // Perform the HTTP request and return the response
    private static HttpResponse performHttpRequest(HttpRequest req) {
        Http http = new Http();
        try {
            return http.send(req);
        } catch (Exception e) {
            System.debug('HTTP request error: ' + e.getMessage());
            return null;
        }
    }

    // Process the HTTP response and log the outcome
    private static void processHttpResponse(HttpResponse res, String jsonPayload) {
        String logOutput = '';
        Boolean succeeded = false;
        Integer statusCode = null;

        if (res != null) {
            logOutput = res.getBody();
            statusCode = res.getStatusCode();
            succeeded = statusCode == 201;
        }

        logIntegration(jsonPayload, logOutput, succeeded, ACCOUNT_MAP_ENDPOINT, statusCode);
    }

    // Get the access token for authentication
    private static String getAccessToken() {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(TOKEN_ENDPOINT);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('x-api-key', API_KEY);

        String requestBody = JSON.serialize(new Map<String, String>{
            'client_id' => CLIENT_ID,
            'client_secret' => CLIENT_SECRET
        });
        req.setBody(requestBody);

        Http http = new Http();
        HttpResponse res;
        try {
            res = http.send(req);
            if (res.getStatusCode() == 200) {
                Map<String, Object> resBody = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                return (String) resBody.get('access_token');
            }
        } catch (Exception e) {
            System.debug('Exception when obtaining access token: ' + e.getMessage());
        }
        return null;
    }

    // Log the result of the integration attempt
    private static void logIntegration(String input, String output, Boolean succeeded, String endpoint, Integer statusCode) {    
        Integration_Log__c log = new Integration_Log__c(
            Input__c = input,
            Output__c = output,
            Succeeded__c = succeeded,
            Endpoint__c = endpoint,
            Status_Code__c = statusCode,
            Apex_Class_Name__c = 'V2SAIntegrationService',
            Integration_Action__c = 'Send Account Data', 
            Target_System__c = 'WideOrbit' 
        );

        insert log;
    }
}