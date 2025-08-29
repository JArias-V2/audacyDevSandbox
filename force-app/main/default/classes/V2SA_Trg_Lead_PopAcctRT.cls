/**
 * 
 * @description Helper class for populating Account record type after Lead conversion
 * @author v2analyst@v2sa.com
 * @created 2015-10-14
 *
*/
public without sharing class V2SA_Trg_Lead_PopAcctRT {
	private static final String LEAD_TYPE_ADVERTISER = 'Advertiser';
	private static final String LEAD_TYPE_AGENCY = 'Agency';

	/**
	*
	* @description Populates Account Record Type during Lead conversion based on Title field on Lead
	* @param Map<Id, Lead> mapOldLeadsById
	* @param Map<Id, Lead> mapNewLeadsById
	* @return none
	*
	*/
	public void populateAcctRT(Map<Id, Lead> mapOldLeadsById, Map<Id, Lead> mapNewLeadsById){
		//set of Accounts which will be updated
		set<Id> setAccountIds = new set<Id>();
		//map Lead by converted Account Id
		map<Id, Lead> mapLeadByAccountId = new map<Id, Lead>();
		system.debug(logginglevel.error, 'List existing accounts before conversion Lead: ' + V2SA_Trg_Account.newMapAccountById.keyset()); 
		Set<Id> setNewInsertedAccounts = V2SA_Trg_Account.newMapAccountById.keyset();
		//fill in map and set declared above
		for(Id leadId : mapNewLeadsById.keySet()){
			//lead is converted; creating set accounts which record type will be update - only new account; 
			//exisitng accounts before lead conversion should be untouched
			if(!mapOldLeadsById.get(leadId).isConverted 
				&& mapNewLeadsById.get(leadId).isConverted
				&& setNewInsertedAccounts.contains(mapNewLeadsById.get(leadId).ConvertedAccountId)){
				
				setAccountIds.add(mapNewLeadsById.get(leadId).ConvertedAccountId);
				mapLeadByAccountId.put(mapNewLeadsById.get(leadId).ConvertedAccountId, mapNewLeadsById.get(leadId));
			}
		}
		
		//map Accounts by Id for update record type
		Map<Id, Account> mapAccountById = new Map<Id, Account>([SELECT Id, RecordTypeId 
												   				  FROM Account 
												  			     WHERE Id IN :setAccountIds]);
		//list Accounts for update
		list<Account> listAccountsForUpdate = new List<Account>();
		
		//set up record type of Account according to Lead Type
		if(mapAccountById != null){
			for(Account acct :mapAccountById.values()){
				if(mapLeadByAccountId.get(acct.Id).Type__c == LEAD_TYPE_AGENCY){
					acct.RecordTypeId = V2SA_AccountRecordType.AGENCY;
				}else if(mapLeadByAccountId.get(acct.Id).Type__c == LEAD_TYPE_ADVERTISER){
					acct.RecordTypeId = V2SA_AccountRecordType.ADVERTISER;
				}
				listAccountsForUpdate.add(acct);
			}
			update listAccountsForUpdate;
		}
	}
	
}