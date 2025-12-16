import { LightningElement, track, wire, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import sendSMSMessage from '@salesforce/apex/ConversiveSMSController.sendSMSMessage';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';

// Contact fields to retrieve
import CONTACT_OBJECT from '@salesforce/schema/Contact';
import CONTACT_NAME from '@salesforce/schema/Contact.Name';
import CONTACT_PHONE from '@salesforce/schema/Contact.Phone';
import CONTACT_MOBILE from '@salesforce/schema/Contact.MobilePhone';
import CONTACT_EMAIL from '@salesforce/schema/Contact.Email';

export default class ConversiveSmsCard extends LightningElement {
    @api recordId; // Automatically gets current record ID on record pages
    
    @track selectedContactId = '';
    @track phoneNumber = '';
    @track message = '';
    @track isLoading = false;
    @track useContactPicker = true;
    @track contactName = '';
    @track isOnContactPage = false;
    @track currentContactData = {};
    @track showFallbackIcon = false; // Controls which icon to show

    // Wire to get current record info (when on Contact page)
    @wire(getRecord, { 
        recordId: '$recordId', 
        fields: [CONTACT_NAME, CONTACT_PHONE, CONTACT_MOBILE, CONTACT_EMAIL] 
    })
    wiredContact({ error, data }) {
        if (data) {
            this.currentContactData = {
                Id: data.id,
                Name: getFieldValue(data, CONTACT_NAME),
                Phone: getFieldValue(data, CONTACT_PHONE),
                MobilePhone: getFieldValue(data, CONTACT_MOBILE),
                Email: getFieldValue(data, CONTACT_EMAIL)
            };
            
            // Check if we're on a Contact record page
            if (data.apiName === 'Contact') {
                this.isOnContactPage = true;
                this.selectedContactId = data.id;
                this.contactName = this.currentContactData.Name;
                
                // Default to using the current contact
                this.useContactPicker = true;
            }
        } else if (error) {
            console.error('Error loading contact:', error);
        }
    }

    // Contact object info
    @wire(getObjectInfo, { objectApiName: CONTACT_OBJECT })
    contactObjectInfo;

    // Image event handlers
    handleImageLoad(event) {
        console.log('Custom icon loaded successfully');
        this.showFallbackIcon = false;
    }

    handleImageError(event) {
        console.log('Custom icon failed to load, showing fallback');
        this.showFallbackIcon = true;
    }

    get inputModeOptions() {
        if (this.isOnContactPage) {
            return [
                { label: `Use Current Contact (${this.contactName})`, value: 'current' },
                { label: 'Select Different Contact', value: 'contact' },
                { label: 'Enter Phone Number', value: 'phone' }
            ];
        }
        
        return [
            { label: 'Select Contact', value: 'contact' },
            { label: 'Enter Phone Number', value: 'phone' }
        ];
    }

    get selectedInputMode() {
        if (this.isOnContactPage && this.useContactPicker && this.selectedContactId === this.recordId) {
            return 'current';
        }
        return this.useContactPicker ? 'contact' : 'phone';
    }

    get isCurrentContactMode() {
        return this.isOnContactPage && this.selectedInputMode === 'current';
    }

    get isContactMode() {
        return this.selectedInputMode === 'contact';
    }

    get isPhoneMode() {
        return this.selectedInputMode === 'phone';
    }

    get isSendDisabled() {
        const hasRecipient = this.useContactPicker 
            ? this.selectedContactId 
            : this.phoneNumber;
        return !hasRecipient || !this.message.trim() || this.isLoading;
    }

    get cardTitle() {
        if (this.isOnContactPage) {
            return `Send SMS - ${this.contactName}`;
        }
        return 'Send SMS via Conversive';
    }

    get currentContactPhone() {
        if (this.currentContactData.MobilePhone) {
            return this.currentContactData.MobilePhone;
        }
        return this.currentContactData.Phone || 'No phone number';
    }

    get currentContactEmail() {
        return this.currentContactData.Email || 'No email';
    }

    handleInputModeChange(event) {
        const selectedMode = event.detail.value;
        
        if (selectedMode === 'current') {
            // Use current contact
            this.useContactPicker = true;
            this.selectedContactId = this.recordId;
            this.contactName = this.currentContactData.Name;
            this.phoneNumber = '';
        } else if (selectedMode === 'contact') {
            // Select different contact
            this.useContactPicker = true;
            this.selectedContactId = '';
            this.contactName = '';
            this.phoneNumber = '';
        } else if (selectedMode === 'phone') {
            // Enter phone manually
            this.useContactPicker = false;
            this.selectedContactId = '';
            this.contactName = '';
            this.phoneNumber = '';
        }
    }

    handleContactSelect(event) {
        const selection = event.detail;
        if (selection && selection.length > 0) {
            this.selectedContactId = selection[0];
            // Get contact name from the lookup component
            const lookupElement = this.template.querySelector('lightning-record-picker');
            if (lookupElement && lookupElement.displayValue) {
                this.contactName = lookupElement.displayValue;
            }
        } else {
            this.selectedContactId = '';
            this.contactName = '';
        }
    }

    handlePhoneChange(event) {
        this.phoneNumber = event.target.value;
    }

    handleMessageChange(event) {
        this.message = event.target.value;
    }

    async handleSendSMS() {
        if (this.isSendDisabled) return;

        this.isLoading = true;

        try {
            const result = await sendSMSMessage({
                contactId: this.useContactPicker ? this.selectedContactId : null,
                phoneNumber: this.useContactPicker ? null : this.phoneNumber,
                message: this.message
            });

            if (result.success) {
                this.showToast('Success', result.message, 'success');
                this.clearForm();
            } else {
                this.showToast('Error', result.message, 'error');
            }

        } catch (error) {
            console.error('SMS sending failed:', error);
            this.showToast(
                'Error', 
                error.body?.message || 'Failed to send SMS. Please try again.',
                'error'
            );
        } finally {
            this.isLoading = false;
        }
    }

    clearForm() {
        // Keep current contact selected if on contact page, just clear message
        if (this.isOnContactPage) {
            this.message = '';
            this.selectedContactId = this.recordId;
            this.contactName = this.currentContactData.Name;
        } else {
            this.selectedContactId = '';
            this.phoneNumber = '';
            this.message = '';
            this.contactName = '';
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title,
            message,
            variant
        }));
    }

    handleClear() {
        this.clearForm();
    }
}