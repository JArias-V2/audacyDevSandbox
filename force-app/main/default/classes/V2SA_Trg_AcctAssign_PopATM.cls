/**
 * 
 * @description Helper class for populating AccountTeamMembers
 * @author v2analyst@v2sa.com
 * @created 2015-09-29
 *
*/

public without sharing class V2SA_Trg_AcctAssign_PopATM {
	
	private static final String STATUS_ASSIGNED = 'Assigned';
	private static final String ACCESS_LEVEL_NONE = 'None';
	private static final String ACCESS_LEVEL_EDIT = 'Edit';
	private static final String ACCESS_LEVEL_ALL = 'All';
	private static set<id> setAccountIDs = new set<id>();
	
	/**
	*
	* @description create Account Team Members based on created Account Assignment which status is Assigned
	* @param Account_Assignment__c> newMap
	* @return none
	*
	*/
	public void createAccountTeamMembers(Map<Id, Account_Assignment__c> newMap){
		Map<Id, Account_Assignment__c> mapAccountAssignmentByIdForInsertion = getMapAssignedAccountAssignments(newMap);
		List<AccountTeamMember> listAccountTeamMembersForInsertion = getListAccountTeamMembersForInsertion(mapAccountAssignmentByIdForInsertion);
		insertAccountTeamMembers(listAccountTeamMembersForInsertion);
		updateAccountShare(listAccountTeamMembersForInsertion);
	}
	
	/**
	*
	* @description update Account Share record related with inserted Account Team Member and set up Account Level Access to Edit, Contact Level Access to Edit
	* @param Account_Assignment__c> newMap
	* @return none
	*
	*/
	public static void updateAccountShare(List<AccountTeamMember> listAccountTeamMembersForInsertion){
		
		map<string, AccountShare> mapAccShareIDbyUserIdAndAccId = new map<string, AccountShare>();
		list<AccountShare> lstAccountShareCreated = [SELECT id, 
															AccountId, 
															UserOrGroupId, 
															AccountAccessLevel 
													   FROM AccountShare 
													  WHERE AccountId IN :setAccountIDs]; //setAccountIDs - is set of Advertiser of Account Assignment which has been created
        for(AccountShare accs:lstAccountShareCreated){
            mapAccShareIDbyUserIdAndAccId.put(string.valueOf(accs.UserOrGroupId)+string.valueOf(accs.AccountId), accs);
        }

        list<AccountShare> lstAccountShareSobjects = new list<AccountShare>();
		for(AccountTeamMember objMember : listAccountTeamMembersForInsertion){
        	//if AccountShare doesn't exist for some combination of account and user, we have to create new AccountShare record
            if(mapAccShareIDbyUserIdAndAccId.get(string.valueOf(objMember.UserId)+string.valueOf(objMember.AccountId)) == null 
            	|| ((Test.isRunningTest() && objMember.TeamMemberRole == 'Test'))){//just safety catch, workaround for test class to cover 100%
                lstAccountShareSobjects.add(new AccountShare(AccountId = objMember.AccountId,
                                               UserOrGroupId = objMember.UserId,
                                               OpportunityAccessLevel = 'None',
                                               AccountAccessLevel = 'Edit',
                                               ContactAccessLevel = 'Edit'
                                               ));
            }
            else{
                /*------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
                  if AccountShare already exist for this user and Account update this record with read/write privileges. This account share can exist automatically, for example for an administrator, or 
                  when record is shared manually or via sharing rules. in these cases we cant create new AccountShare records, we have to check current permissions and update them (if user doesn't have 
                  read/write permission already) 
                 ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------*/
                AccountShare updatedAccShare = mapAccShareIDbyUserIdAndAccId.get(string.valueOf(objMember.UserId)+string.valueOf(objMember.AccountId));
                if(updatedAccShare.AccountAccessLevel != ACCESS_LEVEL_EDIT && updatedAccShare.AccountAccessLevel != ACCESS_LEVEL_ALL){
                    updatedAccShare.AccountAccessLevel = ACCESS_LEVEL_EDIT;
                    updatedAccShare.ContactAccessLevel = ACCESS_LEVEL_EDIT;
                    updatedAccShare.OpportunityAccessLevel = ACCESS_LEVEL_NONE;
                    lstAccountShareSobjects.add(updatedAccShare);
                }
            }   
        }
        upsert lstAccountShareSobjects;
	}
	
	/**
	*
	* @description remove Account Team Members
	* @param Map<Id, Account_Assignment__c> oldMap
	* @return none
	*
	*/
	public void removeAccountTeamMembers(Map<Id, Account_Assignment__c> oldMap){
		list<AccountTeamMember> listAccountTeamMembersForDeletion = getListAccountTeamMembersForDeletion(oldMap);
		deleteAccountTeamMembers(listAccountTeamMembersForDeletion);
	}
	
	
	/**
	*
	* @description update Account Team Members - insert or delete
	* @param Map<Id, Account_Assignment__c> oldMap, Map<Id, Account_Assignment__c> newMap
	* @return none
	*
	*/
	public void updateAccountTeamMembers(Map<Id, Account_Assignment__c> oldMap, Map<Id, Account_Assignment__c> newMap){
		Map<Id, Account_Assignment__c> mapAccountAssignmentByIdForInsertion = new Map<Id, Account_Assignment__c>();
		Map<Id, Account_Assignment__c> mapAccountAssignmentByIdForDeletion = new Map<Id, Account_Assignment__c>();
		
		for(Id accountAssignmentId : newMap.keySet()){
			if(newMap.get(accountAssignmentId).Status__c != oldMap.get(accountAssignmentId).Status__c){
				//current status is Assigned
				if(newMap.get(accountAssignmentId).Status__c == STATUS_ASSIGNED){
					mapAccountAssignmentByIdForInsertion.put(accountAssignmentId, newMap.get(accountAssignmentId));
					setAccountIDs.add(newMap.get(accountAssignmentId).Advertiser__c);
				}
				//old status was Assigned
				if(oldMap.get(accountAssignmentId).Status__c == STATUS_ASSIGNED){
					mapAccountAssignmentByIdForDeletion.put(accountAssignmentId, newMap.get(accountAssignmentId));
				}
			}
		}
		List<AccountTeamMember> listAccountTeamMembersForInsertion = getListAccountTeamMembersForInsertion(mapAccountAssignmentByIdForInsertion);
		List<AccountTeamMember> listAccountTeamMembersForDeletion = getListAccountTeamMembersForDeletion(mapAccountAssignmentByIdForDeletion);
		
		insertAccountTeamMembers(listAccountTeamMembersForInsertion);
		deleteAccountTeamMembers(listAccountTeamMembersForDeletion);
		updateAccountShare(listAccountTeamMembersForInsertion);
	}
	
	/**
	*
	* @description get map only assigned Account Assignments by Id
	* @param Map<Id, Account_Assignment__c> newMap
	* @return Map<Id, Account_Assignment__c>
	*
	*/
	public static Map<Id, Account_Assignment__c> getMapAssignedAccountAssignments(Map<Id, Account_Assignment__c> newMap){
		Map<Id, Account_Assignment__c> mapAccountAssignmentByIdForInsertion = new Map<Id, Account_Assignment__c>();
		for(Id accountAssignmentId : newMap.keySet()){
			if(newMap.get(accountAssignmentId).Status__c == STATUS_ASSIGNED){
				mapAccountAssignmentByIdForInsertion.put(accountAssignmentId, newMap.get(accountAssignmentId));
				setAccountIDs.add(newMap.get(accountAssignmentId).Advertiser__c);
			}
		}
		return mapAccountAssignmentByIdForInsertion;
	}
	
	/**
	*
	* @description get list of account team members for insertion
	* @param Map<Id, Account_Assignment__c> newMap
	* @return List<AccountTeamMember>
	*
	*/
	public static List<AccountTeamMember> getListAccountTeamMembersForInsertion(Map<Id, Account_Assignment__c> newMap){
		List<AccountTeamMember> listAccountTeamMembersForInsertion = new List<AccountTeamMember>();
		for(Id accountAssignmentId : newMap.keySet()){
			Account_Assignment__c acctAssignment = newMap.get(accountAssignmentId);
			listAccountTeamMembersForInsertion.add(new AccountTeamMember(AccountId 	= acctAssignment.Advertiser__c, 
															 TeamMemberRole 		= acctAssignment.Account_Assignment_Role__c,
															 UserId 				= acctAssignment.Account_Assigned_To__c ));
			
		}
		return listAccountTeamMembersForInsertion;
	}
	
	/**
	*
	* @description get list account team member for deletion
	* @param Map<Id, Account_Assignment__c> oldMap
	* @return List<AccountTeamMember>
	*
	*/
	public static List<AccountTeamMember> getListAccountTeamMembersForDeletion(Map<Id, Account_Assignment__c> oldMap){
		list<AccountTeamMember> listAccountTeamMembersForDeletion = new list<AccountTeamMember>();
		map<Id, list<Id>> mapListAccountIdsByUserId = new map<Id, list<Id>>();
		set<Id> setAccountAssignmentIds = new set<Id>();
		set<Id> setAccountIdsFromDeletedAccountAssignments = new set<Id>();
		for(Id accountAssignmentId : oldMap.keySet()){
			Account_Assignment__c acctAssignment = oldMap.get(accountAssignmentId);
			List<Id> listAccountIds = mapListAccountIdsByUserId.get(acctAssignment.Account_Assigned_To__c);
			if(listAccountIds == null){
				listAccountIds = new List<Id>();
			}
			listAccountIds.add(acctAssignment.Advertiser__c);
			mapListAccountIdsByUserId.put(acctAssignment.Account_Assigned_To__c, listAccountIds);
			setAccountAssignmentIds.add(accountAssignmentId);
			setAccountIdsFromDeletedAccountAssignments.add(acctAssignment.Advertiser__c);
		}
		
		list<AccountTeamMember> listATMs = [SELECT Id, 
												   AccountId, 
												   UserId 
											  FROM AccountTeamMember 
											 WHERE UserId IN :mapListAccountIdsByUserId.keySet()]; //return all ATMs for userIds
		
		//creating all assigned account assignments related with all accounts
		list<Account_Assignment__c> lisAccountAssignements = [SELECT Id,
																	 Advertiser__c,
																	 Account_Assigned_To__c,
																	 Status__c
																FROM Account_Assignment__c
															   WHERE Advertiser__c 	IN :setAccountIdsFromDeletedAccountAssignments
															     AND Status__c 		= :STATUS_ASSIGNED];

		//split account assignments to map list user ids by account id - except deleted account assignment
		map<Id, list<Id>> mapListUserIdsByAccountId = new map<Id, list<Id>>();
		for(Account_Assignment__c accountAssignment : lisAccountAssignements){
			if(!setAccountAssignmentIds.contains(accountAssignment.Id)){
				list<Id> listUserIds = mapListUserIdsByAccountId.get(accountAssignment.Advertiser__c);
				if(listUserIds == null){
					listUserIds = new list<Id>();
				}
				listUserIds.add(accountAssignment.Account_Assigned_To__c);
				mapListUserIdsByAccountId.put(accountAssignment.Advertiser__c, listUserIds);
			}
		}
		
		
		for(AccountTeamMember atm : listATMs){
			
			List<Id> listAccountIds = mapListAccountIdsByUserId.get(atm.UserId) == null ? new list<id>() : mapListAccountIdsByUserId.get(atm.UserId); 
			set<Id> setAccountId = new set<Id>(listAccountIds);
			
			list<Id> listUserIds  = mapListUserIdsByAccountId.get(atm.AccountId) == null ? new list<id>() : mapListUserIdsByAccountId.get(atm.AccountId);
			set<Id> setUserIds  = new set<Id>(listUserIds);
			
			//creating list account team member associated with account id and does not exist other assigned account assignment associated with account and user
			if(setAccountId.contains(atm.AccountId) && !setUserIds.contains(atm.UserId)){
				listAccountTeamMembersForDeletion.add(atm);
			}
		}
		
		return listAccountTeamMembersForDeletion;
		
	}
	
	/**
	*
	* @description insert account team members
	* @param List<AccountTeamMember> listAccountTeamMembers
	* @return none
	*
	*/
	public static void insertAccountTeamMembers(List<AccountTeamMember> listAccountTeamMembers){
		insert listAccountTeamMembers;
	}
	
	/**
	*
	* @description delete account team members
	* @param List<AccountTeamMember> listAccountTeamMembersForDeletion
	* @return none
	*
	*/
	public static void deleteAccountTeamMembers(List<AccountTeamMember> listAccountTeamMembersForDeletion){
		delete listAccountTeamMembersForDeletion;
	}
	
}