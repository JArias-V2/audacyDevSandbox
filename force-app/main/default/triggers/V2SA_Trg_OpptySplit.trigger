trigger V2SA_Trg_OpptySplit on OpportunitySplit (after update) {
    Map<Id, OpportunitySplit> mapNew = new Map<Id, OpportunitySplit> ();
	Map<Id, OpportunitySplit> mapOld = new Map<Id, OpportunitySplit> ();

    // list of fields, for which we can run trigger if they are changed
	Set<String> setOfFields = new Set<String> {
		'SplitOwnerId', 'SplitPercentage'
	};
    Boolean triggerDoesntNeedToRun = !V2SA_Util.needToRunTigger(
        setOfFields, mapNew, mapOld, V2SA_OpportunitySplitTriggerHandler.alreadyExecutedBefore, V2SA_OpportunitySplitTriggerHandler.alreadyExecutedAfter
    );
    if (triggerDoesntNeedToRun) {
		return;
	}
    if(Trigger.isAfter){
        if(Trigger.isUpdate){
            V2SA_OpportunitySplitTriggerHandler.afterUpdate(opptySplits, mapOldValuesById);
    }
}
}