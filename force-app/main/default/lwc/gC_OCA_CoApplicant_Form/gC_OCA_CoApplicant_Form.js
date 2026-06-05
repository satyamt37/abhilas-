import { LightningElement, track, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import DocverificationDoneCheck from '@salesforce/apex/GC_OCA_ApplicantInformationController.isDocverificationDone';
import getScreenSettings from '@salesforce/apex/GC_OCA_ApplicantInformationController.getApplicantScreenDetailsDual';
import getCountryData from '@salesforce/apex/GC_OCA_ApplicantInformationController.getCurrentUserCountryData';
import GC_OCA_Coapplicant_Summary_Title_Dual from '@salesforce/label/c.GC_OCA_Coapplicant_Summary_Title_Dual';
import GC_GC_OCA_Privacy_Disclaimer_CoApp from '@salesforce/label/c.GC_GC_OCA_Privacy_Disclaimer_CoApp_Dual'; // US 71575 new custom label
import GC_GC_OCA_Privacy_Agree from '@salesforce/label/c.GC_GC_OCA_Privacy_Agree';
import GC_OCA_CoApp_Confirm_Title from '@salesforce/label/c.GC_OCA_CoApp_Confirm_Title';
import GC_OCA_CoApp_Confirm_Tagline from '@salesforce/label/c.GC_OCA_CoApp_Confirm_Tagline';
import GC_OCA_CoApp_Error_Invalid_ID from '@salesforce/label/c.GC_OCA_CoApp_Error_Invalid_ID';
import GC_OCA_CoApp_Form_Title from '@salesforce/label/c.GC_OCA_CoApp_Form_Title';
import GC_OCA_Coapplicant_Summary_Owner_Dual from '@salesforce/label/c.GC_OCA_Coapplicant_Summary_Owner_Dual';
import GC_OCA_Coapplicant_Summary_Business from '@salesforce/label/c.GC_OCA_Coapplicant_Summary_Business';
import GC_OCA_Required_Fields from '@salesforce/label/c.GC_OCA_Required_Fields';
import GC_OCA_Coapplicant_Info_CoSigner from '@salesforce/label/c.GC_OCA_Coapplicant_Info_CoSigner';
import save_exit from '@salesforce/label/c.GC_OCA_Button_Label_Save_And_Exit';
import GC_OCA_YES from "@salesforce/label/c.GC_OCA_YES";
import GC_OCA_NO from "@salesforce/label/c.GC_OCA_NO";
import GC_OCA_Medicare_Invalid from "@salesforce/label/c.GC_OCA_Medicare_Invalid"; // Added for AU 83089 story
import GC_OCA_OwnershipErrortext2 from "@salesforce/label/c.GC_OCA_OwnershipErrortext2";
import GC_OCA_OwnershipErrortext1 from "@salesforce/label/c.GC_OCA_OwnershipErrortext1";//US 59964
import GC_OCA_Label_Agree_to_Terms from "@salesforce/label/c.GC_OCA_Label_Agree_to_Terms";
import GC_OCA_Label_Dual_Agree_to_Terms from "@salesforce/label/c.GC_OCA_Label_Dual_Agree_to_Terms";
import GC_OCA_Label_Signature from "@salesforce/label/c.GC_OCA_Label_Signature";
import GC_OCA_Dual_Label_Signature from "@salesforce/label/c.GC_OCA_Dual_Label_Signature";
import GC_Code from "@salesforce/label/c.GC_Code";
import GC_OCA_CA_Invalid_SSN from "@salesforce/label/c.GC_OCA_CA_Invalid_SSN";
import GC_OCA_IsJointApp from "@salesforce/label/c.GC_OCA_IsJointApp";
import GC_OCA_IsJoint_App_Part_1 from "@salesforce/label/c.GC_OCA_IsJoint_App_Part_1";
import GC_OCA_IsJointApp_Part_2 from "@salesforce/label/c.GC_OCA_IsJointApp_Part_2";
import GC_OCA_IsJoint_App_Part_3 from "@salesforce/label/c.GC_OCA_IsJoint_App_Part_3";
import GC_OCA_DOB_Validation from '@salesforce/label/c.GC_OCA_DOB_Validation';
import requiredFieldMissing from "@salesforce/label/c.GC_OCA_Required_Field_Error_Message";
import GC_Application_Successful from "@salesforce/label/c.GC_Application_Successful";
import GC_OCA_Cat_Terms_Of_Use_Title from "@salesforce/label/c.GC_OCA_Cat_Terms_Of_Use_Title";
import getCatCardCustomerAgreement from '@salesforce/apex/GC_OCA_TermsAndConditionsController.getCatCardCustomerAgreement';
import GC_OCA_Agree_To_CatCard_CustomerAgreement from "@salesforce/label/c.GC_OCA_Agree_To_CatCard_CustomerAgreement";
import GC_OCA_Business_Purpose_Declaration from "@salesforce/label/c.GC_OCA_Business_Purpose_Declaration";
import GC_OCA_Customer_Agreement_Header from "@salesforce/label/c.GC_OCA_Customer_Agreement_Header";
import verificationStatusCompleteCoApp from '@salesforce/apex/GC_OCA_IDVerification_Controller.verificationStatusCompleteCoApp';
import GC_OCA_CoApp_Subheader_Title from '@salesforce/label/c.GC_OCA_CoApp_Subheader_Title'; // AU - 70434
import GC_OCA_IDVUnsupportedbusinesstypes from "@salesforce/label/c.GC_OCA_IDVUnsupportedbusinesstypes"; //US - 69855
import ID_Verification_Limit_Reached from "@salesforce/label/c.ID_Verification_Limit_Reached";
import ID_Verification_Limit_Reached_Message from "@salesforce/label/c.ID_Verification_Limit_Reached_Message";
import GC_NewCreditApplication_Cancel from "@salesforce/label/c.GC_NewCreditApplication_Cancel";
import GC_OCA_Business_Purpose_Declaration_Hyperlink from "@salesforce/label/c.GC_OCA_Business_Purpose_Declaration_Hyperlink";

import getTCS from '@salesforce/apex/GC_OCA_CoApplicantController.getTCS';
import submitOwnerForm from '@salesforce/apex/GC_OCA_CoApplicantController.submitOwnerForm';
import getDecryptedParams from '@salesforce/apex/GC_OCA_CoApplicantController.decryptParams';

import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
import FORM_FACTOR from '@salesforce/client/formFactor';
import OwnerId from '@salesforce/schema/Account.OwnerId';
import ditKountCallout from '@salesforce/apex/GC_OCA_ApplicantInformationController.ditKountCallout'; //
import kountSDK from "c/kountWebClientSdk"; //

export default class GC_OCA_CoApplicant_Form extends LightningElement {
    modalBackDropClass = 'slds-backdrop slds-backdrop_open';
    modalClass = 'slds-modal slds-fade-in-open';
    ocaId;
    @track ocaobj;
    labels = {
        GC_Code,
        GC_OCA_Label_Signature,
        GC_OCA_Dual_Label_Signature,        
        GC_OCA_Label_Agree_to_Terms,
        GC_OCA_Coapplicant_Summary_Title_Dual,
        GC_GC_OCA_Privacy_Disclaimer_CoApp,
        GC_GC_OCA_Privacy_Agree,
        GC_OCA_CoApp_Confirm_Title,
        GC_OCA_CoApp_Confirm_Tagline,
        GC_OCA_CoApp_Error_Invalid_ID,
        GC_OCA_CoApp_Form_Title, 
        GC_OCA_Coapplicant_Summary_Owner_Dual,
        GC_OCA_Coapplicant_Summary_Business,
        GC_OCA_Required_Fields,
        GC_OCA_Coapplicant_Info_CoSigner,
        save_exit,
        GC_OCA_IsJointApp,
        GC_OCA_IsJoint_App_Part_1,
        GC_OCA_IsJointApp_Part_2,
        GC_OCA_OwnershipErrortext2,
        GC_OCA_OwnershipErrortext1,
        GC_OCA_IsJoint_App_Part_3,
        GC_OCA_Customer_Agreement_Header,
        GC_OCA_Business_Purpose_Declaration,
        GC_OCA_Agree_To_CatCard_CustomerAgreement,
        GC_OCA_Cat_Terms_Of_Use_Title,
        GC_OCA_CoApp_Subheader_Title,// AU - 70434
        GC_OCA_Business_Purpose_Declaration_Hyperlink,
        ID_Verification_Limit_Reached,
        ID_Verification_Limit_Reached_Message,
        GC_NewCreditApplication_Cancel,
        GC_OCA_Label_Dual_Agree_to_Terms,
        GC_OCA_Medicare_Invalid, // Added for AU 83089 

    };
    uuid; //
    showMaxAttemptPopup = false;
    ditSetting;
    hasValidId = false;
    // IndApplicantType = true;
    alreadySigned = false;
    invalidReason = '';
    formLoaded = false;
    isLoading = false;
    componentName = 'CoApplicant Information';
    @track sectionDetail;
    @track currentOcaOwnerId;
    @api tcs;
    residedThreeYears;
    alreadyrendered = false;
    ocaOwner;
    dealerInfo;
    coAppContact = {};
    tcsId;
    countryAndCodeList = [];
    coAppPhone;
    signName;
    signFormCheck = false;
    jointAppCheck = false;
    @track primaryOwner;
    displayBusinessCoApp = false;
    displayIndividualCoApp = false;
    encryptedData;
    displayOfOwnership = false;
    conditionalOfOwnership = false;
     @track idVerificationEnabled = false; // US:69805
    receivedIDVValue = false;// US:69805
   // unsupportedBusinessTypes = []; //To store unsupported Business types
    isMobile = false;
     catCardTcs;
     ocaLocale;
     isAULocale = false;
     isUSLocale = false;
     showinprogressidv= false; //69811
     callIDVComponent = false;
     /* START #71851: Added to hide ID Verification on Co-Applicant for Business */ 
     coApplicantType = ''; 
     coApplicantLocal = ''; 
     idVerificationEnabledforbusinesscoapp = false;
     isBusinessVerfEnabled = false;
     /* END #71851: Added to hide ID Verification on Co-Applicant for Business */ 
     isDocVerfStatus = false;
    connectedCallback() {

        if (FORM_FACTOR == 'Small'||FORM_FACTOR == 'Medium'){
            this.isMobile = true;
        }

        this.initialiseScreen();

        /* var urlString = (window.location.href.replace(/\+/g, "%20"))
        var url = new URL(urlString);
        var urlParams = url.searchParams.get("link");
        //console.log('Params are'+urlParams);

        getDecryptedParams({params: urlParams})
        .then((result) => {
            //console.log('result is'+ JSON.stringify(result));
            
        })
        .catch((error) => {
           // console.log('Error is'); 
        }); */


    }

    closeModal() {
        this.modalBackDropClass = 'slds-backdrop';
        this.modalClass = 'slds-modal';
    }

    initialiseScreen() {
        this.isLoading = true;
        // console.log(`~~~ country List ${libphonenumber.getCountries()}`);
        var urlString = (window.location.href.replace(/\+/g, "%20"))
        var url = new URL(urlString);
        var urlParams = url.searchParams.get("link");
        // console.log(`~~~ urlParams 1`+urlParams);
         this.ocaLocale = url.searchParams.get("language");
        var locale = url.searchParams.get("language").split('_')[1];
       // console.log(' this.ocaOwner.Online_Credit_Application__r' + this.ocaOwner.Id);
        this.isAULocale = locale && locale.toLowerCase().includes('au');
        this.isUSLocale = locale && locale.toLowerCase().includes('us');
        const ocaScreenSetting = {
            screenName: this.componentName,
            ocaType: 'catcard',
            userLocale: locale,
            params: urlParams
        }

        this.ocaScreenSetting = btoa(JSON.stringify(ocaScreenSetting));

        getsignedEncryption({
            token: this.ocaScreenSetting
        })
            .then((result) => {
                this.encryptedData = result; // Store the result in a variable
                getScreenSettings({
                    token: this.encryptedData
                }).then(result => {
                    //  console.log(`~~~ result 1`+JSON.stringify(result));
                    if (result != null) {
                        this.uuid = result.uuid; //
                        this.ditSetting = result.ditKountSetting;
                        this.invalidReason = result.paramResults.invalidReason;
                        this.ocaOwner = result.paramResults.owner;
                          //console.log(`~~~ result 111`+JSON.stringify(this.ocaOwner));
                        /* START #71851: Added condition to hide ID Verification on Co-Applicant for Business */ 
                         //console.log('[#] ocaOwner >>> ' + JSON.stringify(this.ocaOwner));
                        this.coApplicantType = this.ocaOwner.Co_Applicant_Type__c; 
                        this.coApplicantLocal = this.ocaOwner.Online_Credit_Application__r.OCA_Locale__c; 
                        /* END #71851: Added condition to hide ID Verification on Co-Applicant for Business */ 
                        let prefix = "";

                        if (this.isAULocale) {
                            this.ocaOwner.isJointAppCoapp__c = true; // AU default = checked for 80037 story 
                        }

                        if (this.ocaOwner.Online_Credit_Application__r?.Dealer_Name__r?.BillingAddress) {
                            let temp = this.ocaOwner.Online_Credit_Application__r.Dealer_Name__r.BillingAddress;
                            this.dealerInfo = temp.street + ', ' + temp.city + ', ' + temp.state + ', ' + temp.postalCode;
                            prefix = ",";
                        }

                        if (this.ocaOwner.Online_Credit_Application__r?.Dealer_Name__r?.Phone) {
                            this.dealerInfo = this.dealerInfo + prefix + this.ocaOwner.Online_Credit_Application__r.Dealer_Name__r.Phone;
                            prefix = ",";
                        }

                        if (this.ocaOwner.Online_Credit_Application__r?.Dealer_Name__r?.Dealer_Email__c) {
                            this.dealerInfo = this.dealerInfo + prefix + this.ocaOwner.Online_Credit_Application__r.Dealer_Name__r.Dealer_Email__c;
                            prefix = ",";
                        }

                        if (result.paramResults.invalidReason == 'none') {
                            this.currentOcaOwnerId = result.paramResults.ocaId;
                            this.initScreen(result);
                        } else {
                            this.hasValidId = false;
                            this.invalidReason = result.paramResults.invalidReason;
                        }
                    } else {
                        this.hasValidId = false;
                        this.invalidReason = labels.GC_OCA_CoApp_Error_Invalid_ID;
                    }
                    this.getIDVerificationEnabled(); 
                }).catch((error) => {
                    // console.log('Error is here '+error); 
                    // console.log('Error is here '+JSON.stringify(error)); 

                })
                    .finally(() => this.isLoading = false)
            })
            .catch((error) => {
                // console.error(`~~~ 182 ${JSON.stringify(error)}`);
                this.showErrorToast(error.message);
            });



    }

    //to show error message
    showErrorToast(message) {
        const evt = new ShowToastEvent({
            message: message,
            variant: "error",
            mode: "sticky"
        });
        this.dispatchEvent(evt);
    }

    initScreen(result) {
        // console.log('result is here@@@ '+ JSON.stringify(result.paramResults));
        this.sectionDetail = result;
        this.isLoading = false;
        //console.log('oca data is here '+ JSON.stringify(this.sectionDetail));

        //console.log(`~~~ 222`);
        this.ocaobj = this.sectionDetail.ocaDataObj;
        this.primaryOwner = result.primaryOwner;
        this.getIDVerificationEnabled(); 
        this.handleInProgressStateIDV();
        // console.log('result Co_Applicant_Type__c:: '+ this.primaryOwner.Co_Applicant_Type__c);
        if (this.primaryOwner.Co_Applicant_Type__c == 'Business') {
            this.displayBusinessCoApp = true;
            this.idVerificationEnabledforbusinesscoapp =true;
        } else {
            this.displayIndividualCoApp = true;
        }
        this.hasValidId = true;
        // console.log(`~~~ 11`);
        this.fetchTcs();
         this.displayCatCardCustomerAgreement();
        this.initializeCountryCodes();
        //this.renderScreen();

    // Added for US: 50092 To make the Field as Required/Optional based on Unsupported Business types.
 if(typeof this.sectionDetail.fieldDisplayList != 'undefined') {
    let businessTypeValue;
    let unsupportedBusinessTypes;
    this.sectionDetail.fieldDisplayList.forEach(field => { 

    /* START: This is existing code, just moved this code here for the user story 59565*/
    if(field.type === 'date' && this.isMobile === true) {
        field.variant ='';
    }
    /* END: This is existing code, just moved this code here for the user story 59565*/

    //console.log('286 in here:+ JSON.stringify(field));
    if(field.unsupportedBusinessTypes != '' && field.unsupportedBusinessTypes != undefined && field.unsupportedBusinessTypes != 'undefined') { 
    unsupportedBusinessTypes = field.unsupportedBusinessTypes.split(',');
    // console.log('typeof field.unsupportedBusinessTypes' + typeof field.unsupportedBusinessTypes + 'typeof this.unsupportedBusinessTypes ' + typeof unsupportedBusinessTypes);
    // console.log('unsupportedBusinessTypes ' + unsupportedBusinessTypes[0]);

    if(this.primaryOwner.Online_Credit_Application__r?.Business_Type__c) {
    businessTypeValue = this.primaryOwner.Online_Credit_Application__r?.Business_Type__c;
    }
    //Checking if the unsupported-business-type-in mdt-record includes the business-type that user-selected. 
    this.displayOfOwnership = unsupportedBusinessTypes.includes(businessTypeValue) ? true : false; 
    //console.log('this.displayOfOwnership: '+this.displayOfOwnership);
    this.conditionalOfOwnership = field.conditionalDisplayType == 'Optional' ? true : false;
    //console.log('this.conditionalOfOwnership' + this.conditionalOfOwnership);
    // Setting field as not required if all three condition's met
    if(field.fieldApiName === 'of_Ownership__c' && (this.displayOfOwnership && this.conditionalOfOwnership)) {
     field.isRequired = false;
    field.placeholderLabel = field.fieldLabel;
    }
    else if(field.fieldApiName == 'of_Ownership__c')
    {
    field.isRequired = true;
    }

    }
});
    }
}

    initializeCountryCodes() {
        let countryOptions = [];
        // console.log(`~~~ country List ${libphonenumber.getCountries()}`);
        let countriesList = libphonenumber.getCountries();
        countriesList.forEach(function (item) {
            let countryOption = {};
            let countryCode = libphonenumber.getCountryCallingCode(item);
            let countryAndCode = item + ' (+' + countryCode + ')';
            countryOption.label = countryAndCode;
            countryOption.value = countryAndCode;
            countryOptions.push(countryOption);

        });
        this.countryAndCodeList = countryOptions;
    }

    renderedCallback() {
        // console.log(`~~~ rendered call back`);
        if (this.sectionDetail != null && this.alreadyrendered == false) {
            const areYouOCAOwner = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === 'Are_you_oca_owner__c');
            const haveYouResident = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === 'Have_you_resided_at_this_address_for_3__c');
            const areYouOCAOwnerVal = areYouOCAOwner?.fieldValue;
            const haveYouResidentVal = haveYouResident?.fieldValue;
            //  console.log(`~~~ areYou oca owner ${areYouOCAOwner} ~~~ have you resided ${haveYouResident}`);
            if (/* haveYouResidentVal == GC_OCA_NO || */ haveYouResidentVal == undefined) {
                // console.log(`~~~ have you resided No`);
                this.template.querySelector('[data-entry="Previous_Home_Street__c"]')?.classList.add('slds-hide');
                this.template.querySelector('[data-id="Previous_Home_City__c"]')?.classList.add('slds-hide');
                this.template.querySelector('[data-id="Previous_Home_Postal_Code__c"]')?.classList.add('slds-hide');

                this.template.querySelector('[data-id="Previous_Home_Country__c"]')?.classList.add('slds-hide');
                this.template.querySelector('[data-id="Previous_Home_State__c"]')?.classList.add('slds-hide');
                this.template.querySelector('[data-id="PREVIOUS ADDRESS"]')?.classList.add('slds-hide');
            }

                if (haveYouResidentVal && haveYouResidentVal == GC_OCA_YES) {
                this.residedThreeYears = true;
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if (element.name == 'Previous_Home_Street__c' ||
                        element.name == 'Previous_Home_City__c' || element.name == 'Previous_Home_Postal_Code__c') {
                        element.classList.add('slds-hide');
                    }
                });

                this.template.querySelector('[data-id="Previous_Home_Country__c"]').classList.add('slds-hide');
                this.template.querySelector('[data-id="Previous_Home_State__c"]').classList.add('slds-hide');
                if (this.template.querySelector('[data-id="PREVIOUS ADDRESS"]') != null) {
                    this.template.querySelector('[data-id="PREVIOUS ADDRESS"]').classList.add('slds-hide');
                }
                 } else if (haveYouResidentVal && haveYouResidentVal == GC_OCA_NO) {
                this.residedThreeYears = false;
            }
        }
             if (haveYouResidentVal && haveYouResidentVal == GC_OCA_YES) {
            this.alreadyrendered = true;
        }
    }

    fetchTcs() {
        var urlString = (window.location.href.replace(/\+/g, "%20"))
        var url = new URL(urlString);
        var urlParams = url.searchParams.get("link");
        // console.log(`language: ${url.searchParams.get("language")}`);
        const params = {
            dealerId: this.ocaobj.Dealer_Name__c, 
            locale: url.searchParams.get("language"), 
            isCatCard: true, 
            urlParams: urlParams
        }
        this.params = btoa(JSON.stringify(params));
        // console.log(`~~~ param get tcs 1 ${this.params}`);
        // console.log(`~~~ param get tcs 2 ${JSON.stringify(this.params)}`);
        getsignedEncryption({
            token: this.params
        })
            .then((result) => {
                this.encryptedData = result; // Store the result in a variable
                getTCS({ 
                    token: this.encryptedData 
                }) .then((result) => {
                //console.log(`~~~ result get tcs ${JSON.stringify(result)}`);
                this.tcs = result.tcs;
                //console.log('this.tcs:' + this.tcs);
                this.tcsId = result.catAgreementId;
                })
                .catch((error) => {
                // console.error(`~~~ ${JSON.stringify(error)}`);
                });
            })
            .catch((error) => {
                this.showErrorToast(error.message);
            });
    }

    handleChange(event) {
        let targetId = event.target.dataset.targetId;
        const fieldName = this.sectionDetail.fieldDisplayList[targetId];
        const fieldValue = event.detail.value;

        if (event.target.name == 'SignName') {
            this.signName = event.detail.value;
            //console.log('inside sign name:' +  this.signName);
        }
        // console.log('check field name3--' + event.target.name);
        // console.log('check field name3 val--' + event.detail.value);
        // console.log('check targetId--' + fieldName);
        if (fieldName !== undefined) {
            if (fieldName.objectApiName == 'Online_Credit_Application_Owner__c') {
                this.ocaOwner[fieldName.fieldApiName] = fieldValue;
            }
            if (fieldName.objectApiName == 'Contact') {
                this.coAppContact[fieldName.fieldApiName] = fieldValue;
            }
        }
        // console.log(`~~~ oca Owner: ${JSON.stringify(this.ocaOwner)}`);

        // Check if the element is a checkbox
        if (event.target.type === 'checkbox') {
            //console.log('Is Checked ---', event.target.checked);
             if(event.target.name == 'catCardCustAgree')
                this.ocaOwner.Cat_Card_Customer_Agreement_Acceptance__c = event.target.checked;
            if(event.target.name == 'busPurpose')
                this.ocaOwner.Business_Purpose_Declaration_Agreement__c = event.target.checked;
            this.sectionDetail.fieldDisplayList[targetId].fieldValue = event.target.checked;
            this.sectionDetail.fieldDisplayList[targetId].booleanValue = event.target.checked;
            this.sectionDetail.fieldDisplayList[targetId].variant = typeof fieldValue !== undefined && fieldValue !== null && fieldValue !== '' ? '' : 'label-hidden';
        } else {
            // console.log('Field Value --', event.detail.value);
            // console.log('check field name333--' + event.target.name);
            this.sectionDetail.fieldDisplayList[targetId].variant = typeof fieldValue !== undefined && fieldValue !== null && fieldValue !== '' ? '' : 'label-hidden';
            this.sectionDetail.fieldDisplayList[targetId].fieldValue = fieldName.fieldApiName == 'Contact__r.MobilePhone' ? null : event.detail.value;
            this.refreshUI();

        }
        // console.log('check old param--' + JSON.stringify(this.sectionDetail.fieldDisplayList));
        // console.log(`~~~ field ${fieldName.fieldApiName} ~~~ object API Name: ${fieldName.objectApiName} ~~~ object fieldLabel: ${fieldName.fieldLabel}  ~~~ object fieldSequence: ${fieldName.fieldSequence}`);
        if (fieldName.fieldApiName == 'Contact__r.MobilePhone') {
            this.coAppPhone = event.detail.value;
        }

        if (fieldName.fieldApiName == 'Date_of_Birth__c') {
            if (fieldValue != null) {
                var isUnder18YearsOld = this.isUnder18YearsOld(new Date(fieldValue));

                if (isUnder18YearsOld) {
                    this.template.querySelectorAll('lightning-input').forEach(element => {
                        if (element.name == 'Date_of_Birth__c') {
                            element.setCustomValidity(GC_OCA_DOB_Validation);
                            element.reportValidity();
                            element.value = null;
                            return false;
                        }
                    });
                } else {
                    this.template.querySelectorAll('lightning-input').forEach(element => {
                        if (element.name == 'Date_of_Birth__c') {
                            element.setCustomValidity('');
                            element.reportValidity();
                            return false;
                        }
                    });
                }
            }
        }
        
       // Allow only numbers && 10-11 digits for Medicare field- 83089 AU story 
        if (fieldName.fieldApiName === 'Medicare_ID__c') {
            if (fieldValue != null) {
                var medicare = fieldValue.replace(/\D/g, ''); // Remove non-numeric characters
                var mediRegex = /^\d{10,11}$/; // 10–11 digits only
                var isValid = mediRegex.test(medicare);
                if (fieldValue.length != medicare.length) {
                    this.template.querySelectorAll('lightning-input').forEach(element => {
                        if (element.name == 'Medicare_ID__c') {
                            element.setCustomValidity(GC_OCA_CA_Invalid_SSN);
                            element.reportValidity();
                            element.value = null;
                            return false;
                        }
                    });
                } else if (!isValid && medicare.length > 0) {
                    this.template.querySelectorAll('lightning-input').forEach(element => {
                        if (element.name == 'Medicare_ID__c') {
                            element.setCustomValidity(GC_OCA_Medicare_Invalid);
                            element.reportValidity();
                            element.value = null;
                            return false;
                        }
                    });
                }

                else {
                    this.template.querySelectorAll('lightning-input').forEach(element => {
                        if (element.name == 'Medicare_ID__c') {
                            element.setCustomValidity('');
                            element.reportValidity();
                            return false;

                        }
                    });

                }
            }
        }
        
        if (fieldName.fieldApiName == 'Have_you_resided_at_this_address_for_3__c') {
            if (fieldValue == GC_OCA_NO) {
                this.residedThreeYears = false;
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    //console.log(` ~~~ element Name: ${element.name}`);
                    if (element.name == 'Previous_Home_Street__c' ||
                        element.name == 'Previous_Home_City__c' || element.name == 'Previous_Home_Postal_Code__c') {
                        element.classList.remove('slds-hide');
                        // console.log(`~~~ class list ${element.classList}`);
                    }
                });
                this.template.querySelector('[data-id="Previous_Home_Country__c"]').classList.remove('slds-hide');
                this.template.querySelector('[data-id="Previous_Home_State__c"]').classList.remove('slds-hide');
                this.template.querySelector('[data-id="PREVIOUS ADDRESS"]').classList.remove('slds-hide');
                this.refreshUI();
            }
            if (fieldValue == GC_OCA_YES) {
                this.residedThreeYears = true;
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if (element.name == 'Previous_Home_Street__c' ||
                        element.name == 'Previous_Home_City__c' || element.name == 'Previous_Home_Postal_Code__c') {
                        element.classList.add('slds-hide');
                    }
                });
                this.template.querySelector('[data-id="Previous_Home_Country__c"]').classList.add('slds-hide');
                this.template.querySelector('[data-id="Previous_Home_State__c"]').classList.add('slds-hide');
                if (this.template.querySelector('[data-id="PREVIOUS ADDRESS"]') != null) {
                    this.template.querySelector('[data-id="PREVIOUS ADDRESS"]').classList.add('slds-hide');
                }
                this.resetPreviousAddressField();
            }
        }


        if (fieldName.fieldApiName === 'Social_Security_Number__c') {
            if (fieldValue != null) {
                var ssn = fieldValue.replace(/\D/g, '');
                if ((fieldValue.length != ssn.length) || (ssn.length < this.sectionDetail.fieldDisplayList[targetId].maxLengthField)) {
                    this.template.querySelectorAll('lightning-input').forEach(element => {
                        if (element.name == 'Social_Security_Number__c') {
                            element.setCustomValidity(GC_OCA_CA_Invalid_SSN);
                            element.reportValidity();
                            element.value = null;
                            return false;
                        }
                    });
                } else {
                    this.template.querySelectorAll('lightning-input').forEach(element => {
                        if (element.name == 'Social_Security_Number__c') {
                            element.setCustomValidity('');
                            element.reportValidity();
                            return false;
                        }
                    });
                }
            }
        }
        if (fieldName.fieldApiName === 'of_Ownership__c') {
        if (fieldValue != null) {
           if (/[^0-9]/.test(fieldValue)) {
            this.template.querySelectorAll('lightning-input').forEach(element => {
                if (element.name === 'of_Ownership__c') {
                    element.setCustomValidity(GC_OCA_OwnershipErrortext1);
                    element.reportValidity();
                    element.value = null;
                    return false;
                }
            });
        } else {
            var percentageValue = fieldValue.replace(/\D/g, ''); // Remove non-numeric characters
            var percentageNumber = parseInt(percentageValue, 10); // Convert to integer

            if (isNaN(percentageNumber) || percentageNumber < 1 || percentageNumber > 100) {
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if (element.name === 'of_Ownership__c') {
                        element.setCustomValidity(GC_OCA_OwnershipErrortext2);
                        element.reportValidity();
                        element.value = null;
                        return false;
                    }
                });
            } else {
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if (element.name === 'of_Ownership__c') {
                        element.setCustomValidity('');
                        element.reportValidity();
                        return false;
                    }
                });
            }
        }
            }
    }

    }
    resetPreviousAddressField() {
        this.sectionDetail.fieldDisplayList.forEach(field => {
            if (
                field.fieldApiName == 'Online_Credit_Application_Owner__r.Previous_Home_Street__c' || field.fieldApiName == 'Online_Credit_Application_Owner__r.Previous_Home_City__c' ||
                field.fieldApiName == 'Online_Credit_Application_Owner__r.Previous_Home_Postal_Code__c' || field.fieldApiName === 'Online_Credit_Application_Owner__r.Previous_Home_Country__c' || field.fieldApiName === 'Online_Credit_Application_Owner__r.Previous_Home_State__c'
            ) {
                field.fieldValue = null;
                field.variant = 'label-hidden';
            }
        });
        this.refreshUI();
    }

    handleJointAppChange(event) {
        this.ocaOwner.isJointAppCoapp__c = event.target.checked;
    }
    validateCoApp() {
        //console.log(`~~~ validation CoApp`);

        const allValid = [...this.template.querySelectorAll('lightning-input,lightning-combobox,lightning-radio-group')]
            // const allValid = [ ...this.template.querySelectorAll('lightning-input')]
            .reduce((validSoFar, inputCmp) => {

                if (inputCmp.classList.contains('slds-hide') == false) {
                    let isVaild = false;
                    let value = inputCmp.type == 'checkbox' ? inputCmp.checked : inputCmp.value;
                    let isReuqired = inputCmp.required;
                    let fieldName = inputCmp.fieldName;
                    //this.currentData[fieldName] = value;
                    isVaild = isReuqired ? !!value : true;
                    //console.log('isVaild>>>>>'+ inputCmp.name+'<><'+ isVaild+' Type '+inputCmp.type+' value '+inputCmp.value+' checked '+inputCmp.checked);
                    //console.log(inputCmp.name+ '>>>'+ inputCmp.value + '>>>' + inputCmp.required+'>>>'+isVaild);
                    if (!isVaild) {
                        inputCmp.checkValidity();
                        inputCmp.setCustomValidity(requiredFieldMissing);

                        inputCmp.reportValidity();
                    } else {
                        inputCmp.setCustomValidity('');
                        inputCmp.reportValidity();
                    }
                    if (inputCmp.name === 'Social_Security_Number__c') {
                        //console.log(`~~~ 1`);
                        if (value != null) {
                            //console.log(`~~~ 2 ${value}`);
                            const maxLength = 9;
                            var ssn = value.replace(/\D/g, '');
                            if ((value.length != ssn.length) || (ssn.length < maxLength)) {
                                inputCmp.setCustomValidity(GC_OCA_CA_Invalid_SSN);
                                inputCmp.reportValidity();
                                isVaild = false;
                            } else {
                                inputCmp.setCustomValidity('');
                                inputCmp.reportValidity();
                            }
                        } else {
                            isVaild = false;
                        }
                    }

                    if (inputCmp.name == 'Date_of_Birth__c') {
                        if (value != null) {
                            var isUnder18YearsOld = this.isUnder18YearsOld(new Date(value));

                            if (isUnder18YearsOld) {
                                inputCmp.setCustomValidity(GC_OCA_DOB_Validation);
                                inputCmp.reportValidity();
                                //inputCmp.value = null;
                                isVaild = false;
                            } else {
                                inputCmp.setCustomValidity('');
                                inputCmp.reportValidity();
                            }
                        }
                    }
                    
                    // Added for AU 83089 story 
                    if (inputCmp.name == 'Medicare_ID__c') {
                        if (value != null) {
                            var medicare = value.replace(/\D/g, ''); // Remove non-numeric characters
                            var mediRegex = /^\d{10,11}$/; // 10–11 digits only
                            var isValid = mediRegex.test(medicare);
                            if (value.length != medicare.length) {
                                inputCmp.checkValidity();
                                inputCmp.setCustomValidity(GC_OCA_CA_Invalid_SSN);
                                inputCmp.reportValidity();
                                isVaild = false;
                            } else if (!isValid && medicare.length > 0) {
                                inputCmp.checkValidity();
                                inputCmp.setCustomValidity(GC_OCA_Medicare_Invalid);
                                inputCmp.reportValidity();
                                isVaild = false;
                            }
                            else {
                                inputCmp.setCustomValidity('');
                                inputCmp.reportValidity();
                            }
                        }
                    }
                       
                    // if that checkbox is false and fieldnames are from previous home address run validation or else skip it

                    //console.log('isVaild>>>>>'+ inputCmp.name+'<><'+ isVaild);
                    return validSoFar && isVaild && inputCmp.checkValidity();
                } else {
                    return validSoFar && true;
                }
            }, true);
        //console.log(`~~~ after return`);
        let phoneValid = false;
        this.template.querySelectorAll('c-gc_oca_genericphonefield').forEach((child) => {
            // this.template.querySelectorAll('lightning-input, c-gc_oca_genericphonefield').forEach((child)=>{
            // console.log('check phone reportValidity --'+child.reportValidity());
            phoneValid = child.reportValidity();
        });
        // console.log(`~~~ 11after return`);
        return allValid && this.coAppPhone != null && this.coAppPhone != undefined && phoneValid;


    }

    submitCoAppForm() {
        this.isLoading = true;
        const allValid = this.validateCoApp();
        // console.log('allValid ::' + allValid);
        if (!allValid) {
            this.isLoading = false;
            //console.log('~~~ dispatch event Required missing');
            const event = new ShowToastEvent({
                variant: 'error',
                title: 'Online Application',
                message: requiredFieldMissing,
            });
            this.dispatchEvent(event);
        } else {
            let docCheck = {
                ocaId  : this.ocaobj.Id,
                OwnerEmail: this.ocaOwner['Business_Email__c']
            };

            docCheck = btoa(JSON.stringify(docCheck));

            getsignedEncryption({ token: docCheck })
            .then((result) => {
                this.encryptedData = result;

                DocverificationDoneCheck({
                    token: this.encryptedData
                }).then(result => {
                    //console.log('result value is'+ result);
                    //if(result == '' || this.isUSLocale == false) { 
                        if((this.idVerificationEnabled && result == '') || !this.idVerificationEnabled || !this.isUSLocale) {
                        this.showMaxAttemptPopup = false;
                        // console.log('~~~ in else 1'+ this.coAppContact.MailingCountry);
                        if(this.coAppContact.MailingCountry == ''|| this.coAppContact.MailingCountry== null){
                            this.sectionDetail.fieldDisplayList.forEach(field => {
                                if (field.fieldApiName === 'MailingCountry') { 
                                    // console.log('~~~ check value'+ field.fieldValue);
                                    this.coAppContact.MailingCountry = field.fieldValue;
                                }
                            });
                        }
                            //return;           
                        var urlString = (window.location.href.replace(/\+/g, "%20"))
                        var url = new URL(urlString);
                        var urlParams = url.searchParams.get("link");
                    
                        //console.log('ocaowners is' + JSON.stringify(this.ocaOwner));
                    // console.log('ownerId is' + JSON.stringify(this.ocaOwner.Id));
                            submitOwnerForm({
                                ocaOwnerJSONString: JSON.stringify(this.ocaOwner),
                                phone: this.coAppPhone,
                                mailingCountry: this.coAppContact.MailingCountry,
                                mailingStreet: this.coAppContact.MailingStreet,
                                mailingCity: this.coAppContact.MailingCity,
                                mailingState: this.coAppContact.MailingState,
                                mailingPostal: this.coAppContact.MailingPostalCode,
                                TCSInformation: this.tcs,
                                tcsId: this.tcsId,
                                signName: this.signName,
                                params: urlParams,
                                doEQFBusinessVerificationCall : this.isBusinessVerfEnabled,
                                doDocVerfStatusCall : this.isDocVerfStatus
                            })
                            .then((result) => {
                                this.isLoading = false;
                                this.hasValidId = false;
                                this.alreadySigned = true;
                            //  console.log('result:::'+JSON.stringify(result));
                                // console.log(`~~~ coApp submit result ${result}`);
                                const event = new ShowToastEvent({
                                    variant: 'success',
                                    title: GC_Application_Successful
                                });
                                this.dispatchEvent(event);
                            })
                            .catch(error => {
                                this.isLoading = false;
                                // console.error(`~~~ error submit coApp ${JSON.stringify(error)}`);
                                // console.error('~~~ error submit coApp::' + error);
                            })  
                    } else if(result == 'Max attempt reached') {
                        this.isLoading = false;
                        this.showMaxAttemptPopup = true;
                    } else if(result == 'Callout Pending') {
                        this.isLoading = false;
                        this.showMaxAttemptPopup = false;
                        this.template.querySelector("c-gc_oca_idv_verification").startIdvVerification();
                    }
                });
            });        
        }
    }

    closeIdvmodalpopup() {
        this.idVerificationEnabled = true;
        this.callIDVComponent = true;
        this.showMaxAttemptPopup = false;
    }

    refreshUI() {
        // This method forces a re-render of the component
        this.sectionDetail = { ...this.sectionDetail };
    }
    isUnder18YearsOld(selectedDOB) {
        var maxBirthDate = new Date();
        maxBirthDate = new Date(maxBirthDate.setYear(maxBirthDate.getFullYear() - 18));
        var maxYear = maxBirthDate.getFullYear();
        var maxMonthOnMaxYear = maxBirthDate.getMonth() + 1;
        var maxDayOnMaxMonthOnMaxYear = maxBirthDate.getDate();
        if (selectedDOB.getFullYear() > maxYear) {
            return true;
        }
        if (selectedDOB.getFullYear() == maxYear) {
            if (selectedDOB.getMonth() > maxMonthOnMaxYear) {
                return true;
            }
            if (selectedDOB.getMonth() == maxMonthOnMaxYear) {
                if (selectedDOB.getDate() >= maxDayOnMaxMonthOnMaxYear) {
                    return true;
                }
            }
        }
        return false;
    }
   //Added as per US-66982 to display cat card customer agreement for coapp

    displayCatCardCustomerAgreement() {
        getCatCardCustomerAgreement({
            langLocale: this.ocaLocale,
		}).then(result => {
            this.catCardTcs = result.tcs;
        }).catch(error=>{
        });
    }
// Added by krishna to fetch if id verification started US:69805
     getIDVerificationEnabled() {
    getCountryData()
        .then(result => {           
            var invalidBusinessTypes = GC_OCA_IDVUnsupportedbusinesstypes.split(';');//US 69855
            const locale = this.primaryOwner?.Online_Credit_Application__r?.OCA_Locale__c;

            const isIDVEnabled = result.Enable_IDV_ID_Verification__c === true;
            const isUSLocale = locale && locale.toLowerCase().includes('us');
            const isCoAppType = 'Business'; // Added for #71851
            //Aishwarya added AND condition below for are you owner as part of bug 81350 
            if (isIDVEnabled && isUSLocale && !invalidBusinessTypes.includes(this.ocaOwner.Online_Credit_Application__r.Business_Type__c) && this.ocaOwner.Online_Credit_Application__r.Are_you_oca_owner__c == true) { //added AND condition US:69855
                // this.idVerificationEnabled = true;
                /* START #71851: Added condition to hide ID Verification on Co-Applicant for Business */ 
                    this.coApplicantType = this.ocaOwner.Co_Applicant_Type__c; 
                    this.coApplicantLocal = this.ocaOwner.Online_Credit_Application__r.OCA_Locale__c; 
                    if(this.coApplicantType == isCoAppType && isUSLocale){ 
                        this.idVerificationEnabled = false;
                        this.receivedIDVValue = false; 
                    }else{ 
                        this.idVerificationEnabled = true; 
                        this.receivedIDVValue = true;

                    } 
                /* END #71851: Added condition to hide ID Verification on Co-Applicant for Business */ 
                //this.receivedIDVValue = true;
                if(isIDVEnabled && this.idVerificationEnabledforbusinesscoapp)
                    {
                        this.isBusinessVerfEnabled = true;
                       // console.log('i am here re:' + this.isBusinessVerfEnabled);
                    }
                if(isIDVEnabled && this.coApplicantType == 'Individual' && this.ocaOwner.Document_Verification_Trust_Status__c == null)
                    {
                        this.isDocVerfStatus = true;
                    }
                  
            }
            //START: Added as part of US-88647
            if(isIDVEnabled && isUSLocale && !invalidBusinessTypes.includes(this.ocaOwner.Online_Credit_Application__r.Business_Type__c)
                 && this.ocaOwner.Online_Credit_Application__r.Are_you_oca_owner__c == false){
                this.coApplicantType = this.ocaOwner.Co_Applicant_Type__c; 
                this.coApplicantLocal = this.ocaOwner.Online_Credit_Application__r.OCA_Locale__c; 
                //console.log(' this.coApplicantType IDV:::::'+ this.coApplicantType );
                //console.log('this.coApplicantLocal IDV:::::' +this.coApplicantLocal);
                if(this.coApplicantType == 'Individual' && isUSLocale){ 
                    //console.log('i am here IFFFF IDV:' );
                    this.idVerificationEnabled = true;
                    this.receivedIDVValue = true; 
                }
            }
            //END: Added as part of US-88647
        })
        .catch(error => {
        //    console.error('Error in getCountryData:', error);
        });
}

// Added by krishna to fetch if id verification started US:69805
       handleIDV_Verification(event) {
        //console.log('received event data'+ JSON.stringify(event.detail));
        this.receivedIDVValue = event.detail.checkIdvStarted;
        
        if(event.detail.calloutDITKout) {
                 const kountConfig = {
                    clientID: this.ditSetting.ClientID,
                    environment : this.ditSetting.Env,
                    isSinglePageApp: true,
                    //isDebugEnabled: true
                 };
                 kountSDK(kountConfig, this.uuid); 

            let calloutSetting = {    
                ocaId: this.ocaobj.Id,
                currentComponent: this.componentName,
                sessionId: this.uuid,
                skipCallhistorytracker: true,
                OwnerEmail: this.ocaOwner['Business_Email__c'],
                ownerDob: this.ocaOwner['Date_of_Birth__c'],
                ownerSsn: this.ocaOwner['Social_Security_Number__c'],
                ownerFirstname: this.ocaOwner['First_Name__c'],
                ownerLastname: this.ocaOwner['Last_Name__c'],
                ownermailingCountry: this.coAppContact['MailingCountry'],
                ownermailingStreet: this.coAppContact['MailingStreet'],
                ownermailingCity: this.coAppContact['MailingCity'],
                ownermailingState: this.coAppContact['MailingState'],
                ownermailingPostal: this.coAppContact['MailingPostalCode']
            };
            //console.log('Step 1 - Original calloutSetting object:', calloutSetting);
            calloutSetting = btoa(JSON.stringify(calloutSetting));
            //console.log('Step 2 - Base64-encoded calloutSetting:', calloutSetting);
            getsignedEncryption({
                token: calloutSetting
            })
            .then((result) => {
                this.encryptedData = result;
                //console.log('Step 3 - Encrypted token received:', this.encryptedData);
                ditKountCallout({
                token: this.encryptedData //uncomment
                /*ocaId: this.ocaobj.Id, //comment until 846
                currentComponent: this.componentName,
                sessionId: this.uuid,
                skipCallhistorytracker: true,
                OwnerEmail: this.ocaOwner['Business_Email__c'],
                ownerDob: this.ocaOwner['Date_of_Birth__c'],
                ownerSsn: this.ocaOwner['Social_Security_Number__c'] */
                }).then(result => {
                    //console.log('Success data is:', result);
                    if (result == true) {
                        this.template.querySelector("c-gc_oca_idv_verification").idvCalloutResponseTracker();
                    }
                }).catch(error => {
                    //console.error('Callout error:', error);
                    const event = new ShowToastEvent({
                        variant: 'error',
                        title: 'Online Application',
                        message: error?.body?.message || error?.message || 'Unknown error occurred',
                    });
                    this.dispatchEvent(event);
                });
            })
                .catch((error) => {
                    //console.error('Encryption error:', error);
                    this.showErrorToast(error?.message || 'Encryption failed');
                });
        }
    } //

    //story changes  69811
    handleInProgressStateIDV() {

        let tokenPayload = {
            currentOcaId: this.ocaobj.Id,
            OwnerEmail: this.ocaOwner['Business_Email__c']
        };
        tokenPayload = btoa(JSON.stringify(tokenPayload));
        var invalidBusinessTypes = GC_OCA_IDVUnsupportedbusinesstypes.split(';'); //Aishwarya Added as part of BFX 80159

                getsignedEncryption({ token: tokenPayload })
                    .then((result) => {
                            this.encryptedData = result;
                            verificationStatusCompleteCoApp({ token: this.encryptedData })
                                                  .then((result) => {
                                                   // Dispatch a custom event with the result
                                                    this.showinprogressidv = result;
                                                    if (this.coApplicantLocal && this.coApplicantLocal.toLowerCase() === 'en_us' && this.coApplicantType != 'Business' && !invalidBusinessTypes.includes(this.ocaOwner.Online_Credit_Application__r.Business_Type__c) 
                                                        && this.ocaOwner.Online_Credit_Application__r.Are_you_oca_owner__c == true) {//Aishwarya added AND condition for are you owner as part of bug 81350
                                                        this.receivedIDVValue = !result;
                                                    }
                                                    this.callIDVComponent = true;// 69811
                                                      
                                                  })
                                                  .catch(error => {
                                                     // console.error('Error verificationStatusCompleteCoApp callout:', error);
                                                  });
                                          })
                                          .catch(error => {
                                            // console.error('Error verificationStatusComplete token:', error);
                                          });

      /*  verificationStatusCompleteCoApp({ currentOcaId: this.ocaobj.Id })
            .then(result => {
                console.log('>>>>>result>>>',result);
                // Dispatch a custom event with the result
                this.showinprogressidv = result;
                this.callIDVComponent = true;// 69811
            })
            .catch(error => {
            });*/
    }
}