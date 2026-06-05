import { LightningElement, api, wire, track } from 'lwc';
import getScreenSettings from '@salesforce/apex/GC_OCA_ApplicantInformationController.getApplicantScreenDetails';
import getCoAppDetails from '@salesforce/apex/GC_OCA_ApplicantInformationController.getCoAppDetails';//65755
import getCurrentUserCountryData from '@salesforce/apex/GC_OCA_ApplicantInformationController.getCurrentUserCountryData';//Story 65929
import getSaveSettings from '@salesforce/apex/GC_OCA_ApplicantInformationController.saveInformation';
import getTriggerCallout from '@salesforce/apex/GC_OCA_ApplicantInformationController.triggerCallout';
import upsertCoApplicant from '@salesforce/apex/GC_OCA_ApplicantInformationController.upsertCoApplicant';
import getCoApplicant from '@salesforce/apex/GC_OCA_ApplicantInformationController.getCoApplicant';
import isRelatedPartyOwner from '@salesforce/apex/GC_OCA_ApplicantInformationController.isRelatedPartyOwner';
import deletePrimaryOwner from '@salesforce/apex/GC_OCA_ApplicantInformationController.deletePrimeOwner';
import save_exit from '@salesforce/label/c.GC_OCA_Button_Label_Save_And_Exit';
import save from '@salesforce/label/c.GC_OCA_Button_Label_Save_And_Exit';
import invalidPhone from "@salesforce/label/c.GC_Phone_Invalid_Error";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import {NavigationMixin} from "lightning/navigation";
import GC_OCA_DOB_Validation from '@salesforce/label/c.GC_OCA_DOB_Validation';
import GC_OCA_OwnershipErrortext4 from '@salesforce/label/c.GC_OCA_OwnershipErrortext4';
import GC_OCA_Primary_Applicant_LicenseUpload from '@salesforce/label/c.GC_OCA_Primary_Applicant_LicenseUpload';
import GC_OCA_DualOwnership_Text from '@salesforce/label/c.GC_OCA_DualOwnership_Text';
import GC_OCA_Primary_Applicant_LicenseUpload_Info from '@salesforce/label/c.GC_OCA_Primary_Applicant_LicenseUpload_Info';
import GC_OCA_Applicant_Information_Title from '@salesforce/label/c.GC_OCA_Applicant_Information_Title';
import GC_OCA_ApplicantInfo_Summary from '@salesforce/label/c.GC_OCA_ApplicantInfo_Summary';
import GC_OCA_Dual_CoAppInfo_Heading from '@salesforce/label/c.GC_OCA_Dual_CoAppInfo_Heading';
import GC_OCA_Dual_CoappInfo_subhead_1 from '@salesforce/label/c.GC_OCA_Dual_CoappInfo_subhead_1';
import GC_OCA_Dual_CoappInfo_subhead_2 from '@salesforce/label/c.GC_OCA_Dual_CoappInfo_subhead_2';
import GC_OCA_Dual_Coapplicant1 from '@salesforce/label/c.GC_OCA_Dual_Coapplicant1';
import GC_OCA_Applicant_Info_FirstName from '@salesforce/label/c.GC_OCA_Applicant_Info_FirstName';
import GC_OCA_Applicant_Info_LastName from '@salesforce/label/c.GC_OCA_Applicant_Info_LastName';
import GC_OCA_Applicant_Info_MiddleName from '@salesforce/label/c.GC_OCA_Applicant_Info_MiddleName';
import GC_OCA_CoApplicant_Info_BusinessName from '@salesforce/label/c.GC_OCA_CoApplicant_Info_BusinessName';
import GC_OCA_Dual_CoAppInfo_ownershippercent from '@salesforce/label/c.GC_OCA_Dual_CoAppInfo_ownershippercent';
import GC_OCA_Dual_CoAppInfo_Email from '@salesforce/label/c.GC_OCA_Dual_CoAppInfo_Email';
import GC_OCA_Field_Label_CoApplicant from '@salesforce/label/c.GC_OCA_Field_Label_CoApplicant';
import GC_OCA_CoApplicant_Type from '@salesforce/label/c.GC_OCA_CoApplicant_Type'; // AU:70440
import GC_OCA_Dual_CoAppInfo_Addcoappbutton from '@salesforce/label/c.GC_OCA_Dual_CoAppInfo_Addcoappbutton';
import GC_OCA_CoApplicant_Info_BusinessName_placeholder from '@salesforce/label/c.GC_OCA_CoApplicant_Info_BusinessName_placeholder';
import GC_OCA_Dual_CoAppInfo_Email_placeholder from '@salesforce/label/c.GC_OCA_Dual_CoAppInfo_Email_placeholder';
import GC_OCA_Applicant_Info_FirstName_placeholder from '@salesforce/label/c.GC_OCA_Applicant_Info_FirstName_placeholder';
import GC_OCA_OwnershipErrortext2 from '@salesforce/label/c.GC_OCA_OwnershipErrortext2';
import GC_OCA_OwnershipErrortext1 from '@salesforce/label/c.GC_OCA_OwnershipErrortext1';
import GC_OCA_OwnershipErrortext3 from '@salesforce/label/c.GC_OCA_OwnershipErrortext3';
import GC_OCA_OwnershipErrortext5 from '@salesforce/label/c.GC_OCA_OwnershipErrortext5'; //65687
import GC_OCA_OwnershipErrortext6 from '@salesforce/label/c.GC_OCA_OwnershipErrortext6'; //65687
import GC_OCA_AddCoApplicant_ErrorInfo from '@salesforce/label/c.GC_OCA_AddCoApplicant_ErrorInfo'; // Added by Raja
import GC_OCA_Applicant_Info_MiddleName_placeholder from '@salesforce/label/c.GC_OCA_Applicant_Info_MiddleName_placeholder';
import GC_OCA_Applicant_Info_LastName_placeholder from '@salesforce/label/c.GC_OCA_Applicant_Info_LastName_placeholder';
import GC_OCA_Dual_CoAppInfo_ownershippercent_placeholder from '@salesforce/label/c.GC_OCA_Dual_CoAppInfo_ownershippercent_placeholder';
import GC_OCA_Additional_Owner_Save_Exit_Modal_Message from "@salesforce/label/c.GC_OCA_Additional_Owner_Save_Exit_Modal_Message";
import GC_OCA_SSN_INVALID from "@salesforce/label/c.GC_OCA_SSN_INVALID";
import GC_OCA_YES from "@salesforce/label/c.GC_OCA_YES";
import GC_OCA_NO from "@salesforce/label/c.GC_OCA_NO";
import GC_NewCreditApplication_Exit from "@salesforce/label/c.GC_NewCreditApplication_Exit";
import GC_OCA_driver_license_front from "@salesforce/label/c.GC_OCA_driver_license_front";
import GC_OCA_driver_license_back from "@salesforce/label/c.GC_OCA_driver_license_back";
import GC_OCA_driver_license_selfie from "@salesforce/label/c.GC_OCA_driver_license_selfie";
import GC_OCA_driver_license_Error from "@salesforce/label/c.GC_OCA_driver_license_Error";
import GC_NewCreditApplication_Cancel from "@salesforce/label/c.GC_NewCreditApplication_Cancel";
import GC_NewCreditApplication_Save from "@salesforce/label/c.GC_NewCreditApplication_Save";
import GC_OCA_Required_Fields from '@salesforce/label/c.GC_OCA_Required_Fields';
import GC_OCA_Medicare_Invalid	 from '@salesforce/label/c.GC_OCA_Medicare_Invalid'; // Added for AU - 83089 story
import GC_OCA_BusinessNameLength from '@salesforce/label/c.GC_OCA_BusinessNameLength';
import CATFI_DL_BAD_SQUARE3 from "@salesforce/resourceUrl/CatFi_DL_bad_square3";
import CATFI_DL_BAD_SQUARE2 from "@salesforce/resourceUrl/CatFi_DL_bad_square2";
import CATFI_DL_GOOD_SQUARE1 from "@salesforce/resourceUrl/CatFi_DL_good_square1";
import CATFI_DL_GOOD_SQUARE4 from "@salesforce/resourceUrl/CatFi_DL_good_square4";
import gc_oca_css from "@salesforce/resourceUrl/GC_OCA_CSS";
import { loadStyle } from 'lightning/platformResourceLoader';
import FORM_FACTOR from '@salesforce/client/formFactor';
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
import getApplicantPrefillFromOldOCA from '@salesforce/apex/GC_OCA_PrefillService.getApplicantPrefillFromOldOCA';


export default class Gc_oca_applicantInformation extends NavigationMixin(LightningElement) {
    @api sectionDetail;
    encryptedData;
    sectionDetailUpdated;
    @api index;
    @api currentIndex;
    @api nextsectionLabel;
    @track screenData;
	@track showConfirmPopup = false;
    @track ocaWrapper;
    @api displayScreen = false;
    @api screenName;
    @api componentName = 'Applicant Information';
    @api ocaApp;
    @track recId;
    @track currentComponent = 'GC_OCA_Primary_Applicant';
    @track residedThreeYears ;
    @api coAppScreenName = 'Co Applicant Addition'; // 65755
    @track coAppSectionDetail ; // 65755
    currentData = {};
    @track isLoading = true; // Property to control spinner visibility
    CatFi_DL_bad_square3 = CATFI_DL_BAD_SQUARE3;
    CatFi_DL_bad_square2 = CATFI_DL_BAD_SQUARE2;
    CatFi_DL_good_square1 = CATFI_DL_GOOD_SQUARE1;
    CatFi_DL_good_square4 = CATFI_DL_GOOD_SQUARE4;
    alreadyrendered = false;
    @track coApplicantList = [];
    @track applicantsToDelete = [];
    ocaId;
    @api ocaobj;
    @track picklistOptions = [];
    @track showDemographics = false;
    @track displayDemographics = false;
    @api progressStepper;
    unsupportedBusinessTypes =  [];
    percentOwnershipOptional =  [];
    supportedBusinessTypes =  [];
    displayCoAppSection;
    hideAreYouOwner = false;
    displayWhatIsYourTitle = false;
    hidePriorBankruptcy = false;
    coappOwnershipPercentRequired = true;
    isMobile = false;
    error;
    editfield = false;  // US: 75953
    disableCoappList = false; // US: 75953
    disableInput = false; // US: 75953
    solepropBusinessType = false; // US: 75953
    //middleNameRequired;
    supportedFileFormat = ['.png','.jpg','.jpeg']; //66479
    supportedFileFormatDL = ['.png','.jpg','.jpeg','.pdf','.csv']// US:82570
    overwriteFileFormat = true; // 66479
    idVerification = false;//Story 65929
    @track percentofBusinessOwnership;// 65687
    isPhoneValid; // 79441
    isAULocale = false; // US:82570
    label = {
        save_exit,
        save,
        GC_OCA_Applicant_Information_Title,
        GC_OCA_Primary_Applicant_LicenseUpload,
        GC_OCA_Primary_Applicant_LicenseUpload_Info,
        GC_OCA_ApplicantInfo_Summary,
        GC_OCA_Required_Fields,
        GC_OCA_OwnershipErrortext4,
        GC_OCA_ApplicantInfo_Summary,
        GC_OCA_Dual_CoAppInfo_Heading,
        GC_OCA_Dual_CoappInfo_subhead_1,
        GC_OCA_Dual_CoappInfo_subhead_2,
        GC_OCA_Dual_Coapplicant1,
        GC_OCA_Applicant_Info_MiddleName,
        GC_OCA_Applicant_Info_LastName,
        GC_OCA_Applicant_Info_FirstName,
        GC_OCA_Dual_CoAppInfo_ownershippercent,
        GC_OCA_Dual_CoAppInfo_Email,
        GC_OCA_Dual_CoAppInfo_Addcoappbutton,
        GC_OCA_Field_Label_CoApplicant,
        GC_OCA_CoApplicant_Type, //AU:70440
        GC_OCA_CoApplicant_Info_BusinessName,
        GC_OCA_CoApplicant_Info_BusinessName_placeholder,
        GC_OCA_Dual_CoAppInfo_Email_placeholder,
        GC_OCA_Applicant_Info_FirstName_placeholder,
        GC_OCA_Applicant_Info_MiddleName_placeholder,
        GC_OCA_Applicant_Info_LastName_placeholder,
        GC_OCA_OwnershipErrortext2,
        GC_OCA_OwnershipErrortext1,
        GC_OCA_OwnershipErrortext3,
        GC_OCA_OwnershipErrortext5, //65687
        GC_OCA_OwnershipErrortext6, //65687
        GC_OCA_Dual_CoAppInfo_ownershippercent_placeholder,
		GC_NewCreditApplication_Exit,
		GC_OCA_Additional_Owner_Save_Exit_Modal_Message,
		GC_NewCreditApplication_Cancel,
		GC_NewCreditApplication_Save,
        GC_OCA_DualOwnership_Text,
        GC_OCA_BusinessNameLength,
        GC_OCA_driver_license_front, // US:82570
        GC_OCA_driver_license_back, // US:82570
        GC_OCA_driver_license_selfie, // US:82570
        GC_OCA_driver_license_Error, // US:82570
        GC_OCA_AddCoApplicant_ErrorInfo, // Added by Raja
        GC_OCA_Medicare_Invalid, // Added for AU 83089 story 
        GC_OCA_YES,
        GC_OCA_NO
    };
    
    get coappoptions() {
        return [
            { label: 'Individual', value: 'Individual' },
            { label: 'Business', value: 'Business' },
        ];
    }


    connectedCallback() {
        if (FORM_FACTOR == 'Small'||FORM_FACTOR == 'Medium'){
            this.isMobile = true;
        }
        if (this.index === this.currentIndex) {
            this.initialiseScreen();
        }
        // this.variantVal = "label-hidden"; 
        this.dispatchEvent(new CustomEvent('screenLoaded', {
            currentIndex: this.currentIndex
        }));
        loadStyle(this, gc_oca_css + "/street_name.css");
        this.prefillOnLoad();
    }

    get buisnessType(){
        alert(this.ocaobj?.Business_Type__c);
        return this.ocaobj?.Business_Type__c;
    }

    handleChange(event) {
       // console.log('element.fieldValue--> ' + event.detail.value);


        try{
        let targetId = event.target.dataset.targetId;
        // const fieldName = this.sectionDetail.fieldDisplayList[4];
        const fieldName = this.sectionDetail.fieldDisplayList[targetId];
        const fieldValue = event.detail.value;
        if(fieldName != undefined || fieldName != 'undefined'){
        // Check if the element is a checkbox
        if (event.target.type === 'checkbox') {
            this.sectionDetail.fieldDisplayList[targetId].fieldValue = event.target.checked;
            this.sectionDetail.fieldDisplayList[targetId].booleanValue = event.target.checked;
            this.sectionDetail.fieldDisplayList[targetId].variant = typeof fieldValue !== undefined && fieldValue !== null &&  fieldValue !== ''? '' : 'label-hidden';
        } else {
            this.sectionDetail.fieldDisplayList[targetId].variant = typeof fieldValue !== undefined && fieldValue !== null &&  fieldValue !== ''? '' : 'label-hidden';
            this.sectionDetail.fieldDisplayList[targetId].fieldValue = event.detail.value;
            this.refreshUI();

        }
    }

        // console.log('fieldName.fieldApiName2 --> '+ fieldName.fieldApiName); 
        if(fieldName.fieldApiName != undefined || fieldName.fieldApiName != 'undefined'){

      
        if(fieldName.fieldApiName == 'Are_you_oca_owner__c') {

            if(fieldValue == GC_OCA_NO || fieldValue == '' || fieldValue == undefined ) {
                //console.log('element.fieldValue--> ' + fieldValue);
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    //console.log('element.name --> ' + element.name); 
                    if(element.name == 'Online_Credit_Application_Owner__r.Date_of_Birth__c' ||
                    element.name == 'Online_Credit_Application_Owner__r.of_Ownership__c' || 
                    element.name == 'Online_Credit_Application_Owner__r.Drivers_Licence_Number__c' || 
                    element.name == 'Drivers_License_Card_Number__c' ||
                    element.name == 'Medicare_ID__c' ||
                    element.name == 'Online_Credit_Application_Owner__r.Drivers_License_State__c' || 
                    element.name == 'Online_Credit_Application_Owner__r.Social_Security_Number__c' ||
                    element.name == 'Business_Contact__r.MailingStreet' || element.name == 'Business_Contact__r.MailingCity' ||
                    element.name == 'Business_Contact__r.MailingPostalCode' || element.name == 'Online_Credit_Application_Owner__r.Previous_Home_Street__c' || 
                    element.name == 'Online_Credit_Application_Owner__r.Previous_Home_City__c' || element.name == 'Online_Credit_Application_Owner__r.Previous_Home_Postal_Code__c') {
                        element.classList.add('slds-hide');
                    } 
                });
                //console.log('in 231'+this.coApplicantList);
                // Added to check if business type is SoleProp and Ownership Validation is Checked on MDT Record to Disable the Add Coapp Btn US:75953
                const ownerShipField = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === 'Online_Credit_Application_Owner__r.of_Ownership__c');
                if(this.ocaobj.Business_Type__c == 'Sole Proprietor' && ownerShipField.solePropValidation ){
                   this.solepropBusinessType = true;
                   this.disableCoappList = false;

                }
            // Updated by harshdeep to not show is this mobile phone field when Are you owner is selected as NO US:60416
                this.template.querySelectorAll('lightning-combobox,lightning-radio-group').forEach(element => {
                    // console.log('element.name --> ' + element.name); 
                    if(element.name == 'Online_Credit_Application_Owner__r.Drivers_License_State__c' || element.name == 'Online_Credit_Application_Owner__r.Is_this_a_mobile_phone__c' ) {
                        element.classList.add('slds-hide');
                    }  
                    
                });
                

                if(this.residedThreeYears == false) {
                    this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Previous_Home_Country__c"]').classList.add('slds-hide');
                    this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Previous_Home_State__c"]').classList.add('slds-hide');
                    this.template.querySelector('[data-id="PREVIOUS ADDRESS"]').classList.add('slds-hide');
                }
                this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Have_you_resided_at_this_address_for_3__c"]').classList.add('slds-hide');
                this.template.querySelector('[data-id="Business_Contact__r.MailingCountry"]').classList.add('slds-hide');
                this.template.querySelector('[data-id="Business_Contact__r.MailingState"]').classList.add('slds-hide');
                this.template.querySelector('[data-id="HOME ADDRESS"]').classList.add('slds-hide');
               
                this.resetPreviousAddressField();
                this.resetHomeAddressOtherField();
            }
            if(fieldValue == GC_OCA_YES) {
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if(element.name == 'Online_Credit_Application_Owner__r.Date_of_Birth__c' ||
                    element.name == 'Online_Credit_Application_Owner__r.of_Ownership__c' || 
                    element.name == 'Online_Credit_Application_Owner__r.Drivers_Licence_Number__c' || 
                    element.name == 'Drivers_License_Card_Number__c' || 
                    element.name == 'Medicare_ID__c' ||
                    element.name == 'Online_Credit_Application_Owner__r.Drivers_License_State__c' || 
                    element.name == 'Online_Credit_Application_Owner__r.Social_Security_Number__c' || 
                    element.name == 'Business_Contact__r.MailingStreet' || element.name == 'Business_Contact__r.MailingCity' ||
                    element.name == 'Business_Contact__r.MailingPostalCode' || ( this.residedThreeYears == false && (element.name == 'Online_Credit_Application_Owner__r.Previous_Home_Street__c' || 
                    element.name == 'Online_Credit_Application_Owner__r.Previous_Home_City__c' || element.name == 'Online_Credit_Application_Owner__r.Previous_Home_Postal_Code__c'))) {
                        element.classList.remove('slds-hide');
                    }   
                });
        // Added by Harshdeep to check if business type is SoleProp and Ownership Validation is Checked on MDT Record to Disable the Ownership Field and make it defalut to 100 if Are you owner YES US:75953
                const ownerShipField = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === 'Online_Credit_Application_Owner__r.of_Ownership__c');
                if(this.ocaobj.Business_Type__c == 'Sole Proprietor' && ownerShipField.solePropValidation){
                    this.sectionDetail.fieldDisplayList.forEach(field => {
                    if(field.fieldApiName == 'Online_Credit_Application_Owner__r.of_Ownership__c'){
                         this.solepropBusinessType = false;
                        field.fieldValue = '100';
                        field.fieldisEditable = true;
                        field.variant = '';
                        this.disableCoappList = true;
                    }
         // Remove coapplicants if any coapp is displayed if YES is selected
               if (this.coApplicantList.length > 0) {
                this.coApplicantList.forEach(coapp => {
                  if (coapp.Id) {
                     this.applicantsToDelete.push({ Id: coapp.Id });
                       }
                   });
                       this.coApplicantList = [];
                }
                    });
                 }else{
                    this.disableCoappList = false;
                 }
        // End Added to check if business type is SoleProp and Ownership Validation is Checked on MDT Record to Disable the Ownership Field and make it defalut to 100 if Are you owner YES US:75953

                // Updated by harshdeep to show is this mobile phone field when Are you owner is selected as YES US:60416
                 this.template.querySelectorAll('lightning-combobox,lightning-radio-group').forEach(element => {
                    // console.log('element.name --> ' + element.name); 
                     if( element.name == 'Online_Credit_Application_Owner__r.Drivers_License_State__c' || element.name == 'Online_Credit_Application_Owner__r.Is_this_a_mobile_phone__c') {
                         element.classList.remove('slds-hide');
                     }
                     
                });
                this.template.querySelector('[data-id="Business_Contact__r.MailingCountry"]').classList.remove('slds-hide');
                this.template.querySelector('[data-id="Business_Contact__r.MailingState"]').classList.remove('slds-hide');
                if(this.residedThreeYears == false) {
                    this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Previous_Home_Country__c"]').classList.remove('slds-hide');
                    this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Previous_Home_State__c"]').classList.remove('slds-hide');
                    this.template.querySelector('[data-id="PREVIOUS ADDRESS"]').classList.remove('slds-hide');
                }
                this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Have_you_resided_at_this_address_for_3__c"]').classList.remove('slds-hide');
                this.template.querySelector('[data-id="HOME ADDRESS"]').classList.remove('slds-hide');

            const unsupportedBusiType = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === 'Online_Credit_Application_Owner__r.of_Ownership__c');
            if(unsupportedBusiType ){
                this.percentOwnershipOptional = unsupportedBusiType.percentOwnershipOptional.split(',');
            }
            this.sectionDetail.fieldDisplayList.forEach(field => {
                if(field.fieldApiName == 'Online_Credit_Application_Owner__r.of_Ownership__c'){
                    if(this.percentOwnershipOptional.includes(this.sectionDetail.ocaDataObj.Business_Type__c)) {
                        field.isRequired = false;
                        field.showOwnershipHelpText = false; // US: 56857
                        field.placeholderLabel = field.fieldLabel; // US: 56857 added by harshdeep for asterik issue
                    } else {
                        field.isRequired = true;
                        field.showOwnershipHelpText = true;
                    }
                }
            }); 
            }
            // Added the delete primary owner method to delete primary owner if Are you owner is selected as NO US: 60416
            if(fieldValue == GC_OCA_NO ) {
                deletePrimaryOwner({         
                              ocaId : this.sectionDetail.ocaDataObj.Id,    
                          }).then(result => {
                             // console.log('check result' + JSON.stringify(result));
                      }).catch(error=>{
                          // console.log('error11--'+JSON.stringify(error));
                      });  
            }

        }

        if(fieldName.fieldApiName == 'Online_Credit_Application_Owner__r.Have_you_resided_at_this_address_for_3__c') {
            if(fieldValue == GC_OCA_NO) {
                this.residedThreeYears = false;
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if(element.name == 'Online_Credit_Application_Owner__r.Previous_Home_Street__c' || 
                    element.name == 'Online_Credit_Application_Owner__r.Previous_Home_City__c' || element.name == 'Online_Credit_Application_Owner__r.Previous_Home_Postal_Code__c') {
                        element.classList.remove('slds-hide');
                    }   
                });
                this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Previous_Home_Country__c"]').classList.remove('slds-hide');
                this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Previous_Home_State__c"]').classList.remove('slds-hide');
                this.template.querySelector('[data-id="PREVIOUS ADDRESS"]').classList.remove('slds-hide');
            }
            if(fieldValue == GC_OCA_YES) {
                this.residedThreeYears = true;
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if(element.name == 'Online_Credit_Application_Owner__r.Previous_Home_Street__c' || 
                    element.name == 'Online_Credit_Application_Owner__r.Previous_Home_City__c' || element.name == 'Online_Credit_Application_Owner__r.Previous_Home_Postal_Code__c') {
                        element.classList.add('slds-hide');
                    }   
                });
                this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Previous_Home_Country__c"]').classList.add('slds-hide');
                this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Previous_Home_State__c"]').classList.add('slds-hide');
                if(this.template.querySelector('[data-id="PREVIOUS ADDRESS"]') != null) {
                    this.template.querySelector('[data-id="PREVIOUS ADDRESS"]').classList.add('slds-hide');
                }
                this.resetPreviousAddressField();
            }
        }

        

        if(fieldName.fieldApiName == 'Online_Credit_Application_Owner__r.Date_of_Birth__c') {
			if(fieldValue != null) {
				var isUnder18YearsOld = this.isUnder18YearsOld(new Date(fieldValue));

				if(isUnder18YearsOld){
					this.template.querySelectorAll('lightning-input').forEach(element => {
						if(element.name == 'Online_Credit_Application_Owner__r.Date_of_Birth__c') {
							element.setCustomValidity(GC_OCA_DOB_Validation);
							element.reportValidity();
							element.value = null;
							return false;
						}   
					});
				} else {
					this.template.querySelectorAll('lightning-input').forEach(element => {
						if(element.name == 'Online_Credit_Application_Owner__r.Date_of_Birth__c') {
							element.setCustomValidity('');
							element.reportValidity();
							return false;
						}   
					});
				}
			}
		}

        if(fieldName.fieldApiName  === 'Online_Credit_Application_Owner__r.Social_Security_Number__c') {
			if(fieldValue != null) {
                var ssn = fieldValue.replace(/\D/g,'');
				if((fieldValue.length != ssn.length) || (ssn.length < this.sectionDetail.fieldDisplayList[targetId].maxLengthField)){
					this.template.querySelectorAll('lightning-input').forEach(element => {
						if(element.name == 'Online_Credit_Application_Owner__r.Social_Security_Number__c') {
							element.setCustomValidity(GC_OCA_SSN_INVALID);
							element.reportValidity();
							element.value = null;
							return false;
						}   
					});
				} else {
					this.template.querySelectorAll('lightning-input').forEach(element => {
						if(element.name == 'Online_Credit_Application_Owner__r.Social_Security_Number__c') {
							element.setCustomValidity('');
							element.reportValidity();
							return false;
						}   
					});
				}
			}
		}
       // Allow only numbers && 10-11 digits for Medicare field- 83089 AU story 
        if(fieldName.fieldApiName  === 'Medicare_ID__c') {
			if(fieldValue != null) {
                var medicare = fieldValue.replace(/\D/g,''); // // Remove non-numeric characters
                var mediRegex = /^\d{10,11}$/; // 10–11 digits only
                var isValid = mediRegex.test(medicare);               
				if(fieldValue.length != medicare.length){
					this.template.querySelectorAll('lightning-input').forEach(element => {
						if(element.name == 'Medicare_ID__c') {
							element.setCustomValidity(GC_OCA_SSN_INVALID);
							element.reportValidity();
							element.value = null;
							return false;
						}   
					});
				} else if (!isValid && medicare.length > 0) {
                   this.template.querySelectorAll('lightning-input').forEach(element => {
						if(element.name == 'Medicare_ID__c') {
							element.setCustomValidity(GC_OCA_Medicare_Invalid);
							element.reportValidity();
							element.value = null;
							return false;
                        }
                    });
                }
                
                else {
					    this.template.querySelectorAll('lightning-input').forEach(element => {
						     if(element.name == 'Medicare_ID__c') {
                                element.setCustomValidity('');
                                element.reportValidity();
                                return false;
                                
						    }   
					    });
				    
			        }
                }
		    }

        if (fieldName.fieldApiName === 'Online_Credit_Application_Owner__r.of_Ownership__c') {
        if (fieldValue != null) {
           if (/[^0-9]/.test(fieldValue)) {
            this.template.querySelectorAll('lightning-input').forEach(element => {
                if (element.name === 'Online_Credit_Application_Owner__r.of_Ownership__c') {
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
                    if (element.name === 'Online_Credit_Application_Owner__r.of_Ownership__c') {
                        element.setCustomValidity(GC_OCA_OwnershipErrortext2);
                        element.reportValidity();
                        element.value = null;
                        return false;
                    }
                });
            } else {
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if (element.name === 'Online_Credit_Application_Owner__r.of_Ownership__c') {
                        element.setCustomValidity('');
                        element.reportValidity();
                        return false;
                    }
                });
            }
        }
            }
    }

        if(fieldName.fieldApiName  === 'Online_Credit_Application_Owner__r.Drivers_Licence_Number__c') {
			if(fieldValue != null) {
				this.template.querySelectorAll('lightning-input').forEach(element => {
					if(element.name == 'Online_Credit_Application_Owner__r.Drivers_Licence_Number__c') {
                        element.setCustomValidity('');
                        element.reportValidity();
                        return false;
					}   
				});
			}
		}

        if(fieldName.fieldApiName  === 'Online_Credit_Application_Owner__r.of_Ownership__c') {
            if(this.coApplicantList.length){
                this.coApplicantList.forEach(coap => {
                    if(!coap.isCoApplicant) {
                        coap.ownership = fieldValue;
                    }
                });
            }
		}
    }
        // if (event.detail.value == null || event.detail.value == ''|| event.detail.value == undefined){
        //     // console.log('variantVal Value if--',fieldName.variant);
        //     fieldName.variant = "label-hidden"; 
        //     this.sectionDetail.fieldDisplayList[targetId].variant = fieldName.variant;
        // }else {
        //     fieldName.variant = ""; 
        //     this.sectionDetail.fieldDisplayList[targetId].variant = fieldName.variant;
        // }

        //this.sectionDetail.fieldDisplayList[targetId].fieldValue = event.detail.value;
    }catch(error){
        // console.log('An error occurred:', error);
        // console.log('An error occurred:', JSON.stringify(error));

    } 
}
    

    resetHomeAddressOtherField() { // Todo Navaneet    
        // Updated by harshdeep included Home address fields
            this.sectionDetail.fieldDisplayList.forEach(field => {
                if (field.fieldApiName == 'Online_Credit_Application_Owner__r.Date_of_Birth__c' || field.fieldApiName == 'Online_Credit_Application_Owner__r.of_Ownership__c' || 
                field.fieldApiName == 'Online_Credit_Application_Owner__r.Drivers_Licence_Number__c' || field.fieldApiName == 'Online_Credit_Application_Owner__r.Social_Security_Number__c'  
                ||  field.fieldApiName == 'Online_Credit_Application_Owner__r.Drivers_License_State__c' ||  field.fieldApiName == 'Business_Contact__r.MailingCity' ||  field.fieldApiName == 'Business_Contact__r.MailingState' 
                ||  field.fieldApiName == 'Business_Contact__r.MailingStreet' ||  field.fieldApiName == 'Business_Contact__r.MailingPostalCode' ||  field.fieldApiName == 'Business_Contact__r.MailingCountry'
                ) { 
                    field.fieldValue = null; 
                    field.showOwnershipHelpText = false;
                    field.variant = 'label-hidden';
                }
            });

            if(this.coApplicantList.length){
                this.coApplicantList.forEach(coap => {
                    if(coap.isCoApplicant == false) {
                        coap.ownership = null;
                    }
                })
            }

            this.refreshUI();
    }

    resetPreviousAddressField() { // Todo Navaneet     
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
    
    renderedCallback() {
        // console.log('this.alreadyrendered --'+this.alreadyrendered);
        // console.log('render call back 1--'+JSON.stringify(this.ocaobj));

        //US:35715 Added to control Coapp section if unsupported business type has been selected.
        if(this.sectionDetail != null ||this.sectionDetail != undefined){
            if(this.ocaobj.Unsupported_Business_Types_Coapp__c!= 'undefined' ||this.ocaobj.Unsupported_Business_Types_Coapp__c !=undefined){
                if(this.ocaobj.Unsupported_Business_Types_Coapp__c == true){
                    // Added by harshdeep to Blank out coapp's details if unsupported business type is selected US: 60169
                    this.coApplicantList.forEach(coapp => {

                        coapp.firstName =  '';
                        coapp.middleName = '';
                        coapp.lastName = '';
                        coapp.ownership = '';
                        coapp.email = '';
                        coapp.businessName = '';
                        coapp.type = '';
                        
                    });
                    this.displayCoAppSection =  false;
                }else{
                    this.displayCoAppSection =  true;
                }
            }

            const unsupportedBusiType = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === 'Online_Credit_Application_Owner__r.of_Ownership__c');
            if(unsupportedBusiType ){
                this.percentOwnershipOptional = unsupportedBusiType.percentOwnershipOptional.split(',');
            }
            this.sectionDetail.fieldDisplayList.forEach(field => {
                if(field.fieldApiName == 'Online_Credit_Application_Owner__r.of_Ownership__c'){
                    if(this.percentOwnershipOptional.includes(this.sectionDetail.ocaDataObj.Business_Type__c)) {
                        field.isRequired = false;
                        field.showOwnershipHelpText = false; // US: 56857
                        field.placeholderLabel = field.fieldLabel; // US: 56857 added by harshdeep for asterik issue
                    } else {
                        field.isRequired = true;
                        //field.showOwnershipHelpText = true;
                    }
                }
            });

        }

         if(this.sectionDetail != null && this.alreadyrendered == false ) {
            const areYouOCAOwner = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === 'Are_you_oca_owner__c');
            const haveYouResident = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === 'Online_Credit_Application_Owner__r.Have_you_resided_at_this_address_for_3__c');
            let areYouOCAOwnerVal = '';
            let haveYouResidentVal = '';
            if(areYouOCAOwner ||haveYouResidentVal){
                areYouOCAOwnerVal =  areYouOCAOwner.fieldValue;
                haveYouResidentVal =  haveYouResident.fieldValue;

            }

            if( areYouOCAOwnerVal == GC_OCA_NO || areYouOCAOwnerVal == undefined ||areYouOCAOwnerVal == 'undefined') {
                 this.template.querySelectorAll('lightning-input').forEach(element => {
                     if(element.name == 'Online_Credit_Application_Owner__r.Date_of_Birth__c' ||
                     element.name == 'Online_Credit_Application_Owner__r.of_Ownership__c' || 
                     element.name == 'Online_Credit_Application_Owner__r.Drivers_Licence_Number__c' || 
                     element.name == 'Drivers_License_Card_Number__c' || 
                     element.name == 'Medicare_ID__c' ||
                     element.name == 'Online_Credit_Application_Owner__r.Social_Security_Number__c' ||
                     element.name == 'Business_Contact__r.MailingStreet' || element.name == 'Business_Contact__r.MailingCity' ||
                     element.name == 'Business_Contact__r.MailingPostalCode' || element.name == 'Online_Credit_Application_Owner__r.Previous_Home_Street__c' || 
                     element.name == 'Online_Credit_Application_Owner__r.Previous_Home_City__c' || element.name == 'Online_Credit_Application_Owner__r.Previous_Home_Postal_Code__c') {
                         element.classList.add('slds-hide');
                     }   
                 });
                this.template.querySelectorAll('lightning-combobox,lightning-radio-group').forEach(element => {
                     //console.log('element.name --> ' + element.name); 
                    if(
                    element.name == 'Online_Credit_Application_Owner__r.Drivers_License_State__c' || 
                    element.name == 'Online_Credit_Application_Owner__r.Is_this_a_mobile_phone__c'  ) {
                        element.classList.add('slds-hide');
                    }  
                     
                });

                 this.template.querySelector('[data-id="Business_Contact__r.MailingCountry"]').classList.add('slds-hide');
                 this.template.querySelector('[data-id="Business_Contact__r.MailingState"]').classList.add('slds-hide'); 
                 this.template.querySelector('[data-id="HOME ADDRESS"]').classList.add('slds-hide');
                 this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Have_you_resided_at_this_address_for_3__c"]').classList.add('slds-hide');

                 if(haveYouResidentVal == GC_OCA_NO || haveYouResidentVal == undefined ||haveYouResidentVal == 'undefined') {
                    this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Previous_Home_Country__c"]').classList.add('slds-hide');
                    this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Previous_Home_State__c"]').classList.add('slds-hide');
                    this.template.querySelector('[data-id="PREVIOUS ADDRESS"]').classList.add('slds-hide');
                 }
                 
                 this.sectionDetail.fieldDisplayList.forEach(field => {
                    if (field.fieldApiName == 'Online_Credit_Application_Owner__r.of_Ownership__c' ) { 
                        field.showOwnershipHelpText = false;                    }
                });
             }

             /*if( areYouOCAOwnerVal == GC_OCA_YES){
                this.sectionDetail.fieldDisplayList.forEach(field => {
                    if(this.ocaobj != 'undefined' || this.ocaobj != undefined){
                        if(this.ocaobj.Conditional_Required__c != 'undefined' ||this.ocaobj.Conditional_Required__c  !=undefined ){
                            if(this.ocaobj.Conditional_Required__c ==true){
                                field.isRequired = false;
                                field.placeholderLabel = field.fieldLabel;
                            }
                        }
                    }
                });
             }*/
             if( haveYouResidentVal == GC_OCA_YES ) {
                 this.residedThreeYears = true;
                 this.template.querySelectorAll('lightning-input').forEach(element => {
                    if(element.name == 'Online_Credit_Application_Owner__r.Previous_Home_Street__c' || 
                     element.name == 'Online_Credit_Application_Owner__r.Previous_Home_City__c' || element.name == 'Online_Credit_Application_Owner__r.Previous_Home_Postal_Code__c') {
                         element.classList.add('slds-hide');
                     }   
                 });

                 this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Previous_Home_Country__c"]').classList.add('slds-hide');
                 this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Previous_Home_State__c"]').classList.add('slds-hide');
                 if(this.template.querySelector('[data-id="PREVIOUS ADDRESS"]') != null) {
                    this.template.querySelector('[data-id="PREVIOUS ADDRESS"]').classList.add('slds-hide');
                 }
             } else if(haveYouResidentVal == GC_OCA_NO) {
                this.residedThreeYears = false;
             }

             if( areYouOCAOwnerVal == undefined || areYouOCAOwnerVal == GC_OCA_NO || haveYouResidentVal == GC_OCA_YES ) {
                 this.alreadyrendered = true;
             }

         }
            if (this.coApplicantList != null && this.coApplicantList != undefined) {
                if((this.ocaobj != 'undefined' || this.ocaobj != undefined) && (this.sectionDetail != null ||this.sectionDetail != undefined)){
                if(this.ocaobj.Conditional_Required__c != 'undefined' ||this.ocaobj.Conditional_Required__c  !=undefined ){
                if(this.ocaobj.Conditional_Required__c ==true){
                    this.coappOwnershipPercentRequired = false;
                    this.coappOwnershipPercentPlaceholder = this.label.GC_OCA_Dual_CoAppInfo_ownershippercent
                }else{
                    this.coappOwnershipPercentRequired = true;
                    this.coappOwnershipPercentPlaceholder = this.label.GC_OCA_Dual_CoAppInfo_ownershippercent_placeholder
                }
                }
            }

                this.coApplicantList.forEach(coapp => {

                    coapp.firstNameVariant = coapp.firstName ? '' : 'label-hidden';
                    coapp.emailVariant = coapp.email ? '' : 'label-hidden';
                    coapp.middleNameVariant = coapp.middleName ? '' : 'label-hidden';
                    coapp.lastNameVariant = coapp.lastName ? '' : 'label-hidden';
                    coapp.businessNameVariant = coapp.businessName ? '' : 'label-hidden';
                    coapp.ownershipVariant = coapp.ownership ? '' : 'label-hidden';
                    
                });
            }
         //console.log('sectionDetail render call back'+JSON.stringify(this.sectionDetail));  
        
                            

    }
    

    refreshUI() {
        // This method forces a re-render of the component
        this.sectionDetail = {...this.sectionDetail};
    }

    @api
    handleCheckRequireFields() {
    this.currentData = {};
    try{ 
        const allValid = [ ...this.template.querySelectorAll('lightning-input,lightning-combobox,lightning-radio-group')]

            .reduce((validSoFar, inputCmp) => { 
                if(inputCmp.classList.contains('slds-hide') == false) {
                    let isVaild = false;
                    let value = inputCmp.value;
                    let isReuqired = inputCmp.required;
                    let fieldName = inputCmp.fieldName;
                    this.currentData[fieldName] = value;
                    isVaild = isReuqired ? !!value : true;
                    if (!isVaild) {
                        inputCmp.checkValidity();
                        inputCmp.setCustomValidity('Required fields are missing');
                        inputCmp.reportValidity();
                    } else {
                        inputCmp.setCustomValidity('');
                        inputCmp.reportValidity();
                    }

                    if(inputCmp.name == 'Online_Credit_Application_Owner__r.Date_of_Birth__c') {
                        if(value != null) {
                            var isUnder18YearsOld = this.isUnder18YearsOld(new Date(value));
            
                            if(isUnder18YearsOld){
                                inputCmp.setCustomValidity(GC_OCA_DOB_Validation);
                                inputCmp.reportValidity();
                                inputCmp.value = null;
                                isVaild = false;
                            } else {
                                inputCmp.setCustomValidity('');
                                inputCmp.reportValidity();
                            }
                        }
                    }
                    // Added for AU 83089 story 
                    if(inputCmp.name == 'Medicare_ID__c') {
                        if(value != null) {
                           var medicare = value.replace(/\D/g,''); // // Remove non-numeric characters
                           var mediRegex = /^\d{10,11}$/; // 10–11 digits only
                           var isValid = mediRegex.test(medicare);
                            if(value.length != medicare.length){
                                inputCmp.checkValidity();
                                inputCmp.setCustomValidity(GC_OCA_SSN_INVALID);
                                inputCmp.reportValidity();
                                isVaild = false;
                            } else if (!isValid && medicare.length > 0){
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
                    if(inputCmp.name == 'Online_Credit_Application_Owner__r.Social_Security_Number__c') {
                        if(value != null) {
                            const maxLength = 9;
                            var ssn = value.replace(/\D/g,'');
                            if((value.length != ssn.length) || (ssn.length < maxLength)){
                                inputCmp.checkValidity();
                                inputCmp.setCustomValidity(GC_OCA_SSN_INVALID);
                                inputCmp.reportValidity();
                                isVaild = false;
                            } else {
                                inputCmp.setCustomValidity('');   
                                inputCmp.reportValidity();
                            }
                        } else  {
                            isVaild = false;
                        }
                    }
                    // if that checkbox is false and fieldnames are from previous home address run validation or else skip it
                    //validation for numeric field (Only numbers 1-100, no % allowed)
                    if (inputCmp.name === 'Online_Credit_Application_Owner__r.of_Ownership__c') {
                        if (value != null) {
                            var numericValue = Number(value);

                            if (isNaN(numericValue) || numericValue < 1 || numericValue > 100 || value.includes('%')) {
                                inputCmp.setCustomValidity(GC_OCA_OwnershipErrortext4);
                                inputCmp.reportValidity();
                                inputCmp.value = null;
                                isVaild = false;
                            } else {
                                inputCmp.setCustomValidity('');
                                inputCmp.reportValidity();
                            }
                        }
                    }
                    return validSoFar && isVaild && inputCmp.checkValidity();
                } else {
                    return validSoFar && true;
                }
            }, true);
            if (this.sectionDetail != undefined){
                if (this.sectionDetail.contactRole) {
                this.currentData['Contact_Role_Multi__c'] = this.sectionDetail.contactRole;
                }
                    const phoneNo = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === 'Business_Contact__r.MobilePhone');
                    const phoneNoVal =  phoneNo.fieldValue;
                    return allValid && phoneNoVal != null && phoneNoVal != '';
            }
    } catch (error) {
        // Handle the error accordingly (e.g., display a notification, return false, etc.)
        // console.error('check error - '+error);
        return false;
    }
}

    @api getSectionData() {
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


    @api
    updateText(event, calledByStepper, jumpToIndex) {
        // if(this.showDemographics){
        //     // Save logic for demographic data
        //     return;
        // }
        // let allvalid = true;
        // application info save logic
        try{
        let allValid = this.handleCheckRequireFields();
        //  US:82570 Added to make sure the AU DL File is uploaded
        const frontCmp = this.template.querySelector('c-gc_oca_gbl_fileupload[data-section="OCA DL Front"]');
        const backCmp = this.template.querySelector('c-gc_oca_gbl_fileupload[data-section="OCA DL Back"]');
        const selfieCmp = this.template.querySelector('c-gc_oca_gbl_fileupload[data-section="OCA DL Selfie"]');
        const frontValid = frontCmp?.validate();
        const backValid = backCmp?.validate();
        const selfieValid = selfieCmp?.validate();
        if (!allValid) {
            const event = new ShowToastEvent({
                variant: 'error',
                title: 'Online Application',
                message:
                    'Required fields are missing',
            });
            this.dispatchEvent(event);
        } 
        
        // 79441 - Add Validation for Phone number
        else if (this.isPhoneValid === false) {
            const event = new ShowToastEvent({
                variant: 'error',
                title: 'Online Application',
                message: invalidPhone,
            });
            this.dispatchEvent(event);
        } 
         //  US:82570 Added to make sure the AU DL File is uploaded
        else if (this.isAULocale && (!frontValid || !backValid || !selfieValid)) {
            const event = new ShowToastEvent({
                variant: 'error',
                title: 'Online Application',
                message: GC_OCA_driver_license_Error,
            });
            this.dispatchEvent(event);
        }
        else {
                var ownership = 100;
                let areYouOCAOwnerVal = '';
                let ownershipVal = '';
                const areYouOCAOwner = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === 'Are_you_oca_owner__c');
                var ownershipPercent =  this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === 'Online_Credit_Application_Owner__r.of_Ownership__c');

                if(areYouOCAOwner || ownershipPercent){
                    areYouOCAOwnerVal =  areYouOCAOwner.fieldValue;
                    ownershipVal =  ownershipPercent.fieldValue;
                }

                var coAppOwnership = 0;
                var ownershipBPercent = ownershipVal != null && ownershipVal != undefined && ownershipVal != 'undefined' ? parseFloat(ownershipVal) : 0;

                const unsupportedBusiType = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === 'Online_Credit_Application_Owner__r.of_Ownership__c');
                if(unsupportedBusiType ){
                    this.unsupportedBusinessTypes = unsupportedBusiType.unsupportedBusinessTypes;
                    this.percentOwnershipOptional = unsupportedBusiType.percentOwnershipOptional.split(',');
                }
                var primaryEmail = [];// added for 61354 , throw error when co-Applicant or Primary email is similar
                let isDuplicateEmail = false;
                this.sectionDetail.fieldDisplayList.forEach(element => {
                    if(element.fieldApiName == 'Business_Contact__r.Email' && element.fieldValue !== ''){
                        primaryEmail.push(element.fieldValue);
                    }
                })
                if(this.coApplicantList.length){
                    this.coApplicantList.forEach(coap => {
                        if(coap.ownership != "" && coap.ownership != undefined && coap.ownership  != null && coap.isCoApplicant) {
                            coAppOwnership += parseFloat(coap.ownership);
                            ownershipBPercent += parseFloat(coap.ownership);
                        }
                        if(coap.email != "" && coap.email != undefined && coap.email != null && coap.isCoApplicant && primaryEmail.includes(coap.email)){
                            isDuplicateEmail = true;
                        }else{
                            primaryEmail.push(coap.email);
                        }// added for 61354 throw error when co-Applicant or Primary email is similar
                    });
                }
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if(element.name == 'Online_Credit_Application_Owner__r.of_Ownership__c' && !element.classList.contains('slds-hide')) {
                        ownership = element.value;
                        return;
                    }
                });

                //console.log('Raw percentofBusinessOwnership:', this.percentofBusinessOwnership);
                //console.log('Parsed percentofBusinessOwnership:', parseFloat(this.percentofBusinessOwnership));
               // console.log('Type of parsed percentofBusinessOwnership:', typeof parseFloat(this.percentofBusinessOwnership));

                if (/[^0-9]/.test(coAppOwnership) || coAppOwnership > 100) {
                    const event = new ShowToastEvent({
                        variant: 'error',
                        title: 'Online Application',
                        message: this.label.GC_OCA_OwnershipErrortext3,
                        });
                        this.dispatchEvent(event);
                   //65687
                } else if(( (ownership < parseFloat(this.percentofBusinessOwnership) || this.sectionDetail.ocaDataObj.Business_Type__c == 'Partnership') && this.coApplicantList.length < 1) && !this.percentOwnershipOptional.includes(this.sectionDetail.ocaDataObj.Business_Type__c) && !this.unsupportedBusinessTypes.includes(this.sectionDetail.ocaDataObj.Business_Type__c)) {
                    const event = new ShowToastEvent({
                        variant: 'error',
                        title: 'Online Application',
                        message: this.label.GC_OCA_AddCoApplicant_ErrorInfo,// Added by Raja                            
                    });
                    this.dispatchEvent(event);
                    //65687
                } else if(areYouOCAOwnerVal == GC_OCA_NO  && !this.percentOwnershipOptional.includes(this.sectionDetail.ocaDataObj.Business_Type__c) && !this.unsupportedBusinessTypes.includes(this.sectionDetail.ocaDataObj.Business_Type__c) &&  coAppOwnership < parseFloat(this.percentofBusinessOwnership) ) {
                    const event = new ShowToastEvent({
                        variant: 'error',
                        title: 'Online Application',
                        message: this.label.GC_OCA_OwnershipErrortext5,//65687
                    });
                    //65687
                    this.dispatchEvent(event);
                } else if(areYouOCAOwnerVal == GC_OCA_YES && !this.percentOwnershipOptional.includes(this.sectionDetail.ocaDataObj.Business_Type__c) && !this.unsupportedBusinessTypes.includes(this.sectionDetail.ocaDataObj.Business_Type__c) && ownershipBPercent < parseFloat(this.percentofBusinessOwnership)) {
                    const event = new ShowToastEvent({
                        variant: 'error',
                        title: 'Online Application',
                        message: this.label.GC_OCA_OwnershipErrortext6,//65687
                    });
                    this.dispatchEvent(event);
                }else if(isDuplicateEmail){ // added for 61354 throw error when co-Applicant or Primary email is similar
                    const event = new ShowToastEvent({
                        variant: 'error',
                        title: 'Online Application',
                        message:
                            'Email address has already been used. Please enter a different email address.',
                    });
                    this.dispatchEvent(event);
                }else {
                    let indexNumber;
                    if(calledByStepper) {
                        indexNumber = jumpToIndex;
                    } else {
                        indexNumber = this.currentIndex + 1;
                    }
                     // const indexNumber = this.currentIndex + 1;
                    const steps = this.progressStepper;
                    const currentStep = steps[indexNumber].name;

                    // console.log('Check Section Details', this.sectionDetail);
                
                    this.isLoading = true; // Show spinner
                    let saveSetting = {
                                screenDetailsData : JSON.stringify(this.sectionDetail),
                                currentComponent  : this.currentComponent,
                                calledFromNext    : false,
                                sectionIndex      : indexNumber,
                                screenName        : currentStep
                    };

                    const jsonString = JSON.stringify(saveSetting);
                    const base64Token = btoa(unescape(encodeURIComponent(jsonString)));

                    getsignedEncryption({ token: base64Token })
                    .then((result) => {
                        this.encryptedData = result; 

                    getSaveSettings({
                    token: this.encryptedData
                        /* screenDetailsData : JSON.stringify(this.sectionDetail),
                        currentComponent  : this.currentComponent,
                        calledFromNext    : false,
                        sectionIndex      : indexNumber,
                        screenName        : currentStep */
                    }).then(async result => {
                        this.coApplicantList.forEach(coap => {
                        });
                       await this.saveCoApplicant();
    
                        getTriggerCallout({
                            currentComponent:this.currentComponent,
                        }).then(result1 => {
                        }).catch(error => {
                        });
    
                        if (this.ocaobj && this.ocaobj.Display_Dodd_Frank__c && this.sectionDetail.displayDemographic) {
                            this.displayDemographics = true;
                            this.alreadyrendered = false;
                            this.isLoading = false;
                        } else {
                            this.handleNextScreen();
                            this.isLoading = false;
                        }
        
                        //  this.hideSpinner = true;
                    }).catch(error => {
                        // console.log('errorrr=='+JSON.stringify(error))
                        //  console.log('errorrr=='+error)

                        this.isLoading = false; // Hide spinner if there's an error
                        const event = new ShowToastEvent({
                            variant: 'error',
                            title: 'Online Application',
                            message: error.body.message,
                        });
                        this.dispatchEvent(event); 
                });
            })
            .catch(error => {
                 //console.error('Error verificationStatusComplete token:', error);
            }); 
        }
    }
        return allValid;
    } catch (error) {
        // Handle the error accordingly (e.g., display a notification, return false, etc.)
        //  console.log('check error - '+JSON.stringify(error));
        //  console.log('check error2 - '+error);

        return false;
    }
    }
    
    initialiseScreen() {
        getScreenSettings({
            screenName: this.componentName,
            ocaType: 'catcard'

        }).then(async result => {
            if (this.index === this.currentIndex) {
                this.displayScreen = true;
            }
            this.recId = result.recordId;
            this.sectionDetail = result;
            this.sectionDetailUpdated = result;
            this.ocaId = this.sectionDetail.ocaDataObj.Id;
            this.ocaobj = this.sectionDetail.ocaDataObj;
            this.getCoAppRequiredDetails(); // 65755 
            // US:82570 Added by harshdeep to get AU locale
            const ocaLocale = this.ocaobj.OCA_Locale__c;        
            if (ocaLocale && ocaLocale.includes('_')) {
                const countryFromLocale = ocaLocale.split('_')[1];  
                this.isAULocale = countryFromLocale && countryFromLocale.toLowerCase().includes('au'); 
                //console.log('isAULocale: ' + this.isAULocale);
            }
            //65687
            this.sectionDetail.fieldDisplayList.forEach(field => {
                if (field.fieldApiName === 'Online_Credit_Application_Owner__r.of_Ownership__c') {
        // Start Added to check if business type is SoleProp and Ownership Validation is Checked on MDT Record to Disable the Add Coapp btn on screen load if Are you owner YES US:75953
                const ownerShipField  = this.sectionDetail.fieldDisplayList.find(f => f.fieldApiName === 'Are_you_oca_owner__c');
                const percentownerShipField = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === 'Online_Credit_Application_Owner__r.of_Ownership__c');
                if(ownerShipField.fieldValue == GC_OCA_YES && this.ocaobj.Business_Type__c == 'Sole Proprietor'&& percentownerShipField.solePropValidation) {
                       field.fieldisEditable = true;
                       this.disableCoappList = true;
                    }
         // End Added to check if business type is SoleProp and Ownership Validation is Checked on MDT Record to Disable the Add Coapp btn on screen load if Are you owner YES US:75953    
                  else  if (field.percentofBusinessOwnership) {
                        this.percentofBusinessOwnership = field.percentofBusinessOwnership;
                 } else if (field.fieldValue) {
                        this.percentofBusinessOwnership = field.fieldValue;
                 }
                 // US: 75953 Setting attribute true on Screen Load by Harshdeep
                 if(this.ocaobj.Business_Type__c == 'Sole Proprietor' && percentownerShipField.solePropValidation){
                    this.solepropBusinessType = true;
                 }
                 }
             });
            getCoApplicant({ocaId:this.ocaId})
            .then(result => this.buildCoApp(result))
            .catch(err =>{this.error = err})
            //  this.hideSpinner = true;

            // Added by Ashwini K - for not to set Are you owner as default (value = No)
            this.sectionDetail.fieldDisplayList.forEach(field => {
                if (field.fieldApiName === 'Are_you_oca_owner__c') {                         
                    //set Are_you_oca_owner__c to undefined if Prior_Bankruptcy__c is undefined
                    const priorBankruptcyField = this.sectionDetail.fieldDisplayList.find(f => f.fieldApiName === 'Prior_Bankruptcy__c');
                    if (priorBankruptcyField && priorBankruptcyField.fieldValue === undefined) {
                        field.fieldValue = undefined;                   
                    }
     // Added to check if business type is SoleProp and Ownership Validation is Checked on MDT Record to Make the Coapp Ownership defalut to 100 US:75953                  
                    const ownerShipField  = this.sectionDetail.fieldDisplayList.find(f => f.fieldApiName === 'Online_Credit_Application_Owner__r.of_Ownership__c');
                    if(ownerShipField && ownerShipField.fieldValue === undefined && this.ocaobj.Business_Type__c == 'Sole Proprietor' && ownerShipField.solePropValidation ){
                        ownerShipField.fieldValue = '100';
                        ownerShipField.fieldisEditable = true;
                        ownerShipField.variant = '';
                        this.disableCoappList = true;
                    } 
                }
                if(field.type === 'date' && this.isMobile === true) {
                    field.variant ='';
                }
            });

            /* added to render Upload Id section Story 65929 Date 28/4/25*/
            getCurrentUserCountryData().then(result => {
                //console.log('>>>>>>>>>>>>',this.ocaobj.RecordType.Name);//show for retail only
                if(result){
                    this.idVerification = result.Enable_IDV_ID_Verification__c;
                }
             }).catch(
                //error => console.log('error in getIDVerification--'+error)
                ) 
              /* added to render Upload Id section Story 65929 Date 28/4/25 till here*/
        
        })
        .finally(() => this.isLoading = false)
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

    loadPrevScreen(){
        this.displayDemographics = false;
        getCoApplicant({ocaId:this.ocaId})
            .then(result => this.buildCoApp(result))
            .catch(err =>{this.error = err})
    }
// Added one to make the Coapp Type defalut to Individual if OCA Business Type is Sole prop US:75953
    getCoApp(index,soleProp){
        return {
            title: this.label.GC_OCA_Dual_Coapplicant1 + (index),
            firstName:"",
            isCoApplicant:true,
            middleName:"",
            lastName:"",
            type:soleProp ? 'Individual' : '',
            isBusiness:false,
            isIndividual:soleProp ? true : '',
            email:"",
            ownership: soleProp ? '100' : '',
            businessName:"",
            //Id:"",
            ocaId:this.ocaId,
            emailVariant:"label-hidden",
            ownershipVariant:"label-hidden",
            firstNameVariant:"label-hidden",
            middleNameVariant:"label-hidden",
            lastNameVariant:"label-hidden",
            businessNameVariant:"label-hidden"
        };
    }

    addCoApplicant(){
         if(this.solepropBusinessType){
          this.disableCoappList = true;
		}
      //console.log('in 1139'+this.solepropBusinessType);
         this.coApplicantList.push(this.getCoApp(this.coApplicantList.length,this.solepropBusinessType));
       //this.coApplicantList.push(this.getCoApp(this.coApplicantList.length));
      // console.log('in 1140'+JSON.stringify(this.coApplicantList));
    }

     //Story : 65755  AUS - Label change and Required Validation on the Applicant Information and Co-Applicant form   
     getCoAppRequiredDetails() {
        getCoAppDetails({ screenName: this.coAppScreenName })
            .then(result => {
                this.coAppSectionDetail = result.coAppMiddleNameRequired;
            })
            .catch(error => {
               //console.error('Error fetching co-app detail config:', error);
            });
    }

    removeCoApplicant(event){
        let lstIndex = event.target.dataset.index;
        if(this.coApplicantList[lstIndex].Id){
            this.applicantsToDelete.push({Id:this.coApplicantList[lstIndex].Id});
        }
// After Coapp is Removed on Are You Onwer No have to make the add coapp button enable again US:75953 added by Harshdeep
       if(this.solepropBusinessType){
          this.disableCoappList = false;
		}
        this.coApplicantList.splice(lstIndex, 1);
        this.coApplicantList.map((ele,index) => ele.title = this.label.GC_OCA_Dual_Coapplicant1 + index);
    }

    handleCoAppChange(event){
        let index = event.target.dataset.index;
        let fld = event.target.dataset.fld;

        if(fld && fld == 'co-app-type'){
            //var applicationId = (this.coApplicantList[index].Id != null && this.coApplicantList[index].Id != "")?  this.coApplicantList[index].Id :"";

            this.coApplicantList[index] = {...this.getCoApp(parseInt(index))};            
            this.coApplicantList[index].type = event.target.value;
            //if(applicationId != '' && applicationId.length > 0) {
            //    this.coApplicantList[index].Id = applicationId
            //}
            this.coApplicantList[index].isBusiness = event.target.value != 'Individual';
            this.coApplicantList[index].isIndividual = event.target.value != 'Business';
            //if(event.target.value == 'Individual') {
           //     this.coApplicantList[index].businessName = '';
           // } else {
           //     this.coApplicantList[index].firstName = '';
            //    this.coApplicantList[index].middleName = '';
           //     this.coApplicantList[index].lastName = '';
           // }
        } else {
            this.coApplicantList[index][event.target.name] = event.target.value;
        }
        this.coApplicantList[index][`${event.target.name}Variant`] = event.target.value  ? '':'label-hidden';
     
         
    }


    async saveCoApplicant(){
        let coAppList = [];
        const areYouOCAOwner = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === 'Are_you_oca_owner__c');
       // console.log('areYouOCAOwner.fieldValue:', areYouOCAOwner?.fieldValue);
        if(this.coApplicantList.length){
            this.coApplicantList.forEach(coap => {
              //added as a part of 72848
                var obj = {
                    id: coap.Id,
                    businessEmail: coap.email,
                    ownership: coap.ownership,
                    coApplicantType: coap.type,
                    ocaId: coap.ocaId,
                    isBusiness: coap.isBusiness,
                    isIndividual: coap.isIndividual,
                    isCoApplicant: coap.isCoApplicant,
                   // isOCAOwner: (coap.isCoApplicant === false && areYouOCAOwner) ? areYouOCAOwner.fieldValue : false
                   isOCAOwner: coap.isCoApplicant === true ? areYouOCAOwner?.fieldValue === 'Yes' : false //Aishwarya : Added as part of bug 85261

                    
                };
                //console.log(' obj.isCoApplicant>>>>>>>>',  obj.isCoApplicant);
                //console.log('areYouOCAOwner:', areYouOCAOwner);
               // 
              // console.log('obj.isOCAOwner>>>>>>>>' + obj.isOCAOwner);
                // Conditionally add name fields
                if (coap.isBusiness) {
                    obj.businessName = coap.businessName;
                } else if (coap.isIndividual) {
                    obj.firstName = coap.firstName;
                    obj.middleName = coap.middleName;
                    obj.lastName = coap.lastName;
                }

                // console.log('in 1213'+coap.isCoApplicant);
                // console.log('in 1213'+coap.isBusiness);
                // console.log('in 1213'+coap.isIndividual);


                if(coap.isCoApplicant == false || (coap.isCoApplicant == true && (coap.isBusiness == true || coap.isIndividual == true))) {

                    coAppList.push(obj);
                }
                    
            })        

        } const upsertCoapps = {
            applicants:coAppList,
          applicantsToDelete:this.applicantsToDelete
             
           };
           
           this.upsertCoapps = btoa(JSON.stringify(upsertCoapps));
          
               getsignedEncryption({
             token: this.upsertCoapps      
           })
           .then((result) => {
             this.encryptedData = result; // Store the result in a variable
             upsertCoApplicant({token:this.encryptedData})
           })
           .catch(err =>{this.error = err})

       // console.log('check this.applicantsToDelete' + JSON.stringify(coAppList));
       // await upsertCoApplicant({applicants:coAppList, applicantsToDelete:this.applicantsToDelete,ocaId:this.ocaId})
     //   await upsertCoApplicant({applicants:coAppList, applicantsToDelete:this.applicantsToDelete})
    }

    buildCoApp(coAppData){
         const areYouOCAOwner = this.sectionDetail.fieldDisplayList.find(field => field.fieldApiName === 'Are_you_oca_owner__c');
        if(coAppData && coAppData.length){
            this.coApplicantList = [];
            coAppData.forEach((coap,index) => {
                let obj = {
                    email:coap.Business_Email__c,
                    ownership:coap.of_Ownership__c,
                    businessName: coap.Business_Name__c,
                    type:coap.Co_Applicant_Type__c,
                    Id:coap.Id,
                    ocaId:this.ocaId, //Updated by Ashwini K - for Coapp Edit not working issue 
                    firstName:coap.First_Name__c,
                    middleName:coap.Middle_Name__c,
                    lastName:coap.Last_Name__c,
                    isBusiness:coap.Co_Applicant_Type__c != 'Individual',
                    isIndividual: coap.Co_Applicant_Type__c == 'Individual',
                    title: this.label.GC_OCA_Dual_Coapplicant1 + (index),
                    isCoApplicant: coap.Co_Applicant_Type__c != null
                }
                this.coApplicantList.push(obj);
        // Added to Delete the Coapp added if already present when SoleProp Validation is True for Are you owner YES US:75953        
                if(this.solepropBusinessType == true && areYouOCAOwner.fieldValue == 'Yes')
                {
                      if (this.coApplicantList.length > 0) {
                        this.coApplicantList.forEach(coapp => {
                        if (coapp.Id) {
                           this.applicantsToDelete.push({ Id: coapp.Id });
                           this.coApplicantList = [];
                       }
                   });
                    
                }
                }
            })
        }
    }

	openConfirmBox() {
        this.showConfirmPopup = true;
    }

    saveandexitdemographic(event) {
        this.isLoading = true; // Show spinner
        //Added when save & exit clicked we should save last step and index
        const indexNumber =   this.currentIndex;
        const steps =       this.progressStepper;
        const currentStep =   steps[indexNumber].name;

            let saveSetting = {
                                screenDetailsData : JSON.stringify(this.sectionDetail),
                                currentComponent  : this.currentComponent,
                                calledFromNext    : false,
                                sectionIndex      : indexNumber,
                                screenName        : currentStep
                    };

                    const jsonString = JSON.stringify(saveSetting);
                    const base64Token = btoa(unescape(encodeURIComponent(jsonString)));

                    getsignedEncryption({ token: base64Token })
                    .then((result) => {
            this.encryptedData = result; 

                getSaveSettings({
                   // token: this.encryptedData
                       /* screenDetailsData : JSON.stringify(this.sectionDetail),
                        currentComponent  : this.currentComponent,
                        calledFromNext    : false,
                        sectionIndex      : indexNumber,
                        screenName        : currentStep */
            }).then(async result => {
                this[NavigationMixin.Navigate]({
                    type: 'comm__namedPage',
                    attributes: {
                        name: 'GC_OCA_Tab__c'
                }
                });
                    this.isLoading = false;
            }).catch(error=>{
                this.isLoading = false;
                const event = new ShowToastEvent({
                        variant: 'error',
                        title: 'Online Application',
                        message: error.body.message,
                    });
                    this.dispatchEvent(event); 
             });
                this.showConfirmPopup = false;
            })
            .catch(error => {
                // console.error('Error verificationStatusComplete token:', error);
            }); 
    }
	
	saveandexit(event) {
        const indexNumber = this.currentIndex;
        const steps = this.progressStepper;
        const currentStep = steps[indexNumber].name;
		this.isLoading = true; // Show spinner

        // 79441
        this.sectionDetail.fieldDisplayList.forEach(field => {
			if (field.fieldApiName === 'Business_Contact__r.MobilePhone') {
				//console.log('isPhoneValid Save Exit '+ this.isPhoneValid );
				if (this.isPhoneValid === false) {
						field.fieldValue = null;
						this.isLoading = false;                             
				}
			}
		});

		let saveSetting = {
                                screenDetailsData : JSON.stringify(this.sectionDetail),
                                currentComponent  : this.currentComponent,
                                calledFromNext    : false,
                                sectionIndex      : indexNumber,
                                screenName        : currentStep
                    };

                        const jsonString = JSON.stringify(saveSetting);
                        const base64Token = btoa(unescape(encodeURIComponent(jsonString)));

                    getsignedEncryption({ token: base64Token })
                    .then((result) => {
                    this.encryptedData = result;
                    getSaveSettings({
                    token: this.encryptedData
		}).then(async result => {
            await this.saveCoApplicant();

			this[NavigationMixin.Navigate]({
				type: 'comm__namedPage',
				attributes: {
					name: 'GC_OCA_Tab__c'
			  }
			});
            this.isLoading = false;
		}).catch(error=>{
            this.isLoading = false;
			const event = new ShowToastEvent({
                    variant: 'error',
                    title: 'Online Application',
                    message: error.body.message,
                });
                this.dispatchEvent(event); 
        });
        this.showConfirmPopup = false;	
         })
            .catch(error => {
                // console.error('Error verificationStatusComplete token:', error);
            });	
    }
	
	closemodalpopup() {
        this.showConfirmPopup = false;
    }

    @wire(isRelatedPartyOwner,{ocaId:'$ocaId'})
    isRelPartyOwner;

    getPhoneFlag(event) {
        this.isPhoneValid = event.detail.phoneFlagValue;
        // console.log('Check Event Value - Get Phone Flag ',JSON.stringify(event.detail));
    }
    //START : As part of 88323
    prefillOnLoad() {
        // Call the Apex method to get prefill data with Id
        getApplicantPrefillFromOldOCA()
            .then(result => {
                if (result) {
                   // console.log('result ',JSON.stringify(result));
                   if (this.sectionDetail.primaryContact.Portal_Locale__c == 'en_US') {
                    this.prefillData = result;
                    this.hydrateFieldsWithPrefill();
                   }
                } else {
                }
            })
            .catch(error => {
               // console.error('Error fetching prefill data:', error);
            });
    }

    hydrateFieldsWithPrefill() {
        if (!this.prefillData) {
            return;
        }

        // Map prefill data to fields in sectionDetail
        if (this.sectionDetail && this.sectionDetail.fieldDisplayList) {
        this.sectionDetail.fieldDisplayList.forEach(field => {
            if (field.fieldApiName === 'Are_you_oca_owner__c' && this.prefillData.areYouOCAOwner !== undefined) {
                const isOwner = this.prefillData.areYouOCAOwner === true;
                field.fieldValue = isOwner ? this.label.GC_OCA_YES : this.label.GC_OCA_NO;
                field.variant = '';
            }
            if (field.fieldApiName === 'Prior_Bankruptcy__c' && this.prefillData.priorBankruptcy) {
                field.fieldValue = this.prefillData.priorBankruptcy;
                field.variant = '';
            }
            // When Are_you_oca_owner__c is prefilled to Yes, mirror the same UI visibility as manual selection
            if (field.fieldApiName === 'Are_you_oca_owner__c') {
                const ownerVal = field.fieldValue;
                Promise.resolve().then(() => {
                if (ownerVal === this.label.GC_OCA_YES) {
                    // Show the same fields as in handleChange() for YES
                    this.template.querySelectorAll('lightning-input').forEach(element => { 
                        if (
                            element.name == 'Online_Credit_Application_Owner__r.Date_of_Birth__c' ||
                            element.name == 'Online_Credit_Application_Owner__r.of_Ownership__c' ||
                            element.name == 'Online_Credit_Application_Owner__r.Drivers_Licence_Number__c' ||
                            element.name == 'Drivers_License_Card_Number__c' ||
                            element.name == 'Medicare_ID__c' ||
                            element.name == 'Online_Credit_Application_Owner__r.Drivers_License_State__c' ||
                            element.name == 'Online_Credit_Application_Owner__r.Social_Security_Number__c' ||
                            element.name == 'Business_Contact__r.MailingStreet' ||
                            element.name == 'Business_Contact__r.MailingCity' ||
                            element.name == 'Business_Contact__r.MailingPostalCode' ||
                            (this.residedThreeYears == false &&
                                (element.name == 'Online_Credit_Application_Owner__r.Previous_Home_Street__c' ||
                                element.name == 'Online_Credit_Application_Owner__r.Previous_Home_City__c' ||
                                element.name == 'Online_Credit_Application_Owner__r.Previous_Home_Postal_Code__c'))
                        ) {
                            element.classList.remove('slds-hide');
                        }
                    });
                    this.template.querySelectorAll('lightning-combobox,lightning-radio-group').forEach(element => {
                        if (element.name == 'Online_Credit_Application_Owner__r.Drivers_License_State__c' ||
                            element.name == 'Online_Credit_Application_Owner__r.Is_this_a_mobile_phone__c') {
                            element.classList.remove('slds-hide');
                        }
                    });
                    const bcCountry = this.template.querySelector('[data-id="Business_Contact__r.MailingCountry"]');
                    const bcState = this.template.querySelector('[data-id="Business_Contact__r.MailingState"]');
                    const prevCountry = this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Previous_Home_Country__c"]');
                    const prevState = this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Previous_Home_State__c"]');
                    const prevAddrHdr = this.template.querySelector('[data-id="PREVIOUS ADDRESS"]');
                    const resided3Y = this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Have_you_resided_at_this_address_for_3__c"]');
                    const homeAddrHdr = this.template.querySelector('[data-id="HOME ADDRESS"]');
                    bcCountry && bcCountry.classList.remove('slds-hide');
                    bcState && bcState.classList.remove('slds-hide');
                    if (this.residedThreeYears == false) {
                        prevCountry && prevCountry.classList.remove('slds-hide');
                        prevState && prevState.classList.remove('slds-hide');
                        prevAddrHdr && prevAddrHdr.classList.remove('slds-hide');
                    }
                    resided3Y && resided3Y.classList.remove('slds-hide');
                    homeAddrHdr && homeAddrHdr.classList.remove('slds-hide');

                    // Replicate required/optional logic for ownership field
                    const ownershipField = this.sectionDetail.fieldDisplayList.find(f => f.fieldApiName === 'Online_Credit_Application_Owner__r.of_Ownership__c');
                    if (ownershipField) {
                        if (ownershipField.percentOwnershipOptional) {
                            this.percentOwnershipOptional = ownershipField.percentOwnershipOptional.split(',');
                        }
                        this.sectionDetail.fieldDisplayList.forEach(f => {
                            if (f.fieldApiName == 'Online_Credit_Application_Owner__r.of_Ownership__c') {
                                if (this.percentOwnershipOptional.includes(this.sectionDetail.ocaDataObj.Business_Type__c)) {
                                    f.isRequired = false;
                                    f.showOwnershipHelpText = false;
                                    f.placeholderLabel = f.fieldLabel;
                                } else {
                                    f.isRequired = true;
                                    f.showOwnershipHelpText = true;
                                }
                            }
                        });
                    }

                    // Sole Proprietor handling
                    const ownerShipField = this.sectionDetail.fieldDisplayList.find(f => f.fieldApiName === 'Online_Credit_Application_Owner__r.of_Ownership__c');
                    if (this.ocaobj?.Business_Type__c == 'Sole Proprietor' && ownerShipField?.solePropValidation) {
                        this.sectionDetail.fieldDisplayList.forEach(f => {
                            if (f.fieldApiName == 'Online_Credit_Application_Owner__r.of_Ownership__c') {
                                this.solepropBusinessType = false;
                                f.fieldValue = f.fieldValue || '100';
                                f.fieldisEditable = true;
                                f.variant = '';
                                this.disableCoappList = true;
                            }
                        });
                        // Clear existing coapplicants if needed
                        if (this.coApplicantList.length > 0) {
                            this.coApplicantList.forEach(coapp => {
                                if (coapp.Id) {
                                    this.applicantsToDelete.push({ Id: coapp.Id });
                                }
                            });
                            this.coApplicantList = [];
                        }
                    } else {
                        this.disableCoappList = false;
                    }
                } else if (ownerVal === this.label.GC_OCA_NO || ownerVal === undefined) {
                    //  NO branch from onchange to hide fields
                    this.template.querySelectorAll('lightning-input').forEach(element => {
                        if (
                            element.name == 'Online_Credit_Application_Owner__r.Date_of_Birth__c' ||
                            element.name == 'Online_Credit_Application_Owner__r.of_Ownership__c' ||
                            element.name == 'Online_Credit_Application_Owner__r.Drivers_Licence_Number__c' ||
                            element.name == 'Drivers_License_Card_Number__c' ||
                            element.name == 'Medicare_ID__c' ||
                            element.name == 'Online_Credit_Application_Owner__r.Drivers_License_State__c' ||
                            element.name == 'Online_Credit_Application_Owner__r.Social_Security_Number__c' ||
                            element.name == 'Business_Contact__r.MailingStreet' ||
                            element.name == 'Business_Contact__r.MailingCity' ||
                            element.name == 'Business_Contact__r.MailingPostalCode' ||
                            element.name == 'Online_Credit_Application_Owner__r.Previous_Home_Street__c' ||
                            element.name == 'Online_Credit_Application_Owner__r.Previous_Home_City__c' ||
                            element.name == 'Online_Credit_Application_Owner__r.Previous_Home_Postal_Code__c'
                        ) {
                            element.classList.add('slds-hide');
                        }
                    });
                    this.template.querySelectorAll('lightning-combobox,lightning-radio-group').forEach(element => {
                        if (
                            element.name == 'Online_Credit_Application_Owner__r.Drivers_License_State__c' ||
                            element.name == 'Online_Credit_Application_Owner__r.Is_this_a_mobile_phone__c'
                        ) {
                            element.classList.add('slds-hide');
                        }
                    });

                    if (this.residedThreeYears == false) {
                        const prevCountry = this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Previous_Home_Country__c"]');
                        const prevState = this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Previous_Home_State__c"]');
                        const prevAddrHdr = this.template.querySelector('[data-id="PREVIOUS ADDRESS"]');
                        prevCountry && prevCountry.classList.add('slds-hide');
                        prevState && prevState.classList.add('slds-hide');
                        prevAddrHdr && prevAddrHdr.classList.add('slds-hide');
                    }
                    const resided3Y = this.template.querySelector('[data-id="Online_Credit_Application_Owner__r.Have_you_resided_at_this_address_for_3__c"]');
                    const bcCountry = this.template.querySelector('[data-id="Business_Contact__r.MailingCountry"]');
                    const bcState = this.template.querySelector('[data-id="Business_Contact__r.MailingState"]');
                    const homeAddrHdr = this.template.querySelector('[data-id="HOME ADDRESS"]');
                    resided3Y && resided3Y.classList.add('slds-hide');
                    bcCountry && bcCountry.classList.add('slds-hide');
                    bcState && bcState.classList.add('slds-hide');
                    homeAddrHdr && homeAddrHdr.classList.add('slds-hide');

                    this.resetPreviousAddressField();
                    this.resetHomeAddressOtherField();

                    // Sole Prop NO  from onchange
                    const ownerShipFieldNo = this.sectionDetail.fieldDisplayList.find(f => f.fieldApiName === 'Online_Credit_Application_Owner__r.of_Ownership__c');
                    if (this.ocaobj?.Business_Type__c == 'Sole Proprietor' && ownerShipFieldNo?.solePropValidation) {
                        this.solepropBusinessType = true;
                        this.disableCoappList = false;
                    }
                }
            });
        }

            // Owner First Name
            // if (field.fieldApiName === 'Online_Credit_Application_Owner__r.First_Name__c' && this.prefillData.businessContactFirstName) {
            //     field.fieldValue = this.prefillData.businessContactFirstName;
            //     field.variant = '';
            // }
            // Owner Middle Name
            if (field.fieldApiName === 'Business_Contact__r.Middle_Name__c' && this.prefillData.businessContactMiddleName) {
                field.fieldValue = this.prefillData.businessContactMiddleName;
                field.variant = '';
            }
            // Owner Last Name
            // if (field.fieldApiName === 'Online_Credit_Application_Owner__r.Last_Name__c' && this.prefillData.businessContactLastName) {
            //     field.fieldValue = this.prefillData.businessContactLastName;
            //     field.variant = '';
            // }
            // Ownership %
            if (field.fieldApiName === 'Online_Credit_Application_Owner__r.of_Ownership__c' && this.prefillData.ownerOwnershipPercent) {
                field.fieldValue = this.prefillData.ownerOwnershipPercent;
                field.variant = '';
            }
              // Is this a mobile phone 
              if (field.fieldApiName === 'Online_Credit_Application_Owner__r.Is_this_a_mobile_phone__c' && this.prefillData.isMobilePhone) {
                field.fieldValue = this.prefillData.isMobilePhone;
                field.variant = '';
            }
            if (field.fieldApiName === 'Online_Credit_Application_Owner__r.Have_you_resided_at_this_address_for_3__c' && this.prefillData.ownerResided3Years) {
                field.fieldValue = this.prefillData.ownerResided3Years;
                this.residedThreeYears = this.prefillData.ownerResided3Years === this.label.GC_OCA_YES || this.prefillData.ownerResided3Years === true;
                field.variant = '';
            }
        });
    }
        this.refreshUI();
    }
    //END : As part of 88323
}