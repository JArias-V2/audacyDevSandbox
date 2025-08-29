/**
 * @description Helper class for creted Account Assigments for all Stations from Selected Market 
 *
 * @author v2analyst@v2sa.com
 * @created 2015-10-26
 *
*/

public without sharing class V2SA_Trg_AcctAssign_Station {
	// Declaration of variables
	Map<Id,Account_Assignment__c> mapAccAssigment = new Map<Id,Account_Assignment__c>();
	List<Station__c> listAllStation = new List<Station__c>();
	
	/**
	 * Called for before insert trigger execution.
	 * Creates list of new Account Assignments for each Station from Market if checkbox Create_Assignments_for_All_Stations__c is ticked
	 * 
	 * @param newAcctAssignments - New Account Assigmets which will be inserted
	 * @return null
	 */ 
	public void createAcctAssignmentsForAllStationsOfSelectedMarket (List<Account_Assignment__c> newAcctAssignments){
		
		// list Account Assignments which have ticked checkbox Create_Assignments_for_All_Stations__c
		List<Account_Assignment__c> listAcctAssignsToCreateAssignsForAllStations = getListAcctAssignsToCreateAssignsForAllStations(newAcctAssignments);
		// map MarketId by Account Assignment Id
		Map<Id,Id> mapMarketIdByAcctAssigmentId = getMapMarketIdByAcctAssignementId(listAcctAssignsToCreateAssignsForAllStations);

		// split Stations(list) by Market Id
		Map<Id,List<Station__c>> mapListStationbyMarketId = splitListStationsByMarketId(mapMarketIdByAcctAssigmentId);
		
		// insert list New Account Assignements
		insert createListNewAccountAssignmentsForAllStations(listAcctAssignsToCreateAssignsForAllStations, mapListStationbyMarketId);
	}
	
	/**
	* Gets list Account Assignments to Create Assignment for All Stations
	* @param List<Account_Assignment__c>
	* @return List<Account_Assignment__c>
	*/
	List<Account_Assignment__c> getListAcctAssignsToCreateAssignsForAllStations(List<Account_Assignment__c> newAcctAssignments){
		list<Account_Assignment__c> listAcctAssignsToCreateAssignsForAllStations = new list<Account_Assignment__c>();
		for(Account_Assignment__c acctAssignment : newAcctAssignments){
			if(acctAssignment.Create_Assignments_for_All_Stations__c){
				listAcctAssignsToCreateAssignsForAllStations.add(acctAssignment);
			}
		}
		return listAcctAssignsToCreateAssignsForAllStations;
	}
	
	/**
	* Gets map of Market IDs by Account Assignment Id
	* @param List<Account_Assignment__c>
	* @return Map<Id,Id>
	*/
	private Map<Id,Id> getMapMarketIdByAcctAssignementId(List<Account_Assignment__c> newAcctAssignments){
		Map<Id,Id> mapMarketIdByAcctAssigmentId = new Map<Id,Id>();
		for(Account_Assignment__c acctAssignment: newAcctAssignments){
			mapMarketIdByAcctAssigmentId.put(acctAssignment.ID, acctAssignment.Market__c);
		}
		return mapMarketIdByAcctAssigmentId;
	}
	
	/**
	* Splits Stations by Market Id
	* @param Map<Id,Id> mapMarketIdByAcctAssigmentId
	* @return Map<Id,List<Station__c>>
	*/
	private Map<Id,List<Station__c>> splitListStationsByMarketId(Map<Id,Id> mapMarketIdByAcctAssigmentId){
		Map<Id,List<Station__c>> mapSetStationbyMarketId = new Map<Id,List<Station__c>>();
		// Find all stations for Markets
		for(Station__c Station : [Select Id,Market__c,Name FROM Station__c Where Market__c IN : mapMarketIdByAcctAssigmentId.values()]){
			if(mapSetStationbyMarketId.get(Station.Market__c) == null) {
				mapSetStationbyMarketId.put(Station.Market__c, new List<Station__c>());
			}
			// Added Market
			List<Station__c> listStations = mapSetStationbyMarketId.get(Station.Market__c);
			listStations.add(Station);
		}
		return mapSetStationbyMarketId;
	}
	
	/**
	* Creates list New Account Assignments for all Stations of Market
	* @param List<Account_Assignment__c> listAcctAssignsToCreateAssignsForAllStations
	* @param Map<Id,List<Station__c>> mapListStationbyMarketId
	* @return List<Account_Assignment__c>
	*/
	private List<Account_Assignment__c> createListNewAccountAssignmentsForAllStations(List<Account_Assignment__c> listAcctAssignsToCreateAssignsForAllStations, Map<Id,List<Station__c>> mapListStationbyMarketId){
		List<Account_Assignment__c> listNewAccAssigment = new List<Account_Assignment__c>();
		// Loop for adding new Account Assigment to the list
		for (Account_Assignment__c insertedAcctAssignement : listAcctAssignsToCreateAssignsForAllStations){
				// List all stations from current Market.
				List<Station__c> listStations =  mapListStationbyMarketId.get(insertedAcctAssignement.Market__c);
				
				for(Integer i = 0; i < listStations.size(); i++){
					
					if(i == 0){//inserted Account Assignment Station is overwritten by the first item of list Stations
						insertedAcctAssignement.Station__c = listStations[i].Id;
					}else{//for other items of list Stations new Account Assignment is created
						Account_Assignment__c newAcctAssignment = new Account_Assignment__c();
						newAcctAssignment.Market__c 				= insertedAcctAssignement.Market__c;
						newAcctAssignment.Advertiser__c 			= insertedAcctAssignement.Advertiser__c;
						newAcctAssignment.Account_Assigned_To__c 	= insertedAcctAssignement.Account_Assigned_To__c;
						newAcctAssignment.Station__c 				= listStations[i].Id;
						newAcctAssignment.Status__c 				= insertedAcctAssignement.Status__c;
						newAcctAssignment.Account_Assignment_Role__c = insertedAcctAssignement.Account_Assignment_Role__c;
						listNewAccAssigment.add(newAcctAssignment);
					}
				}
		}
		return listNewAccAssigment;
	}

}