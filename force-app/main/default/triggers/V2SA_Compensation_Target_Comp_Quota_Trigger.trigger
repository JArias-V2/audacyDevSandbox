trigger V2SA_Compensation_Target_Comp_Quota_Trigger on Compensation_Target_Comp_And_Quota__c (before insert, before update, after insert, after update) {
    if(Trigger.isBefore) {
        if(Trigger.isInsert) 
            V2SA_TargetCompQuota_TriggerHelper.beforeInsert(Trigger.new);
        if(Trigger.isUpdate) 
            V2SA_TargetCompQuota_TriggerHelper.beforeUpdate(Trigger.new);
    }
    if(Trigger.isAfter) {
        if(Trigger.isInsert) 
            V2SA_TargetCompQuota_TriggerHelper.afterInsert(Trigger.new);
        if(Trigger.isUpdate) 
            V2SA_TargetCompQuota_TriggerHelper.afterUpdate(Trigger.new);
    }
}