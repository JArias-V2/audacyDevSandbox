public without sharing class V2SA_StringUtils {
	
	/**
	 * @description Splits string to set of strings by some delimiter string
	 * @param String inputString 
	 * @param String delimiter 
	 */
	public static set<String> splitStringToSet(String inputString, String delimiter){
		set<String> setStrings = new set<String>();
		if(inputString == null || inputString.length() == 0){
			return setStrings;
		}
		while(inputString.length() > 0) {
			if(inputString.indexOf(delimiter) > 0){
				setStrings.add(inputString.substring(0, inputString.indexOf(delimiter)));
				inputString = inputString.substring(inputString.indexOf(delimiter)+1);
			}else{
				setStrings.add(inputString);
				inputString = '';
			}
		}
		return setStrings;
	}
    
}