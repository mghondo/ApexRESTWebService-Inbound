public class LeadApiResponse {
    @AuraEnabled
    public Boolean success { get; set; }
    
    @AuraEnabled
    public Object data { get; set; }
    
    @AuraEnabled
    public String message { get; set; }
    
    @AuraEnabled
    public String errorCode { get; set; }
    
    public LeadApiResponse() {
        this.success = false;
        this.data = null;
        this.message = '';
        this.errorCode = '';
    }
    
    public LeadApiResponse(Boolean success, Object data, String message) {
        this.success = success;
        this.data = data;
        this.message = message;
        this.errorCode = '';
    }
    
    public LeadApiResponse(Boolean success, Object data, String message, String errorCode) {
        this.success = success;
        this.data = data;
        this.message = message;
        this.errorCode = errorCode;
    }
    
    public static LeadApiResponse createSuccess(Object data, String message) {
        return new LeadApiResponse(true, data, message);
    }
    
    public static LeadApiResponse createError(String message, String errorCode) {
        return new LeadApiResponse(false, null, message, errorCode);
    }
}