trigger V2SA_AdvisrEventTrigger on Advisr_Event__c (before insert, before update, before delete, after insert, after update, after delete, after undelete) {
    Advisr_Integration_Settings__mdt settings = Advisr_Integration_Settings__mdt.getInstance('Main');
    if(settings == null){
        return; // Don't run the Trigger if the Custom Settings does not exist
    } else if(!settings.Is_AdvisrEvent_Trigger_Active__c) {
        return; // Don't run the Trigger if the Custom Setting has this trigger turned off.
    }

    V2SA_AdvisrEventTriggerHandler handler = new V2SA_AdvisrEventTriggerHandler(Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap, settings);

    if(Trigger.isBefore) {
        if(Trigger.isInsert) {
            handler.beforeInsert();
        } else if (Trigger.isUpdate) {
            handler.beforeUpdate();
        } else if(Trigger.isDelete) {
            handler.beforeDelete();
        }
    } else if (Trigger.isAfter) {
        if(Trigger.isInsert) {
            handler.afterInsert();
        } else if (Trigger.isUpdate) {
            handler.afterUpdate();
        } else if(Trigger.isDelete) {
            handler.afterDelete();
        } else if(Trigger.isUndelete) {
            handler.afterUndelete();
        }
    }
}