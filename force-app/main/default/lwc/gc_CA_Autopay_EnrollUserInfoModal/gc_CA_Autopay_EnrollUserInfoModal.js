import { LightningElement,wire,track,api } from 'lwc';

import CBA_FirstNameReq from "@salesforce/label/c.GC_AutoPay_CBA_FirstNameReq";
import CBA_LastNameReq from "@salesforce/label/c.GC_AutoPay_LastNameReq";
import CBA_EmailReq from "@salesforce/label/c.GC_AutoPay_CBA_EmailReq";
import CBA_mobileNoReq from "@salesforce/label/c.GC_AutoPay_CBA_mobileNoReq";
import CBA_FirstName from "@salesforce/label/c.GC_AutoPay_CBA_FirstName";
import CBA_LastName from "@salesforce/label/c.GC_AutoPay_CBA_LastName";
import CBA_Email from "@salesforce/label/c.GC_AutoPay_CBA_Email";
import CBA_mobile from "@salesforce/label/c.GC_AutoPay_CBA_mobile";
import CBA_Cancel from "@salesforce/label/c.GC_AutoPay_CBA_Cancel";
import CBA_Submit from "@salesforce/label/c.GC_AutoPay_CBA_Submit";
import CBA_header from "@salesforce/label/c.GC_AutoPay_ChangeBankAccount";

import { loadScript } from 'lightning/platformResourceLoader';
import LIB_PHONE_NUMBER from '@salesforce/resourceUrl/libphonenumberjsmax'
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import CONTACT_OBJECT from '@salesforce/schema/Contact';
import MOBILE_COUNTRY_CODE_FIELD from '@salesforce/schema/Contact.Mobile_Country_Code__c';
import { ShowToastEvent } from "lightning/platformShowToastEvent";

import UserDetails from "@salesforce/apex/GC_AutoPaySideBarMenuController.getUserInfo";
import UpdateForEnroll from "@salesforce/apex/GC_AutoPaySideBarMenuController.UpdateForEnroll";
import Duplicate_PrimaryMessage from "@salesforce/label/c.GC_AutoPay_Duplicate_PrimaryMessage";
import Duplicate_SecondaryMessage from "@salesforce/label/c.GC_AutoPay_Duplicate_SecondaryMessage";

export default class Gc_CA_Autopay_EnrollUserInfoModal extends LightningElement {
    @api LogInUserCountryChecking;
    @track EnrollModelPopUpOpen=true;
    EnrollSubmitModelPopUpOpen =false;
    //main var
    @api enrollHeader;
    @api enrollSelectedData=[];
    accountData=[];
    enrollSubHeader='';
    @api primmsg;
    @api secondmsg;
    //ends
   ModalAccountData =[];
   ModalAccountName='';
   ModalAccountNumber='';
   rowSelectionFornotenrolled = "NotEnrolledCatdata";
   rowSelectionForenrolled ="EnrolledCatdata";
    contactSupportPage = 'contactsupport';
    FirstNameInput ="";
    lastNameInput ="";
    EmailInput="";
    @track MobileNoInput;
    CountryCodeInput="";
    @track firstNameRequired=false;
    @track LastNamerequired=false;
    @track emailrequired=false;
    @track mobileNumberRequired=false;
    @track mobileCountryCodeRequired=false;
    isLoaded=true;
    //validaiton mobile elements
    @track isMobileInvalid=false;
    mobileFieldClass = "slds-form-element_1-col";
    mobileFieldError = "";
    @track mobile;
          // Labels
          headerlables = {
           CBA_FirstNameReq,CBA_LastNameReq,CBA_EmailReq,CBA_mobileNoReq,
            CBA_FirstName,CBA_LastName,CBA_Email,CBA_mobile,CBA_Cancel,CBA_Submit,CBA_header
        }
        connectedCallback()
        {
          this.EnrollOpenModelPopUp1();
          this.loadLibPhoneNumber();

        }
        canceldispatchevt()
       {
        this.dispatchEvent(new CustomEvent("cancelevent",{detail:true}));

       }
       canceleventValue=false;
       cancelevent(event)
       {
         // console.log('cancel event 374 '+event.detail);
         this.canceleventValue=event.detail;
         this.canceldispatchevt();
        //  if(this.canceleventValue==true)
       }
        //Enroll button code starts here - US - 18407
        EnrollOpenModelPopUp1(){

        UserDetails({ })
          .then((result) => {
            //console.log('user info '+ JSON.stringify(result));
              if (result != undefined && result != null) {
                //this.CBAModelPopUpOpen=true;
                this.FirstNameInput = result.firstNameValue;
                this.lastNameInput = result.lastNameValue;
                this.EmailInput  =result.confirmEmail;
                this.MobileNoInput = result.mobilePhone;
                if(this.MobileNoInput == undefined)
                {
                  this.MobileNoInput='';
                }
                this.CountryCodeInput=result.mobileCountryCode;
                // this.EnrollModelPopUpOpen=true; 
                  this.error = undefined;
              }
              else if (error) {
                  this.error = result.error;
              }
          })
        // } 
    }
    @wire(getObjectInfo, { objectApiName: CONTACT_OBJECT })
    objectInfo;

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: MOBILE_COUNTRY_CODE_FIELD
    })
    picklistValues;
    fnchange(event){
      this.FirstNameInput = event.target.value;
    }
    Lnchange(event){
     this.lastNameInput = event.target.value;
    }
    emailchange(event){
      this.EmailInput = event.target.value;
    }
     mobilechange(event){
      this.MobileNoInput = event.target.value;
      this.formatPhoneNumber();
      }
     mobilecountrycodechange(event) {
      this.CountryCodeInput = event.target.value;
      this.formatPhoneNumber();
     }
    EnrollCancel(event)
    {   
      const cancelEvent = new CustomEvent('cancelevent',{detail:true});
       this.dispatchEvent(cancelEvent);    
           this.amountPassDueChecking=false;
           this.EnrollModelPopUpOpen=false;
           this.firstNameRequired=false;
           this.LastNamerequired=false;
           this.mobileNumberRequired=false;
           this.emailrequired=false;
          //  const dataTableGeneric = this.template.querySelector('[data-title="' + this.headerlables.NotEnrolled + '"]');
          //  dataTableGeneric.resetSelectedRows(event);
    }
    EnrollSubmit(event)
    {
      this.amountPassDueChecking=false;
      // this.EnrollSubmitModelPopUpOpen=true;
        this.firstNameRequired = this.FirstNameInput == '' ? true : false;
        this.LastNamerequired = this.lastNameInput == '' ? true : false;
        this.emailrequired = this.EmailInput == '' ? true : false;
        this.mobileNumberRequired =this.MobileNoInput == '' ? true : false;
        this.mobileCountryCodeRequired = this.CountryCodeInput ==''? true : false;
        if(this.firstNameRequired ||
          this.LastNamerequired||
           this.emailrequired ||
           this.mobileNumberRequired
           )
        {
         // console.log('one of the inputs are false ');
        }
        else
        {
          this.isLoaded=false;
          this.enrollSubHeader=this.enrollHeader;
          this.accountData=this.enrollSelectedData;
          // this.validatePhoneNumber();
          this.EnrollModelPopUpOpen=false;
         // console.log('account data selected '+JSON.stringify(this.accountData));
          UpdateForEnroll({returnacctlist : JSON.stringify(this.accountData),
              Enrollfname :this.FirstNameInput,
              EnrollLname :this.lastNameInput,
              Enrollemail :this.EmailInput,
              Enrollmob :this.MobileNoInput
            })
            .then(result => {
              let success = result;
              if (success) {
                this.isLoaded=true;
                this.EnrollSubmitModelPopUpOpen=true;
                //console.log('[SB] case created');
              } 
              else {
                this.isLoaded=true;
                const evt = new ShowToastEvent({
                  title: Duplicate_PrimaryMessage,
                  message: Duplicate_SecondaryMessage,
                  variant: "error",
                  mode: "sticky"
                });
                this.dispatchEvent(evt);
                this.canceldispatchevt();
                this.EnrollSubmitModelPopUpOpen=false;
              }  
              //  console.log('result response for Enroll 200 '+JSON.stringify(response));        
              }).catch(error => {
              //console.log('result response error 267 '+JSON.stringify(error));
             })
          // console.log('cba data 374 '+JSON.stringify(this.CBAData));

        }
      }
        
      loadLibPhoneNumber() {
        loadScript(this, LIB_PHONE_NUMBER)
        .then(() => {
            //console.log('Successfully loaded libphonenumber');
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
    formatPhoneNumber() {
      if (this.MobileNoInput) {
          // Check if user is typing alphabetic characters in Mobile field
          let regex = /[a-zA-Z]/g;
          let containsAlpha = this.MobileNoInput.match(regex);
          if (containsAlpha != null) {
              this.mobileNumberRequired = true;
              this.mobileFieldClass = "slds-form-element_1-col slds-has-error";
              this.mobileFieldError = mobile_only_nums_error;
          } else {
              this.mobileNumberRequired = false;
              this.mobileFieldClass = "slds-form-element_1-col";
              this.mobileFieldError = "";
              // Perform auto-formatting on the phone number
              if (this.MobileNoInput.length > 4 && this.MobileNoInput.length != 6) {
                  //console.log('formatPhoneNumber() countryCode -> ' + this.CountryCodeInput);
                  if (this.CountryCodeInput) {
                      // Strip out country code from Mobile Country Code
                      let code = this.CountryCodeInput.slice(0, 2);
                      // Format the phone number based on country code
                      this.MobileNoInput = new libphonenumber.AsYouType(code).input(this.MobileNoInput);
                  }
              }
          }
          // Send the formatted number to the tracked "mobile" input field
          this.mobile = this.MobileNoInput;
          //console.log('formatPhoneNumber() mobile -> ' + this.mobile);
          this.MobileNoInput= this.mobile;
          // Above assignment doesn't seem to trigger the re-rendering
          let element = this.template.querySelector('lightning-input-field[data-element="MobileNumber"]');
          setTimeout(() => element.value = this.MobileNoInput);
      }
  }
  validatePhoneNumber() {
   // console.log('validatePhoneNumber() countryCode -> ' + this.CountryCodeInput);
   // console.log('validatePhoneNumber() phoneNumber -> ' + this.MobileNoInput);
    // Strip out country code from Mobile Country Code
    let code = this.CountryCodeInput.slice(0, 2);
    //console.log('slice country code '+code);
    let parsedPhoneNumber = new libphonenumber.parsePhoneNumberFromString(this.MobileNoInput, code);
    // console.log('validatePhoneNumber() parsedPhoneNumber -> ', parsedPhoneNumber);
    if (parsedPhoneNumber.country) {
        let phoneType = parsedPhoneNumber.getType();
        let isValidPhone = parsedPhoneNumber.isValid();
        // console.log('validatePhoneNumber() phoneType -> ', phoneType);
        // console.log('validatePhoneNumber() isValidPhone -> ', isValidPhone);
        let regex = /[a-zA-Z]/g;
        let containsAlpha = this.MobileNoInput.match(regex);
        if (!isValidPhone ||
            containsAlpha != null ||
            (phoneType != "FIXED_LINE_OR_MOBILE" && phoneType != "MOBILE" && phoneType != "PAGER")
        ) {
            this.mobileNumberRequired = true;
            this.mobileFieldClass = "slds-form-element_1-col slds-has-error";
            this.mobileFieldError = input-label-error;
        } else {
            this.mobileNumberRequired = false;
            this.mobileFieldClass = "slds-form-element_1-col";
            this.mobileFieldError = "mob error js";
        }
    }
}
       //Enroll button code ends here - US - 18407

}