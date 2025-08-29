/** @Class Name : V2SALineItemsController
 * @Author : DV (v2analyst@v2sa.com)
 * @Description : Controller that enables the component, fetchs, and updates the Opportunity Line Items.
 * @TestClass : V2SALineItemsControllerTest
 * @ Trigger Name : -
 * @ChangeHistory:
 *
 * 02/20/23 - Created
 **/
public with sharing class V2SALineItemsController {
    @AuraEnabled
    public static List<V2SALineItemsWrapper> getLineItems(Id oppId) {
        try {
            System.debug('--V2SALineItemsController-- getLineItems - ' + oppId);
            return V2SALineItemsHandler.getLineItems(oppId);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
            //throw e;
        }
    }
    @AuraEnabled
    public static void saveLineItems(Id oppId, string dataStr) {
        try {
            List<V2SALineItemsWrapper> data = (List<V2SALineItemsWrapper>) JSON.deserialize(
                dataStr,
                List<V2SALineItemsWrapper>.class
            );
            System.debug('--V2SALineItemsController-- saveLineItems - ' + data);
            V2SALineItemsHandler.saveLineItems(oppId, data);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
            //throw e;
        }
    }

    @AuraEnabled
    public static List<V2SALineItemsWrapper.PickListValues> recalculateRevenueCodeMapping(
        string productId
    ) {
        try {
            System.debug(
                '--V2SALineItemsController-- recalculateRevenueCodeMapping - ' + productId
            );
            return V2SALineItemsHandler.recalculateRevenueCodeMapping(productId);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
            //throw e;
        }
    }
}