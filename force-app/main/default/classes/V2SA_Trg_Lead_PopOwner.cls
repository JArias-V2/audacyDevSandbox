/**
 * 
 * @description Helper class for populating Lead Owner
 * @author v2analyst@v2sa.com
 * @created 2015-10-20
 *
*/
public without sharing class V2SA_Trg_Lead_PopOwner {

	private static final String APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED = 'Met with Customer - Qualified';
	public final static list<Lead> listLeadsUseDefaultAssignmentRule = new list<Lead>();
	/**
	*
	* @description populate Lead Owner to the user in the Account Executive field on Lead when Appointment Status=Met with Customer - Qualified
	* @param Map<Id, Lead> mapOldLeadsById
	* @param Map<Id, Lead> mapNewLeadsById
	* @return none
	*
	*/
	
	//public void populateOwner(Map<Id, Lead> mapOldLeadsById, Map<Id, Lead> mapNewLeadsById){
	public void populateOwner(Map<Id, Lead> mapOldLeadsById, List<Lead> listNewLeads){
		
		for(Lead leadTemp : listNewLeads){
			if(!leadTemp.isConverted){
				//new lead or updated lead has Appoitment Status 'Met with Customer - Qualified'; in this case Owner is set to Account Executive
				if((mapOldLeadsById == null //is insert
				    || mapOldLeadsById.get(leadTemp.Id).Appointment_Status__c != leadTemp.Appointment_Status__c
					|| mapOldLeadsById.get(leadTemp.Id).Account_Executive__c != leadTemp.Account_Executive__c)
				&& leadTemp.Appointment_Status__c == APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED
				&& leadTemp.Account_Executive__c != null
				){
					leadTemp.OwnerId = leadTemp.Account_Executive__c;
					Database.DMLOptions dmo = new Database.DMLOptions();
	        		dmo.assignmentRuleHeader.useDefaultRule = false;
					leadTemp.setOptions(dmo);
				}else 
					//new Lead is created and does not have Appoitment Status 'Met with Customer - Qualified'; in this case Default Lead Assignment Rule is fired in after insert trigger
					if(leadTemp.id != null 
						&& mapOldLeadsById == null 
						&& leadTemp.Appointment_Status__c != APPOITMENT_STATUS_MET_WITH_CUSTOMER_QUALIFIED){ 
	        		listLeadsUseDefaultAssignmentRule.add(leadTemp);
	        		Database.DMLOptions dmo = new Database.DMLOptions();
	        		dmo.assignmentRuleHeader.useDefaultRule = true;
				}
			}else{
				listLeadsUseDefaultAssignmentRule.clear();
			}
		}
		
	}
	
	
	/**
	*
	* @description populate Lead Owner by default Lead Assignement Rule
	* @param list<Lead> listLeadsUsedDefaultAssignmentRule
	* @return none
	*
	*/
	public void fireDefaultLeadAssignmentRule(list<Lead> listLeadsUsedDefaultAssignmentRule){
		List<Lead> listLeadUpdate = new List<Lead>();
		for(Lead tempLead  : listLeadsUsedDefaultAssignmentRule){
			Database.DMLOptions dmo = new Database.DMLOptions();
        	dmo.assignmentRuleHeader.useDefaultRule = true;
			tempLead.setOptions(dmo);
			listLeadUpdate.add(tempLead);
		}
		update listLeadUpdate;
		
	}
}