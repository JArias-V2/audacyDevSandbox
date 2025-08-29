trigger V2SABoostrRevenueScheduleTrigger on Boostr_Revenue_Schedule__c (before insert, before update, before delete, after insert, after update, after delete, after undelete) {
    Boostr_Integration_Setting__mdt settings = Boostr_Integration_Setting__mdt.getInstance('Main');
    if(settings == null){
        return; // Don't run the Trigger if the Custom Settings does not exist
    } else if(!settings.Is_BoostrRevenueSchedule_Trigger_Active__c) {
        return; // Don't run the Trigger if the Custom Setting has this trigger turned off.
    }

    V2SABoostrRevenueScheduleHandler handler = new V2SABoostrRevenueScheduleHandler(Trigger.new, Trigger.old, Trigger.newMap, Trigger.oldMap, settings);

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