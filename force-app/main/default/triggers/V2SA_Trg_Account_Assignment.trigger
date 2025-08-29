trigger V2SA_Trg_Account_Assignment on Account_Assignment__c (before insert, before update, before delete, after insert, after update, after delete) {

    Map<Id, Account_Assignment__c> mapOld = new Map<Id, Account_Assignment__c>();
    Map<Id, Account_Assignment__c> mapNew = new Map<Id, Account_Assignment__c>();
    list<Account_Assignment__c> listNew = trigger.new;
    
    // list of fields, for which we can run trigger if they are changed
    Set<String> setOfFields = new Set<String> {};

    if (!V2SA_Util.needToRunTigger(setOfFields, mapNew, mapOld, V2SA_Trg_Account_Assignment.alreadyExecutedBefore, V2SA_Trg_Account_Assignment.alreadyExecutedAfter)) {
        return;
    }
    
    if(trigger.isBefore){
        if (trigger.isInsert){
            V2SA_Trg_Account_Assignment.beforeInsert(listNew);
        }
        if(trigger.isUpdate){
            V2SA_Trg_Account_Assignment.beforeUpdate(mapOld, mapNew);
        }
        if(trigger.isDelete){
            V2SA_Trg_Account_Assignment.beforeDelete(mapOld);
        }
    }else if(trigger.isAfter){
        if (trigger.isInsert){
            V2SA_Trg_Account_Assignment.afterInsert(mapNew);
        }
        if(trigger.isUpdate){
            V2SA_Trg_Account_Assignment.afterUpdate(mapOld, mapNew);
        }
        if(trigger.isDelete){
            V2SA_Trg_Account_Assignment.afterDelete(mapOld);
        }
    }
    
    
    
}