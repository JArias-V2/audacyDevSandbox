({
	getOpportunity : function(component, event, helper) {
        var opportunityAction = component.get("c.getOpportunity");
        opportunityAction.setParams({"opportunityId": component.get("v.recordId")});
        opportunityAction.setCallback(this, function(response) {
            var state = response.getState();
            if(component.isValid() && state === "SUCCESS") {
                component.set("v.opportunity", response.getReturnValue());
                this.getAccount(component, event, helper)
            }
        });
        $A.enqueueAction(opportunityAction);
    },
    getAccount: function(component, event, helper) {
      var accountAction = component.get("c.getAccount");
        var opportunity = component.get("v.opportunity")
        accountAction.setParams({"accountId": opportunity.AccountId});
        
        accountAction.setCallback(this, function(response) {
            var state = response.getState();
            if(component.isValid() && state === "SUCCESS") {
                component.set("v.account", response.getReturnValue());
                this.getAgency(component, event, helper)
            }
        });
        $A.enqueueAction(accountAction)  
    },
    getAgency: function(component, event, helper) {
      var agencyAction = component.get("c.getAgency");
        var opportunity = component.get("v.opportunity")
        agencyAction.setParams({"agencyId": opportunity.Agency__c});
        
        agencyAction.setCallback(this, function(response) {
            var state = response.getState();
            if(component.isValid() && state === "SUCCESS") {
                component.set("v.agency", response.getReturnValue());
                this.openSummit(component, event, helper)
            }
        });
        $A.enqueueAction(agencyAction)  
    },
    openSummit : function(component, event, helper) {
        var opportunity = component.get("v.opportunity")
        var account = component.get("v.account")
        var agency = component.get("v.agency")
        var url = 'http://ui-prod.mysummit.entercom.com/input?'
        url = url + 'opportunity_id='+ opportunity.Opportunity_ID_18_Digit__c
		url = url + '&type='+ opportunity.Opportunity_Type__c
		url = url + '&advertiser='+ encodeURI(account.Name)
		url = url + '&wot_advertiser_id='+ account.WOT_Advertiser_ID__c
		url = url + '&advertiser_id='+ account.Id
		url = url + '&opportunity='+ encodeURI(opportunity.Name)
		url = url + '&agency='+ encodeURI(agency.Name)
		url = url + '&agency_id='+ agency.Id
        url = url + '&rfp_id='
        url = url + '&source_system=SalesForce'
        
		var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url" : url
        });
        urlEvent.fire();
        $A.get("e.force:closeQuickAction").fire();
    }
})