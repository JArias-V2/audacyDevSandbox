/**
 * This class contains unit tests for validating the behavior of ‘V2SA_Lead_Touches.cls’ related with 'V2SA_Lead_Touches.page' functionality.
 * @autor v2sa (v2analyst@v2sa.com)
 * Created: 26 october, 2015
 */ 
@isTest(seeAllData = false)
private class V2SA_Lead_TouchesTest {

    Integer numOfLeads = 1;

	static String ADD_TOUCH 		 = 'AddTouch';

	static V2SA_Lead_Touches leadTouchesExtension;

	static List<Lead> listLeads;

    /**
     * @description Helper method to generate Leads with required parameters
     *
     * @param Ineger numOfLeads
     * @param Boolean doInsert 		
	 *
     * @return void
     */
    static void createLeads() {
    	createLeads(1, 0, true);
    }
    static void createLeads(Integer numOfCurrentTouches) {
    	createLeads(1, numOfCurrentTouches, true);
    }
    static void createLeads(Integer numLeads, Integer numOfCurrentTouches, Boolean doInsert) {

        listLeads = new List<Lead>();
        for (Integer i = 0; i < numLeads; i++) {
            listLeads.add(new Lead (
                    Company = 'Test Company' + String.valueOf(i),
                    FirstName = 'FirstName',
                    LastName = 'LastLead' + String.valueOf(i),
                    Country = 'Slovakia',
                    Status = 'New Market Prospect',
                    Email = 'Lead' + String.valueOf(i) + '@example2.com',
                    Type__c = 'Advertiser',
                    Role__c = 'Owner',
                    Current_Touches__c = numOfCurrentTouches,
                    AE_Email__c = 'testemail@example.com', 
                 	Appointment_Date__c = date.today() + 100 
                )
            );
        }

        if (doInsert) {
        	V2SA_Util_Variables.resetAllVariables();
        	insert listLeads;
        }
    }//createLeads

    /**
     * @description Helper method to call  V2SA_Lead_Touches
     *
     * @param Lead objLead 
     * @param String typeOfAction
	 *
     * @return V2SA_Lead_Touches
     */
    static V2SA_Lead_Touches loadPage() {
    	return loadPage(listLeads[0], ADD_TOUCH);
    }
    static V2SA_Lead_Touches loadPage(String typeOfAction) {
    	return loadPage(listLeads[0], typeOfAction);
    }
    static V2SA_Lead_Touches loadPage(Lead objLead, String typeOfAction) {

    	PageReference pageRefOnLeadTouches = Page.V2SA_Lead_Touches; 
        Test.setCurrentPageReference(pageRefOnLeadTouches);
            
        // Add parameters to page URL
        pageRefOnLeadTouches.getParameters().put('id', objLead.Id);
        pageRefOnLeadTouches.getParameters().put('type', typeOfAction);

        // Instantiate a new controller with all parameters in the page
        V2SA_Lead_Touches leadTouchesExt = new V2SA_Lead_Touches();

        return leadTouchesExt;
    }

    /** 
     *  This test method contains function test for validating the behavior of ‘V2SA_Lead_Touches.cls’ and 'V2SA_Lead_Touches.page' functionality,
     *  where configuration contains:
     *  'Current_Touches__c' = '0' .
     *  SCENARIO:
     *          1. 'Add Touch' button click.
     *  Expectations:
     *          1. 'Current_Touches__c' = '1' .
     */
    static testMethod void testPositiveAddTouch() {
        String testingMethodName = 'testPositiveAddTouch';
        
        //CREATE TEST DATA

        createLeads();

        leadTouchesExtension = loadPage();

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            leadTouchesExtension.executeAction();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS

        system.assertEquals(1, [SELECT Current_Touches__c FROM Lead WHERE Id = :listLeads[0].Id].Current_Touches__c, 'Number Of Touches is wrong');

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
    }//testPositiveAddTouch


    /** 
     *  This test method contains function test for validating the behavior of ‘V2SA_Lead_Touches.cls’ and 'V2SA_Lead_Touches.page' functionality,
     *  where configuration contains:
     *  'Current_Touches__c' = '0' .
     *  SCENARIO:
     *          1. 99x 'Add Touch' button click.
     *  Expectations:
     *          1. 'Current_Touches__c' = '99' .
     */
    static testMethod void testPositiveBulkAddTouch() {
        String testingMethodName = 'testPositiveAddTouch';
        
        //CREATE TEST DATA

        createLeads();

        leadTouchesExtension = loadPage();

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            for (Integer i = 0; i < 99; i++) {
                leadTouchesExtension.executeAction();
            }

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS

        system.assertEquals(99, [SELECT Current_Touches__c FROM Lead WHERE Id = :listLeads[0].Id].Current_Touches__c, 'Number Of Touches is wrong');

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
    }//testPositiveAddTouch

    /** 
     *  This test method contains function test for validating the behavior of ‘V2SA_Lead_Touches.cls’ and 'V2SA_Lead_Touches.page' functionality,
     *  where configuration contains:
     *  'Current_Touches__c' = '10' .
     *  SCENARIO:
     *          1. 3x 'Add Touch' button click. 
     *  Expectations:
     *          1. 'Current_Touches__c' = '13' .
     */
    static testMethod void testPositiveAddTouchFromTen() {
        String testingMethodName = 'testPositiveAddTouchFromTen';
        
        //CREATE TEST DATA

        Integer setCurrentTouches = 10;
        createLeads(setCurrentTouches);

        leadTouchesExtension = loadPage();

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            // 1.
            leadTouchesExtension.executeAction();
            leadTouchesExtension.executeAction();
            leadTouchesExtension.executeAction();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS

        system.assertEquals(13, [SELECT Current_Touches__c FROM Lead WHERE Id = :listLeads[0].Id].Current_Touches__c, 'Number Of Touches is wrong');

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
    }//testPositiveAddTouchFromTen

    /** 
     *  This test method contains function test for validating the behavior of ‘V2SA_Lead_Touches.cls’ and 'V2SA_Lead_Touches.page' functionality,
     *  where configuration contains:
     *  'Current_Touches__c' = '0' .
     *  SCENARIO:
     *          1. Delete Lead
     *          2. 'Add Touch' button click.
     *  Expectations:
     *          1. Nothing will happen
     */
    static testMethod void testNegative() {
        String testingMethodName = 'testNegativeMix';
        
        //CREATE TEST DATA

        createLeads();

        leadTouchesExtension = loadPage();

        //RUN TEST
        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before startTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before startTest() ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
        system.Test.startTest();

            // 1.
            delete listLeads;

            // 2.
            leadTouchesExtension.executeAction();

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage before stopTest() ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query before stopTest() ' + testingMethodName+  '() unit test: ' + Limits.getDMLRows());
        system.Test.stopTest();

        //ASSERTS

        //system.debug(GOVERNOR_LIMITS);
        system.debug(LoggingLevel.ERROR, 'SOQL query usage at the end of ' + testingMethodName + '() unit test: ' + Limits.getQueries());
        system.debug(LoggingLevel.ERROR, 'DML rows query at the end of ' + testingMethodName + '() unit test: ' + Limits.getDMLRows());
    }//testNegativeMix
    
}