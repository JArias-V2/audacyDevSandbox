/**
 *  Helper class V2SA_Util contains common and generalised methods which are used in various V2SA code of the overall delivered solution.
 *  NOTE: many methods have been commented out to increase code coverage (as each method is covered if it is leveraged from a functional class)
 *  Please review available methods and uncomment if any one is necessary for newly developed code/solutions.
*/
public class V2SA_Util{
	static public map<String, map<String, String>> customSettingsOfMaps { get; set; }
	static public map<String, Boolean> cacheIfUserHasPermisionSet {get; set;}
	public static Date today {get {return today == null ? Date.today() : today;} set;}
    
    
	/**
	 * @description A method to get a random number.
	 *
	 * @param range		for number (0 - range)
	 * @return			random number
	 */
	/*public static Integer randomNumber(Integer range) {
		Double x = math.random() * range;
		return x.intValue();
	}*/
	public static Boolean needToRunTigger(Set<String> setOfFields, map<Id, sObject> mapObjectForExecute, Map<Id, sObject> mapOldObjectForExecute, Set<Id> alreadyExecutedBefore, Set<Id> alreadyExecutedAfter) {
		return needToRunTrigger(setOfFields, mapObjectForExecute, mapOldObjectForExecute,  alreadyExecutedBefore, alreadyExecutedAfter);
	}

	/**
	 * @description Called to check, if the trigger is executing first time in context on the same data.
	 * 
	 * @param setOfFields				Set Of Field Names, on which changes should be tracked 
	 * @param mapObjectForExecute		Map of sObjects by Id, which will contain all of the sObjects from Trigger.New. Can be not empty - if, for example we need to add record not from Trigger.new as a parameter
	 * @param mapOldObjectForExecute	Map of sObjects by Id, which will contain all of the sObjects from Trigger.Old. Can be not empty - if, for example we need to add record not from Trigger.new as a parameter
	 * @param alreadyExecutedBefore		Set of Ids of records, that have already been processed by before trigger 
	 * @param alreadyExecutedAfter		Set of Ids of records, that have already been processed by after trigger 
	 * @return							Boolean flag that indicates, if trigger execution is needed. (If the trigger did not run in this context) 
	 */
	
    public static Boolean needToRunTrigger(Set<String> setOfFields, map<Id, sObject> mapObjectForExecute, Map<Id, sObject> mapOldObjectForExecute, Set<Id> alreadyExecutedBefore, Set<Id> alreadyExecutedAfter) {
		// We need run trigger for all records for before statement, becasue there are no IDs. 
		// If there will be issue with execution update after there is some workflow, need to create some custom ID during execution of before insert
		if (trigger.isInsert || trigger.isUndelete) {

			// for each object from Trigger.New - add it to mapObjectForExecute collection
			for (sObject theObject : Trigger.new) {
				mapObjectForExecute.put(theObject.id, theObject);
			}
			// if it's after insert trigger, we do not want run update trigger after there is some workflow, which fire update trigger
			if (trigger.isAfter) {
				for (sObject theObject : trigger.new) {
					alreadyExecutedBefore.add(theObject.Id);
					alreadyExecutedAfter.add(theObject.Id);
				}
			}
		} else if (trigger.isUpdate) {
			Boolean change;
			// check for field updates for each object from trigger.new
			for (sObject theObject : trigger.new) {
				change = false;
				if (setOfFields.isEmpty()) {
					change = true;
				} else {
					// check if monitored fields were changed or not
					for (String field : setOfFields) {
						if (theObject.get(field) != trigger.oldMap.get(theObject.id).get(field)) {
							change = true;
							break;
						}
					}
				}
				// if any field was changed, we want to work with record
				if (change) {
					if (trigger.isBefore) {
						if (!alreadyExecutedBefore.contains(theObject.Id)) {
							alreadyExecutedBefore.add(theObject.Id);
							mapObjectForExecute.put(theObject.Id, theObject);
							mapOldObjectForExecute.put(theObject.id, trigger.oldMap.get(theObject.id));
						}
					} else {
						if (!alreadyExecutedAfter.contains(theObject.Id)) {
							alreadyExecutedAfter.add(theObject.Id);
							mapObjectForExecute.put(theObject.Id, theObject);
							mapOldObjectForExecute.put(theObject.id, trigger.oldMap.get(theObject.id));
						}
					}
				}
			}
		} else if (trigger.isDelete) {
			if (trigger.isBefore) {
				// fill alreadyExecutedBefore - Set of Ids, and mapOldObjectForExecute - map of id -> sObject
				for (sObject theObject : trigger.old) {
					if (!alreadyExecutedBefore.contains(theObject.Id)) {
						alreadyExecutedBefore.add(theObject.Id);
						mapOldObjectForExecute.put(theObject.id, trigger.oldMap.get(theObject.id));
					}
				}
			} else {
				// fill alreadyExecutedAfter - Set of Ids, and mapOldObjectForExecute - map of id -> sObject
				for (sObject theObject : trigger.old) {
					if (!alreadyExecutedAfter.contains(theObject.Id)) {
						alreadyExecutedAfter.add(theObject.Id);
						mapOldObjectForExecute.put(theObject.id, trigger.oldMap.get(theObject.id));
					}
				}
			}

		}
		// if there are not records for execute, we do not need run trigger
		if (mapObjectForExecute.isEmpty() && mapOldObjectForExecute.isEmpty()) {
            if(trigger.isDelete)
                System.debug('Delete Trigger FALSE');
			system.debug(logginglevel.error, 'mapObjectForExecute1: ' + mapObjectForExecute);
			system.debug(logginglevel.error, 'mapOldObjectForExecute1: ' + mapOldObjectForExecute);
			return false;
		}
        if(trigger.isDelete)
            System.debug('Delete Trigger TRUE');
		return true;
	}
	
	/**
	 * @description Method returns String value from a Custom Setting by key.
	 *
	 * @param nameCustomSetting		String of the custom setting API 'Name'
	 * @param key					String of the custom settings 'Key'
	 * @return 						Returns String of the custom setting 'Value'
	 */
	/*public static String getValueByKeyFromCustomSettings(String nameCustomSetting, String key) {

		if (customSettingsOfMaps == null) {
			customSettingsOfMaps = new map<String, map<String, String>> ();
		}
		if (customSettingsOfMaps.get(nameCustomSetting) == null) {
			map<String, String> mapValues = new map<String, String> ();
			if (nameCustomSetting == 'Setting_mapOppRTtoPB') {
				list<Setting_mapOppRTtoPB__c> lstObj = Setting_mapOppRTtoPB__c.getAll().values();
				for (Setting_mapOppRTtoPB__c setting : lstObj) {
					mapValues.put(setting.Key__c, setting.Value__c);
				}
			} else if (nameCustomSetting == 'Setting_mapOppRTtoAccAssignBusinessUnit') {
				list<Setting_mapOppRTtoAccAssignBusinessUnit__c> lstObj = Setting_mapOppRTtoAccAssignBusinessUnit__c.getAll().values();
				for (Setting_mapOppRTtoAccAssignBusinessUnit__c setting : lstObj) {
					mapValues.put(setting.Key__c, setting.Value__c);
				}
			} Commented by AC June 16 2017
            
			
				// not use now
				else if (nameCustomSetting == 'Setting_mapFieldIdByNamesForLayouts') {
				list<Setting_mapFieldIdByNamesForLayouts__c> lstObj = Setting_mapFieldIdByNamesForLayouts__c.getAll().values();
				for (Setting_mapFieldIdByNamesForLayouts__c setting : lstObj) {
					mapValues.put(setting.Key__c, setting.Value__c);
				}
			
			if (mapValues.size() > 0) {
				customSettingsOfMaps.put(nameCustomSetting, mapValues);
			}
		}
		if (customSettingsOfMaps.get(nameCustomSetting) != null) {
			return customSettingsOfMaps.get(nameCustomSetting).get(key);
		} else {
			return null;
		}
	}*/

	/**
	 * @description Called to extract all field (based on param field) values from List of sObjects (based on param objects).  
	 * @param objects		List of sObjects from which we extract all field values
	 * @param field			Field of the sObject which we want to extract 
	 * @return 				Set<String> All possible field (as param) values extracted from the list of sObjects
	 **/
	public static Set<String> getFieldValues(SObject[] objects, SObjectField field) {
		return getFieldValues(objects, field.getDescribe().getName());
	}

	/**
	 * @description Called to extract all field (based on param field) values from List of sObjects (based on param objects).  
	 * @param objects		List of sObjects from which we extract all field values
	 * @param field 		Field (string) of the sObject which we want to extract 
	 * @return 				Set<String>  All possible field (as param) values extracted from  the list of sObjects
	 **/
	public static Set<String> getFieldValues(SObject[] objects, String field) {
		Set<String> result = new Set<String> ();
		if (objects != null && !objects.isEmpty()) {
			// fill result Set with extracted values:
			for (SObject o : objects) {
				result.add(String.valueOf(o.get(field)));
			}
			result.remove(null);
		}
		return result;
	}

	/**
	 * @description Get values from a picklist to the list of SelectOption.
	 * @param fieldName		SObjectField from which we will get picklist values
	 * @param firstValue 	String to add into selectOption as a first value (e.g. --None--)
	 * @return 				SelectOption list extracted from the picklist field
	 **/
	/*public static List<selectOption> getPickValues(Schema.SObjectField fieldName, String firstValue) {
		List<SelectOption> options = new List<SelectOption> (); //new list for holding all of the picklist options
		if (firstValue != null) { //if there is a first value being provided
			options.add(new selectOption(firstValue, firstValue)); //add the first option
		}
		List<Schema.PicklistEntry> picklistValues = fieldName.getDescribe().getPickListValues(); //grab the list of picklist values for the field on the sObject
		for (Schema.PicklistEntry a : picklistValues) { //for all values in the picklist list
			options.add(new SelectOption(a.getValue(), a.getLabel())); //add the value and label to our final SelectOption list
		}
		return options; //return the SelectOption list
	}*/

	/**
	 * @description Checks, if user due to their profile or Permisssion Set assignment is allowed to bypass the rules.
	 * @param userID 		User's Id.
	 * @return 				Boolean result if the current user is allowed to bypass the rules
	 
	public static Boolean isUserAllowedToPassRules(Id userID) {
		Boolean result = false;
		User currentUser = [SELECT id, ProfileId FROM User WHERE id = :userID];
		Profile currUserProfile = [SELECT Name FROM Profile WHERE id = :currentUser.ProfileId LIMIT 1];
		String userProfile = null;
		if (currUserProfile != null) {
			userProfile = currUserProfile.Name;
		}
		// check if user is allowed to pass rules based on his Profile
		Setting_AllowedUsersForFeature__c settingIntegrationUserProfiles = Setting_AllowedUsersForFeature__c.getInstance(Util_Variables.FEATURE_SETTINGS_EDIT_OLI_MPS);
		if (settingIntegrationUserProfiles != null && settingIntegrationUserProfiles.Allowed_Values__c != null) {
			List<String> listProfileNames = settingIntegrationUserProfiles.Allowed_Values__c.split(';');
			result = new Set<String> (listProfileNames).contains(userProfile);
		}
		if (!result) {
			// check if user is allowed to pass rules based on Permission Set assignment
			PermissionSet permSetPassRules = [SELECT id FROM PermissionSet WHERE Label = :Util_Variables.FEATURE_SETTINGS_EDIT_OLI_MPS LIMIT 1];
			if (permSetPassRules != null) {
				List<PermissionSetAssignment> listPermSetAssign = [SELECT id, AssigneeId FROM PermissionSetAssignment WHERE AssigneeId = :userID AND PermissionSetId = :permSetPassRules.id];
				result = new Set<String> (Util.getFieldValues(listPermSetAssign, PermissionSetAssignment.AssigneeId)).contains(userID);
			}
		}
		return result;
	}
	*/
	
	/**
	 * @description Checks, if user has Permisssion Set.
	 * @param userID 				user Id to check
	 * @param permissionSetName 	Name of the permission to check
	 * @return 						Boolean result if the user has Permisssion Set 
	 */
    /*
	public static Boolean hasUserPermissonSet(Id userID, String permissionSetName ) {
		if(cacheIfUserHasPermisionSet != null && cacheIfUserHasPermisionSet.get(userID + ';' + permissionSetName) != null) {
			return cacheIfUserHasPermisionSet.get(userID + ';' + permissionSetName);
		}
		
		Boolean result = false;
		// check if user has Permission Set
		PermissionSet permissionSet = [SELECT id FROM PermissionSet WHERE Label =: permissionSetName];
		if (permissionSet != null) {
			List<PermissionSetAssignment> listPermSetAssign = [SELECT id, AssigneeId FROM PermissionSetAssignment WHERE AssigneeId = :userID AND PermissionSetId = :permissionSet.id];
			result = new Set<String> (V2SA_Util.getFieldValues(listPermSetAssign, PermissionSetAssignment.AssigneeId)).contains(userID);
		}
		if (cacheIfUserHasPermisionSet == null) {
			cacheIfUserHasPermisionSet = new Map<String, Boolean>();
		}
		//cache value, so next time we do not need to load it from DB
		cacheIfUserHasPermisionSet.put(userID + ';' + permissionSetName, result);
		return result;
	}
*/
	

	/**
	 * @description Determines if sObject contains specific field.
	 * @param fieldName		SObjectField to find on the SObject so
	 * @param so 			SObject which may possible contains wanted field
	 * @return 				Boolean result if the SObject contains wanted field
	 **/
	public static Boolean hasSObjectField(Schema.SObjectField fieldName, SObject so) {
		return so.getSobjectType().getDescribe().fields.getMap().keySet().contains(String.valueOf(fieldName).toLowerCase());
	}

	/**
	 * @description Get objects (based on param mapNewSOById) with changed fields (based on param setFields).
	 * @param mapNewSOById		Map with new sObject values 
	 * @param mapOldSOById 		Map with old sObject values
	 * @param setFields 		Set of sObject fields which would be checked if there were changed or not
	 * @param isAnd 			Boolean value which determine if we use AND or OR logic operation between fields in setFields while comparing the change (if true  AND, if  false - OR)
	 * @param resultMap 		Result Map with sObjects NOTE: We can't create method which can return type of the object based on param,therefore we are using ability to send variable by pointer
	 * @return 					Boolean result if the resultMap is not empty i.e. if sObject fields were changed or not
	 **/
	 public static Boolean extractObjectsWithChangedFields(Map<Id, sObject> mapNewSOById, Map<Id, sObject> mapOldSOById, Set<Schema.SObjectField> setFields, Boolean isAnd, Map<Id, sObject> resultMap) {
		for (sObject tempSO : mapNewSOById.values()) {
			// counter to save number of changed fields
			Integer countDiff = 0;
			for (Schema.SObjectField tempSField : setFields) {
				if (hasSObjectField(tempSField, tempSO)) {
					// if field  is changed - increment counter
					if (tempSO.get(tempSField) != mapOldSOById.get(tempSO.id).get(tempSField)) {
						countDiff++;
					}
				}
			}
			// if it should be AND operation  and counter equals to number of size of set with fields - put object to result map
			if (isAnd) {
				if (countDiff == setFields.size()) {
					resultMap.put(tempSO.id, tempSO);
				}
			// if it should be OR operation  and counter is greater then 0 - put object to result map
			} else if (countDiff != 0) {
				resultMap.put(tempSO.id, tempSO);
			}
		}
		
		if (!resultMap.isEmpty()) {
			return true;
		} else {
			return false;
		}
	}

	/**
	 * @description A method to convert the map (keys will be values, values will be keys) and to put converted map into original map
	 * @param inMap 	1 level nested map
	 * @return 			Returns converted map
	 **/
	 /*public static Map<String, Set<String>> convertToSymmetricMap(Map<String, Set<String>> inMap) {
		Map<String, Set<String>> result = new Map<String, Set<String>> ();
		for (String key : inMap.keySet()) {
			for (String value : inMap.get(key)) {
				Set<String> tempSet = new Set<String> ();
				if (!result.containsKey(value)) {
					tempSet.add(key);
				} else {
					tempSet = result.get(value);
					tempSet.add(key);
				}
				result.put(value, tempSet);
			}
		}
		result.putAll(inMap);
		return result;
	}*/
	
    /**
     *	@description				Evaluate simple boolean expression, e.g. T && F, FF || T
     *
     *	@param		String			Boolean expression in string [T && (F || T)]
     *	@return		Boolean			Returns result of parsed expression
     */
    /*private static Boolean evaluateSimpleBooleanExpression(String expr) {
    	Boolean bool1;
    	Boolean bool2;
    	Boolean result;
    	
    	String boolStr1 = expr.substring(0, 1);
		String op = expr.substring(1, 3);
		String boolStr2 = expr.substring(3, 4);
		
		if (boolStr1 == 'T') bool1 = true;
		else bool1 = false;
		if (boolStr2 == 'T') bool2 = true;
		else bool2 = false;
		
		if (op == '&&') {
			result = bool1 && bool2;
		} else if (op == '||') {
			result = bool1 || bool2;
		}
		
		return result;
    }*/
    
    /**
     *	@description				Parse boolean expression in string format
     *
     *	@param		String			Boolean expression in string [T && (F || T)]
     *	@return		Boolean			Returns result of parsed expression
     */
    /*public static Boolean parseBooleanExpression(String expr) {
    	expr = expr.replace(' ', '');
    	String exprTmp = '';
    	Boolean result;
    	Integer indexStartBracket = 0;
    	Integer indexEndBracket = 0;
    	
    	if (expr.contains('(') && expr.contains(')')) {
    		indexStartBracket = expr.lastIndexOf('(');
    		exprTmp = expr.substring(indexStartBracket + 1, expr.length());
    		indexEndBracket = expr.indexOf(')', indexStartBracket);
    		exprTmp = exprTmp.substring(0, exprTmp.indexOf(')'));
    		
    		result = V2SA_Util.evaluateSimpleBooleanExpression(exprTmp);
    		
    		if (result == true) {
    			exprTmp = 'T';
    		} else {
    			exprTmp = 'F';
    		}

    		exprTmp = expr.substring(0, indexStartBracket) + exprTmp + expr.substring(indexEndBracket + 1, expr.length());
    		expr = exprTmp;
    		
    		if (expr.length() == 1) {
    			return result;
    		} else {
    			return parseBooleanExpression(expr);
    		}
    	} else {
    		result = evaluateSimpleBooleanExpression(expr);
    		
    		if (result == true) {
    			exprTmp = 'T';
    		} else {
    			exprTmp = 'F';
    		}
    		
    		exprTmp += expr.substring(4, expr.length());
    		expr = exprTmp;
    		
    		if (expr.length() == 1) {
    			return result;
    		} else {
    			return parseBooleanExpression(expr);
    		}
    	}
    	
    	return false;
    }*/
    
    /**
     *	@description				Get public group ID
     *
     *	@param		String			Name of the public group
     *	@return		Id				Public Group Id
     */
    /*
    public static ID getPublicGroupId(String groupName) {
    	return [SELECT Id FROM Group WHERE Name = :groupName].Id;
    }
*/
    
    /**
     *	@description				Get document folder ID
     *
     *	@param		String			Name of the Folder
     *	@return		Id				Folder Id
     */
    /*
    public static ID getFolderId(String folderName) {
    	return [SELECT Id FROM Folder WHERE Name = :folderName].Id;
    }
*/      
}