/**
 * 
 * @description Class contains list of Contact record type ids, Names as constants
 * @author v2analyst@v2sa.com
 * @created 2015-10-21
 *
*/

public without sharing class V2SA_ContactRecordType {

	public static final String NAME_AGENCY = 'Agency';
	public static final String NAME_ADVERTISER = 'Advertiser';
	public static final Id AGENCY = Contact.sObjectType.getDescribe().getRecordTypeInfosByName().get(NAME_AGENCY).getRecordTypeId();
	public static final Id ADVERTISER = Contact.sObjectType.getDescribe().getRecordTypeInfosByName().get(NAME_ADVERTISER).getRecordTypeId();

}