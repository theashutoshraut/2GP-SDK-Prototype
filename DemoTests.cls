/**
 * ConversiveSDK Demo Code for Developer Console
 * Copy and paste these code blocks into Execute Anonymous Apex
 */

// ============================================================================
// DEMO 1: Setup - Create Test Data
// ============================================================================
// Run this first to create a test contact with consent

System.debug('==== DEMO 1: Creating Test Data ====');

// Create test contact
Contact demoContact = new Contact(
    FirstName = 'Demo',
    LastName = 'Customer',
    Phone = '+1234567890',
    MobilePhone = '+1987654321',
    Email = 'demo@conversive.com'
);
insert demoContact;
System.debug('✅ Contact created: ' + demoContact.Id);

// Create SMS consent
Conversive_Consent__c consent = new Conversive_Consent__c(
    Contact__c = demoContact.Id,
    SMS_Consent__c = true,
    Consent_Date__c = Date.today(),
    Expiry_Date__c = Date.today().addDays(365)
);
insert consent;
System.debug('✅ Consent created: ' + consent.Id);

// Create custom settings (if not exists)
Conversive_Settings__c settings = Conversive_Settings__c.getOrgDefaults();
if (settings == null) {
    settings = new Conversive_Settings__c(
        Name = 'Default',
        API_Key__c = 'demo-api-key-12345',
        Server_URL__c = 'https://api.conversive.com',
        Timeout_Seconds__c = 30
    );
    insert settings;
    System.debug('✅ Settings created');
} else {
    System.debug('✅ Settings already exist');
}

System.debug('✅ Test data setup complete!');
System.debug('Contact ID: ' + demoContact.Id);

// ============================================================================
// DEMO 2: Test SDK Version and Initialization
// ============================================================================
// Simple test to verify SDK is installed and working

System.debug('==== DEMO 2: Testing SDK Initialization ====');

// Initialize SDK
ConversiveSDK sdk = new ConversiveSDK();
System.debug('✅ SDK initialized');

// Get SDK version
String version = sdk.getVersion();
System.debug('SDK Version: ' + version);

System.debug('✅ SDK ready to use!');

// ============================================================================
// DEMO 3: Test Authentication (Will Show Connection Error - Expected)
// ============================================================================
// This will attempt to authenticate with the gateway server

System.debug('==== DEMO 3: Testing Authentication ====');

ConversiveSDK sdk = new ConversiveSDK();

try {
    Boolean authResult = sdk.authenticate();
    
    if (authResult) {
        System.debug('✅ Authentication successful');
    } else {
        System.debug('⚠️ Authentication failed (expected if no real server)');
    }
} catch (Exception e) {
    System.debug('⚠️ Authentication error (expected): ' + e.getMessage());
}

System.debug('Note: Authentication will fail without a real Conversive server');

// ============================================================================
// DEMO 4: Test SMS Sending (End-to-End)
// ============================================================================
// Complete demo showing the full SMS flow

System.debug('==== DEMO 4: Testing Complete SMS Flow ====');

// Get the demo contact (replace with your contact ID from Demo 1)
Contact demoContact = [SELECT Id, Name, Phone FROM Contact WHERE FirstName = 'Demo' AND LastName = 'Customer' LIMIT 1];
System.debug('Using contact: ' + demoContact.Name + ' (' + demoContact.Id + ')');

// Initialize SDK
ConversiveSDK sdk = new ConversiveSDK();
System.debug('✅ SDK initialized');

// Authenticate (will fail without real server, but that's OK for demo)
System.debug('Attempting authentication...');
try {
    Boolean authResult = sdk.authenticate();
    System.debug('Auth result: ' + authResult);
} catch (Exception e) {
    System.debug('⚠️ Auth error (expected): ' + e.getMessage());
}

// Try to send SMS (will work if authenticated, otherwise shows consent check)
System.debug('Attempting to send SMS...');
try {
    ConversiveResponse response = sdk.sendSMS(
        demoContact.Id, 
        demoContact.Phone, 
        'Hello from ConversiveSDK demo!'
    );
    
    System.debug('SMS Result:');
    System.debug('  Success: ' + response.success);
    System.debug('  Message: ' + response.message);
    System.debug('  Transaction ID: ' + response.transactionId);
    System.debug('  Timestamp: ' + response.timestamp);
} catch (Exception e) {
    System.debug('⚠️ SMS error: ' + e.getMessage());
}

// ============================================================================
// DEMO 5: Check Consent Status
// ============================================================================
// Verify consent checking is working

System.debug('==== DEMO 5: Testing Consent Validation ====');

// Get the demo contact
Contact demoContact = [SELECT Id, Name FROM Contact WHERE FirstName = 'Demo' AND LastName = 'Customer' LIMIT 1];
System.debug('Checking consent for: ' + demoContact.Name);

// Query consent records
List<Conversive_Consent__c> consents = [
    SELECT Id, Contact__c, SMS_Consent__c, Consent_Date__c, Expiry_Date__c
    FROM Conversive_Consent__c 
    WHERE Contact__c = :demoContact.Id 
    AND SMS_Consent__c = true 
    AND (Expiry_Date__c = null OR Expiry_Date__c > TODAY)
];

if (!consents.isEmpty()) {
    System.debug('✅ Valid SMS consent found');
    System.debug('  Consent Date: ' + consents[0].Consent_Date__c);
    System.debug('  Expiry Date: ' + consents[0].Expiry_Date__c);
} else {
    System.debug('❌ No valid consent found');
}

// ============================================================================
// DEMO 6: Test Without Consent (Should Fail)
// ============================================================================
// Demo showing consent validation in action

System.debug('==== DEMO 6: Testing Without Consent ====');

// Create contact without consent
Contact noConsentContact = new Contact(
    FirstName = 'No',
    LastName = 'Consent',
    Phone = '+1111111111',
    Email = 'noconsent@test.com'
);
insert noConsentContact;
System.debug('Created contact without consent: ' + noConsentContact.Id);

// Try to send SMS (should fail due to no consent)
ConversiveSDK sdk = new ConversiveSDK();

try {
    // Authenticate first
    sdk.authenticate();
    
    // Try to send SMS
    ConversiveResponse response = sdk.sendSMS(
        noConsentContact.Id, 
        noConsentContact.Phone, 
        'This should fail - no consent'
    );
    
    System.debug('SMS Result:');
    System.debug('  Success: ' + response.success);
    System.debug('  Message: ' + response.message);
    
    if (!response.success) {
        System.debug('✅ Correctly blocked SMS due to no consent');
    }
} catch (Exception e) {
    System.debug('Error: ' + e.getMessage());
}

// Cleanup
delete noConsentContact;
System.debug('Cleaned up test contact');

// ============================================================================
// DEMO 7: View SDK Logs
// ============================================================================
// Check the logging functionality

System.debug('==== DEMO 7: Viewing SDK Logs ====');

// Query recent logs
List<Conversive_Log__c> recentLogs = [
    SELECT Id, Level__c, Message__c, Timestamp__c, User__r.Name
    FROM Conversive_Log__c 
    ORDER BY Timestamp__c DESC 
    LIMIT 10
];

System.debug('Recent SDK Logs (' + recentLogs.size() + ' found):');
System.debug('==========================================');

for (Conversive_Log__c log : recentLogs) {
    System.debug(log.Level__c + ' | ' + log.Timestamp__c + ' | ' + log.Message__c);
}

// ============================================================================
// DEMO 8: Complete Demo Script (All-in-One)
// ============================================================================
// Run this for a complete demo from start to finish

System.debug('==== COMPLETE CONVERSIVE SDK DEMO ====');
System.debug('======================================');

// Step 1: Initialize
System.debug('\n1. Initializing SDK...');
ConversiveSDK sdk = new ConversiveSDK();
System.debug('   ✅ SDK Version: ' + sdk.getVersion());

// Step 2: Check Settings
System.debug('\n2. Checking configuration...');
Conversive_Settings__c settings = Conversive_Settings__c.getOrgDefaults();
if (settings != null) {
    System.debug('   ✅ API Key configured');
    System.debug('   ✅ Server URL: ' + settings.Server_URL__c);
} else {
    System.debug('   ⚠️ No settings found - creating defaults...');
    settings = new Conversive_Settings__c(
        Name = 'Default',
        API_Key__c = 'demo-api-key',
        Server_URL__c = 'https://api.conversive.com'
    );
    insert settings;
}

// Step 3: Get or Create Test Contact
System.debug('\n3. Setting up test contact...');
List<Contact> existingContacts = [SELECT Id, Name, Phone FROM Contact WHERE FirstName = 'Demo' AND LastName = 'Customer' LIMIT 1];
Contact testContact;

if (existingContacts.isEmpty()) {
    testContact = new Contact(
        FirstName = 'Demo',
        LastName = 'Customer',
        Phone = '+1234567890',
        Email = 'demo@conversive.com'
    );
    insert testContact;
    System.debug('   ✅ Created contact: ' + testContact.Id);
    
    // Create consent
    Conversive_Consent__c consent = new Conversive_Consent__c(
        Contact__c = testContact.Id,
        SMS_Consent__c = true,
        Consent_Date__c = Date.today(),
        Expiry_Date__c = Date.today().addDays(365)
    );
    insert consent;
    System.debug('   ✅ Created consent');
} else {
    testContact = existingContacts[0];
    System.debug('   ✅ Using existing contact: ' + testContact.Name);
}

// Step 4: Test Authentication
System.debug('\n4. Testing authentication...');
try {
    Boolean authResult = sdk.authenticate();
    if (authResult) {
        System.debug('   ✅ Authentication successful');
    } else {
        System.debug('   ⚠️ Authentication failed (expected without real server)');
    }
} catch (Exception e) {
    System.debug('   ⚠️ Auth error: ' + e.getMessage().substring(0, 50) + '...');
}

// Step 5: Test SMS Sending
System.debug('\n5. Testing SMS sending...');
try {
    ConversiveResponse response = sdk.sendSMS(
        testContact.Id,
        testContact.Phone,
        'Demo message from ConversiveSDK'
    );
    
    System.debug('   Result: ' + response.success);
    System.debug('   Message: ' + response.message);
} catch (Exception e) {
    System.debug('   Error: ' + e.getMessage());
}

// Step 6: Check Logs
System.debug('\n6. Checking SDK logs...');
Integer logCount = [SELECT COUNT() FROM Conversive_Log__c];
System.debug('   ✅ Total log entries: ' + logCount);

// Step 7: Summary
System.debug('\n======================================');
System.debug('DEMO COMPLETE!');
System.debug('======================================');
System.debug('Test Contact ID: ' + testContact.Id);
System.debug('SDK Version: ' + sdk.getVersion());
System.debug('Logs Created: ' + logCount);
System.debug('\nNext Steps:');
System.debug('  1. Check Conversive_Log__c object for detailed logs');
System.debug('  2. Test LWC component on Contact record page');
System.debug('  3. Configure real API endpoint for production');
System.debug('======================================');

// ============================================================================
// DEMO 9: Cleanup (Run When Done Testing)
// ============================================================================
// Remove all demo test data

System.debug('==== CLEANUP: Removing Demo Data ====');

// Delete demo contacts
List<Contact> demoContacts = [SELECT Id FROM Contact WHERE (FirstName = 'Demo' AND LastName = 'Customer') OR (FirstName = 'No' AND LastName = 'Consent')];
System.debug('Deleting ' + demoContacts.size() + ' demo contacts...');
delete demoContacts;

// Delete all logs (optional)
List<Conversive_Log__c> allLogs = [SELECT Id FROM Conversive_Log__c];
System.debug('Deleting ' + allLogs.size() + ' log records...');
delete allLogs;

// Note: Consent records will cascade delete with contacts

System.debug('✅ Cleanup complete!');

// ============================================================================
// DEMO 10: Quick Status Check
// ============================================================================
// Quick check of SDK status and data

System.debug('==== CONVERSIVE SDK STATUS CHECK ====');

// Check SDK installation
System.debug('SDK Version: ' + new ConversiveSDK().getVersion());

// Check settings
Conversive_Settings__c settings = Conversive_Settings__c.getOrgDefaults();
System.debug('Settings: ' + (settings != null ? 'Configured ✅' : 'Not configured ❌'));

// Count records
System.debug('Contacts: ' + [SELECT COUNT() FROM Contact]);
System.debug('Consents: ' + [SELECT COUNT() FROM Conversive_Consent__c]);
System.debug('Logs: ' + [SELECT COUNT() FROM Conversive_Log__c]);

System.debug('==================================');