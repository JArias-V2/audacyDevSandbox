/**
 * 
 * @description Helper class for V2SA_Trg_Contact trigger
 * @author v2analyst@v2sa.com
 * @created 2015-10-16
 *
*/

public without sharing class V2SA_Trg_Contact {
	public static Set<Id> alreadyExecutedBefore = new Set<Id> ();
	public static Set<Id> alreadyExecutedAfter = new Set<Id> ();
	public static Map<Id, Contact> newMapContactById = new map<Id, Contact>();
	/**
	*
	* @description called from V2SA_Trg_Contact trigger before insert event
	* @param Map<Id, Contact> newMap
	* @return none
	*
	*/
	public static void beforeInsert(list<Contact> newList){
	}
	
	/**
	*
	* @description called from V2SA_Trg_Contact trigger before update event
	* @param Map<Id, Contact> oldMap, Map<Id, Contact> newMap
	* @return none
	*
	*/
	public static void beforeUpdate(Map<Id, Contact> oldMap, Map<Id, Contact> newMap){}
	
	/**
	*
	* @description called from V2SA_Trg_Contact trigger before delete event
	* @param Contact> newMap
	* @return none
	*
	*/
	public static void beforeDelete(Map<Id, Contact> oldMap){}
	
	/**
	*
	* @description called from V2SA_Trg_Contact trigger after insert event
	* @param Map<Id, Contact> newMap
	* @return none
	*
	*/
	public static void afterInsert(Map<Id, Contact> newMap){
		system.debug(logginglevel.error, 'map new contacts: ' + newMap);
		newMapContactById = newMap;
	}
	
	/**
	*
	* @description called from V2SA_Trg_Contact trigger after update event
	* @param Map<Id, Contact> oldMap, Map<Id, Contact> newMap
	* @return none
	*
	*/
	public static void afterUpdate(Map<Id, Contact> oldMap, Map<Id, Contact> newMap){
	}
	
	/**
	*
	* @description called from V2SA_Trg_Contact trigger after delete event
	* @param Contact> newMap
	* @return none
	*
	*/
	public static void afterDelete(Map<Id, Contact> oldMap){
	}
	

}