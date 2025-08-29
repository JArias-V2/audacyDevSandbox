/**
 * @description Trigger for Opportunity records
 */
trigger V2SA_OpportunityTrigger on Opportunity (after update) {
    Map<Id, Opportunity> mapNew = new Map<Id, Opportunity> ();
	Map<Id, Opportunity> mapOld = new Map<Id, Opportunity> ();

    // list of fields, for which we can run trigger if they are changed
	Set<String> setOfFields = new Set<String> {
		'StageName', 'Sync_to_Boostr__c', 'AccountId', 'Agency__c'
	};

    Boolean triggerDoesntNeedToRun = !V2SA_Util.needToRunTigger(
        setOfFields, mapNew, mapOld, V2SA_OpportunityTriggerHandler.alreadyExecutedBefore, V2SA_OpportunityTriggerHandler.alreadyExecutedAfter
    );

    if (triggerDoesntNeedToRun) {
		return;
	}

    if (Trigger.isAfter) {
		if (Trigger.isUpdate) {
			V2SA_OpportunityTriggerHandler.AfterUpdate(Trigger.new, mapOld);
		}
	}
}