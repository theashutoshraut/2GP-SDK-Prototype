public with sharing class ConversiveSMSController {
    
    @AuraEnabled
    public static SMSResult sendSMSMessage(Id contactId, String phoneNumber, String message) {
        try {
            // Input validation
            if (String.isBlank(message)) {
                return new SMSResult(false, 'Message cannot be empty');
            }
            
            if (contactId == null && String.isBlank(phoneNumber)) {
                return new SMSResult(false, 'Either contact or phone number must be provided');
            }
            
            // Get phone number from contact if not provided
            String targetPhoneNumber = phoneNumber;
            if (contactId != null && String.isBlank(phoneNumber)) {
                targetPhoneNumber = getPhoneFromContact(contactId);
                if (String.isBlank(targetPhoneNumber)) {
                    return new SMSResult(false, 'Selected contact does not have a phone number');
                }
            }
            
            // Initialize ConversiveSDK
            ConversiveSDK sdk = new ConversiveSDK();
            
            // Authenticate
            if (!sdk.authenticate()) {
                return new SMSResult(false, 'Failed to authenticate with Conversive server');
            }
            
            // Send SMS
            ConversiveResponse response;
            if (contactId != null) {
                response = sdk.sendSMS(contactId, targetPhoneNumber, message);
            } else {
                return new SMSResult(false, 'Direct phone number SMS requires contact selection for consent validation');
            }
            
            if (response.success) {
                return new SMSResult(true, 'SMS sent successfully', response.transactionId);
            } else {
                return new SMSResult(false, response.message);
            }
            
        } catch (Exception e) {
            return new SMSResult(false, 'An unexpected error occurred: ' + e.getMessage());
        }
    }
    
    private static String getPhoneFromContact(Id contactId) {
        try {
            Contact contact = [SELECT Phone, MobilePhone FROM Contact WHERE Id = :contactId LIMIT 1];
            return String.isNotBlank(contact.MobilePhone) ? contact.MobilePhone : contact.Phone;
        } catch (QueryException e) {
            return null;
        }
    }
    
    public class SMSResult {
        @AuraEnabled public Boolean success { get; set; }
        @AuraEnabled public String message { get; set; }
        @AuraEnabled public String transactionId { get; set; }
        
        public SMSResult(Boolean success, String message) {
            this.success = success;
            this.message = message;
        }
        
        public SMSResult(Boolean success, String message, String transactionId) {
            this(success, message);
            this.transactionId = transactionId;
        }
    }
}