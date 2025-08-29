public without sharing class V2SA_Security_Account_Assignments {
    
    public void NewAccountAssignment(List<Account_Assignment__c> newAcctAssignments){
        
        List<Account_Assignment__c> accAssignment = newAcctAssignments;
        List<Id> accs_id = new List<Id>();
        Map<Id,String> acc_ads = new Map<Id,String>();
        List<Account> accs = new List<Account>();
        
        for(Account_Assignment__c acc_asg : accAssignment){
            accs_id.add(acc_asg.Advertiser__c);
            acc_ads.put(acc_asg.Advertiser__c,acc_asg.Account_Assigned_To__c);
        }
        
        for(Account acc : [SELECT id,Assignee_Ids__c FROM Account WHERE Id IN :accs_id]){
            if(acc_ads.containsKey(acc.Id))
                if(acc.Assignee_Ids__c != null){
                    if(!acc.Assignee_Ids__c.contains(acc_ads.get(acc.Id)))
                        acc.Assignee_Ids__c += acc_ads.get(acc.Id) + ';';
                }   
                else{
                    acc.Assignee_Ids__c = acc_ads.get(acc.Id) + ';';
                }
               	accs.add(acc);
            }
        update accs;
    }
    
    public void DeleteAccountAssignment(Map<Id,Account_Assignment__c> delAcctAssignments){
        
        List<Id> accs_id = new List<Id>();
        List<Id> asg_id = new List<Id>();
        Map<Id,String> acc_ads = new Map<Id,String>();
        Map<Id,String> ads_acc = new Map<Id,String>();
        List<Account> accs = new List<Account>();
        
        for(Account_Assignment__c acc_asg : delAcctAssignments.values()){
            accs_id.add(acc_asg.Advertiser__c);
            asg_id.add(acc_asg.Account_Assigned_To__c);
            acc_ads.put(acc_asg.Advertiser__c,acc_asg.Account_Assigned_To__c);
        }
        
        List<Account_Assignment__c> accs_asg = [SELECT id, Advertiser__c, Account_Assigned_To__c 
                                                FROM Account_Assignment__c 
                                                WHERE Advertiser__c IN :accs_id];
        
        for(Id temp_acc : asg_id){
            Integer count = 0;
            for(Account_Assignment__c temp : accs_asg){
                if(temp.Account_Assigned_To__c == temp_acc){
                    count++;
                }
                if(count>1){
                    acc_ads.remove(temp.Advertiser__c);
                }
            }
        }
        
        for(Account acc : [SELECT id,Assignee_Ids__c FROM Account WHERE Id IN :accs_id]){
            if(acc_ads.containsKey(acc.Id))
                if(acc.Assignee_Ids__c != null){
                    if(acc.Assignee_Ids__c.contains(acc_ads.get(acc.Id))){
                        acc.Assignee_Ids__c = acc.Assignee_Ids__c.remove(acc_ads.get(acc.Id) + ';');
                    }
                }
            	accs.add(acc);
            }
        update accs;
    }
}