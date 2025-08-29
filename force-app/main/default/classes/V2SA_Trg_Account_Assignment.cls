/**
 * 
 * @description Helper class for V2SA_Trg_Account_Assignment trigger
 * @author v2analyst@v2sa.com
 * @created 2015-09-29
 *
*/
public without sharing class V2SA_Trg_Account_Assignment {
	
	public static Set<Id> alreadyExecutedBefore = new Set<Id> ();
	public static Set<Id> alreadyExecutedAfter = new Set<Id> ();
	/**
	*
	* @description called from V2SA_Trg_Account_Assignment trigger before insert event
	* @param List<Id, Account_Assignment__c> newList
	* @return none
	*
	*/
	public static void beforeInsert(list<Account_Assignment__c> newList){
		V2SA_Trg_AcctAssign_Station trgAcctAssignStation = new V2SA_Trg_AcctAssign_Station();
		trgAcctAssignStation.createAcctAssignmentsForAllStationsOfSelectedMarket(newList);
        //New Account Assignment
        V2SA_Security_Account_Assignments trgAssignIds = new V2SA_Security_Account_Assignments();
        trgAssignIds.NewAccountAssignment(newList);
	}
	
	/**
	*
	* @description called from V2SA_Trg_Account_Assignment trigger before update event
	* @param Map<Id, Account_Assignment__c> oldMap, Map<Id, Account_Assignment__c> newMap
	* @return none
	*
	*/
	public static void beforeUpdate(Map<Id, Account_Assignment__c> oldMap, Map<Id, Account_Assignment__c> newMap){}
	
	/**
	*
	* @description called from V2SA_Trg_Account_Assignment trigger before delete event
	* @param Account_Assignment__c> newMap
	* @return none
	*
	*/
	public static void beforeDelete(Map<Id, Account_Assignment__c> oldMap){
        //Delete Account Assignment
        V2SA_Security_Account_Assignments trgAssignIds = new V2SA_Security_Account_Assignments();
        trgAssignIds.DeleteAccountAssignment(oldMap);
    }
	
	/**
	*
	* @description called from V2SA_Trg_Account_Assignment trigger after insert event
	* @param Map<Id, Account_Assignment__c> newMap
	* @return none
	*
	*/
	public static void afterInsert(Map<Id, Account_Assignment__c> newMap){
		V2SA_Trg_AcctAssign_PopATM trgAcctAssignPopATM = new V2SA_Trg_AcctAssign_PopATM();
		trgAcctAssignPopATM.createAccountTeamMembers(newMap);
	}
	
	/**
	*
	* @description called from V2SA_Trg_Account_Assignment trigger after update event
	* @param Map<Id, Account_Assignment__c> oldMap, Map<Id, Account_Assignment__c> newMap
	* @return none
	*
	*/
	public static void afterUpdate(Map<Id, Account_Assignment__c> oldMap, Map<Id, Account_Assignment__c> newMap){
		V2SA_Trg_AcctAssign_PopATM trgAcctAssignPopATM = new V2SA_Trg_AcctAssign_PopATM();
		trgAcctAssignPopATM.updateAccountTeamMembers(oldMap, newMap);
	}
	
	/**
	*
	* @description called from V2SA_Trg_Account_Assignment trigger after delete event
	* @param Account_Assignment__c> newMap
	* @return none
	*
	*/
	public static void afterDelete(Map<Id, Account_Assignment__c> oldMap){
		V2SA_Trg_AcctAssign_PopATM trgAcctAssignPopATM = new V2SA_Trg_AcctAssign_PopATM();
		trgAcctAssignPopATM.removeAccountTeamMembers(oldMap);
	}
	
	

}