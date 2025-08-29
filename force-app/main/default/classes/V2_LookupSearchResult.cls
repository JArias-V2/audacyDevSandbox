/**
* Class used to serialize a single Lookup search result item
* The Lookup controller returns a List<V2_LookupSearchResult> when sending search result back to Lightning
*/
public class V2_LookupSearchResult {

    private Id id;
    private String sObjectType;
    private String icon;
    private String title;
    private String subtitle;
	private Object objectValue;
        
    public V2_LookupSearchResult(Id id, String sObjectType, String icon, String title, String subtitle, Object objectValue) {
        this.id = id;
        this.sObjectType = sObjectType;
        this.icon = icon;
        this.title = title;
        this.subtitle = subtitle;
        this.objectValue = objectValue;
    }

    @AuraEnabled
    public Id getId() {
        return id;
    }

    @AuraEnabled
    public String getSObjectType() {
        return sObjectType;
    }

    @AuraEnabled
    public String getIcon() {
        return icon;
    }

    @AuraEnabled
    public String getTitle() {
        return title;
    }

    @AuraEnabled
    public String getSubtitle() {
        return subtitle;
    }
    
    @AuraEnabled
    public Object getValue() {
        return objectValue;
    }
}