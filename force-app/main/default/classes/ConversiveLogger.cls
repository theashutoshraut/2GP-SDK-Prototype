/**
 * Simple logging utility
 * File: ConversiveLogger.cls
 */
public class ConversiveLogger {
    
    private static final String LOG_LEVEL = 'INFO'; // INFO, WARN, ERROR
    
    public void info(String message) {
        if (isLoggingEnabled('INFO')) {
            logMessage('INFO', message);
        }
    }
    
    public void warn(String message) {
        if (isLoggingEnabled('WARN')) {
            logMessage('WARN', message);
        }
    }
    
    public void error(String message) {
        if (isLoggingEnabled('ERROR')) {
            logMessage('ERROR', message);
        }
    }
    
    private void logMessage(String level, String message) {
        try {
            // Create log record in custom object
            Conversive_Log__c logRecord = new Conversive_Log__c(
                Level__c = level,
                Message__c = message,
                Timestamp__c = DateTime.now(),
                User__c = UserInfo.getUserId()
            );
            
            insert logRecord;
            
        } catch (Exception e) {
            // Fallback to debug log
            System.debug('[' + level + '] Conversive SDK: ' + message);
        }
    }
    
    private Boolean isLoggingEnabled(String level) {
        // Simple level checking - can be enhanced
        return true;
    }
}