/**
 * Usage Example Class
 * File: ConversiveSDKUsageExample.cls
 */
public class ConversiveSDKUsageExample {
    
    /**
     * Example method showing how to use the SDK
     */
    public static void sendWelcomeSMS(Id contactId) {
        try {
            // Initialize SDK
            ConversiveSDK sdk = new ConversiveSDK();
            
            // Authenticate
            if (!sdk.authenticate()) {
                System.debug('Authentication failed');
                return;
            }
            
            // Get contact details
            Contact customer = [SELECT Phone FROM Contact WHERE Id = :contactId LIMIT 1];
            
            // Send SMS
            String message = 'Welcome to our service! Thank you for your consent.';
            ConversiveResponse response = sdk.sendSMS(contactId, customer.Phone, message);
            
            if (response.success) {
                System.debug('SMS sent successfully: ' + response.transactionId);
            } else {
                System.debug('SMS failed: ' + response.message);
            }
            
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
        }
    }
    
    /**
     * Bulk SMS sending example
     */
    public static void sendBulkSMS(List<Id> contactIds, String message) {
        try {
            // Initialize SDK once
            ConversiveSDK sdk = new ConversiveSDK();
            
            // Authenticate once
            if (!sdk.authenticate()) {
                System.debug('Bulk SMS failed: Authentication error');
                return;
            }
            
            // Get contacts with consent
            List<Contact> contacts = [
                SELECT Id, Phone 
                FROM Contact 
                WHERE Id IN :contactIds 
                AND Phone != null
            ];
            
            Integer successCount = 0;
            Integer failCount = 0;
            
            for (Contact contact : contacts) {
                ConversiveResponse response = sdk.sendSMS(contact.Id, contact.Phone, message);
                if (response.success) {
                    successCount++;
                } else {
                    failCount++;
                    System.debug('SMS failed for contact ' + contact.Id + ': ' + response.message);
                }
            }
            
            System.debug('Bulk SMS complete - Success: ' + successCount + ', Failed: ' + failCount);
            
        } catch (Exception e) {
            System.debug('Bulk SMS error: ' + e.getMessage());
        }
    }
    
    /**
     * Check consent status for contact
     */
    public static Boolean hasValidSMSConsent(Id contactId) {
        try {
            List<Conversive_Consent__c> consents = [
                SELECT Id, SMS_Consent__c, Expiry_Date__c
                FROM Conversive_Consent__c 
                WHERE Contact__c = :contactId 
                AND SMS_Consent__c = true 
                AND (Expiry_Date__c = null OR Expiry_Date__c > TODAY)
                LIMIT 1
            ];
            
            return !consents.isEmpty();
            
        } catch (Exception e) {
            System.debug('Consent check error: ' + e.getMessage());
            return false;
        }
    }
    
    /**
     * Create consent record for contact
     */
    public static void createSMSConsent(Id contactId, Integer validityDays) {
        try {
            Conversive_Consent__c consent = new Conversive_Consent__c(
                Contact__c = contactId,
                SMS_Consent__c = true,
                Consent_Date__c = Date.today(),
                Expiry_Date__c = validityDays != null ? Date.today().addDays(validityDays) : null
            );
            
            insert consent;
            System.debug('SMS consent created for contact: ' + contactId);
            
        } catch (Exception e) {
            System.debug('Failed to create consent: ' + e.getMessage());
        }
    }
}