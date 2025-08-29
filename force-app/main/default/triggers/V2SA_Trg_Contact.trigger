trigger V2SA_Trg_Contact on Contact (after delete, after insert, after undelete, after update, before delete, before insert, before update) {

	map<Id, Contact> mapNew = new map<Id, Contact>();
	map<Id, Contact> mapOld = new map<Id, Contact>();
	
	list<Contact> listNew = trigger.new;
    // list of fields, for which we can run trigger if they are changed
    Set<String> setOfFields = new Set<String> {};

    if (!V2SA_Util.needToRunTigger(setOfFields, mapNew, mapOld, V2SA_Trg_Contact.alreadyExecutedBefore, V2SA_Trg_Contact.alreadyExecutedAfter)) {
        return;
    }
    
	if(trigger.isBefore){
		if (trigger.isInsert){
			V2SA_Trg_Contact.beforeInsert(trigger.new);
		}
		if(trigger.isUpdate){
			V2SA_Trg_Contact.beforeUpdate(mapOld, mapNew);
		}
		if(trigger.isDelete){
			V2SA_Trg_Contact.beforeDelete(mapOld);
		}
	}else if(trigger.isAfter){
		if(trigger.isInsert){
			V2SA_Trg_Contact.afterInsert(mapNew); 
		}
		if(trigger.isUpdate){
			V2SA_Trg_Contact.afterUpdate(mapOld, mapNew);
		}
		if(trigger.isDelete){
			V2SA_Trg_Contact.afterDelete(mapOld);
		}
	}
	
}