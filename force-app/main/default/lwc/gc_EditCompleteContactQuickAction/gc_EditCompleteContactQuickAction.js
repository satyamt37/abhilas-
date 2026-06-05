import { LightningElement, api, track, wire } from 'lwc';
import { CloseActionScreenEvent } from 'lightning/actions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { loadScript } from 'lightning/platformResourceLoader';
import LIB_PHONE_NUMBER from '@salesforce/resourceUrl/libphonenumberjsmax'

import getContactData from "@salesforce/apex/GC_EditCompleteContactController.getContactDescriptionInfo";
import updateUserData from "@salesforce/apex/GC_EditCompleteContactController.updateUserDetails";

import FIRST_NAME_FIELD from '@salesforce/schema/Contact.FirstName';
import LAST_NAME_FIELD from '@salesforce/schema/Contact.LastName';
import EMAIL_FIELD from '@salesforce/schema/Contact.Email';
import MOBILE_COUNTRY_CODE_FIELD from '@salesforce/schema/Contact.Mobile_Country_Code__c';
import MOBILE_FIELD from '@salesforce/schema/Contact.MobilePhone';
import CONTACT_TYPE_FIELD from '@salesforce/schema/Contact.Contact_Type__c';
import ROLE_FIELD from '@salesforce/schema/Contact.Role__c';
import ACCOUNT_FIELD from '@salesforce/schema/Contact.AccountId';
import ACC_NAME from '@salesforce/schema/Contact.Account.Name';
import CON_NAME from '@salesforce/schema/Contact.Name';

import complete_contact from "@salesforce/label/c.GC_Complete_Contact";
import save from "@salesforce/label/c.GP_save";
import cancel from "@salesforce/label/c.GP_Cancel";
import complete_contact_warning from "@salesforce/label/c.GC_Complete_Contact_Warning";
import complete_contact_success_msg from "@salesforce/label/c.GC_Complete_Contact_Success_Msg";
import mobile_only_nums_error from "@salesforce/label/c.GC_Mobile_Only_Nums_Error";
import mobile_invalid_error from "@salesforce/label/c.GC_Mobile_Invalid_Error";
import mobile_country_code_required_error from "@salesforce/label/c.GC_Mobile_Country_Code_Required_Error";
import accountName from "@salesforce/label/c.GC_Account_Name";
import contactOrigin from "@salesforce/label/c.GC_Contact_Origin";

import { getRecord,getFieldValue } from 'lightning/uiRecordApi';
const FIELDS = [
    'Account.Name'
];

const MCF_CUSTOMER_CONTACT = "MCF Customer Contact";
const MCF_PROSPECT_CUSTOMER_CONTACT = "MCF Prospect Customer Contact";
const MCF_DEALER_CONTACT = "MCF Dealer Contact";

export default class Gc_EditCompleteContactQuickAction extends LightningElement {
    // Expose a field to make it available in the template
    firstNameField = FIRST_NAME_FIELD;
    lastNameField = LAST_NAME_FIELD;
    emailField = EMAIL_FIELD;
    mobileCountryCodeField = MOBILE_COUNTRY_CODE_FIELD;
    mobileField = MOBILE_FIELD;
    contactTypeField = CONTACT_TYPE_FIELD;
    roleField = ROLE_FIELD;
    accountField = ACCOUNT_FIELD;
    accountName = ACC_NAME; 
    contactName; 
    modalTitle;
    countryCode;
    phoneNumber;

    @track name;
    @track email;
    @track mobileCountryCode;
    @track mobile;
    @track contactType;
    @track role;
    @track description;
    @track isShowWarning;
    @track isEmailRequired=false;
    @track isMobileInvalid=false;
    @track isCodeRequired=false;

    message = complete_contact_success_msg;
    completeContactTitle = complete_contact;

    completeContactLabels = {
        complete_contact,
        save,
        cancel,
        complete_contact_warning,
        accountName,
        contactOrigin,
        mobile_country_code_required_error
    }
    

    // Flexipage provides recordId and objectApiName
    @api recordId;
    @api objectApiName = "Contact";
    hasRendered = false;
    focusCodeField = false;
    focusOnMobileField = false;

    mobileFieldClass = "slds-form-element_1-col";
    mobileFieldError = ""
    
    @wire(getRecord, {
        recordId: '$recordId',
        fields: [ACC_NAME, CON_NAME],
        optionalFields: [MOBILE_COUNTRY_CODE_FIELD, MOBILE_FIELD]
    })
    wiredRecord({ error, data }) {
         if (data) {
            this.accountName = getFieldValue(data, ACC_NAME);
            this.contactName = getFieldValue(data, CON_NAME);
            this.countryCode = getFieldValue(data, MOBILE_COUNTRY_CODE_FIELD);
            this.phoneNumber = getFieldValue(data, MOBILE_FIELD);
        }
    }

    renderedCallback() {
        this.modalTitle = this.completeContactTitle.concat(" ", this.contactName);
        if (!this.hasRendered && this.recordId != undefined) {
            this.hasRendered = true;
            this.loadLibPhoneNumber();
            this.getContactInfoData();
            this.mobileCountryCode = this.countryCode;
        }
        console.log('modalTitle', this.modalTitle);
        console.log('countryCode:', this.mobileCountryCode);
        console.log('phoneNumber:', this.phoneNumber);
        if (this.focusOnMobileField) {
            this.focusOnMobileField = false;
            let element = this.template.querySelector('lightning-input-field[data-element="MobileNumber"]');
            setTimeout(() => element.focus());
        } else if (this.focusCodeField) {
            this.focusCodeField = false;
            let element = this.template.querySelector('lightning-input-field[data-element="CountryCode"]');
            setTimeout(() => element.focus());
        }
    }
    
    loadLibPhoneNumber() {
        loadScript(this, LIB_PHONE_NUMBER)
        .then(() => {
            console.log('Successfully loaded libphonenumber');
            this.formatPhoneNumber();
        })
        .catch(error => {
            // eslint-disable-next-line no-console
            console.error({
            message: 'Error occured when loading libphonenumber',
            error
            });
        });
    }
    
    getContactInfoData() {
        getContactData({contactRecordId: this.recordId})
        .then((result) => {
            console.log('contact data--->',result);
            // console.log('contact data--->',result.Description);
            this.description = result;
            if (this.description == MCF_CUSTOMER_CONTACT ||
                this.description == MCF_PROSPECT_CUSTOMER_CONTACT ||
                this.description == MCF_DEALER_CONTACT
            ) {
                this.isShowWarning = true;
                this.isEmailRequired = true;
            } else {
                this.isShowWarning = false;
                this.isEmailRequired = false;
            }
        })
        .catch((error) => {
          console.log("Error in getContactData");
          console.log(error);
          this.isSpinner = true;
        });
    }

    closeQuickAction() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    saveRecord() {
        let okToSave = true;
        // Check if mobile phone number is entered
        if (this.phoneNumber) {
            // If mobile country code is not provided, show error
            if (this.mobileCountryCode == undefined || this.mobileCountryCode == '') {
                okToSave = false;
                this.isCodeRequired = true;
            } else {
                this.isCodeRequired = false;
                // Validate mobile phone number against country code
                this.validatePhoneNumber();
                if (this.isMobileInvalid) {
                    okToSave = false;
                } else {
                    console.log('saveRecord() mobile (before): ' + this.phoneNumber);
                    // Send only numbers to the tracked "mobile" input field
                    this.mobile = this.phoneNumber.replace(/\D/g, '');
                    console.log('saveRecord() mobile (after): '+ this.mobile);
                }
            }
        }
        // Use focusCodeField so that tracked field won't force render
        this.focusCodeField = this.isCodeRequired;
        // Now, click the hidden Submit button
        if (okToSave) {
            const btn = this.template.querySelector(".hidden");
            if (btn) { 
                btn.click();
            }  
        }
    }

    handleSuccess(event) {
        const evt = new ShowToastEvent({
            message: this.message,
            variant: 'success',
        });
        this.dispatchEvent(evt);
        this.dispatchEvent(new CloseActionScreenEvent());
        //console.log('description--->',this.description);
        if (this.description == MCF_CUSTOMER_CONTACT ||
            this.description == MCF_PROSPECT_CUSTOMER_CONTACT ||
            this.description == MCF_DEALER_CONTACT
        ) {
            updateUserData({contactRecordId: this.recordId})
            .then((result) => {
                //console.log('contact data--->',result);
            })
            .catch((error) => {
            console.log("Error in updateUserData");
            console.log(error);
            this.isSpinner = true;
            });
        }
        
        //console.log('onsuccess event recordEditForm',event.detail.id);
    }

    handleSubmit(event) {
        console.log('onsubmit event recordEditForm: '+ JSON.stringify(event.detail.fields));
    }

    handleCodeChange(event) {
        console.log('handleCodeChange event.detail.value -> ' + JSON.stringify(event.detail.value));
        let value = event.detail.value;
        if (this.phoneNumber && (value == undefined || value == '')) {
            this.isCodeRequired = true;
        } else {
            this.isCodeRequired = false;
        }
        this.mobileCountryCode = value;
        this.formatPhoneNumber();
    }

    handleMobileChange(event) {
        console.log('handleMobileChange event.detail.value -> ' + JSON.stringify(event.detail.value));
        this.phoneNumber = event.detail.value;
        // Keep the focus on Mobile field
        this.focusOnMobileField = true;
        this.formatPhoneNumber();
    }

    formatPhoneNumber() {
        if (this.phoneNumber) {
            // Check if user is typing alphabetic characters in Mobile field
            let regex = /[a-zA-Z]/g;
            let containsAlpha = this.phoneNumber.match(regex);
            if (containsAlpha != null) {
                this.isMobileInvalid = true;
                this.mobileFieldClass = "slds-form-element_1-col slds-has-error";
                this.mobileFieldError = mobile_only_nums_error;
            } else {
                this.isMobileInvalid = false;
                this.mobileFieldClass = "slds-form-element_1-col";
                this.mobileFieldError = "";
                // Perform auto-formatting on the phone number
                if (this.phoneNumber.length > 4 && this.phoneNumber.length != 6) {
                    console.log('formatPhoneNumber() countryCode -> ' + this.mobileCountryCode);
                    if (this.mobileCountryCode) {
                        // Strip out country code from Mobile Country Code
                        let code = this.mobileCountryCode.slice(0, 2);
                        // Format the phone number based on country code
                        this.phoneNumber = new libphonenumber.AsYouType(code).input(this.phoneNumber);
                    }
                }
            }
            // Send the formatted number to the tracked "mobile" input field
            this.mobile = this.phoneNumber;
            console.log('formatPhoneNumber() mobile -> ' + this.mobile);
            // Above assignment doesn't seem to trigger the re-rendering
            let element = this.template.querySelector('lightning-input-field[data-element="MobileNumber"]');
            setTimeout(() => element.value = this.phoneNumber);
        }
    }

    validatePhoneNumber() {
        console.log('validatePhoneNumber() countryCode -> ' + this.mobileCountryCode);
        console.log('validatePhoneNumber() phoneNumber -> ' + this.phoneNumber);
        // Strip out country code from Mobile Country Code
        let code = this.mobileCountryCode.slice(0, 2);
        let parsedPhoneNumber = new libphonenumber.parsePhoneNumberFromString(this.phoneNumber, code);
        console.log('validatePhoneNumber() parsedPhoneNumber -> ', parsedPhoneNumber);
        if (parsedPhoneNumber.country) {
            let phoneType = parsedPhoneNumber.getType();
            let isValidPhone = parsedPhoneNumber.isValid();
            console.log('validatePhoneNumber() phoneType -> ', phoneType);
            console.log('validatePhoneNumber() isValidPhone -> ', isValidPhone);
            let regex = /[a-zA-Z]/g;
            let containsAlpha = this.phoneNumber.match(regex);
            if (!isValidPhone ||
                containsAlpha != null ||
                (phoneType != "FIXED_LINE_OR_MOBILE" && phoneType != "MOBILE" && phoneType != "PAGER")
            ) {
                this.isMobileInvalid = true;
                this.mobileFieldClass = "slds-form-element_1-col slds-has-error";
                this.mobileFieldError = mobile_invalid_error;
            } else {
                this.isMobileInvalid = false;
                this.mobileFieldClass = "slds-form-element_1-col";
                this.mobileFieldError = "";
            }
        }
    }
}