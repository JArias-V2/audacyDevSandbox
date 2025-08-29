/**
 * 
 * @description Helper class for populating Contact record type after Lead conversion
 * @author v2analyst@v2sa.com
 * @created 2015-10-14
 *
*/
public without sharing class V2SA_Trg_Lead_PopContRT {
	
	private static final String LEAD_TYPE_ADVERTISER = 'Advertiser';
	private static final String LEAD_TYPE_AGENCY = 'Agency';

	/**
	*
	* @description Populates Contact Record Type during Lead conversion based on Title field on Lead
	* @param Map<Id, Lead> mapOldLeadsById
	* @param Map<Id, Lead> mapNewLeadsById
	* @return none
	*
	*/
	public void populateContRT(Map<Id, Lead> mapOldLeadsById, Map<Id, Lead> mapNewLeadsById){
		//set of Contacts which will be updated
		set<Id> setContactIds = new set<Id>();
		//map Lead by converted Contact Id
		map<Id, Lead> mapLeadByContactId = new map<Id, Lead>();
		
		map<Id, Id> mapContactIdByAccountId = new map<Id, Id>();
		map<Id, Account> mapAccountByContactId = new map<Id, Account>();
		
		system.debug(logginglevel.error, 'List existing contacts before conversion Lead: ' + V2SA_Trg_Contact.newMapContactById.keyset()); 
		Set<Id> setNewInsertedContacts = V2SA_Trg_Contact.newMapContactById.keyset();
		//fill in map and set declared above
		for(Id leadId : mapNewLeadsById.keySet()){
			//lead is converted; creating set contacts which record type will be update - only new contact; 
			//exisitng contacts before lead conversion should be untouched
			if(!mapOldLeadsById.get(leadId).isConverted 
				&& mapNewLeadsById.get(leadId).isConverted
				&& setNewInsertedContacts.contains(mapNewLeadsById.get(leadId).ConvertedContactId)){
				
				setContactIds.add(mapNewLeadsById.get(leadId).ConvertedContactId);
				mapLeadByContactId.put(mapNewLeadsById.get(leadId).ConvertedContactId, mapNewLeadsById.get(leadId));
				mapContactIdByAccountId.put(mapNewLeadsById.get(leadId).ConvertedAccountId, mapNewLeadsById.get(leadId).ConvertedContactId);
			}
		}
		
		Map<Id, Account> mapAccountById = new Map<Id, Account>([SELECT Id, RecordTypeId 
																  FROM Account
																 WHERE Id IN :mapContactIdByAccountId.keySet()]);
		for(Id accountId : mapContactIdByAccountId.keySet()){
			mapAccountByContactId.put(mapContactIdByAccountId.get(accountId), mapAccountById.get(accountId));
		}
		
		//map Contacts by Id for update record type
		Map<Id, Contact> mapContactById = new Map<Id, Contact>([SELECT Id, RecordTypeId 
												   				  FROM Contact 
												  			     WHERE Id IN :setContactIds]);
		//list Contacts for update
		list<Contact> listContactsForUpdate = new List<Contact>();
		
		//set up record type of Contact according to Lead Type
		if(mapContactById != null){
			for(Contact cont :mapContactById.values()){
				if(mapAccountByContactId.get(cont.Id).RecordTypeId == V2SA_AccountRecordType.AGENCY){
					cont.RecordTypeId = V2SA_ContactRecordType.AGENCY;
				}else if(mapAccountByContactId.get(cont.Id).RecordTypeId == V2SA_AccountRecordType.ADVERTISER){
					cont.RecordTypeId = V2SA_ContactRecordType.ADVERTISER;
				}
				cont.IsConverted__c = false;
				system.debug(logginglevel.error, mapAccountByContactId.get(cont.Id).RecordTypeId);
				system.debug(logginglevel.error, cont.RecordTypeId);
				listContactsForUpdate.add(cont);
			}
			system.debug(logginglevel.error, listContactsForUpdate);
			update listContactsForUpdate;
		}
	}

}