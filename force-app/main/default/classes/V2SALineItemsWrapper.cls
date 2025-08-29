/** @Class Name : V2SALineItemsWrapper
 * @Author : DV (v2analyst@v2sa.com)
 * @Description : DTO Class to support Opportunity Product Selector classes
 * @TestClass : V2SALineItemsWrapper
 * @ Trigger Name : -
 * @ChangeHistory:
 *
 * 02/20/23 - Created
 **/
public class V2SALineItemsWrapper {
    @AuraEnabled
    public string Id { get; set; }
    @AuraEnabled
    public string ProductId { get; set; }
    @AuraEnabled
    public string ProductLabel { get; set; }
    @AuraEnabled
    public List<PickListValues> ProductOptions { get; set; }
    @AuraEnabled
    public string RevenueCode { get; set; }
    @AuraEnabled
    public List<PickListValues> RevenueCodeOptions { get; set; }
    @AuraEnabled
    public Date StartDate { get; set; }
    @AuraEnabled
    public Date EndDate { get; set; }
    @AuraEnabled
    public decimal Budget { get; set; }
    @AuraEnabled
    public string Description { get; set; }
    @AuraEnabled
    public Boolean IsNew { get; set; }
    @AuraEnabled
    public String LineItemType { get; set; }

    public class PickListValues {
        public PickListValues(string label, string value) {
            this.label = label;
            this.value = value;
        }
        @AuraEnabled
        public string label { get; set; }
        @AuraEnabled
        public string value { get; set; }
        public Boolean equals(Object obj) {
            if (obj instanceof PickListValues) {
                PickListValues p = (PickListValues) obj;
                return ((label == p.label) && (value == p.value));
            }
            return false;
        }

        public Integer hashCode() {
            return (31 * label.hashCode()) ^ value.hashCode();
        }
    }
}