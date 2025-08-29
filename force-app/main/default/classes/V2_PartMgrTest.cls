/** @Class Name : V2_PartMgrTest
 * @Author : DV (v2analyst@v2sa.com)
 * @Description : Test class for the V2_PartMgr classes.
 * @TestClass : V2_PartMgrTest
 * @ Trigger Name : -
 * @ChangeHistory:
 *
 * 08/3/23 - Created
 **/

@isTest
public class V2_PartMgrTest {
    @testSetup
    public static void createTestData() {
        Lead l1 = new Lead();
        l1.Company = 'Company A';
        l1.LastName = 'LastName 1';
        l1.Status = 'New Market Prospect';
        l1.Phone = '(415) 535-1290';
        insert l1;

        Account acc = new Account(
            name = 'Advertiser 1',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Advertiser/Brand').getRecordTypeId(),
            BillingStreet = 'street abc'
        );
        insert (acc);

        Account acc2 = new Account(
            name = 'Agency 1',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Agency').getRecordTypeId(),
            BillingStreet = 'street abc'
        );
        insert (acc2);

        Contact cont = new Contact(LastName = 'Contact Advertiser 1', AccountId = acc.Id, Title = 'Owner');
        insert (cont);

        Contact cont2 = new Contact(
            LastName = 'Contact Agency 1',
            AccountId = acc2.Id,
            Title = 'Owner',
            RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Agency').getRecordTypeId()
        );
        insert (cont2);

        Meeting_Summary__c ms = new Meeting_Summary__c();
        ms.Name = 'Meeting Summary 1';
        ms.Purpose__c = 'Proposal Review';
        ms.Type__c = 'In-Person';
        ms.Status__c = 'Completed';
        ms.Advertiser__c = acc.Id;
        ms.Agency__c = acc2.Id;
        ms.Primary_Advertiser_Contact__c = cont.Id;
        ms.Primary_Agency_Contact__c = cont2.Id;
        ms.Lead__c = l1.Id;

        insert ms;

        Lead l2 = new Lead();
        l2.Company = 'Company A';
        l2.LastName = 'Lead Search';
        l2.Status = 'New Market Prospect';
        l2.Phone = '(415) 535-1290';
        insert l2;

        Contact cont3 = new Contact(LastName = 'Contact Search', AccountId = acc.Id, Title = 'Owner');
        insert cont3;

        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];
        User u = new User();
        u.Alias = 'JD';
        u.CommunityNickname = 'JD';
        u.Email = 'user123@audacy.com.v2dev';
        u.LastName = 'Doe Search';
        u.Username = 'user123@audacy.com.v2dev';
        u.FirstName = 'Jhon';
        u.EmailEncodingKey = 'UTF-8';
        u.LanguageLocaleKey = 'en_US';
        u.LocaleSidKey = 'en_US';
        u.TimeZoneSidKey = 'Jhon';
        u.TimeZoneSidKey = 'Asia/Tokyo';
        u.ProfileId = p.Id;
        insert u;
    }

    @isTest
    public static void testNewMeetingSummaryTrgSync() {
        Account acc1 = [SELECT Id FROM Account WHERE Name LIKE '%Advertiser 1%' LIMIT 1];
        Account acc2 = [SELECT Id FROM Account WHERE Name LIKE '%Agency 1%' LIMIT 1];
        Contact c1 = [SELECT Id FROM Contact WHERE Name LIKE '%Contact Advertiser 1%' LIMIT 1];
        Contact c2 = [SELECT Id FROM Contact WHERE Name LIKE '%Contact Agency 1%' LIMIT 1];
        Lead l1 = [SELECT Id FROM Lead WHERE Name LIKE '%LastName 1%' LIMIT 1];

        Test.startTest();

        Meeting_Summary__c ms = new Meeting_Summary__c();
        ms.Name = 'Meeting Summary 1';
        ms.Purpose__c = 'Proposal Review';
        ms.Type__c = 'In-Person';
        ms.Status__c = 'Completed';
        ms.Advertiser__c = acc1.Id;
        ms.Agency__c = acc2.Id;
        ms.Primary_Advertiser_Contact__c = c1.Id;
        ms.Primary_Agency_Contact__c = c2.Id;
        ms.Lead__c = l1.Id;

        insert ms;
        Test.stopTest();

        List<Internal_Participant__c> mpList = [SELECT Id FROM Internal_Participant__c WHERE Meeting__c = :ms.Id];
        System.assertEquals(mpList.size(), 4);
    }

    @isTest
    public static void testNewMeetingSummaryTrgUpdateRemoveLookups() {
        Meeting_Summary__c ms = [SELECT Id FROM Meeting_Summary__c WHERE Name LIKE '%Meeting Summary 1%' LIMIT 1];

        Test.startTest();
        ms.Primary_Advertiser_Contact__c = null;
        ms.Primary_Agency_Contact__c = null;
        ms.Lead__c = null;
        update ms;
        Test.stopTest();

        List<Internal_Participant__c> mpList = [SELECT Id FROM Internal_Participant__c WHERE Meeting__c = :ms.Id];
        System.assertEquals(mpList.size(), 1);
    }

    @isTest
    public static void testgetParticipantCandidatePicklistAll() {
        Meeting_Summary__c ms = [SELECT Id FROM Meeting_Summary__c WHERE Name LIKE '%Meeting Summary 1%' LIMIT 1];

        Test.startTest();
        V2_PartMgr.limitedCandidatesWrapper result = V2_PartMgr.getParticipantCandidatePicklist('All Related Contacts/Users', ms.Id, true);
        Test.stopTest();

        System.assertEquals(result.Candidates.size(), 4);
    }
    @isTest
    public static void testgetParticipantCandidatePicklistMP() {
        Meeting_Summary__c ms = [SELECT Id FROM Meeting_Summary__c WHERE Name LIKE '%Meeting Summary 1%' LIMIT 1];

        Test.startTest();
        V2_PartMgr.limitedCandidatesWrapper result = V2_PartMgr.getParticipantCandidatePicklist('Meeting Participants', ms.Id, true);
        Test.stopTest();

        System.assertEquals(result.Candidates.size(), 4);
    }
    @isTest
    public static void testgetParticipantCandidatePicklistA1() {
        Meeting_Summary__c ms = [SELECT Id FROM Meeting_Summary__c WHERE Name LIKE '%Meeting Summary 1%' LIMIT 1];

        Test.startTest();
        V2_PartMgr.limitedCandidatesWrapper result = V2_PartMgr.getParticipantCandidatePicklist('Advertiser 1 Contacts', ms.Id, true);
        Test.stopTest();

        System.assertEquals(result.Candidates.size(), 0);
    }
    @isTest
    public static void testgetParticipantCandidatePicklistA2() {
        Meeting_Summary__c ms = [SELECT Id FROM Meeting_Summary__c WHERE Name LIKE '%Meeting Summary 1%' LIMIT 1];

        Test.startTest();
        V2_PartMgr.limitedCandidatesWrapper result = V2_PartMgr.getParticipantCandidatePicklist('Agency 1 Contacts', ms.Id, true);
        Test.stopTest();

        System.assertEquals(result.Candidates.size(), 1);
    }
    @isTest
    public static void testsearchByText() {
        Meeting_Summary__c ms = [SELECT Id FROM Meeting_Summary__c WHERE Name LIKE '%Meeting Summary 1%' LIMIT 1];

        Test.startTest();
        List<V2_LookupSearchResult> result = V2_PartMgr.searchByText('Search', new List<string>(), ms.Id);
        if (result.size() > 0) {
            result[0].getId();
            result[0].getSObjectType();
            result[0].getIcon();
            result[0].getTitle();
            result[0].getSubtitle();
            result[0].getValue();
        }
        Test.stopTest();

        System.assertNotEquals(result.size(), 0);
    }

    @isTest
    public static void testgetTextSearchPartWrappersByOffset() {
        Meeting_Summary__c ms = [SELECT Id FROM Meeting_Summary__c WHERE Name LIKE '%Meeting Summary 1%' LIMIT 1];

        Test.startTest();
        V2_PartMgr.offsetCandidatesWrapper result = V2_PartMgr.getTextSearchPartWrappersByOffset('Search', ms.Id, 10, 0, false);
        Test.stopTest();

        System.assertNotEquals(result.Candidates.size(), 0);
    }

    @isTest
    public static void testgetPickListForSearch() {
        Meeting_Summary__c ms = [SELECT Id FROM Meeting_Summary__c WHERE Name LIKE '%Meeting Summary 1%' LIMIT 1];

        Test.startTest();
        List<V2_PartMgr.LocalSelect> result = V2_PartMgr.getPickListForSearch(ms.Id);
        Test.stopTest();

        System.assertNotEquals(result.size(), 0);
    }

    @isTest
    public static void testaddremoveParticipantFromLightning() {
        Meeting_Summary__c ms = [SELECT Id FROM Meeting_Summary__c WHERE Name LIKE '%Meeting Summary 1%' LIMIT 1];
        Contact c1 = [SELECT Id FROM Contact WHERE Name LIKE '%Contact Search%' LIMIT 1];
        Lead l1 = [SELECT Id FROM Lead WHERE Name LIKE '%Search%' LIMIT 1];
        User u1 = [SELECT Id FROM User WHERE Name LIKE '%Search%' LIMIT 1];

        V2_PartMgr.ParticipantWrapper pw = new V2_PartMgr.ParticipantWrapper('', null, c1.Id, ms.Id, 'External - Contact');
        V2_PartMgr.ParticipantWrapper pw2 = new V2_PartMgr.ParticipantWrapper('', null, l1.Id, ms.Id, 'External - Lead');
        V2_PartMgr.ParticipantWrapper pw3 = new V2_PartMgr.ParticipantWrapper('', null, u1.Id, ms.Id, 'Internal');

        Test.startTest();
        pw.participantId = V2_PartMgr.addParticipantFromLightning(JSON.serialize(new List<V2_PartMgr.ParticipantWrapper>{ pw }));
        pw2.participantId = V2_PartMgr.addParticipantFromLightning(JSON.serialize(new List<V2_PartMgr.ParticipantWrapper>{ pw2 }));
        pw3.participantId = V2_PartMgr.addParticipantFromLightning(JSON.serialize(new List<V2_PartMgr.ParticipantWrapper>{ pw3 }));
        System.assertNotEquals(pw.participantId, null);
        System.assertNotEquals(pw2.participantId, null);
        System.assertNotEquals(pw3.participantId, null);
        V2_PartMgr.removeParticipantFromLightning(JSON.serialize(new List<V2_PartMgr.ParticipantWrapper>{ pw }));
        V2_PartMgr.removeParticipantFromLightning(JSON.serialize(new List<V2_PartMgr.ParticipantWrapper>{ pw2 }));
        V2_PartMgr.removeParticipantFromLightning(JSON.serialize(new List<V2_PartMgr.ParticipantWrapper>{ pw3 }));
        Test.stopTest();
    }

    @isTest
    public static void testV2SA_Util() {
        Map<Id, Meeting_Summary__c> ms = new Map<Id, Meeting_Summary__c>(
            [SELECT Id FROM Meeting_Summary__c WHERE Name LIKE '%Meeting Summary 1%' LIMIT 1]
        );
        V2SA_Util.getFieldValues(new List<Meeting_Summary__c>{ ms.values() }, 'Id');
        V2SA_Util.hasSObjectField(Meeting_Summary__c.Id, ms.values()[0]);
        V2SA_Util.extractObjectsWithChangedFields(
            ms,
            ms,
            new Set<Schema.SObjectField>{ Meeting_Summary__c.Id },
            true,
            new Map<Id, sObject>()
        );
    }
    @isTest
    public static void testdeleteMeetingSummary() {
        Meeting_Summary__c ms = [SELECT Id FROM Meeting_Summary__c WHERE Name LIKE '%Meeting Summary 1%' LIMIT 1];
        delete ms;
    }
    @isTest
    public static void testupdateMeetingParticipant() {
        Internal_Participant__c mp = [SELECT Id FROM Internal_Participant__c WHERE ParticipantType__c = 'Internal' LIMIT 1];

        Test.startTest();
        mp.Participant_Notes__c = 'TEST';
        update mp;
        Test.stopTest();
    }
    @isTest
    public static void testremoveMeetingParticipant() {
        Internal_Participant__c mp = [SELECT Id FROM Internal_Participant__c WHERE ParticipantType__c = 'External' LIMIT 1];
        Internal_Participant__c mp2 = [SELECT Id FROM Internal_Participant__c WHERE ParticipantType__c = 'Internal' LIMIT 1];

        Test.startTest();
        delete mp;
        try {
            delete mp2;
        } catch (Exception e) {
        }
        Test.stopTest();
    }

    @isTest
    public static void testupdateMSOwnership() {
        Meeting_Summary__c ms = [SELECT Id FROM Meeting_Summary__c WHERE Name LIKE '%Meeting Summary 1%' LIMIT 1];
        User u = [SELECT Id FROM User WHERE Name LIKE '%Doe%' LIMIT 1];

        Test.startTest();
        ms.OwnerId = u.Id;
        update ms;
        Test.stopTest();
    }
    @isTest
    public static void testupdateMPOwnership() {
        Meeting_Summary__c ms = [SELECT Id FROM Meeting_Summary__c WHERE Name LIKE '%Meeting Summary 1%' LIMIT 1];
        Contact c1 = [SELECT Id FROM Contact WHERE Name LIKE '%Contact Search%' LIMIT 1];
        Lead l1 = [SELECT Id FROM Lead WHERE Name LIKE '%Search%' LIMIT 1];
        User u1 = [SELECT Id FROM User WHERE Name LIKE '%Search%' LIMIT 1];

        V2_PartMgr.ParticipantWrapper pw = new V2_PartMgr.ParticipantWrapper('', null, u1.Id, ms.Id, 'Internal');
        pw.participantId = V2_PartMgr.addParticipantFromLightning(JSON.serialize(new List<V2_PartMgr.ParticipantWrapper>{ pw }));

        Internal_Participant__c mp = [SELECT Id, Meeting_Owner__c FROM Internal_Participant__c WHERE Id = :pw.participantId LIMIT 1];
        System.debug('OOP-' + mp);
        Test.startTest();
        V2SA_Trg_Internal_Participant.alreadyExecutedBefore = new Set<Id>();
        V2SA_Trg_Internal_Participant.alreadyExecutedAfter = new Set<Id>();
        V2SA_Trg_InternalParticipant_Owner.isUpdateFromInternalPart = false;
        mp.Meeting_Owner__c = true;
        update mp;
        Test.stopTest();
    }
}