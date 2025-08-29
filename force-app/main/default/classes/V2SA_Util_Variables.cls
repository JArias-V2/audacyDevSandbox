/**
	Helper class to store variables and constants in order to facilitate code managemet.
	@author v2analyst@v2sa.com
	Created 2015-Aug-28
*/
public without sharing class V2SA_Util_Variables {
    //VF page V2SA_StationLineItemSelector - controller extension V2SA_ProductSelector.cls
    public static Integer LIMIT_FOR_NUMBER_OF_PRODUCTS_DISPLAYED = 1000;
    public static String DEFAULT_SELECT_OPTION_FOR_SEARCH_FILTER = '---All---';

	/**
    *	Helper method to reset static variables in all triggers. 
    *	This is used in Test classes because of behaviour of static variable during transaction and related to 
    *	solution of the issue with the static variable during transaction
    *	where trigger will not work for more then 200 records.
    *
    *	@param null
    */
	 public static void resetAllVariables(){
	    	
	    	// Static Sets from V2SA_Trg_OLI.cls
	    	V2SA_Trg_OLI.alreadyExecutedBefore 			= new Set<Id> ();
	    	V2SA_Trg_OLI.alreadyExecutedAfter			= new Set<Id> ();
	    	
	    	// Static Sets from V2SA_Trg_Lead.cls
	    	V2SA_Trg_Lead.alreadyExecutedBefore 		= new Set<Id> ();
	    	V2SA_Trg_Lead.alreadyExecutedAfter			= new Set<Id> ();
	    	
	    	// Static Sets from V2SA_Trg_Meeting_Summary_UpdateDateOnAcc.cls
	    	V2SA_Trg_Meeting_Summary.alreadyExecutedBefore 		= new Set<Id> ();
	    	V2SA_Trg_Meeting_Summary.alreadyExecutedAfter		= new Set<Id> ();
	    	
	    	// Static Sets from Account assignment.cls
	    	V2SA_Trg_Account_Assignment.alreadyExecutedBefore 	= new Set<Id> ();
	    	V2SA_Trg_Account_Assignment.alreadyExecutedAfter	= new Set<Id> ();

	    	// Static Sets from V2SA_Trg_Account.cls
	    	V2SA_Trg_Account.alreadyExecutedBefore 		= new Set<Id> ();
	    	V2SA_Trg_Account.alreadyExecutedAfter		= new Set<Id> ();
	    	// RESET Static Sets from V2SA_Trg_Account.cls TO DO: create  alreadyExecutedBefore and alreadyExecutedAfter static variables
	    	V2SA_Trg_Account.newMapAccountById = new map<Id, Account>();
	    	
	    	// Static Sets from V2SA_Trg_Contact.cls
	    	V2SA_Trg_Contact.alreadyExecutedBefore 		= new Set<Id> ();
	    	V2SA_Trg_Contact.alreadyExecutedAfter		= new Set<Id> ();
	    	
	    	// Static Sets from V2SA_Trg_OLI.cls
	    	V2SA_Trg_OLI.alreadyExecutedBefore 		= new Set<Id> ();
	    	V2SA_Trg_OLI.alreadyExecutedAfter		= new Set<Id> ();
	    	
	    	
	 }
 }