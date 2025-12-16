# Create all meta.xml files at once using a loop
cd force-app/main/default/classes/

# List of your class names
classes=("ConversiveSDK" "ConversiveAuthService" "ConversiveSMSService" "ConversiveResponse" "ConversiveLogger" "ConversiveException" "ConversiveSDKTest" "ConversiveSDKUsageExample")

# Generate meta.xml for each class
for class_name in "${classes[@]}"; do
cat > "${class_name}.cls-meta.xml" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<ApexClass xmlns="http://soap.sforce.com/2006/04/metadata">
    <apiVersion>60.0</apiVersion>
    <status>Active</status>
</ApexClass>
EOF
echo "Created ${class_name}.cls-meta.xml"
done
