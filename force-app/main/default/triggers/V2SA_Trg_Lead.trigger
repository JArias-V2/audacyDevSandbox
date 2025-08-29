/**
 *  Single trigger on Lead to cover all situations to have controll over execution order
 *  Uses V2SA_Trg_Lead class as part of trigger handler pattern.
 */
trigger V2SA_Trg_Lead on Lead(after delete, after insert, after undelete, after update, before delete, before insert, before update) {

    Map<Id, Lead> mapNew = new Map<Id, Lead> ();
    Map<Id, Lead> mapOld = new Map<Id, Lead> ();
    list<Lead> listNew = trigger.new;
    // list of fields, for which we can run trigger if they are changed
    Set<String> setOfFields = new Set<String> {};

    if (!V2SA_Util.needToRunTigger(setOfFields, mapNew, mapOld, V2SA_Trg_Lead.alreadyExecutedBefore, V2SA_Trg_Lead.alreadyExecutedAfter)) {
        return;
    }

    if (Trigger.isBefore) {
        if (Trigger.isInsert) {
            V2SA_Trg_Lead.BeforeInsert(listNew);
        }
        if (Trigger.isUpdate) {
            V2SA_Trg_Lead.BeforeUpdate(mapNew, mapOld);
        }
        if (Trigger.isDelete) {
            V2SA_Trg_Lead.BeforeDelete(mapOld);
        }
    } else if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            V2SA_Trg_Lead.AfterInsert(mapNew);
        }
        if (Trigger.isUpdate) {
            V2SA_Trg_Lead.AfterUpdate(mapNew, mapOld);
        }
        if (Trigger.isDelete) {
            V2SA_Trg_Lead.AfterDelete(mapOld);
        }
    }
}