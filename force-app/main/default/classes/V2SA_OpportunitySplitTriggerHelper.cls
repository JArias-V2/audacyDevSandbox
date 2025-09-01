public with sharing class V2SA_OpportunitySplitTriggerHelper {

    public void sendSplitToBoostr(OpportunitySplit opportunitySplit, NamedCredential namedCredential){
        System.enqueueJob(new V2SA_SendDataToBoostrQueueable(opportunitySplit, namedCredential));
    }
}