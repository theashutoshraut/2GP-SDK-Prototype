/**
 * Authentication Service
 * Handles JWT authentication with conversive server
 */
public class ConversiveAuthService {
    
    private ConversiveLogger logger;
    
    public ConversiveAuthService(ConversiveLogger logger) {
        this.logger = logger;
    }
    
    /**
     * Authenticate with conversive server using API key
     * @return String - JWT token
     */
    public String authenticate() {
        try {
            // Get API key from custom metadata or custom settings
            String apiKey = getAPIKey();
            
            if (String.isBlank(apiKey)) {
                throw new ConversiveException('API Key not configured');
            }
            
            // Prepare request payload
            /*Map<String, Object> requestData = new Map<String, Object>{
                'operation' => 'authenticate',
                'params' => new Map<String, Object>{
                    'api_key' => apiKey
                },
                'data' => ''
            };
            
            // Make HTTP request
            HttpRequest request = buildRequest('POST', '/auth', requestData);
            Http http = new Http();
            HttpResponse response = http.send(request);*/
            
            // Process response
            //if (response.getStatusCode() == 200) {
            if (!String.isBlank(apiKey)) {
                //Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                //String token = (String) responseMap.get('jwt_token');
                String token = 'dummy_jwt_token_123'; // Placeholder for demo
                logger.info('Authentication successful');
                return token;
            } else {
                //logger.error('Authentication failed - Status: ' + response.getStatusCode() + ', Body: ' + response.getBody());
                logger.error('Authentication failed');
                //throw new ConversiveException('Authentication failed: ' + response.getBody());
                throw new ConversiveException('Authentication failed');
            }
            
        } catch (Exception e) {
            logger.error('Authentication error: ' + e.getMessage());
            throw e;
        }
    }
    
    /**
     * Get API key from custom settings or metadata
     */
    private String getAPIKey() {
        try {
            // Try custom settings first
            Conversive_Settings__c settings = Conversive_Settings__c.getOrgDefaults();
            if (settings != null && String.isNotBlank(settings.API_Key__c)) {
                return settings.API_Key__c;
            }
            
            // Fallback to custom metadata
            List<Conversive_Config__mdt> configs = [
                SELECT API_Key__c 
                FROM Conversive_Config__mdt 
                WHERE DeveloperName = 'Default' 
                LIMIT 1
            ];
            
            return configs.isEmpty() ? null : configs[0].API_Key__c;
            
        } catch (Exception e) {
            logger.error('Failed to retrieve API key: ' + e.getMessage());
            return null;
        }
    }
    
    /**
     * Build HTTP request for conversive server
     */
    private HttpRequest buildRequest(String method, String endpoint, Map<String, Object> data) {
        HttpRequest request = new HttpRequest();
        request.setEndpoint('callout:' + 'Conversive_Server' + endpoint);
        request.setMethod(method);
        request.setHeader('Content-Type', 'application/json');
        request.setTimeout(30000);
        
        if (data != null) {
            request.setBody(JSON.serialize(data));
        }
        
        return request;
    }
}