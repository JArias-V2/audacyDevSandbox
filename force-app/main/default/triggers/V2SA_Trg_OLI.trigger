trigger V2SA_Trg_OLI on OpportunityLineItem(after delete, after insert, after undelete, after update, before delete, before insert, before update) {

	Map<Id, OpportunityLineItem> mapNew = new Map<Id, OpportunityLineItem> ();
	Map<Id, OpportunityLineItem> mapOld = new Map<Id, OpportunityLineItem> ();
	list<OpportunityLineItem> newList = Trigger.new;
	
	// list of fields, for which we can run trigger if they are changed
	Set<String> setOfFields = new Set<String> {
		'Flight_Start_Date__c', 'Flight_End_Date__c', 'Total_Budget__c'
	};

	if (!V2SA_Util.needToRunTigger(setOfFields, mapNew, mapOld, V2SA_Trg_OLI.alreadyExecutedBefore, V2SA_Trg_OLI.alreadyExecutedAfter)) {
		return;
	}

	if (Trigger.isBefore) {
		if (Trigger.isInsert) {
			V2SA_Trg_OLI.BeforeInsert(newList);
		}
		if (Trigger.isUpdate) {
			V2SA_Trg_OLI.BeforeUpdate(mapNew, mapOld);
		}
		if (Trigger.isDelete) {
			V2SA_Trg_OLI.BeforeDelete(mapOld);
		}
	} else if (Trigger.isAfter) {
		if (Trigger.isInsert) {
			V2SA_Trg_OLI.AfterInsert(mapNew);
		}
		if (Trigger.isUpdate) {
			V2SA_Trg_OLI.AfterUpdate(mapNew, mapOld);
		}
		if (Trigger.isDelete) {
			V2SA_Trg_OLI.AfterDelete(mapOld);
		}
	}
}