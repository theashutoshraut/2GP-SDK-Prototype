/**
 * Response wrapper class
 * File: ConversiveResponse.cls
 */
public class ConversiveResponse {
    @AuraEnabled public Boolean success { get; set; }
    @AuraEnabled public String message { get; set; }
    @AuraEnabled public String transactionId { get; set; }
    @AuraEnabled public DateTime timestamp { get; set; }
    
    public ConversiveResponse(Boolean success, String message) {
        this.success = success;
        this.message = message;
        this.timestamp = DateTime.now();
    }
    
    public ConversiveResponse(Boolean success, String message, String transactionId) {
        this(success, message);
        this.transactionId = transactionId;
    }
}