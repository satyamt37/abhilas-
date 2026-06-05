import { LightningElement, api, wire, track } from 'lwc';
import getScreenSettings from '@salesforce/apex/GC_OCA_ApplicantInformationController.getApplicantScreenDetails';
import getSaveSettings from '@salesforce/apex/GC_OCA_ApplicantInformationController.saveInformation';
import submitGeocodeQueueJob from '@salesforce/apex/GC_OCA_ApplicantInformationController.submitGeocodeQueueJob';
import save_exit from '@salesforce/label/c.GC_OCA_Button_Label_Save_And_Exit';
import save from '@salesforce/label/c.GC_OCA_Button_Label_Save_And_Exit';
import GC_OCA_Required_Fields from '@salesforce/label/c.GC_OCA_Required_Fields';
import GC_OCA_BusinessInfo_Summary from '@salesforce/label/c.GC_OCA_BusinessInfo_Summary';
import GC_OCA_Business_Information_Title from '@salesforce/label/c.GC_OCA_Business_Information_Title';
import GC_OCA_Final_Disclosure_Note from '@salesforce/label/c.GC_OCA_Final_Disclosure_Note';
import GC_OCA_Futuredate from '@salesforce/label/c.Gc_oca_futuredate';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from "lightning/navigation";
import invalidPhone from "@salesforce/label/c.GC_Phone_Invalid_Error";
import requiredFieldMissing from "@salesforce/label/c.GC_OCA_Required_Field_Error_Message";
import GC_OCA_FEDERAL_ID_INVALID from "@salesforce/label/c.GC_OCA_FEDERAL_ID_INVALID";
import GC_OCA_ABN_Invalid from "@salesforce/label/c.GC_OCA_ABN_Invalid";
import GC_OCA_ACN_Invalid from "@salesforce/label/c.GC_OCA_ACN_Invalid";
import GC_NewCreditApplication_Exit from "@salesforce/label/c.GC_NewCreditApplication_Exit";
import GC_OCA_Additional_Owner_Save_Exit_Modal_Message from "@salesforce/label/c.GC_OCA_Additional_Owner_Save_Exit_Modal_Message";
import GC_NewCreditApplication_Cancel from "@salesforce/label/c.GC_NewCreditApplication_Cancel";
import GC_NewCreditApplication_Save from "@salesforce/label/c.GC_NewCreditApplication_Save";
import GC_CatCardRequest from "@salesforce/label/c.GC_OCA_CatCardRequest";
import GC_Continue from "@salesforce/label/c.GC_Continue";
import pilotprogramdealererror from "@salesforce/label/c.GC_OCA_pilotprogramdealererror";
import GC_OCA_Unsupported_Business_Type from "@salesforce/label/c.GC_OCA_Unsupported_Business_Type";
import GC_OCA_UploadTrustDeed from "@salesforce/label/c.GC_OCA_UploadTrustDeed";
import FileUpload_Error from "@salesforce/label/c.GC_OCA_driver_license_Error";
import gc_oca_css from "@salesforce/resourceUrl/GC_OCA_CSS";
import { loadStyle } from 'lightning/platformResourceLoader';
import FORM_FACTOR from '@salesforce/client/formFactor';
import GC_OCA_Business_Name_textbox from '@salesforce/label/c.GC_OCA_Business_Name_textbox';
import GC_OCA_Unsupported_Business_Types from '@salesforce/label/c.GC_OCA_Unsupported_Business_Types';
import getLatestPrimaryApplicantPrefill from '@salesforce/apex/GC_OCA_PrefillService.getLatestPrimaryApplicantPrefill';
/* START 66110: Added */
import setSelectedIndustry from '@salesforce/apex/GC_OCA_ApplicantInformationController.setSelectedIndustry';
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
//import setSelectedIndustry from '@salesforce/apex/GC_OCA_CommonUtils.getOCASubIndustry';
/* END 66110: Added */
/* START 65064 - SKYC Search and Create */
import searchAndCreateSKYCCallout from "@salesforce/apex/GC_OCA_SKYC_SearchCreateWrapper.skycSearchAndCreateCallout";
/* START 65064 - SKYC Search and Create */
// import kountSDK from "c/kountWebClientSdk";


export default class Gc_oca_businessInformation extends NavigationMixin(LightningElement) {
@api sectionDetail;
encryptedData;
sectionDetailUpdated;
pilotProgramEnabledForDual = false;
closeModal = false;
@track showConfirmPopup = false;
@track unsupportedTypePopup = false;
@track methodCalled = false;
@api index;
@api currentIndex;
@api nextsectionLabel;
@track screenData;
@track ocaWrapper;
@api displayScreen = false;
@api screenName;
@api componentName = 'Business Information';
@track currentComponent = 'GC_OCA_Business_Background';
currentData = {};
@track isLoading = false; // Property to control spinner visibility
@track isCatCard = true;
// uuid;
@track selectedValue;
@track picklistOptions = [];
@track displayDisclosure = false;
@track isPhoneValid;
displayFedTaxId = false; //added to track FedTaxId
displayACN = false; // added to track ACN for 60784
// @track fieldValuePresent =false;
// @track isPhoneBlank ;
isDisabled = true;
@track searchTerm = '';
@track searchTermFromChild = '';
@track searchComponent;
@track childInputValue;
@track recId; // US:80695
@api label = '';
  @api tooltipText = 'Helpful information';
  @api value;

  @track show = true;
  tooltipId = 'tooltip-' + Math.random().toString(36).substring(2, 9);
supportedFileFormatDL = ['.png','.jpg','.jpeg','.pdf','.csv']// US:80695
overwriteFileFormat = true; // 80695
isFileUpload = false; // US: 80695
displayDeedFileUpload = false; // US: 80695
selectedDealer;
@api progressStepper;
//unsupportedBusinessTypes = ['Municipality (Government-Local)','Tribal Government or Instrumentality']; //To store unsupported Business types
unsupportedBusinessTypes = (GC_OCA_Unsupported_Business_Types || '')
    .split(',')
    .map(s => s.trim())
    .filter(Boolean);//To store unsupported Business typesselectedDealerName;
isMobile = false;
checkFieldLength = 0; //Added for 59976
checkACNLength = 0; // Added for 60784
/* START 66110 */
checkIndustryLabel = '';
checkIndustryValue = '';
checkCountryValue = '';
checkSubIndustryFlag = true;
/* END 66110 */
/* START 65064 */
businessTypeSKYC = '';
previousABN = ''; 
updatedABN = ''; 
businessName ='';
/* END 65064 */
businessNameField =false;

label = {
save_exit,
save,
GC_OCA_BusinessInfo_Summary,
GC_OCA_Business_Information_Title,
GC_OCA_Required_Fields,
GC_OCA_Final_Disclosure_Note,
GC_NewCreditApplication_Exit,
GC_OCA_Additional_Owner_Save_Exit_Modal_Message,
GC_NewCreditApplication_Cancel,
GC_NewCreditApplication_Save,
GC_Continue,
GC_CatCardRequest,
GC_OCA_Unsupported_Business_Type,
GC_OCA_UploadTrustDeed, // US:80695
FileUpload_Error,GC_OCA_Business_Name_textbox // US:80695
};

connectedCallback() {
if (FORM_FACTOR == 'Small' || FORM_FACTOR == 'Medium') {
    this.isMobile = true;
}

if (this.index === this.currentIndex) {
    // console.log('check screen---122');
    this.initializeScreen();
    // Call prefill data on component load
    this.prefillOnLoad();
}


// this.dispatchEvent(new CustomEvent('screenLoaded', {
//       currentIndex: this.currentIndex
//    })); Commented by SM

// console.log('check loadStyle before ', gc_oca_css);
loadStyle(this, gc_oca_css + "/street_name.css");
}

renderedCallback() {
if (typeof this.sectionDetail == undefined || typeof this.sectionDetail.fieldDisplayList == undefined) {
    // console.log('sectionDetail in undefined');
    return;
}


    /* START SKYC */
    this.previousABN = this.sectionDetail.ocaDataObj.Federal_Tax_ID_Number__c;
    //this.updatedABN = this.previousABN;
    /* END SKYC */

const fieldDisplayList = this.sectionDetail.fieldDisplayList;
/* START: captured Federal_Tax_ID_Number__c value from metedata, Added for 59976 */
const fedTaxId = fieldDisplayList.find(field => field.fieldApiName === 'Federal_Tax_ID_Number__c');

if (fedTaxId) {
    this.checkFieldLength = fedTaxId.maxLengthField;
}
/* END: captured Federal_Tax_ID_Number__c value from metedata, Added for 59976 */

/* START: captured ACN__c value from metadata, Added for 60784 */
const acnNum = fieldDisplayList.find(field => field.fieldApiName === 'ACN__c');
if (acnNum) {
    this.checkACNLength = acnNum.maxLengthField;
}
/* END: captured ACN__c value from metedata, Added for 60784 */


const shippingField = fieldDisplayList.find(field => field.fieldApiName === 'Account__r.ShippingStreet');
const billingField = fieldDisplayList.find(field => field.fieldApiName === 'Account__r.BillingStreet');

// console.log('Field Value:', shippingField.fieldValue);
const shippingFieldVal = shippingField.fieldValue;
const billingFieldVal = billingField.fieldValue;


if (shippingFieldVal == undefined) {
    this.template.querySelector('.padding_top_custom_shipping').classList.add('padding_top_custom_with_shipping_value_rendered');
}

if (billingFieldVal == undefined) {
    this.template.querySelector('.padding_top_custom_billing').classList.add('padding_top_custom_with_shipping_value_rendered');
}

if (shippingField || billingField) {
    if (shippingFieldVal != undefined) {
        // console.log('Field Value length:', shippingFieldVal.length);
        if (shippingFieldVal.length > 0) {
            // console.log('Field Value:', shippingField.fieldValue);
            this.template.querySelector('.padding_top_custom_shipping').classList.remove('padding_top_custom_with_shipping_value_rendered');
        }

        if (shippingFieldVal.length <= 0) {
            this.template.querySelector('.padding_top_custom_shipping').classList.add('padding_top_custom_with_shipping_value_rendered');
        }
    }

    if ((billingFieldVal != undefined)) {
        if (billingFieldVal.length > 0) {
            this.template.querySelector('.padding_top_custom_billing').classList.remove('padding_top_custom_with_shipping_value_rendered');
        }

        if (billingFieldVal.length <= 0) {
            this.template.querySelector('.padding_top_custom_billing').classList.add('padding_top_custom_with_shipping_value_rendered');
        }
    }
    // console.log('sectionDetail '+JSON.stringify(this.sectionDetail));
}


// added by Navaneeth 
this.template.querySelectorAll('lightning-input').forEach(element => {
    if (element.name == 'Gross_Annual_Revenue__c') {
        element.formatter = 'currency';
    }
});
// added by Anupam
if (typeof this.sectionDetail.fieldDisplayList != 'undefined') {
    let businessTypeValue;
    this.sectionDetail.fieldDisplayList.forEach(field => {
        if (field.conditionalDisplay && field.unsupportedBusinessTypes != '' && field.unsupportedBusinessTypes != undefined && field.unsupportedBusinessTypes != 'undefined') {
               if(field.fieldApiName != 'Federal_Tax_ID_Number__c' && (this.sectionDetail.primaryContact.Portal_Locale__c !='en_AU'||this.sectionDetail.primaryContact.Portal_Locale__c !='en_US'))

                this.unsupportedBusinessTypes = field.unsupportedBusinessTypes.slice(',');

        }

        //Hide fields with conditional type for unsupported business types - US 50062
        let hideField = field.conditionalDisplayType == 'Hide' ? true : false;
        let businessTypesToHide = [];
        if (hideField  && field.unsupportedBusinessTypes != '' && field.unsupportedBusinessTypes != undefined ) {

            businessTypesToHide = field.unsupportedBusinessTypes.slice(',');

        }

        //this will check if Business Type field contains a specific value for which Federal tax id field has to be hidden
        if (field.fieldApiName === 'Business_Type__c') {
            businessTypeValue = field.fieldValue;
            //console.log('businessTypeValue:' + businessTypeValue);
            if (businessTypeValue == 'Trust') {
                this.displayDeedFileUpload = true;
            }
            else{
                this.displayDeedFileUpload = false;
            }
        }
         
        if (businessTypeValue != null && (this.unsupportedBusinessTypes != null || businessTypesToHide != null)) {
            this.displayFedTaxId = this.unsupportedBusinessTypes.includes(businessTypeValue) ? false : true;
            console.log('businessTypesToHide Input' + businessTypesToHide);
            console.log('businessTypeValue Input' + businessTypeValue);
            let displayField = businessTypesToHide.includes(businessTypeValue) ? false : true;
            if (acnNum != null) { //ACN field may not be present if country is not Australia
                this.displayACN = acnNum.unsupportedBusinessTypes.includes(businessTypeValue) ? false : true;
            }
            this.template.querySelectorAll('lightning-input').forEach(element => {
                console.log('element.name First If' +element.name);
                console.log('displayField Input' + displayField);
                console.log('displayFedTaxId Input' + this.displayFedTaxId);
                if ((element.name == 'Federal_Tax_ID_Number__c' && !this.displayFedTaxId && this.sectionDetail.primaryContact.Portal_Locale__c != 'en_AU') || (element.name == 'Gross_Annual_Revenue__c' && !displayField)) {
                   console.log('in 273');
                    element.classList.add('slds-hide');
                    element.required = false;
                } else if (element.name == 'Federal_Tax_ID_Number__c' || element.name == 'Gross_Annual_Revenue__c') {
                    element.required = true;

                } else if (element.name == 'ACN__c' && !this.displayACN) {  // Hide fields for unsupported business types - 60784 story
                    element.classList.add('slds-hide');
                    element.required = false;
                } else if (element.name == 'ACN__c' && this.displayACN) {   // Display ACN for supported business types - 60784 story
                    element.classList.remove('slds-hide');
                    element.required = true;

                }
                
            });
        }
        else {

            // Hide ACN if business type field is blank - 60784 story
            if (businessTypeValue == null) {
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if (element.name === 'ACN__c') {
                        element.classList.add('slds-hide');
                        element.required = false;
                    }
                });
            }
        }
    });
    // Added as part of UserStory#56611
    this.template.querySelectorAll('lightning-combobox,lightning-input').forEach(elements => {
        if (elements.name == 'Dual_Number_of_Employees__c' || elements.name == 'Gross_Annual_Revenue__c') {
            let unsupportedTypes = [];

            //Hide fields for unsupported business types - US 50062
            let field = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === elements.name);
            if (field != null && field.unsupportedBusinessTypes != '' && field.unsupportedBusinessTypes != undefined && field.unsupportedBusinessTypes != 'undefined') {
                unsupportedTypes = field.unsupportedBusinessTypes.slice(',');
                let businessTypeUnsupported = unsupportedTypes.includes(businessTypeValue) ? true : false;
                let hideField = field.conditionalDisplayType == 'Hide' ? true : false;
                if (businessTypeUnsupported && hideField) {
                    elements.classList.add('slds-hide');
                    elements.value = '';
                    elements.required = false;
                } else {
                    elements.classList.remove('slds-hide');
                    elements.required = true;
                }
            }
        }
    });

}
// console.log('@ sectionDetail <<< ' + JSON.stringify(this.sectionDetail));
/* START 66110: Check selected industry and passing to Apex */
if ((this.sectionDetail.primaryContact.MailingCountry == 'US' || this.sectionDetail.primaryContact.Portal_Locale__c == 'en_US') && this.checkSubIndustryFlag == true) {
    setSelectedIndustry({
        selectedIndusry: this.sectionDetail.accountSobj.OCA_Industry__c //this.checkIndustryValue
    }).then(result => {
        const fieldApiNameToReplace = "Sub_CIC_Code__c";
        const field = this.sectionDetail.fieldDisplayList.find(item => item.fieldApiName === fieldApiNameToReplace);
        if (field) {
            //field.fieldValue = '';
            field.picklistOptions = result; // Replace picklistOptions
        }
        this.refreshUI();
        // this.sectionDetail.fieldDisplayList[6].fieldValue = true;
    }).catch(error => {
    });
}
/* END 66110: Check selected industry and passing to Apex */
}



async handleChange(event) {
let targetId = event.target.dataset.targetId;
const fieldName = event.target.name;
    const fieldValue = event.detail.value;
    const fieldLabel = event.target.label;
    //user story 75951
    if(fieldName == 'Account__r.Name'){
        this.businessName = fieldValue;
          return fieldName.placeholderLabel ? 'toolTip_placeHolder' : '';

    }
     //code to show textbox below business name 
     if(fieldName =='Business_Type__c' && (fieldValue =='Sole Proprietor'||fieldValue =='Sole Trader')){
      this.showTextBox = true;
    }  else if(fieldName =='Business_Type__c' && (fieldValue !='Sole Proprietor'||fieldValue !='Sole Trader'))
    {
      this.showTextBox = false;
    }
    //US: 80695 Added by harshdeep for Trust deed file upload feature 
    if (fieldName == 'Business_Type__c' && fieldValue == 'Trust') {
        this.displayDeedFileUpload = true;
    }
    else {
        this.displayDeedFileUpload = false;
    }
    /* START 65064 - SKYC Search & Create Callout */
    if(fieldName == 'Business_Type__c'){
        this.businessTypeSKYC = fieldValue;
    }
    /* END 65064 - SKYC Search & Create Callout */
    /* START 66110: Check selected industry and passing to Apex */
    if ((this.sectionDetail.primaryContact.MailingCountry == 'US' || this.sectionDetail.primaryContact.Portal_Locale__c == 'en_US') && fieldLabel == 'Industry') {
        await setSelectedIndustry({
            selectedIndusry: fieldValue
        }).then(result => {
        const fieldApiNameToReplace = "Sub_CIC_Code__c";
        const field = this.sectionDetail.fieldDisplayList.find(item => item.fieldApiName === fieldApiNameToReplace);
        if (field) {
            field.fieldValue = '';
            field.picklistOptions = result; // Replace picklistOptions
        }
    }).catch(error => {
    });
}
/* END 66110: Check selected industry and passing to Apex */
if (event.target.type === 'checkbox') {
    const checkboxId = event.target.dataset.checkboxId;
    // console.log('check checkbox val--'+event.target.checked);
    const isChecked = event.target.checked;

    // Check if the changed checkbox is "Billing Address same as Physical Address"
    if (checkboxId === 'Billing_Address_same_as_Physical_Address__c' && isChecked == true) {
        // Code to copy Physical Address to Billing Address
        this.copyPhysicalToBilling();
        if (this.template.querySelector('.padding_top_custom_billing')) {
            if (event.detail.value != '') {
                this.template.querySelector('.padding_top_custom_billing').classList.add('padding_top_custom_with_billing_value');
            }
        }

    } else {
        //clear Billing Address
        this.clearBillingAddress();

        if (this.template.querySelector('.padding_top_custom_billing')) {
            if (fieldValue.length <= 0) {
                this.template.querySelector('.padding_top_custom_billing').classList.remove('padding_top_custom_with_billing_value');
            }
        }
    }

    this.sectionDetail.fieldDisplayList[targetId].fieldValue = event.target.checked;
    // console.log('checkbox value --'+event.target.value);
    // this.sectionDetail.fieldDisplayList[targetId].booleanValue = event.target.checked;
    this.sectionDetail.fieldDisplayList[targetId].variant = typeof fieldValue !== undefined && fieldValue !== null && fieldValue !== '' ? '' : 'label-hidden';

} else {
    // console.log('Event Detail:', JSON.stringify(event.detail));
    // console.log('Field Value:'+ event.detail.value);
    // console.log('fieldApiName::::'+ this.sectionDetail.fieldDisplayList[targetId].fieldApiName);

    // Code to set variant  
    if (this.sectionDetail.fieldDisplayList[targetId].fieldApiName == 'Gross_Annual_Revenue__c') {
        this.sectionDetail.fieldDisplayList[targetId].variant = '';
    } else {
        this.sectionDetail.fieldDisplayList[targetId].variant = typeof fieldValue !== undefined && fieldValue !== null && fieldValue !== '' ? '' : 'label-hidden';
    }

    this.refreshUI();
    this.sectionDetail.fieldDisplayList[targetId].fieldValue = event.detail.value;
    // const fieldName = event.target.dataset.checkboxId;

    if (this.sectionDetail.fieldDisplayList[targetId].fieldApiName === 'Federal_Tax_ID_Number__c') {

        if (fieldValue != null) {
            var taxId = fieldValue.replace(/\D/g, '');
            if ((fieldValue.length != taxId.length)
                || (taxId.length < this.sectionDetail.fieldDisplayList[targetId].maxLengthField && this.sectionDetail.primaryContact.Portal_Locale__c == 'en_US')) {
                this.checkFieldLength = this.sectionDetail.fieldDisplayList[targetId].maxLengthField; //Added for 59976
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if (element.name == 'Federal_Tax_ID_Number__c') {
                        element.setCustomValidity(GC_OCA_FEDERAL_ID_INVALID);
                        element.reportValidity();

                        element.value = null;
                        return false;
                    }
                });
            } else if (taxId.length > 0 && taxId.length < this.checkFieldLength && this.sectionDetail.primaryContact.Portal_Locale__c == 'en_AU') {
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if (element.name == 'Federal_Tax_ID_Number__c') {
                        element.setCustomValidity(GC_OCA_ABN_Invalid);
                        element.reportValidity();
                        element.value = null;
                        return false;
                    }
                });

            }

            else {
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if (element.name == 'Federal_Tax_ID_Number__c') {
                        element.setCustomValidity('');
                        element.reportValidity();
                        return false;
                    }
                });
            }
        }
        this.updatedABN = event.detail.value; 
    }

    // ACN validation to allow only numbers - 60784
    if (this.sectionDetail.fieldDisplayList[targetId].fieldApiName === 'ACN__c') {

        if (fieldValue != null) {
            var acnNum = fieldValue.replace(/\D/g, '');
            const rawACN = event.detail.value;
            var maxLen = this.sectionDetail.fieldDisplayList[targetId].maxLengthField; // expect 9                  
            
            if ((fieldValue.length != acnNum.length)) {

                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if (element.name == 'ACN__c') {
                        element.setCustomValidity(GC_OCA_FEDERAL_ID_INVALID);
                        element.reportValidity();
                        element.value = null;
                        return false;
                    }
                });
            } else if (acnNum.length > 0 && acnNum.length < maxLen) {
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if (element.name == 'ACN__c') {
                        element.setCustomValidity(GC_OCA_ACN_Invalid);
                        element.reportValidity();
                        element.value = null;
                        return false;
                    }
                });

            }
            else {
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if (element.name == 'ACN__c') {
                        element.setCustomValidity('');
                        element.reportValidity();
                        return false;
                    }
                });

            }
        }
    }


    if (this.sectionDetail.fieldDisplayList[targetId].fieldApiName === 'Account__r.BillingState') {
        var selectedStateLabel = event.target.options.find(opt => opt.value === fieldValue).label;
        var selectedStateValue = event.target.options.find(opt => opt.value === fieldValue).value;

        if (selectedStateLabel === 'California' || selectedStateLabel === 'New York') {
            this.displayDisclosure = true;
        } else {
            this.displayDisclosure = false;
            //    console.log('check state11' + selectedStateLabel);
        }
    }

    if (this.sectionDetail.fieldDisplayList[targetId].fieldApiName === 'Account__r.Cust_Business_Start_Date__c') {
        var enteredDate = event.detail.value;

        if (enteredDate != null) {
            var currentDate = new Date();

            if (Date.parse(enteredDate) > currentDate) {
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if (element.name == 'Account__r.Cust_Business_Start_Date__c') {
                        element.setCustomValidity(GC_OCA_Futuredate);
                        element.reportValidity();
                        element.value = null;
                        return false;
                    }
                });
            } else {
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if (element.name == 'Account__r.Cust_Business_Start_Date__c') {
                        element.setCustomValidity('');
                        element.reportValidity();
                        return false;
                    }
                });
            }
        }
    }

    if ((this.sectionDetail.fieldDisplayList[targetId].fieldApiName === 'Account__r.ShippingStreet')) {
        if (this.template.querySelector('.padding_top_custom_shipping')) {
            if (event.detail.value != '') {
                this.template.querySelector('.padding_top_custom_shipping').classList.add('padding_top_custom_with_shipping_value');
            }
            // console.log('test remove 0-- '+fieldValue.length);
            if (fieldValue.length <= 0) {
                this.template.querySelector('.padding_top_custom_shipping').classList.remove('padding_top_custom_with_shipping_value');
            }
        }

    }

    if (this.sectionDetail.fieldDisplayList[targetId].fieldApiName == 'Account__r.BillingStreet') {
        if (this.template.querySelector('.padding_top_custom_billing')) {

            if (fieldValue.length <= 0) {
                this.template.querySelector('.padding_top_custom_billing').classList.add('padding_top_custom_with_billing_value');
            }

            // console.log('test remove 0-- '+fieldValue.length);
            if (fieldValue.length <= 0) {
                this.template.querySelector('.padding_top_custom_billing').classList.remove('padding_top_custom_with_billing_value');
            }
        }

    }
    //added by Anupam
    if (this.sectionDetail.fieldDisplayList[targetId].fieldApiName == 'Business_Type__c') {
        let element;
        let acnElement;
        let unsupportedTypes = [];
        //let businessType = this.sectionDetail.fieldDisplayList[targetId].fieldValue; // US 91359
        const businessType = event.detail.value; // 
        console.log('Selected business type:', businessType);
        // US91359 CHANGES START
        if (this.unsupportedBusinessTypes && this.unsupportedBusinessTypes.includes(businessType) && this.sectionDetail.primaryContact.Portal_Locale__c == 'en_US') {
            this.unsupportedTypePopup = true;

            const businessTypeCmp = this.template.querySelector(
                'lightning-combobox[name="Business_Type__c"]'
            );
            if (businessTypeCmp) {
                businessTypeCmp.setCustomValidity(this.label.GC_OCA_Unsupported_Business_Type);
                businessTypeCmp.reportValidity();
            }
        } else {
            const businessTypeCmp = this.template.querySelector(
                'lightning-combobox[name="Business_Type__c"]'
            );
            if (businessTypeCmp) {
                businessTypeCmp.setCustomValidity('');
                businessTypeCmp.reportValidity();
            }
        }
        // US91359 CHANGES END
        this.template.querySelectorAll('lightning-input').forEach(elements => {
            if (elements.name == 'Federal_Tax_ID_Number__c') {
                element = elements;
            }
            if (elements.name == 'ACN__c') {
                acnElement = elements;
            }

            //Hide fields for unsupported business types - US 50062
            let field = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === elements.name);
            //console.log('in 374'+field.unsupportedBusinessTypes);

            if (field != null && field.unsupportedBusinessTypes != '' && field.unsupportedBusinessTypes != undefined && field.unsupportedBusinessTypes != 'undefined') {
                 //unsupportedTypes = field.unsupportedBusinessTypes.slice(','); // US91359
                // US91359 CHANGES START
                 unsupportedTypes = String(field.unsupportedBusinessTypes)
                    .split(',')
                    .map(s => s.trim())
                    .filter(Boolean);
                // US91359 CHANGES END
                let businessTypeUnsupported = unsupportedTypes.includes(businessType) ? true : false;
                let hideField = field.conditionalDisplayType == 'Hide' ? true : false;
                console.log('in 646'+hideField);
                if (businessTypeUnsupported && hideField && elements.name != 'Federal_Tax_ID_Number__c' && this.sectionDetail.primaryContact.Portal_Locale__c != 'en_AU' ) {
                    
                console.log('in 648'+hideField);

                    elements.classList.add('slds-hide');
                    elements.required = false;
                    
                } else {

                     console.log('in 649'+hideField);

                    elements.classList.remove('slds-hide');
                    elements.required = true;
                }
            }
        });

        if (acnElement != null) { //ACN may not be present if country is not Australia
            if (this.unsupportedBusinessTypes.includes(this.sectionDetail.fieldDisplayList[targetId].fieldValue)) {
                //to hide and clear the ACN value  - 60784 story
                acnElement.classList.add('slds-hide');
                acnElement.value = '';
                acnElement.required = false;
            } else {
                acnElement.classList.remove('slds-hide');
                acnElement.required = true;
            }
        }

        if (this.unsupportedBusinessTypes.includes(this.sectionDetail.fieldDisplayList[targetId].fieldValue)) {
        // if (this.unsupportedBusinessTypes.includes(businessType)){
            //to hide and wipe out Federal Tax Id Number field
           if(this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName != 'Federal_Tax_ID_Number__c') && 
            this.sectionDetail.primaryContact.Portal_Locale__c != 'en_AU')
           {
            element.classList.add('slds-hide');
           // element.value = '';
            element.required = false;
           }
           else{
                         console.log('in 687');

             element.classList.remove('slds-hide');
            element.required = true;
           }
            // this.displayFedTaxId = false;
        } else {
             console.log('in 683');

            element.classList.remove('slds-hide');
            element.required = true;
            // this.displayFedTaxId = true;
        }

        // Added as part of UserStory#56611
        this.template.querySelectorAll('lightning-combobox').forEach(elements => {
            if (elements.name == 'Dual_Number_of_Employees__c') {
                let unsupportedTypes = [];

                //Hide fields for unsupported business types - US 50062
                let field = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === elements.name);
                if (field != null && field.unsupportedBusinessTypes != '' && field.unsupportedBusinessTypes != undefined && field.unsupportedBusinessTypes != 'undefined') {
                    unsupportedTypes = field.unsupportedBusinessTypes.slice(',');
                    let businessTypeUnsupported = unsupportedTypes.includes(businessType) ? true : false;
                    let hideField = field.conditionalDisplayType == 'Hide' ? true : false;
                    if (businessTypeUnsupported && hideField ) {
                        elements.classList.add('slds-hide');
                        elements.value = '';
                        elements.required = false;
                    } else {
                        elements.classList.remove('slds-hide');
                        elements.required = true;
                    }
                }
            }
        });
        // For unsupported business types, display a pop-up
        if (this.sectionDetail.fieldDisplayList[targetId].unsupportedBusinessTypes != '' && this.sectionDetail.fieldDisplayList[targetId].unsupportedBusinessTypes != undefined) {
            //console.log('Unsupported Type on Change');
            let unsupportedTypes = this.sectionDetail.fieldDisplayList[targetId].unsupportedBusinessTypes.slice(',');
            if (unsupportedTypes.includes(businessType)) {
                this.unsupportedTypePopup = true;
            }
        }

    }
}
/*console.log('@ Field Details: \n'
+ 'fieldValue <<< ' + fieldValue + '\n'
+ 'fieldLabel <<< ' + fieldLabel + '\n'
+ 'fieldApiName <<< ' + this.sectionDetail.fieldDisplayList[targetId].fieldApiName + '\n'
+ 'maxLengthField <<< ' + this.sectionDetail.fieldDisplayList[targetId].maxLengthField + '\n'
+ 'regexPattern <<< ' + this.sectionDetail.fieldDisplayList[targetId].regexPattern + '\n'
// + 'sectionDetail <<< ' + JSON.stringify(this.sectionDetail) + '\n'
);*/
}


// Added by Ashwini K - Function to copy Physical Address values to Billing Address
copyPhysicalToBilling() {
// Loop through fieldDisplayList to find and copy the address fields
this.sectionDetail.fieldDisplayList.forEach(field => {
    if (field.fieldApiName === 'Account__r.ShippingCountry') {
        this.setBillingAddressField('Account__r.Billing_Country_OCA__c', field.fieldValue);
    }
    if (field.fieldApiName === 'Account__r.ShippingStreet') {
        this.setBillingAddressField('Account__r.BillingStreet', field.fieldValue);
    }
    if (field.fieldApiName === 'Account__r.ShippingCity') {
        this.setBillingAddressField('Account__r.BillingCity', field.fieldValue);
    }
    if (field.fieldApiName === 'Account__r.ShippingState') {
        var selectedStateLabel = field.picklistOptions.find(opt => opt.value === field.fieldValue).label;
        if (selectedStateLabel === 'California' || selectedStateLabel === 'New York') {
            this.displayDisclosure = true;
        } else {
            this.displayDisclosure = false;
        }
        this.setBillingAddressField('Account__r.BillingState', field.fieldValue);
    }
    if (field.fieldApiName === 'Account__r.ShippingPostalCode') {
        this.setBillingAddressField('Account__r.BillingPostalCode', field.fieldValue);
    }
    ///this.setVariantBillingAddressField(field.variant);

    if (field.fieldApiName === 'Billing_Address_same_as_Physical_Address__c') {
        this.setBooleanValue('Billing_Address_same_as_Physical_Address__c', true);
    }

});
this.refreshUI();
};

// Added by Ashwini K - Function to clear Billing Address if checkbox is unchecked
clearBillingAddress() {
this.sectionDetail.fieldDisplayList.forEach(field => {
    // console.log('field.variant clear --'+field.variant);
    if (field.fieldApiName === 'Account__r.Billing_Country_OCA__c') {
        this.setBillingAddressField('Account__r.Billing_Country_OCA__c', '');
        field.variant = 'label-hidden';
    }
    if (field.fieldApiName === 'Account__r.BillingStreet') {
        this.setBillingAddressField('Account__r.BillingStreet', '');
        field.variant = 'label-hidden';
    }
    if (field.fieldApiName === 'Account__r.BillingCity') {
        this.setBillingAddressField('Account__r.BillingCity', '');
        field.variant = 'label-hidden';
    }
    if (field.fieldApiName === 'Account__r.BillingState') {
        this.setBillingAddressField('Account__r.BillingState', '');
        field.variant = 'label-hidden';
    }
    if (field.fieldApiName === 'Account__r.BillingPostalCode') {
        this.setBillingAddressField('Account__r.BillingPostalCode', '');
        field.variant = 'label-hidden';
    }
    // this.setVariantBillingAddressField(field.variant);
    if (field.fieldApiName === 'Billing_Address_same_as_Physical_Address__c') {
        this.setBooleanValue('Billing_Address_same_as_Physical_Address__c', false);
    }
});

this.refreshUI();
}

setBillingAddressField(apiName, value) {
const billingField = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === apiName);
if (billingField) {
    billingField.fieldValue = value;
    if (value) {
        billingField.variant = '';
    }
}
}

setBooleanValue(apiName, booleanValue) {
const field = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === apiName);
if (field) {
    field.booleanValue = booleanValue;
}
}

setVariantBillingAddressField(value) {
const setVariant = this.sectionDetail.fieldDisplayList.find(field => field.variant);
if (value == 'label-hidden') {
    setVariant.variant = '';
}
}

refreshUI() {
// This method forces a re-render of the component
this.sectionDetail = { ...this.sectionDetail };
this.checkSubIndustryFlag = false;
}

//set state Abbreviation as value in sf record.
get stateOptions() {
const options = this.stateList.map(state => ({
    label: state.Name,
    value: state.Abbreviation__c
}));
}

@api
handleCheckRequireFields() {
this.currentData = {};
try {
    const allValid = [...this.template.querySelectorAll('lightning-input,lightning-combobox,c-gc_oca_genericphonefield,c-gc_oca_dealer-search')]
        // const allValid = [ ...this.template.querySelectorAll('lightning-input,lightning-combobox,c-gc_oca_genericphonefield' )]
        // const allValid = [ ...this.template.querySelectorAll('lightning-input,lightning-combobox')]
        .reduce((validSoFar, inputCmp) => {
            // console.log('is hidden ', inputCmp.classList.contains('slds-hide'));
            if (inputCmp.classList.contains('slds-hide')) {
                inputCmp.required = false;
            }

            let isValid = false;
            //  console.log('check inputCmp--'+JSON.stringify(inputCmp));

            let value = inputCmp.value;


            let isRequired = inputCmp.required;
            let fieldName = inputCmp.fieldName;

            this.currentData[fieldName] = value;
            isValid = isRequired ? !!value : true;

            //console.log('Is Valid --' + isValid);
            //console.log('inputCmp.name--'+inputCmp.name);
            //console.log('Is required --' + inputCmp.required);
            //console.log('inputCmp value --'+inputCmp.value);
            //console.log('check  validsofar--'+validSoFar+'--- is valid---'+isValid);


            //if(inputCmp.name != 'Account__r.Cust_Business_Start_Date__c' && inputCmp.name != 'Federal_Tax_ID_Number__c' ) {
            // if(inputCmp.name == 'Federal_Tax_ID_Number__c' && inputCmp.value =='' && !this.displayFedTaxId) {
            //     return validSoFar && isValid;
            // }
            if (inputCmp.name != 'Account__r.Cust_Business_Start_Date__c' && inputCmp.name != 'Federal_Tax_ID_Number__c' && inputCmp.name != undefined) {
                if (!isValid) {
                    if (inputCmp.name == 'Business_Phone__c') {

                        this.template.querySelectorAll('lightning-input.request-transfer-form, c-gc_oca_genericphonefield').forEach((child) => {
                            // this.template.querySelectorAll('lightning-input, c-gc_oca_genericphonefield').forEach((child)=>{
                            // console.log('check phone reportValidity --'+child.reportValidity());
                            inputCmp = child.reportValidity();
                        });
                        return false;
                    } else
                        if (inputCmp.name == 'Dealer_Name__c') {
                            let isDealerValid = true; // Assume valid unless proven otherwise
                            this.template.querySelectorAll('c-gc_oca_dealer-search').forEach((dealerChild) => {
                                const isChildValid = dealerChild.reportValidity(); // Validate child component
                                if (!isChildValid) {
                                    isDealerValid = false; // Mark as invalid if any child fails
                                }
                            });
                            // If searchTerm is defined and valid, return true
                            if (inputCmp.searchTerm) {
                                return true;
                            }

                            // If not valid, return false
                            return isDealerValid;
                        }

                        else {
                            inputCmp.checkValidity();
                            inputCmp.setCustomValidity(requiredFieldMissing);
                            inputCmp.reportValidity();
                        }
                } else {
                    //   console.log('check value 433 --'+inputCmp.value);

                    if (inputCmp.name == 'Business_Phone__c' && inputCmp.value != '') {
                        // return isValid;
                        return validSoFar && isValid;
                    } else if (inputCmp.name == 'Dealer_Name__c') {
                        if ((inputCmp.value != '' || inputCmp.searchTerm != '')) {
                            return validSoFar && isValid;
                        }
                    } else {
                        //  console.log('check name 422 --'+inputCmp.name);
                        inputCmp.setCustomValidity('');
                        inputCmp.reportValidity();
                    }
                }
                // console.log('final check 1 --'+ inputCmp.name , validSoFar && isValid && inputCmp.checkValidity());
                return validSoFar && isValid && inputCmp.checkValidity();
                // return true;
            } else {
                // console.log('final check 2 --'+ inputCmp.name, 'validSoFar-', validSoFar, 'isValid-',  isValid);
                return validSoFar && isValid;
            }


        }, true);

    //  console.log('check allValid 285 --'+allValid);

    const allCustomValid = [...this.template.querySelectorAll('lightning-input')]
        .reduce((validSoFarFirst, inputCmpFirst) => {

            if (inputCmpFirst.classList.contains('slds-hide')) {
                inputCmpFirst.required = false;
            }

            let isValidFirst = false;
            let valueFirst = inputCmpFirst.value;
            let isRequiredFirst = inputCmpFirst.required;
            let fieldNameFirst = inputCmpFirst.fieldName;
            this.currentData[fieldNameFirst] = valueFirst;
            isValidFirst = isRequiredFirst ? !!valueFirst : true;

            if (inputCmpFirst.name == 'Account__r.Cust_Business_Start_Date__c' || inputCmpFirst.name == 'Federal_Tax_ID_Number__c' || inputCmpFirst.name == 'ACN__c') {
                if (!isValidFirst) {
                    inputCmpFirst.checkValidity();
                    if (inputCmpFirst.name == 'Account__r.Cust_Business_Start_Date__c') {
                        inputCmpFirst.setCustomValidity(GC_OCA_Futuredate);
                    } else if (inputCmpFirst.name === 'Federal_Tax_ID_Number__c') {
                        inputCmpFirst.setCustomValidity(GC_OCA_FEDERAL_ID_INVALID);
                    } else if (inputCmpFirst.name === 'ACN__c') {  // Validation for ACN null check - 60784
                        inputCmpFirst.setCustomValidity(GC_OCA_FEDERAL_ID_INVALID);
                    }

                    inputCmpFirst.reportValidity();
                } else {
                    if (valueFirst != null) {
                        if (inputCmpFirst.name == 'Account__r.Cust_Business_Start_Date__c') {
                            var currentDate = new Date();

                            if (Date.parse(valueFirst) > currentDate) {
                                inputCmpFirst.setCustomValidity(GC_OCA_Futuredate);
                                inputCmpFirst.reportValidity();
                                inputCmpFirst.value = null;
                                return false;
                            } else {
                                return validSoFarFirst && isValidFirst;
                            }
                        } else if (inputCmpFirst.name == 'Federal_Tax_ID_Number__c') {
                            //added by Anupam

                            if (!this.displayFedTaxId) {
                                //    inputCmpFirst.value = ''; //Commented out for US 56943
                                return true;
                            }

                            if (valueFirst != null) {
                                const maxLength = parseInt(this.checkFieldLength);//9; //This value was hardcoded, changed for 59976
                                var taxId = valueFirst.replace(/\D/g, '');
                                if ((valueFirst.length != taxId.length) || (taxId.length < maxLength && this.sectionDetail.primaryContact.Portal_Locale__c == 'en_US')) {
                                    inputCmpFirst.checkValidity();
                                    inputCmpFirst.setCustomValidity(GC_OCA_FEDERAL_ID_INVALID);
                                    inputCmpFirst.reportValidity();
                                    return false;
                                } else if (taxId.length < maxLength && this.sectionDetail.primaryContact.Portal_Locale__c == 'en_AU') {
                                    inputCmpFirst.checkValidity();
                                    inputCmpFirst.setCustomValidity(GC_OCA_ABN_Invalid);
                                    inputCmpFirst.reportValidity();
                                    return false;
                                }
                                
                                else {
                                    inputCmpFirst.setCustomValidity('');
                                    return validSoFarFirst && isValidFirst;
                                }
                            }
                        } else if (inputCmpFirst.name === 'ACN__c' && this.displayACN) { // Skip validation if ACN is hidden else perform validation  - 60784 story

                            if (valueFirst != null) {
                                const maxLength = parseInt(this.checkACNLength);
                                var acnValue = valueFirst.replace(/\D/g, '');

                                if (valueFirst.length !== acnValue.length) {
                                    inputCmpFirst.checkValidity();
                                    inputCmpFirst.setCustomValidity(GC_OCA_FEDERAL_ID_INVALID);
                                    inputCmpFirst.reportValidity();
                                    return false;
                                } else if (acnValue.length < maxLength){
                                    inputCmpFirst.checkValidity();
                                    inputCmpFirst.setCustomValidity(GC_OCA_ACN_Invalid);
                                    inputCmpFirst.reportValidity();
                                    return false;
                                }
                                else {
                                    inputCmpFirst.setCustomValidity('');
                                    return validSoFarFirst && isValidFirst;
                                }
                            }
                        }
                    }
                }
            }

            return validSoFarFirst && isValidFirst;
        }, true);

    return (allValid && allCustomValid);
} catch (error) {
    // Handle the error accordingly (e.g., display a notification, return false, etc.)
    // console.log('check error - '+JSON.stringify(error));
    // console.log('check error2 - '+error);

    return false;
}

}

@api getSectionData() {
// console.log({'objectApiName':this.sectionDetail.objectApiName , 'data':this.currentData, 'sectionApiName' : this.sectionDetail.sectionApiName});
return { 'objectApiName': this.sectionDetail.objectApiName, 'data': this.currentData, 'sectionApiName': this.sectionDetail.sectionApiName };
}

get sectionTitle() {
if (this.sectionDetail) {
    let customLabel = getLabel(this.sectionDetail.sectionApiName);
    if (customLabel !== "") {
        return customLabel;
    } else {
        return this.sectionDetail.sectionTitle;
    }
}
return "";
}



@api updateText(event, calledByStepper, jumpToIndex) {
let allValid = this.handleCheckRequireFields();
//  US: 80695 Added by harshdeep for Trust deed file upload validation
const deedupload = this.template.querySelector('c-gc_oca_gbl_fileupload[data-section="OCA BI Upload"]');
const deeduploadValid = deedupload?.validate();
//console.log('deeduploadValid:'+ deeduploadValid);
 this.sectionDetail.fieldDisplayList.forEach(field => {
        if (field.fieldApiName === 'Account__r.Name') {
           
                field.fieldValue = this.businessName;
            }
        });
if (!allValid) {
    const event = new ShowToastEvent({
        variant: 'error',
        title: 'Online Application',
        message: requiredFieldMissing,
    });
    this.dispatchEvent(event);
} else if (this.isPhoneValid === false) {
    const event = new ShowToastEvent({
        variant: 'error',
        title: 'Online Application',
        message: invalidPhone,
    });
    this.dispatchEvent(event);
}

else if (this.selectedDealer != undefined && this.selectedDealer.enrolledPilot == false && this.pilotProgramEnabledForDual == true) {
    const event = new ShowToastEvent({
        variant: 'error',
        title: "Error: Dealer Selection Doesn't Match",
        message: pilotprogramdealererror,
        mode: 'sticky'
    });
    this.dispatchEvent(event);
}
//  US: 80695 Added by harshdeep for Trust deed file upload validation
else if (deeduploadValid == false && this.isFileUpload == true) {
        const event = new ShowToastEvent({
            variant: 'error',
            title: 'Online Application',
            message: FileUpload_Error,
        });
        this.dispatchEvent(event);
}
else {
    this.isLoading = true; // Show spinner
    this.sectionDetail.fieldDisplayList.forEach(field => {
        if (field.fieldApiName === 'Dealer_Name__c') {
             //console.log('Dealer Value in Next ' + JSON.stringify(this.selectedDealer) );
            if (this.selectedDealer != undefined) {
                field.fieldValue = this.selectedDealer.id;
                 //console.log('Dealer Value in Next 2 ' + this.selectedDealer.id);
            }
        } else if (field.fieldApiName === 'Federal_Tax_ID_Number__c' && this.sectionDetail.primaryContact.Portal_Locale__c != 'en_AU') {
            //to wipe out the Federal Tax ID Number value
            if (!this.displayFedTaxId) {
                field.fieldValue = '';
            }
        } else if (field.fieldApiName === 'ACN__c') {
            //to wipe out the ACN value
            if (!this.displayACN) {
                field.fieldValue = '';
            }
        }
    });

    let indexNumber;
    if (calledByStepper) {
        indexNumber = jumpToIndex;
    } else {
        indexNumber = this.currentIndex + 1;
    }
    const steps = this.progressStepper;
    const currentStep = steps[indexNumber].name;
    let saveSetting = {
        screenDetailsData: JSON.stringify(this.sectionDetail),
        currentComponent: this.currentComponent,
        calledFromNext: true,
        sectionIndex: indexNumber,
        screenName: currentStep
    };


    const jsonString = JSON.stringify(saveSetting);
    const base64Token = btoa(unescape(encodeURIComponent(jsonString)));
    getsignedEncryption({ token: base64Token })
        .then((result) => {
            this.encryptedData = result;

            getSaveSettings({
                token: this.encryptedData
            }).then(result => {
                return submitGeocodeQueueJob({ accountId: this.sectionDetail.ocaDataObj.Retail_Account__c });
            }).then(result => {
                return submitGeocodeQueueJob({ accountId: this.sectionDetail.accountSobj.Id });
            }).then(result => {
                    /* START 65064 - SKYC Search & Create Callout */
                    //console.log('[#] ABN <<< ' + '\n' + 'previousABN: ' + this.previousABN +'\n'+ 'updatedABN: ' + this.updatedABN);
                    if(this.updatedABN != this.previousABN){
                        this.skycCall();
                    }
                    //this.skycCall();
                    /* END 65064 - SKYC Search & Create Callout */
                this.handleNextScreen();
                this.isLoading = false; // Hide spinner 
                 //console.log('business currindex--'+this.currentIndex);
                // this.hideSpinner = true;
            }).catch(error => {
                this.isLoading = false; // Hide spinner if there's an error
                 //console.log("error---"+error.body.message);
                const event = new ShowToastEvent({
                    variant: 'error',
                    title: 'Online Application',
                    message: error.body.message,
                });
                this.dispatchEvent(event);
                //  console.log('business error--'+error);
                //  console.log('business error11--'+JSON.stringify(error));


            });
        })
        .catch(error => {
            // console.error('Error verificationStatusComplete token:', error);
        });

}

return allValid;
}

/* START 65064 - SKYC Search & Create Callout */
skycCall(){
    let isBusunessType = this.sectionDetail.ocaDataObj.Business_Type__c != undefined ? this.sectionDetail.ocaDataObj.Business_Type__c : this.businessTypeSKYC;
    
    // console.log('[#] allValid <<< ' + this.sectionDetail.ocaDataObj.allValid);
        if(isBusunessType == 'Company' || isBusunessType == 'Trust' || isBusunessType == 'Sole Trader' || isBusunessType == 'Partnership'){
            
            searchAndCreateSKYCCallout({
                ocaId: this.sectionDetail.ocaDataObj.Id,
                ocaName: this.sectionDetail.ocaDataObj.Name,
                ownerId: this.sectionDetail.ocaDataObj.OwnerId
            }).then((result)  => {
                // console.log('[#] param <<< ' + this.sectionDetail.ocaDataObj.Id + ' ' + this.sectionDetail.ocaDataObj.Name + ' ' + this.sectionDetail.ocaDataObj.OwnerId);
            }).catch(error => {
                // console.error('Error verificationStatusComplete token:', error);
            });

        //----------
        //this.sectionDetail = {...this.sectionDetail.fieldDisplayList, extIdChange: true};
        //this.refreshUI();
        //console.log('[#] sectionDetail <<< ' + JSON.stringify(this.sectionDetail));
        //----------
        }
}
/* START 65064 - SKYC Search & Create Callout */

openConfirmBox() {
this.showConfirmPopup = true;
}
saveandexit(event) {

//    console.log('saveandexit --');
this.isLoading = true; // Show spinner
this.sectionDetail.fieldDisplayList.forEach(field => {
    // if (field.fieldApiName === 'Account__r.BillingState' || field.fieldApiName === 'Account__r.ShippingState' ) { 
    // 	var selectedStateLabel = field.picklistOptions.find(opt => opt.value === field.fieldValue).label;
    //     console.log('saveandexit --3.1--'+selectedStateLabel);

    //     if(typeof selectedStateLabel !=''){
    // 	        field.fieldValue = selectedStateLabel;
    //     }
    // }

    if (field.fieldApiName === 'Dealer_Name__c') {
        if (this.selectedDealer != undefined) {
            field.fieldValue = this.selectedDealer.id;
            //  console.log('Dealer Value in Save Exit '+ this.selectedDealer.id );
        }
    }
    if (field.fieldApiName === 'Account__r.Name') {
           
                field.fieldValue = this.businessName;
            }

    //  if (field.fieldApiName === 'Federal_Tax_ID_Number__c' ) { 
    //     if(!this.displayFedTaxId) {
    //         field.fieldValue = '';
    //     }
    // }

    // this.isPhoneValid = true ? null : this.isPhoneValid;

    if (field.fieldApiName === 'Business_Phone__c') {
        //// console.log('isPhoneValid Save Exit '+ this.isPhoneValid );
        if (this.isPhoneValid === false) {
            field.fieldValue = null;
            this.isLoading = false;

            // const event = new ShowToastEvent({
            //     variant: 'error',
            //     title: 'Online Application',
            //     message: invalidPhone,
            // });
            // this.dispatchEvent(event);                                   
        }
    }
});
// if (!this.isPhoneValid) {
//     // //console.log('Form validation failed, stopping further actions.');
//     return; // Stop saving if phone is invalid
// }
const indexNumber = this.currentIndex;
const steps = this.progressStepper;
const currentStep = steps[indexNumber].name;
let saveSetting = {
    screenDetailsData: JSON.stringify(this.sectionDetail),
    currentComponent: this.currentComponent,
    calledFromNext: false,
    sectionIndex: indexNumber,
    screenName: currentStep
};


const jsonString = JSON.stringify(saveSetting);
const base64Token = btoa(unescape(encodeURIComponent(jsonString)));
getsignedEncryption({ token: base64Token })
    .then((result) => {
        this.encryptedData = result;
        getSaveSettings({
            token: this.encryptedData
        }).then(result => {
            // console.log('Successfully Saved');
            this[NavigationMixin.Navigate]({
                type: 'comm__namedPage',
                attributes: {
                    name: 'GC_OCA_Tab__c'
                }
            });
            this.isLoading = false;
        }).catch(error => {
            // console.log('Failed Save'+JSON.stringify(error));
            this.isLoading = false;
        });
        this.showConfirmPopup = false;
    })
    .catch(error => {
        // console.error('Error verificationStatusComplete token:', error);
    });
}
initializeScreen() {
// console.log('this.componentName '+this.componentName)
getScreenSettings({
    screenName: this.componentName,
    ocaType: 'catcard'

}).then(result => {

    //console.log('@@ ', JSON.stringify(result))
    //   console.log('result.Sequence' + result.Sequence);
    //   console.log('this.index' + this.index);
    //   console.log('this.index11' + this.currentIndex);
    if (this.index === this.currentIndex) {
        this.displayScreen = true;
        // console.log('inside221--'+this.displayScreen );
    }
    this.recId = result.recordId;
    //console.log('this.recId:'+ this.recId);
    this.sectionDetail = result;
    this.sectionDetailUpdated = result;
    this.ocaWrapper = result.ocaWrapper;
    this.pilotProgramEnabledForDual = result.isPilotProgramEnabledForDual;
   //  console.log('check returned data' + JSON.stringify(result));
    // console.log('check returned oca' + JSON.stringify(this.ocaWrapper));
    // this.uuid = this.sectionDetail.uuid;
    if (typeof this.sectionDetail.fieldDisplayList != 'undefined') {
        this.sectionDetail.fieldDisplayList.forEach(field => {
         //   if(field.isfileupload == 'Industry')
            /* START 66110 */
            // console.log('@ label >>> ' + field.fieldApiName + ' | ' + field.fieldLabel + ' | ' + field.fieldValue);
            if (field.fieldLabel == 'Industry') {
                this.checkIndustryLabel = field.fieldLabel;
                this.checkIndustryValue = field.fieldValue;
            }
            //bug 88358
            if(field.fieldApiName == 'Account__r.Name'){
                this.businessName = field.fieldValue;
                this.businessNameField = true;
            }
            if (field.fieldLabel == 'Country ') {
                this.checkCountryValue = field.fieldValue;
            }
            //code to show textbox below business name 
             if(field.fieldApiName == 'Business_Type__c' && (field.fieldValue == 'Sole Proprietor'||field.fieldValue =='Sole Trader')){
                this.showTextBox = true;
             }
            /* END 66110 */
                /* START SKYC */
                //console.log('[#] Init <<< ' + field.fieldApiName + ' | ' + field.fieldValue);
                if(field.fieldApiName === 'Federal_Tax_ID_Number__c'){
                    this.updatedABN = field.fieldValue;
                    //console.log('[#] Init <<< ' + this.previousABN + ' | ' + this.updatedABN);
                }
                /* START SKYC */
            if (field.fieldApiName === 'Account__r.BillingState') {
                var selectedStateLabel = field.picklistOptions.find(opt => opt.value === field.fieldValue).label;
                if (selectedStateLabel === 'California' || selectedStateLabel === 'New York') {
                    this.displayDisclosure = true;
                }

            }
            if (field.fieldApiName === 'Account__r.Cust_DBA__c' || field.fieldApiName === 'Account__r.Name') {
                if (field.fieldValue && field.fieldValue.includes('oca')) {
                    let businessNameInput = field.fieldValue;
                    if (businessNameInput && businessNameInput.endsWith('oca')) {
                        businessNameInput = businessNameInput.substring(0, businessNameInput.length - 3);
                        field.fieldValue = businessNameInput;
                    }
                    // field.fieldValue = '';
                }
            }
            if (field.fieldApiName === 'Dealer_Name__c') {
                // field.fieldValue = '';
                // 60774-- Dealer selection from pilot page
                var selectedDealer = 'selectedDealer';
                // console.log('Cookie', document.cookie);
                var selectedDealerval = document.cookie.split('; ').find(row => row.startsWith(`${selectedDealer}=`))?.split('=')[1];
                // console.log('Cookie retrived ' + JSON.stringify(selectedDealerval));
                if(field.fieldValue == null &&  selectedDealerval != undefined) {
                    var selectedDealerObj = JSON.parse(selectedDealerval);
                    //console.log('Cookie retrived selectedDealerObj ' + JSON.stringify(selectedDealerObj));
                    this.sectionDetail.fieldDisplayList.forEach(field => {
                        if (field.fieldApiName == 'Dealer_Name__c') {
                            //console.log(' inside Dealer_Name__c');
                            field.fieldValue = selectedDealerObj.id;
                            field.displayValue = selectedDealerObj.dealerName;
                            // this.selectedDealer = selectedDealerObj;
                            this.selectedDealerName = selectedDealerObj.dealerName;
                        }
                    });
                }
                //End -- 60774-- Dealer selection from pilot page
                //console.log('Dealer::: ' + field.fieldValue); 
            }
          //  US: 80695 Added by harshdeep for Trust deed file upload validation
            if (field.isfileupload === true && field.fieldApiName === 'Id') {
                this.isFileUpload = true;
            }
            if (field.type === 'date' && this.isMobile === true) {
                field.variant = '';
            }
        });
    }


}).then(result => {
    /* START 66110: Check selected industry and passing to Apex */
    if ((this.sectionDetail.primaryContact.MailingCountry == 'US' || this.sectionDetail.primaryContact.Portal_Locale__c == 'en_US') && this.checkIndustryLabel == 'Industry') {
        setSelectedIndustry({
            selectedIndusry: this.checkIndustryValue
        }).then(result => {
            const fieldApiNameToReplace = "Sub_CIC_Code__c";
            const field = this.sectionDetail.fieldDisplayList.find(item => item.fieldApiName === fieldApiNameToReplace);
            if (field) {
                //field.fieldValue = '';
                field.picklistOptions = result; // Replace picklistOptions
            }
            this.refreshUI();
            // this.sectionDetail.fieldDisplayList[6].fieldValue = true;
        }).catch(error => {
        });
    }
    /* END 66110: Check selected industry and passing to Apex */
}).catch(error => {
    //  console.log('initializeScreen error--'+JSON.stringify(error));

});
}

handleNextScreen() {
const ocaInfo = this.ocaWrapper;
this.dispatchEvent(new CustomEvent('nextclicked', {
    detail: ocaInfo
}));
}

handlePrevScreen() {
const ocaInfo = this.ocaWrapper;
this.dispatchEvent(new CustomEvent('prevclicked', {
    detail: ocaInfo
}));
}

getPhoneFlag(event) {
// console.log('check val999---'+JSON.stringify(event.detail.mobileNumber));
// console.log('check val999---'+JSON.stringify(event.detail.phoneFlagValue));
this.isPhoneValid = event.detail.phoneFlagValue;
}

handleDealerSelected(event) {
this.selectedDealer = event.detail.selectedDealer;
this.selectedDealerName = this.selectedDealer.dealerName;


const dealerField = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === 'Dealer_Name__c');
if (dealerField) {
    dealerField.fieldValue = this.selectedDealer.id;
}

}

closemodalpopup() {
this.showConfirmPopup = false;
}

closeUnsupportedTypePopup() {
this.unsupportedTypePopup = false;
}

    handlePOIValues(event) {
        const values = event.detail;
        this.handleSave(values);

    }
    //START : As part of 88323
    prefillOnLoad() {
        // Call the Apex method to get prefill data with optional Id
        getLatestPrimaryApplicantPrefill()
            .then(result => {
                if (result) {
                    if (this.sectionDetail.primaryContact.Portal_Locale__c == 'en_US') {
                        this.prefillData = result;
                        //  console.log('check this.prefillData---'+JSON.stringify(this.prefillData));
                        this.hydrateFieldsWithPrefill();
                   }
                } else {
                }
            })
            .catch(error => {
            });
    }

    // Method to hydrate fields with prefill data
    hydrateFieldsWithPrefill() {
        if (!this.prefillData) {
            return;
        }

        // Map prefill data to fields in sectionDetail
        if (this.sectionDetail && this.sectionDetail.fieldDisplayList) {
            this.sectionDetail.fieldDisplayList.forEach(field => {
                // Business Type
                if (field.fieldApiName === 'Business_Type__c' && this.prefillData.businessType) {
                    this.showTextBox = true;
                    field.fieldValue = this.prefillData.businessType;
                    field.variant = '';
                }
                // Dealer Customer Number
                 if (field.fieldApiName === 'Account__r.DCN__c' && this.prefillData.dcn) {
                     field.fieldValue = this.prefillData.dcn;
                     field.variant = '';
                 }

                 // Trade Name
                 if (field.fieldApiName === 'Account__r.Cust_DBA__c' && this.prefillData.tradeName) {
                    field.fieldValue = this.prefillData.tradeName;
                    field.variant = '';
                }

                // Prefill Dealer 
                if (field.fieldApiName === 'Dealer_Name__c' && (this.prefillData.dealerId || this.prefillData.dealerName)) {
                    
                    this.selectedDealer = {
                        id: this.prefillData.dealerId || field.fieldValue,
                        dealerName: this.prefillData.dealerName || field.displayValue
                    };
                    // Set underlying value
                    if (this.prefillData.dealerId) {
                        field.fieldValue = this.prefillData.dealerId;
                    }
                    if (this.prefillData.dealerName) {
                        field.displayValue = this.prefillData.dealerName;
                        this.selectedDealerName = this.prefillData.dealerName;
                    }
                    field.variant = '';
                }
                // FEIN
                if (field.fieldApiName === 'Federal_Tax_ID_Number__c' && this.prefillData.fein) {
                    field.fieldValue = this.prefillData.fein;
                    field.variant = '';
                }
                // Business Phone
                 if (field.fieldApiName === 'Business_Phone__c' && this.prefillData.businessPhone) {
                     field.fieldValue = this.prefillData.businessPhone;
                     field.variant = '';
                 }
                // Number of Employees
                if (field.fieldApiName === 'Dual_Number_of_Employees__c' && this.prefillData.numberOfEmployees) {
                    field.fieldValue = this.prefillData.numberOfEmployees;
                    field.variant = '';
                }
                
            });
        }
        this.refreshUI();
    }
    //END : As part of 88323
}