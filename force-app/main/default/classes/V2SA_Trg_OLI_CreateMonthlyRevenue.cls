/**
 * @version 0.0.0
 * @description Creates Monthly Revenue records for each month covered by the Flight Start and End Dates for each Opportunity Line Item.
 **/
public without sharing class V2SA_Trg_OLI_CreateMonthlyRevenue {

	// Map to store PricebookEntries with additionally  selected fields (they are not visible from data got from trigger)
	private Map<Id, PricebookEntry> mapPricebookEntryById = new Map<Id, PricebookEntry> ();
	
	/**
	 * @description Inserts new Monthly_Revenue__c objects for all OLIs after OLIs insertion
	 * @param mapNewOLIsById Map<Id, OpportunityLineItem> Map of inserted OpportunityLineItems
	 */
	public void insertMonthlyRevenue(Map<Id, OpportunityLineItem> mapNewOLIsById) {
		mapPricebookEntryById = getAlreadyExistedOLIsAsMap(mapNewOLIsById);
		// generates Monthly Revenues for OLIs
		Map<Id, List<Monthly_Revenue__c>> mapListMonRevByOLIId = generMonthlyRevenue(mapNewOLIsById);
		//make correction of Monthly_Amount__c and get all created Monthly Revenues as one list
		List<Monthly_Revenue__c> listMonthRevToInsert = correctMonthAmountForLastMonth(mapListMonRevByOLIId, mapNewOLIsById);
		// put records into database
		insertSobjects(listMonthRevToInsert);
	}
	
	/**
	* @description Method which check for which Opportunity Line Items ware start and end date changed. 
	* 			   For these items code will delete old Montlhy revenues and create new one.
	*				 
	* @param mapNewOLIsById Map<Id, OpportunityLineItem> Map of new values of OpportunityLineItems
	* @param mapNewOLIsById Map<Id, OpportunityLineItem> Map of old values of OpportunityLineItems
	*/
	public void regenerateMonthlyRevenue(Map<Id, OpportunityLineItem> mapNewOLIsById, Map<Id, OpportunityLineItem> mapOldOLIsById) {
		Set<Schema.SObjectField> setFieldToCheck = new Set<Schema.SObjectField> {
			OpportunityLineItem.Flight_Start_Date__c,
			OpportunityLineItem.Flight_End_Date__c,
			OpportunityLineItem.Total_Budget__c
		};
		// get OpportunityLineItem whre Start and End date were changed
		Map<Id, OpportunityLineItem> mapOLIsByIdWhereDateChanged = new Map<Id, OpportunityLineItem> ();
		V2SA_Util.extractObjectsWithChangedFields(mapNewOLIsById, mapOldOLIsById, setFieldToCheck, false, mapOLIsByIdWhereDateChanged);
		
		// delete old mothly revenues
		deleteMonthlyRevenues(mapOLIsByIdWhereDateChanged);
		// create new mothly revenues
		insertMonthlyRevenue(mapOLIsByIdWhereDateChanged);
	}

	/**
	 * @description Creates a list of Monthly_Revenue__c for each OLI for each month
	 * @param mapNewOLIsById Map<Id, OpportunityLineItem> Map of inserted OpportunityLineItems
	 * @return Map<Id, List<Monthly_Revenue__c>> Map list of Monthly_Revenue__c by OpportunityLineItemId
	 **/
	private Map<Id, List<Monthly_Revenue__c>> generMonthlyRevenue(Map<Id, OpportunityLineItem> mapNewOLIsById) {
		Map<Id, List<Monthly_Revenue__c>> mapResultListMonthRevByOLIId = new Map<Id, List<Monthly_Revenue__c>> ();
		List<List<Monthly_Revenue__c>> listListResultMonthRev = new List<List<Monthly_Revenue__c>> ();

		// creates List of Monthly_Revenue__c for each OLI
		for (OpportunityLineItem tempOLI : mapNewOLIsById.values()) {
			List<Monthly_Revenue__c> listMonthRevForOLI = createMonthRevForOLI(tempOLI);
			listListResultMonthRev.add(listMonthRevForOLI);
		}

		//fill map List of Monthly_Revenue__c by OLI id
		for (List<Monthly_Revenue__c> tempListMonthRev : listListResultMonthRev) {
			if (!tempListMonthRev.isEmpty()) {
				mapResultListMonthRevByOLIId.put(tempListMonthRev.get(0).Opportunity_Product_ID__c, tempListMonthRev);
			}

		}
		return mapResultListMonthRevByOLIId;
	}

	/**
	 * @description Creates list of Monthly_Revenue__c for OpportunityLineItem (based on param)
	 * @param OLI OpportunityLineItem OLO for which list of Monthly_Revenue__c should be created
	 * @return List<Monthly_Revenue__c> Created list of  Monthly_Revenue__c
	 */
	private List<Monthly_Revenue__c> createMonthRevForOLI(OpportunityLineItem OLI) {
		List<Monthly_Revenue__c> listMontRevForOLI = new List<Monthly_Revenue__c> ();
		
		// if there are no dates, we don't know for how long we need create monthly revenues
		if(OLI.Flight_Start_Date__c == null || OLI.Flight_End_Date__c == null) {
			return listMontRevForOLI;
		}
		
		//number of days between End date and Start date
		Double daysDiff = OLI.Flight_Start_Date__c.daysBetween(OLI.Flight_End_Date__c) + 1;
		// valuef of amount per day
		Double amountPerDay = OLI.TotalPrice / daysDiff;

		Date tempCurrentDate = Date.valueOf(OLI.Flight_Start_Date__c);
		Date endDate = Date.valueOf(OLI.Flight_End_Date__c);

		// while current date is less or equals End date
		while (tempCurrentDate <= endDate) {
			Integer numberOfDays = 0;
			Monthly_Revenue__c tempMonRev = new Monthly_Revenue__c();

			//if current month equals month of End date month
			if (tempCurrentDate.year() == endDate.year() && tempCurrentDate.month() == endDate.month()) {
				//calculates number of days between End date and Current date
				numberOfDays = tempCurrentDate.daysBetween(endDate);
			} else {
				// if current month is less then End date month
				// calculates number of days between End of month of Current date and Current date
				numberOfDays = tempCurrentDate.daysBetween(goToEndOfMonth(tempCurrentDate));
			}
			// increment number of days
			numberOfDays++ ;
			// calculates Monthly_Amount__c for current month
			tempMonRev.Monthly_Amount__c = ((Decimal)(amountPerDay * numberOfDays)).setScale(2);
			// defines first day of month 
			tempMonRev.Month__c = tempCurrentDate.toStartOfMonth();
			tempMonRev.Opportunity_Product_ID__c = OLI.Id;
            tempMonRev.Opportunity_Product__c = OLI.Id;
			tempMonRev.Opportunity__c = OLI.OpportunityId;
			// ProductId can be taken only from Related to OLI PricebookEntry
			tempMonRev.Product__c = mapPricebookEntryById.get(OLI.PricebookEntryId).Product2Id;
            

			listMontRevForOLI.add(tempMonRev);

			// current date becomes as the first day of the next month
			tempCurrentDate = goToStartOfNextMonth(tempCurrentDate);
		}
		return listMontRevForOLI;
	}

	/**
	 * @description Move to the end of month
	 * @param dt Date Date from which should we go to the end of month
	 * @return Date The end of the month
	 */
	private Date goToEndOfMonth(Date dt) {
		return dt.addMonths(1).toStartOfMonth().addDays(- 1);
	}

	/**
	 * @description Move to the first day of next month
	 * @param dt Date Date from which should we go to the first day of next month
	 * @return Date The first day of next month
	 */
	private Date goToStartOfNextMonth(Date dt) {
		return dt.addMonths(1).toStartOfMonth();
	}

	/**
	 * @description Inserts list of sObjects
	 * @param listSObject List<sObject> List to insert
	 */
	private void insertSobjects(List<sObject> listSObject) {
		if (!listSObject.isEmpty()) {
			insert listSObject;
		}
	}

	/**
	 * @description We should make correction of Monthly_Amount__c of the last month of the list of Monthly_Revenue__c.
	  Calculates difference for correction as difference between TotalPrice of OLI and sum of all Monthly_Amount__c
	 * @param listMonthRevToCheck List<Monthly_Revenue__c> List of Monthly_Revenue__c which should be checked
	 * @param OLI OpportunityLineItem OLI for which list of Monthly_Revenue__c  is created (param listMonthRevToCheck)
	 * @return Double Value of correction should be added to the last Monthly_Revenue__c
	 */
	private Double getCorrectValueOfMonthAmountForLastMonth(List<Monthly_Revenue__c> listMonthRevToCheck, OpportunityLineItem OLI) {
		Double sumOfMonthAmount = 0;
		/*for (Monthly_Revenue__c tempMonthRev : listMonthRevToCheck) {
			sumOfMonthAmount += tempMonthRev.Monthly_Amount__c;
		}
		return OLI.TotalPrice - sumOfMonthAmount;
		*/
		for(Integer i = 0; i < listMonthRevToCheck.size() - 1; i++) {
			sumOfMonthAmount += listMonthRevToCheck[i].Monthly_Amount__c;
		}
		return OLI.TotalPrice - sumOfMonthAmount;
	}

	/**
	 * @description Selects PricebookEntries related to OLIs got from trigger records in order to select additional fields
	 * @param mapNewOLIsById Map<Id, OpportunityLineItem> Map with OLIs 
	 * @return Map<Id, PricebookEntry> Map of selected PricebookEntries
	 */
	private Map<Id, PricebookEntry> getAlreadyExistedOLIsAsMap(Map<Id, OpportunityLineItem> mapNewOLIsById) {
		Set<String> setPBEIds = V2SA_Util.getFieldValues(mapNewOLIsById.values(), OpportunityLineItem.PricebookEntryId);
		return new Map<Id, PricebookEntry> ([SELECT Id, Product2Id FROM PricebookEntry WHERE Id IN :setPBEIds]);
	}

	/**
	 * @description Makes correction for last Monthly_Revenue__c (ordered by month) related to OLI
	 * @param mapListMonRevByOLIId Map<Id, List<Monthly_Revenue__c>> Map with list of Monthly_Revenue__c related by OLI id 
	 * @param mapNewOLIsById Map<Id, OpportunityLineItem> Map of OLIs
	 * @return List<Monthly_Revenue__c> Corrected list of OLI which should be updated
	 */
	private List<Monthly_Revenue__c> correctMonthAmountForLastMonth(Map<Id, List<Monthly_Revenue__c>> mapListMonRevByOLIId, Map<Id, OpportunityLineItem> mapNewOLIsById) {
		List<Monthly_Revenue__c> listMonthRevResult = new List<Monthly_Revenue__c> ();
		for (Id tempOLIId : mapListMonRevByOLIId.keySet()) {
			List<Monthly_Revenue__c> listMonthRev = mapListMonRevByOLIId.get(tempOLIId);
			OpportunityLineItem OLI = mapNewOLIsById.get(tempOLIId);
			// defines last month 
			Integer lastIndexOfList = listMonthRev.size() - 1;
			// make correction
			//listMonthRev.get(lastIndexOfList).Monthly_Amount__c += getCorrectValueOfMonthAmountForLastMonth(listMonthRev, OLI);
			listMonthRev.get(lastIndexOfList).Monthly_Amount__c = getCorrectValueOfMonthAmountForLastMonth(listMonthRev, OLI);
			listMonthRevResult.addAll(listMonthRev);
		}
		return listMonthRevResult;
	}
	
	/**
	* @description Delete all mothly revenues for Opportunity line items
	* @param	mapOLIsById	Map<Id, OpportunityLineItem> Map of opportunity Line items, for which code will delete mothly revenues
	*/
	public void deleteMonthlyRevenues(Map<Id, OpportunityLineItem> mapOLIsById){
		Set<String> setOLIIds = V2SA_Util.getFieldValues(mapOLIsById.values(), OpportunityLineItem.Id);
		delete [SELECT Id FROM Monthly_Revenue__c WHERE Opportunity_Product_ID__c IN :setOLIIds];
	}
}