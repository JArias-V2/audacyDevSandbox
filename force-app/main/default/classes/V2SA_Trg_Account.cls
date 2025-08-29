/**
 * 
 * @description Helper class for V2SA_Trg_Account trigger
 * @author v2analyst@v2sa.com
 * @created 2015-10-16
 *
*/

public without sharing class V2SA_Trg_Account {
	public static Set<Id> alreadyExecutedBefore = new Set<Id> ();
	public static Set<Id> alreadyExecutedAfter = new Set<Id> ();
	public static Map<Id, Account> newMapAccountById = new map<Id, Account>();
	
	/**
	*
	* @description called from V2SA_Trg_Account trigger before insert event
	* @param list<Account> newList
	* @return none
	*
	*/
	public static void beforeInsert(list<Account> newList){ 
	}
	
	/**
	*
	* @description called from V2SA_Trg_Account trigger before update event
	* @param Map<Id, Account> oldMap, Map<Id, Account> newMap
	* @return none
	*
	*/
	public static void beforeUpdate(Map<Id, Account> oldMap, Map<Id, Account> newMap){}
	
	/**
	*
	* @description called from V2SA_Trg_Account trigger before delete event
	* @param Account> newMap
	* @return none
	*
	*/
	public static void beforeDelete(Map<Id, Account> oldMap){}
	
	/**
	*
	* @description called from V2SA_Trg_Account trigger after insert event
	* @param Map<Id, Account> newMap
	* @return none
	*
	*/
	public static void afterInsert(Map<Id, Account> newMap){
		newMapAccountById = newMap;
	}
	
	/**
	*
	* @description called from V2SA_Trg_Account trigger after update event
	* @param Map<Id, Account> oldMap, Map<Id, Account> newMap
	* @return none
	*
	*/
	public static void afterUpdate(Map<Id, Account> oldMap, Map<Id, Account> newMap){
	}
	
	/**
	*
	* @description called from V2SA_Trg_Account trigger after delete event
	* @param Account> newMap
	* @return none
	*
	*/
	public static void afterDelete(Map<Id, Account> oldMap){
	}
	

}