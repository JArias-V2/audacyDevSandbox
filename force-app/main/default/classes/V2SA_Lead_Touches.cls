/**
 * 
 * @description Controller for page V2SA_Lead_Touches, used on custom buttons Add Touch, New Task And Touch, Log a Call and Touch
 * @author v2analyst@v2sa.com
 * @created 2015-10-22
 *
*/

public with sharing class V2SA_Lead_Touches {
	
	public String typeOfAction {get;set;}
	public Id leadId {get;set;}
	public boolean alreadyRun{get;set;}
	
	//constructor
	public V2SA_Lead_Touches(){
		typeOfAction = System.currentPageReference().getParameters().get('type');
		leadId = System.currentPageReference().getParameters().get('id');
		alreadyRun = false;
	}
	
	/**
	*
	* @description Executes action when page is loading
	* @param none
	* @return PageReference
	*
	*/
	public PageReference executeAction(){
		if(!alreadyRun){
			alreadyRun = true;
		}
		return executeAction(typeOfAction, leadId);
	}
	
	/**
	*
	* @description Returns back to lead page
	* @param none
	* @return PageReference
	*
	*/
	public PageReference back(){
		PageReference pageRef = new PageReference('/'+leadId);
		return pageRef;
	}
	
	/**
	*
	* @description Executes action for type of action and lead id
	* @param String typeOfAction
	* @param Id leadId
	* @return PageReference
	*
	*/
	private PageReference executeAction(String typeOfAction, Id leadId){
		if(typeOfAction == 'AddTouch'){
			incrementLeadCurrentTouches(leadId);
		}
		return back();
	}
	
	/**
	*
	* @description Updates Current_Touches__c field on Lead record
	* @param Id leadId
	* @return PageReference
	*
	*/
	private static void incrementLeadCurrentTouches(Id leadId){
		if(leadId != null){
			List<Lead> listUpdLead = [SELECT Id, 
							   	   			 Current_Touches__c
						      			FROM Lead
							 		   WHERE ID = :leadId];
			if(listUpdLead.size() > 0){
				Lead updLead = listUpdLead[0];
				updLead.Current_Touches__c = (updLead.Current_Touches__c == null ? 0 : updLead.Current_Touches__c) + 1;
			
				try{
						update updLead;
				}catch (DmlException dmlExc){
					ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.Info, dmlExc.getMessage()));
				}
			}
		}
	}
}