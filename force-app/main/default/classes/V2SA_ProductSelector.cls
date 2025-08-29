///2015-Aug-28 v2analyst@v2sa.com - commented out - this method is not in use at the moment
/// 2015-Dec-07 Pavol Pilc - adding a parameter (searchPrd) to the invocation of this method "findListPBEsBasedOnFilters".
/**
 * @author v2analyst@v2sa.com
 * @description Extension for V2SA_StationLineItemSelector
*/
public virtual class V2SA_ProductSelector {
	private static final String ALL_SELECT_OPTION = V2SA_Util_Variables.DEFAULT_SELECT_OPTION_FOR_SEARCH_FILTER;
	private static final Integer NUMBER_OF_RECORDS_LIMIT = V2SA_Util_Variables.LIMIT_FOR_NUMBER_OF_PRODUCTS_DISPLAYED;
	public Opportunity theOpp { get; set; }
	public List<SelectOption> listMarketSO { get; set; }
	public String selectedMarket { get; set; }
	public List<SelectOption> listStationSO { get; set; }
	public String selectedStation { get; set; }
	public List<SelectOption> listProductFamilySO { get; set; }
	public String selectedProductFamily { get; set; }
	public List<PricebookEntry> listPBEToDisplay { get; set; }
	public String searchPrd { get; set; }
	public List<OLIROw> listOLIRowsToDisplay { get; set; }
	public Integer selectedRowNumber { get; set; }
	public Boolean refreshPage { get; set; }
	public List<Pricebook2> listActivePBs { get; set; }
	public Boolean displayProductFamilySelector { get; set; }
	private ApexPages.StandardController stdctrl;
	private Pricebook2 theBook;
	private List<OpportunityLineItem> listOLIsToDelete = new List<OpportunityLineItem> ();
	private List<PricebookEntry> listProductEntries{ get; set; }
	
	public String stringFailedIndexRows {get;set;}
	public User currentUser {get;set;}
	public Set<String> setUserMarkets {get;set;}
	public enum FieldToSort {
        LABEL, VALUE
    }
	/**
	 * @description Constructor
	 * @param controller 
	 */
	public V2SA_ProductSelector(ApexPages.StandardController controller) {
		stdctrl = controller;
		init(stdctrl);
		
	}

	/**
	 * @description Initilization objects and variables
	 * @param controller 
	 */
	private void init(ApexPages.StandardController controller) {
		currentUser = [SELECT Id,
							  Markets__c 
						 FROM User 
						WHERE Id = :UserInfo.getUserId()];
		setUserMarkets = V2SA_StringUtils.splitStringToSet(currentUser.Markets__c, ';');
		displayProductFamilySelector = true;
		String oppId;
		PageReference link;
		if (ApexPages.currentPage().getParameters().get('id') != null) {
			oppId = ApexPages.currentPage().getParameters().get('id');
		}
		else {
			oppId = controller.getRecord().Id;
		}

		theOpp = [SELECT Id, Pricebook2Id, Pricebook2.Name FROM Opportunity WHERE Id = :oppId LIMIT 1];

		// Check if Opp has a pricebook associated yet
		if (theOpp.Pricebook2Id == null) {
			listActivePBs = [SELECT Id, Name FROM Pricebook2 WHERE isActive = true LIMIT 2];
			if (listActivePBs.isEmpty()) {
				ApexPages.addmessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Price Book related to this opportunity is not Active. Please contact your administrator.'));
				displayProductFamilySelector = false; //will not allow to display Product Selector
				return;

			}
			theBook = listActivePBs.get(0);
		}
		else {
			theBook = theOpp.Pricebook2;
		}
		listProductEntries =  [SELECT Product2Id,  Product2.name, Product2.Market__c, Product2.IsActive
								 FROM PriceBookEntry 
								WHERE Pricebook2Id = :theBook.id
							 ORDER BY Product2.Family,
							 		  Product2.name];
		fillSelectOptionLists();
		listPBEToDisplay = findListPBEsBasedOnFilters(selectedMarket, selectedStation, selectedProductFamily, searchPrd);
		system.debug(logginglevel.error, 'list products: ' + theBook.id);
		system.debug(logginglevel.error, 'list products: ' + listProductEntries);
	}
	
	/**
	 * @description Selects PriceebookEntries based on search filters
	 * @return PageReference 
	 */
	public PageReference selectPBEToDisplay() {
		listPBEToDisplay = findListPBEsBasedOnFilters(selectedMarket, selectedStation, selectedProductFamily, searchPrd);
		return null;
	}

	/**
	 * @description Selects PriceebookEntries based on search filters and update Station SelectOptions list
	 * @return PageReference 
	 */
	public PageReference selectStationsListAndPBE() {
		listStationSO = convertListToSelectOption(getListOfStations(selectedMarket), 'Call_Letters__c', 'Call_Letters__c', true);
		selectedStation = listStationSO.get(0).getValue();		
		listPBEToDisplay = findListPBEsBasedOnFilters(selectedMarket, selectedStation, selectedProductFamily, searchPrd);
		return null;
	}

	/**
	 * @description Selects PriceebookEntries based on search filters (including name of Product)
	 * @return PageReference 
	 */
	public PageReference findPBEByPrdName() {
		listPBEToDisplay = findListPBEsBasedOnFilters(selectedMarket, selectedStation, selectedProductFamily, searchPrd);
		return null;
	}

	/**
	 * @description Removes selected element from listOLIsToDisplay list
	 * @return PageReference 
	 */
	public PageReference removeOLIFromList() {
		OpportunityLineItem OLIToDelete = convertListOLIRowToListOLI(listOLIRowsToDisplay).get(selectedRowNumber);
		listOLIsToDelete.add(OLIToDelete);
		listOLIRowsToDisplay.remove(selectedRowNumber);
		return null;
	}
	/**
	 * @description Adds selcted Product to OLI list
	 * @return PageReference 
	 */
	public PageReference addtoOLIList() {
		PricebookEntry selectedPBE = listPBEToDisplay.get(selectedRowNumber);
		OpportunityLineItem newOLI = new OpportunityLineItem(OpportunityId = theOpp.Id, PriceBookEntryId = selectedPBE.id, Quantity = 1,
		                                                     PriceBookEntry = selectedPBE);
		List<SelectOption> allRevCodes = new List<SelectOption> ();
        Schema.DescribeFieldResult fieldDescription = OpportunityLineItem.Revenue_Code__c.getDescribe();
        List<Schema.PicklistEntry> entries = fieldDescription.getPicklistValues();
		for (Schema.PicklistEntry entry : entries) {
            allRevCodes.add(new SelectOption(entry.getValue(),entry.getValue()));
        }
        OLIRow tempOLIRow = new OLIRow(newOLI, this);
        tempOLIRow.listRevCodes = allRevCodes;
		listOLIRowsToDisplay.add(tempOLIRow);
		return null;
	}

	/**
	 * @description  CLones selected OpportunityLineItem and add it 
	 * @return PageReference 
	 */
	public PageReference cloneOLI() {
		// system.debug(logginglevel.error, listOLIRowsToDisplay.get(selectedRowNumber));
		OpportunityLineItem OLIToClone = convertListOLIRowToListOLI(listOLIRowsToDisplay).get(selectedRowNumber);
		
		if (!OLIToClone.PriceBookEntry.Product2.IsActive || !OLIToClone.PriceBookEntry.IsActive) {
			ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'You can not clone InActive Product.'));
		} else {
			OpportunityLineItem tempOLI = OLIToClone.clone();
			tempOLI.TotalPrice = null;//both UnitPrice and TotalPrice fields cannot be filled
			List<SelectOption> allRevCodes = new List<SelectOption> ();
            Schema.DescribeFieldResult fieldDescription = OpportunityLineItem.Revenue_Code__c.getDescribe();
            List<Schema.PicklistEntry> entries = fieldDescription.getPicklistValues();
			for (Schema.PicklistEntry entry : entries) {
            	allRevCodes.add(new SelectOption(entry.getValue(),entry.getValue()));
            }
            OLIRow tempOLIRow = new OLIRow(tempOLI, this);
            tempOLIRow.listRevCodes = allRevCodes;
			listOLIRowsToDisplay.add(tempOLIRow);

		}
		return null;
	}
	/**
	 * @description Cancels all changes and refreshes page 
	 * @return PageReference 
	 */
	public PageReference cancel() {
		clearLists();
		init(stdctrl);
		return null;
	}

	/** 2015-Aug-28 v2analyst@v2sa.com - commented out - this method is not in use at the moment
	 * @description 
	 * @return PageReference 
	 
	  public PageReference selectPricebook() {
	  // This simply returns a PageReference to the standard Pricebook selection screen
	  // Note that is uses retURL parameter to make sure the user is sent back after they choose
	  PageReference ref = new PageReference('/oppitm/choosepricebook.jsp');
	  ref.getParameters().put('id', theOpp.Id);
	  ref.getParameters().put('retURL', '/apex/V2SA_ProductSelector?id=' + theOpp.Id);
	  return ref;
	  }*/

	/**
	 * @description Performs insert new created OLIs, update already existed OLIs and  delete set to remove OLIs
	 * @return PageReference 
	 */
	public PageReference saveOLIs() {
		try {
			if (!checkFields(listOLIRowsToDisplay)) {
				upsert convertListOLIRowToListOLI(listOLIRowsToDisplay);
				delete getOLIsToDelete();
				String product = 'Product';
				if (listOLIRowsToDisplay.size() > 1) {
					product += 's';
				}
				ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, product + ' have been saved.'));
				refreshPage = true;
			}
		}
		catch(DmlException ex) {
			String errorMsg;
			stringFailedIndexRows = '';
			system.debug(logginglevel.error, ex.getMessage());
			for(Integer i = 0; i < ex.getNumDml(); i++){
				system.debug(logginglevel.error, ex.getDmlIndex(i));
				stringFailedIndexRows = stringFailedIndexRows + string.valueOf(ex.getDmlIndex(i)) +',';
				if(ex.getDmlMessage(i).contains('Flight End Date cannot be earlier than Flight Start Date.')){
					errorMsg = ' Flight End Date cannot be earlier than Flight Start Date. Please adjust the dates highlighted below.';
				}else{
					errorMsg = ex.getDmlMessage(i);
				}
				ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, errorMsg));
			}
			if(ex.getMessage().contains('Flight End Date cannot be earlier than Flight Start Date.')){
				system.debug(logginglevel.error, stringFailedIndexRows);
				
			}else{
				errorMsg = ex.getMessage();
			}
		}
		return null;
	}

	/**
	 * @description Fills filter lists
	 */
	private void fillSelectOptionLists() {
		if(setUserMarkets != null && setUserMarkets.contains('All Markets')){
			listMarketSO = convertListToSelectOption([SELECT Id, Name FROM Market__c ORDER BY Name ASC], 'Id', 'Name', true);
		}else{
			listMarketSO = convertListToSelectOption([SELECT Id, Name FROM Market__c WHERE Name IN :setUserMarkets ORDER BY Name ASC], 'Id', 'Name', setUserMarkets.size() == 0 ? false : true);
		}
		if(listMarketSO.size() > 0){
			selectedMarket = listMarketSO.get(0).getValue();
			listStationSO = convertListToSelectOption(getListOfStations(selectedMarket), 'Call_Letters__c', 'Call_Letters__c', true);
			selectedStation = listStationSO.get(0).getValue();
		}else{
			selectedMarket = '';
			selectedStation = '';
		}
		listProductFamilySO = getListSOForProductFamily();
		selectedProductFamily = listProductFamilySO.get(0).getValue();
		listOLIRowsToDisplay = convertListOLIToListOLIRow(findOLIs());
	}

	/**
	 * @description Selects Stations based on parameter marletId
	 * @param merkerId String Id of Market 
	 * @return List<Station__c> selected list of Stations
	 */
	private List<Station__c> getListOfStations(String marketId) {
		Set<String> setAvailableMarkets = new Set<String>();
		for(SelectOption marketSO : listMarketSO){
			setAvailableMarkets.add(marketSO.getValue());
		}
		String 	query = 'SELECT ';
				query += 'Id, ';
				query += 'Name, ';
				query += 'Call_Letters__c ';
				query += 'FROM Station__c';
		if (marketId != ALL_SELECT_OPTION) {
			query += ' WHERE Market__c=\'' + marketId + '\'';
		}else{
			query += ' WHERE Market__c IN :setAvailableMarkets';
		}
		return(List<Station__c>) Database.query(query); 
	}
	

	/**
	 * @description Converts list of sObjects to list of SelectOption
	 * @param inDataList  List<sObject> List to convert
	 * @return SelectOption[] converted List of sObjects 
	 */
	private List<SelectOption> convertListToSelectOption(List<sObject> inDataList, String nameIdField, String nameValueField, Boolean addAllOption) {
		List<SelectOption> result = new List<SelectOption> ();
		if (inDataList != null) {
			if(addAllOption){
				result = addAllOption(result);
			}
			// converts list of sObject types to the list of SelectOptions
			for (sObject tempsObject : inDataList) {
				String idField = String.valueOf(tempsObject.get(nameIdField));
				String nameField = String.valueOf(tempsObject.get(nameValueField));
				if(idField != null){
					result.add(new SelectOption(idField, nameField));
				}
			}
		}
		return result;
	}

	/**
	 * @description Add ALL_SELECT_OPTION option to list of SelectOptions
	 * @param listSO List to which all option should be added
	 * @return List<SelectOption> result list
	 */
	private List<SelectOption> addAllOption(List<SelectOption> listSO) {
		listSO.add(new SelectOption(ALL_SELECT_OPTION, ALL_SELECT_OPTION));
		return listSO;
	}

	/**
	 * @description Fill list of SelectOptions for Product family
	 * @return List<SelectOption> generated list
	 */
	private List<SelectOption> getListSOForProductFamily() {
		List<SelectOption> result = new List<SelectOption> ();
		result = addAllOption(result);
		List<Schema.PicklistEntry> prdFamilyValues = Product2.Family.getDescribe().getPicklistValues();
		for (Schema.PicklistEntry pickListEntryValue : prdFamilyValues) {
			result.add(new SelectOption(pickListEntryValue.getValue(), pickListEntryValue.getLabel()));
		}
		return result;
	}

	/**
	 * @description Finds desired PricebookEntries based on params
	 * @param market String If id of Market__c is specified
	 * @param station String If id of Station is specified
	 * @param productFamily String If value of Product Family is specified
	 * @param partOfName String If Name or Part of name is specified
	 * @return List<PricebookEntry> Found list
	 */
	private List<PricebookEntry> findListPBEsBasedOnFilters(String market, String station, String productFamily, String partOfName) {
		market = market==null ? '' : market;
		station = station==null ? '' : station;
		productFamily = productFamily==null ? '' : productFamily;
		String 	query = 'SELECT ';
				query += 'Id, ';
				query += 'Product2.Name, ';
				query += 'Product2.Market__c, ';
				query += 'Product2.Station__c, ';
				query += 'Product2.Station__r.Call_Letters__c, ';
				query += 'Product2.Market__r.Name, ';
				query += 'Product2.Station__r.Name, ';
				query += 'Product2.Family, ';
				query += 'PricebookEntry.UnitPrice, ';
				query += 'PriceBookEntry.isActive, ';
				query += 'PriceBookEntry.Product2.isActive ';
				query += ' FROM  PricebookEntry ';

		String filters = ' WHERE IsActive=true AND Pricebook2Id=\'' + theBook.id + '\'';
		String intro = ' AND ';
		if (partOfName != null) {
			filters += intro + 'Product2.Name LIKE \'%' + String.escapeSingleQuotes(partOfName.escapeJava()) + '%\'';
		}
		if (market != ALL_SELECT_OPTION) {
			filters += intro + 'Product2.Market__c=\'' + market + '\'';
		}else if (setUserMarkets.size() > 0 && !setUserMarkets.contains('All Markets')){
			filters += intro + 'Product2.Market__r.Name IN :setUserMarkets ';
		}
		
		if (station != ALL_SELECT_OPTION) {
			//filters += intro + 'Product2.Station__c=\'' + station + '\''; 
			filters += intro + 'Product2.Station__r.Call_Letters__c=\'' + station + '\'';
		}
		if (productFamily != ALL_SELECT_OPTION) {
			filters += intro + 'Product2.Family=\'' + productFamily + '\'';
		}
		query += filters;
		system.debug(logginglevel.error, query);
		Integer numOfRecords = getCountOfRecords(Schema.PricebookEntry.getSObjectType(), filters);

		if (numOfRecords > NUMBER_OF_RECORDS_LIMIT) {
			ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.WARNING, 'You reached limit to display. Use more restrictive filters.'));
		}
		query += ' ORDER BY Product2.Name LIMIT ' + NUMBER_OF_RECORDS_LIMIT;
		List<PricebookEntry> result = (List<PricebookEntry>) Database.query(query);
		return result;
		
	}

	/**
	 * @description Selects OLI related to current Opportunity
	 * @return List<OpportunityLineItem>  selected list of OLIs
	 */
	private List<OpportunityLineItem> findOLIs() {
		List<OpportunityLineItem> result = new List<OpportunityLineItem> ();
		String 	query = 'SELECT ';
				query += 'Id, ';
				query += 'PriceBookEntry.Product2.Name, ';
				query += 'PriceBookEntry.isActive, ';
				query += 'PriceBookEntry.Product2.isActive, ';
				query += 'Revenue_Code__c, ';
				query += 'Flight_Start_Date__c, ';
				query += 'Flight_End_Date__c, ';
				query += 'Quantity, ';
				query += 'OpportunityId, ';
				query += 'TotalPrice, ';
				query += 'Description, ';
				query += 'Total_Budget__c, ';
				query += 'UnitPrice, ';
				query += 'Discount, ';
				query += 'PriceBookEntry.Product2.Market__c ';
				query += 'FROM OpportunityLineItem ';
		String filters = ' WHERE OpportunityId = \'' + theOpp.id + '\'';
		query += filters;
		query += ' ORDER BY PriceBookEntry.Product2.Name LIMIT ' + NUMBER_OF_RECORDS_LIMIT;
		result = Database.query(query);
		
		return result;
	}

	/**
	 * @description Removes from listOLIsToDelete OLI  which doesn't have specified id
	 * @return List<OpportunityLineItem> list only with OLIs with determined id
	 */
	private List<OpportunityLineItem> getOLIsToDelete() {
		List<OpportunityLineItem> result = new List<OpportunityLineItem> ();
		for (OpportunityLineItem tempOLI : listOLIsToDelete) {
			if (tempOLI.id != null) {
				result.add(tempOLI);
			}
		}
		return result;
	}

	/**
	 * @description Gets number of records from object with search filters
	 * @param sType Schema.sObjectType Object from which records would be counted
	 * @param filters String Filters to search
	 * @return Integer Number of records
	 */
	private Integer getCountOfRecords(Schema.sObjectType sType, String filters) {
		String query = 'SELECT COUNT(Id) recordsCount FROM ' + sType + filters;
		system.debug(logginglevel.error, query);
		List<AggregateResult> aggResult = Database.query(query);
		return Integer.valueOf(aggResult.get(0).get('recordsCount'));
	}

	/**
	 * @description Clears listOLIsToDelete 
	 */
	private void clearLists() {
		listOLIsToDelete.clear();
	}

	/**
	 * @description Converts list of OLIs to list of OLIRow
	 * @param listOli List<OpportunityLineItem> List to convert
	 * @return List<OLIRow> converted list
	 */
	private List<OLIRow> convertListOLIToListOLIRow(List<OpportunityLineItem> listOli) {
		List<OLIRow> result = new List<OLIRow> ();
		for (OpportunityLineItem tempOli : listOli) {
			result.add(new OLIRow(tempOli, this));
		}
		return result;
	}

	/**
	 * @description Converts list of OLIRow to list of OLIs
	 * @param listOLIRow List<OLIRow> List to convert
	 * @return List<OpportunityLineItem> Converted list
	 */
	private List<OpportunityLineItem> convertListOLIRowToListOLI(List<OLIRow> listOLIRow) {
		List<OpportunityLineItem> result = new List<OpportunityLineItem> ();
		for (OLIRow tempOliRow : listOLIRow) {
			if(tempOliRow.OLI.Total_Budget__c != null && tempOliRow.OLI.Quantity != null ){
				tempOliRow.OLI.UnitPrice = tempOliRow.OLI.Total_Budget__c/(tempOliRow.OLI.Quantity * (tempOliRow.OLI.Discount == null ? 1 : 0));
			}
			if(tempOliRow.OLI.Id == null){
				tempOliRow.OLI.PriceBookEntryId = tempOliRow.selectedProduct;
			}
			result.add(tempOliRow.OLI);
		}
		return result;
	}
	
	/**
	 * @description Checks if there is any field validation erros
	 * @param listOLIRow List<OLIRow> List to check fields
	 * @return Boolean Is there any any field validation errors
	 */
	private Boolean checkFields(List<OLIRow> listOLIRow) {

		Boolean isError = false;
		// for each wrapper record validate mandatory fields are filled:
		for (OLIRow tempOLIRow : listOLIRow) {
			if (tempOLIRow.OLI.Total_Budget__c == null) {
				tempOLIRow.OLI.Total_Budget__c.addError('Please enter a Total Budget for each Opportunity Line Item.');
				isError = true;
			}
			Date startDate = date.valueOf(tempOLIRow.OLI.Flight_Start_Date__c);
			system.debug(logginglevel.error, startDate);
			if (tempOLIRow.OLI.Flight_Start_Date__c == null) {
				tempOLIRow.OLI.Flight_Start_Date__c.addError('Please enter a valid date in the Flight Start Date field.');
				isError = true;
			}
			Date endDate = date.valueOf(tempOLIRow.OLI.Flight_End_Date__c);
			if (tempOLIRow.OLI.Flight_End_Date__c == null) {
				tempOLIRow.OLI.Flight_End_Date__c.addError('Please enter a valid date in the Flight End Date field.');
				isError = true;
			}
			
		}
		return isError;
	}

	public class OLIRow {
		public OpportunityLineItem OLI { get; set; }
		public String customId { get; set; }
		public List<SelectOption> listProducts {get; set;}
        public List<SelectOption> listRevCodes {get; set;}
		public String selectedProduct {get; set;}
		/**
		 *Constructor for innerclass	 
		 *@param OLI OpportunityLineItem Opportunity line item
		 */
		public OLIRow(OpportunityLineItem OLI, V2SA_ProductSelector outClass) {
			this.OLI = OLI;
			this.customId = String.valueOf(Datetime.now().getTime()) + String.valueOf(Limits.getHeapSize());
			this.listProducts = getListProductsWithSameMarket(OLI, outClass);
            this.listRevCodes = getValidRevenueCodes(OLI, outClass);
			this.selectedProduct = String.valueOf(OLI.PriceBookEntryId);
			system.debug(logginglevel.error, this.selectedProduct);
		}
		/**
		* Returns picklist products available in same marker as selected pricebook entry
		* @param OpportunityLineItem OLI
		* @param V2SA_ProductSelector outClass
		* @return List<SelectOption>
		**/
		public List<SelectOption> getListProductsWithSameMarket(OpportunityLineItem OLI, V2SA_ProductSelector outClass){
			List<SelectOption> listSOProducts = new List<SelectOption>();
			system.debug(logginglevel.error, outClass);
			for(PriceBookEntry pbe : outClass.listProductEntries){
				if(pbe.Product2.Market__c == OLI.PriceBookEntry.Product2.Market__c && pbe.Product2.IsActive == True){
					listSOProducts.add(new SelectOption(String.valueOf(pbe.Id), pbe.Product2.Name));
				}
			}
			return listSOProducts;  
		}
       	/**
		* Returns the revenue codes that are associated to a product via Line_Item_Revenue_Code_Mapping__c
		* @param OpportunityLineItem OLI
		* @param V2SA_ProductSelector outClass
		* @return List<SelectOption>
		**/
		public List<SelectOption> getValidRevenueCodes(OpportunityLineItem OLI, V2SA_ProductSelector outClass){
			List<SelectOption> result = new List<SelectOption> ();
            Map<String, String> revCodeMap = new Map<String,String>();

            // If the Revenue Code is populated already, add it as the first value            
            if(OLI.Revenue_Code__c != null){
                revCodeMap.put(OLI.Revenue_Code__c,OLI.Revenue_Code__c);
            }
            
            // Query Revenue Codes for the Product and add unique values to the map
            string productId = string.valueof(OLI.PriceBookEntry.Product2Id);
            for (Line_Item_Revenue_Code_Mapping__c eachLIRCM : [SELECT Revenue_Code_Mapping_Name__c 
                                                                FROM Line_Item_Revenue_Code_Mapping__c 
                                                                WHERE Line_Item__c = :productId 
                                                                ORDER BY Revenue_Code_Mapping_Name__c ASC]){
		    		revCodeMap.put(eachLIRCM.Revenue_Code_Mapping_Name__c,eachLIRCM.Revenue_Code_Mapping_Name__c);
            }
            
            if(revCodeMap.size() > 0){
                // Create list of Select Option
                for(String eachRevCode:revCodeMap.values()){
					result.add(new SelectOption(eachRevCode,eachRevCode));
        		}
            }
            else {
                // If no Revenue Codes are returned, populate the SelectOption with all values of the Revenue Code picklist
                Schema.DescribeFieldResult fieldDescription = OpportunityLineItem.Revenue_Code__c.getDescribe();
                List<Schema.PicklistEntry> entries = fieldDescription.getPicklistValues();
				for (Schema.PicklistEntry entry : entries) {
                	result.add(new SelectOption(entry.getValue(),entry.getValue()));
                }
            }
            return result;
		}
	}
	/**
	* Resets stringFailedIndexRows
	* @param none
	* @return none
	*/
	public void resetStringFailedIndexRows(){
		stringFailedIndexRows = '';
	}
	
}