/* 7.12.2015 - Change data type on Last_Meeting_Summary_Date__c from Date to DateTime and add localtime.
/**
 * 
 * @description Helper class for update field Last Meeting Summary on Accaunt
 * @author v2analyst@v2sa.com
 * @created 2015-10-26
 *
*/
public without sharing class V2SA_Trg_Meeting_Summary_UpdateDateOnAcc {
    public V2SA_Trg_Meeting_Summary_UpdateDateOnAcc() {
		System.debug('Class is no longer in use, should be removed in a destructive change');        
    } 
    
    /**
     * Called for after insert, after update and after delete trigger execution.
     * Updates Last Meeting Summary field on Account if Meeting Summary is created or deleted associated with Account
     *
     * @param listNewLeads new Meeting Summary and old Meetimg Summary records that must be inserted
     * @return null
     */
    /*
    public void fillDateOnAccount (Map<Id, Meeting_Summary__c> mapNewMtgSummarysById, Map<Id, Meeting_Summary__c> mapOldMtgSummarysById){
        //set Account Ids contains Advertiser and Agency Ids from Meeting Summary
        Set<Id> setAccountIds = fillSetAccountIds(mapNewMtgSummarysById, mapOldMtgSummarysById);
        //map Account by Id which will be updated
        Map<Id,Account> accUpdate = createMapAccountByIdToUpdate(setAccountIds);
        
        System.debug('accUpdate: ' + accUpdate);
        if (!accUpdate.isEmpty()) { 
        System.debug('accUpdate Updated: ' + accUpdate);
            update accUpdate.values();
        }
    }
    */   
    
    /**
    * Fill setAccountId by Agency and Advertiser Id from Meeting Summary
    * @param Map<Id, Meeting_Summary__c> mapNewMtgSummarysById
    * @param Map<Id, Meeting_Summary__c> mapOldMtgSummarysById
    * @return none
    *
    */
    /*
    private Set<Id> fillSetAccountIds(Map<Id, Meeting_Summary__c> mapNewMtgSummarysById, Map<Id, Meeting_Summary__c> mapOldMtgSummarysById){
        Set<Id> setAccountIds = new Set<ID>();
        // Checking on the empty map
        if (mapNewMtgSummarysById !=null && !mapNewMtgSummarysById.isEmpty()){
            // Loop who sorted Accounts by type
            for(Meeting_Summary__c MtgSumary : mapNewMtgSummarysById.values()){
                if (MtgSumary.Advertiser__c != null){
                    setAccountIds.add(MtgSumary.Advertiser__c);
                }
                if (MtgSumary.Agency__c != null){
                    setAccountIds.add(MtgSumary.Agency__c);
                }
            }
        }
        // Checking on the empty map    
        if (mapOldMtgSummarysById !=null && !mapOldMtgSummarysById.isEmpty()){
            for(Meeting_Summary__c MtgSumary : mapOldMtgSummarysById.values()){
                // Loop who sorted Accounts by type
                if (MtgSumary.Advertiser__c != null){
                    setAccountIds.add(MtgSumary.Advertiser__c);
                }
                if (MtgSumary.Agency__c != null){
                    setAccountIds.add(MtgSumary.Agency__c);
                }
            }
        }
        return setAccountIds;
    }
    */
    
    /**
    * Creates map Account by Id with updated Last Meeting Summary Date
    * @param Set<Id> setAccountIds
    * @return Map<Id,Account>
    *
    **/
    /*    
    private Map<Id,Account> createMapAccountByIdToUpdate(Set<Id> setAccountIds){
        Map<Id,Account> accUpdate = new Map<Id,Account>();
        // The cycle searches biggest date set for the Meeting summary and subsequently set the Account.
        for(AggregateResult AggRes :[SELECT Advertiser__c,MAX(CreatedDate)CrDate
                                       FROM Meeting_Summary__c 
                                      WHERE Advertiser__c IN : setAccountIds 
                                   GROUP BY Advertiser__c]){
            // Updated field Last Meeting Summary on Account on cuurent date                        
            TimeZone tz =  UserInfo.getTimeZone();
            Datetime CreteDateGMT = Datetime.valueOfGMT(String.valueOf(AggRes.get('CrDate')));
            DateTime localTime = CreteDateGMT.AddSeconds(tz.getOffset(CreteDateGMT)/1000);
            Account acc = new Account();
            acc.id = (Id)AggRes.get('Advertiser__c');
            acc.Last_Meeting_Summary_Date__c = datetime.newInstanceGmt(CreteDateGMT.dateGMT(),CreteDateGMT.timeGMT());
            accUpdate.put(acc.id,acc);
            setAccountIds.remove((Id)AggRes.get('Advertiser__c'));
        }
         
        
        for(AggregateResult AggRes :[SELECT Agency__c,MAX(CreatedDate)CrDate
                                       FROM Meeting_Summary__c 
                                      WHERE Agency__c IN :setAccountIds 
                                   GROUP BY Agency__c   ]){
            // Updated field Last Meeting Summary on Account on cuurent date
            TimeZone tz =  UserInfo.getTimeZone();
            Datetime CreteDateGMT = Datetime.valueOfGMT(String.valueOf(AggRes.get('CrDate')));
            DateTime localTime = CreteDateGMT.AddSeconds(tz.getOffset(CreteDateGMT)/1000);
            Account acc = new Account();
            acc.id = (Id)AggRes.get('Agency__c');
            acc.Last_Meeting_Summary_Date__c = datetime.newInstanceGmt(CreteDateGMT.dateGMT(),CreteDateGMT.timeGMT());
            accUpdate.put(acc.id,acc);
            setAccountIds.remove((Id)AggRes.get('Agency__c'));
        }
        
        // If was deleting the last meeting summary on Accounts, set date from Last Meeting Summary on null
        for(Id IdAccount : setAccountIds){
            Account acc = new Account();
            acc.id = IdAccount;
            acc.Last_Meeting_Summary_Date__c = null;
            accUpdate.put(acc.id, acc);
        }
        return accUpdate;
    }
    */
    
}