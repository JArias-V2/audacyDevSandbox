trigger V2SA_Trg_Account on Account (before insert, before update, before delete, after insert, after update, after delete) {

	
	map<Id, Account> mapNew = new map<Id, Account>();
	map<Id, Account> mapOld = new map<Id, Account>();
	list<Account> listNew = trigger.new;
	
	// list of fields, for which we can run trigger if they are changed
    Set<String> setOfFields = new Set<String> {};

    if (!V2SA_Util.needToRunTigger(setOfFields, mapNew, mapOld, V2SA_Trg_Account.alreadyExecutedBefore, V2SA_Trg_Account.alreadyExecutedAfter)) {
        return;
    }
    
	if(trigger.isBefore){
		if (trigger.isInsert){
			V2SA_Trg_Account.beforeInsert(listNew); 
		}
		if(trigger.isUpdate){
			V2SA_Trg_Account.beforeUpdate(mapOld, mapNew);
		}
		if(trigger.isDelete){
			V2SA_Trg_Account.beforeDelete(mapOld);
		}
	}else if(trigger.isAfter){
		if(trigger.isInsert){
			V2SA_Trg_Account.afterInsert(mapNew); 
		}
		if(trigger.isUpdate){
			V2SA_Trg_Account.afterUpdate(mapOld, mapNew);
		}
		if(trigger.isDelete){
			V2SA_Trg_Account.afterDelete(mapOld);
		}
	}
	
	
}