@isTest
public class V2SA_Security_Account_Assignments_Test {
    
    @testSetup 
    static void createUser(){
        User usr = new User(Alias = 'Test', EmailEncodingKey = 'ISO-8859-1', 
                            ProfileId = '00e37000000Xp6ZAAS', LastName = 'test', CommunityNickname = 'test',
                           	UserRoleId = '00E37000000HlYtEAK',Username = 'test@emgail.com', Email = 'test@emgail.com',
                            TimeZoneSidKey = 'America/Los_Angeles', LocaleSidKey = 'en_US', LanguageLocaleKey = 'en_US');
        insert usr;
    }
    
    @isTest
    static void InsertAccountAssignment(){
        User usr = [SELECT id FROM user WHERE Username = 'test@emgail.com'];
        Market__c mark = new Market__c(Name = 'Test_Trigger', Market_VP__c = usr.id, Market_Manager__c = usr.id, Status__c = 'Active');
        insert mark;
       	Account acc = new Account(RecordTypeId  = '012370000005kByAAI', Name  = 'Test_Trigger', 
                                  Market__c = mark.id, Phone = '8098098099',
                                  BillingStreet = 'TEST STREET', BillingCountry = 'United States');
        
        insert acc;
        Account_Assignment__c acc_asg = new Account_Assignment__c(Account_Assigned_To__c = usr.id,
                                                                     Advertiser__c = acc.id,
                                                                     Market__c = mark.id);
		insert acc_asg;
        try{
				Delete acc_asg;
		}
		catch(Exception e){
                System.debug(e);
        }
    }
    
    @isTest
    static void DeleteAccountAssignment(){
        
        User usr = [SELECT id FROM user WHERE Username = 'test@emgail.com'];
        Market__c mark = new Market__c(Name = 'Test_Trigger', Market_VP__c = usr.id, Market_Manager__c = usr.id, Status__c = 'Active');
        insert mark;
       	Account acc = new Account(RecordTypeId  = '012370000005kByAAI', Name  = 'Test_Trigger', 
                                  Market__c = mark.id, Phone = '8098098099',
                                  BillingStreet = 'TEST STREET', BillingCountry = 'United States');
        
        insert acc;
        Account_Assignment__c acc_asg = new Account_Assignment__c(Account_Assigned_To__c = usr.id,
                                                                     Advertiser__c = acc.id,
                                                                     Market__c = mark.id);
        
		insert acc_asg;
        
        Delete [SELECT id FROM Account_Assignment__c WHERE id = :acc_asg.id];
        
    }
}