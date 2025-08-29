/**
 * 
 * @description Class contains list of Account record type ids, Names as constants
 * @author v2analyst@v2sa.com
 * @created 2015-10-14
 *
*/

public without sharing class V2SA_AccountRecordType {
	
	public static final String NAME_AGENCY = 'Agency';
	public static final String NAME_ADVERTISER = 'Advertiser/Brand';
	public static final String NAME_ULTIMATE_PARENT = 'Ultimate Parent';
	public static final Id AGENCY = Account.sObjectType.getDescribe().getRecordTypeInfosByName().get(NAME_AGENCY).getRecordTypeId();
	public static final Id ADVERTISER = Account.sObjectType.getDescribe().getRecordTypeInfosByName().get(NAME_ADVERTISER).getRecordTypeId();
	public static final Id ULTIMATE_PARENT = Account.sObjectType.getDescribe().getRecordTypeInfosByName().get(NAME_ULTIMATE_PARENT).getRecordTypeId();

}