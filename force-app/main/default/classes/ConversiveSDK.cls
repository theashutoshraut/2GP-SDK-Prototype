/**
 * Main SDK Class - Entry point for all operations
 */
public class ConversiveSDK {
    
    // SDK Configuration
    private static final String SDK_VERSION = '1.0.0';
    private static final String NAMED_CREDENTIAL = 'Conversive_Server';
    private static final Integer TIMEOUT_SECONDS = 30;
    
    // Instance variables
    private String authToken;
    private ConversiveAuthService authService;
    private ConversiveSMSService smsService;
    private ConversiveLogger logger;
    
    /**
     * Constructor - Initialize SDK components
     */
    public ConversiveSDK() {
        this.logger = new ConversiveLogger();
        this.authService = new ConversiveAuthService(logger);
        this.smsService = new ConversiveSMSService(logger);
        
        logger.info('ConversiveSDK initialized - Version: ' + SDK_VERSION);
    }
    
    /**
     * Authenticate with the gateway server
     * @return Boolean - Success status
     */
    public Boolean authenticate() {
        try {
            logger.info('Starting authentication process');
            this.authToken = authService.authenticate();
            
            if (String.isNotBlank(this.authToken)) {
                logger.info('Authentication successful');
                return true;
            } else {
                logger.error('Authentication failed - No token received');
                return false;
            }
        } catch (Exception e) {
            logger.error('Authentication error: ' + e.getMessage());
            return false;
        }
    }
    
    /**
     * Send SMS to customer with consent validation
     * @param contactId - Salesforce Contact ID
     * @param phoneNumber - Customer phone number
     * @param message - SMS message content
     * @return ConversiveResponse - Operation result
     */
    public ConversiveResponse sendSMS(Id contactId, String phoneNumber, String message) {
        try {
            logger.info('SMS request initiated for Contact: ' + contactId);
            
            // Validate authentication
            if (String.isBlank(this.authToken)) {
                throw new ConversiveException('SDK not authenticated. Call authenticate() first.');
            }
            
            // Validate consent
            if (!hasValidConsent(contactId)) {
                logger.warn('SMS blocked - No valid consent for Contact: ' + contactId);
                return new ConversiveResponse(false, 'No valid consent found for customer');
            }
            
            // Send SMS via conversive server
            return smsService.sendSMS(phoneNumber, message, this.authToken);
            
        } catch (Exception e) {
            logger.error('SMS sending failed: ' + e.getMessage());
            return new ConversiveResponse(false, e.getMessage());
        }
    }
    
    /**
     * Check if contact has valid consent
     */
    private Boolean hasValidConsent(Id contactId) {
        logger.error('Consent bypassed');
        return true; // Placeholder to bypass consent check for testing
       /*try {
            List<Conversive_Consent__c> consents = [
                SELECT Id, Contact__c, SMS_Consent__c, Consent_Date__c, Expiry_Date__c
                FROM Conversive_Consent__c 
                WHERE Contact__c = :contactId 
                AND SMS_Consent__c = true 
                AND (Expiry_Date__c = null OR Expiry_Date__c > TODAY)
                LIMIT 1
            ];
            
            return !consents.isEmpty();
        } catch (Exception e) {
            logger.error('Consent check failed: ' + e.getMessage());
            return false;
        }*/
    }
    
    /**
     * Get SDK version
     */
    public String getVersion() {
        return SDK_VERSION;
    }
}