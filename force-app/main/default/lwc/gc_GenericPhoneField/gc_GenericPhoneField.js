import { LightningElement,track, api } from 'lwc';  
import code from "@salesforce/label/c.GC_CA_CountryCode"; 
import mobileNumber  from "@salesforce/label/c.GC_CA_MobileNumber";
import notificationOnManagePaymentMandates from "@salesforce/label/c.GC_CA_NotificationOnManagePaymentMandates"; 
import managePaymentMandates  from "@salesforce/label/c.GC_CA_ManagePaymentMandates";
import errorMobileNumberMessageOnManagePaymentMandates from "@salesforce/label/c.GC_CA_ErrorMobileNumberMessageOnManagePaymentMandates";
import getCurrentUserAndContactDetails from "@salesforce/apex/GC_ModificationRequestController.getUserInfo";
import phone_label  from "@salesforce/label/c.GC_PhoneLabel";

import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

export default class Gc_GenericPhoneField extends LightningElement {
    @track chooseCountryCodeVariant;
    @track mobileNumberVariant;
    @track selectedCountryCodeValue;
    @track mobileNumberValue;
    @track countryCodeList=[];
    @api  portalCountry;
    @api mobileCountryCode;
    @track portalCountryMap;
    @track completeMobileNumber;
    @api specificCountryMobileCode;
    @api enableInfo=false;
    @track isMobileNumSet;
    @track selectedCountryCode;
    @api contactId;
    @api isCountryCodeDisabled;
    @api isPhoneNumberDisabled;
    @api mobilePhone;
    contEmail;

    phoneLables = {
        code,
        mobileNumber,//contains Mobile Number text
        notificationOnManagePaymentMandates,
        managePaymentMandates,
        errorMobileNumberMessageOnManagePaymentMandates,
        phone_label

    };
    connectedCallback() {
        loadStyle(this, gC_Ca_Css + "/managepaymentMandates.css");
        loadStyle(this, gC_Ca_Css + "/modificationrequest.css");
        this.mobileNumberVariant="label-hidden";
         this.getCurrentUserAndContactData();
          
    }


    
    itemsValueChange(event){
        this.chooseCountryCodeVariant = "";
        this.selectedCountryCode = event.target.value;
        var countryMobileCode = event.target.value;
        this.portalCountry=countryMobileCode.split(" ")[0];
        this.completeMobileNumber="";
        this.mobileNumberVariant="label-hidden";
        this.template.querySelector('.margin_top_input_custom').classList.remove('margin_top_custom_with_value');
        this.template.querySelector('.margin_top_input_custom').classList.add('margin_top_custom_without_value');
         
        this.isMobileNumSet = false;
        this.setPhoneFlagInParentAttribute();
    
    }
    itemsPhoneValueChange(event){
        this.mobilePhone="";
        var itemName = event.target.name;
        var itemvalue = event.target.value;
    if (itemvalue != null && itemvalue != "" && itemvalue != "undefined") {
        this.mobileNumberVariant = "";
        this.completeMobileNumber = event.target.value;

        this.template.querySelector('.margin_top_input_custom').classList.remove('margin_top_custom_without_value');
        this.template.querySelector('.margin_top_input_custom').classList.add('margin_top_custom_with_value');
         this.completeMobileNumber = this.completeMobileNumber.replace(/\,/g,'');
     
      let phone = this.completeMobileNumber;
      let lastChar = phone.slice(-1);
      let checkDot=lastChar.indexOf('.') !== -1?true:false;
        if (!isFinite(lastChar) && !checkDot) {
        
          this.completeMobileNumber = phone.slice(0,-1);
          this.template.querySelector("[data-entry]").value = phone.slice(0,-1);

        } else {
         
          this.completeMobileNumber = phone;
        }
        
    }
    else{
       
        this.mobileNumberVariant="label-hidden";
        this.template.querySelector('.margin_top_input_custom').classList.remove('margin_top_custom_with_value');
        this.template.querySelector('.margin_top_input_custom').classList.add('margin_top_custom_without_value');
         this.isMobileNumSet = false;
        this.setPhoneFlagInParentAttribute();
    }
        var inputVal = event.target.value;        
        var inputName = event.target.name;
        var country = this.portalCountry;

        // Check if user is typing alphabetic chars in mobile num field
        var regex = /[a-zA-Z]/g;
       // var regex = /^([0|\+[0-9]{1,5})?([7-9][0-9]{9})$/;
        var containsAlpha = inputVal.match(regex);
       
        if (inputName == "phone" && inputVal.length > 4 && inputVal.length != 6 && containsAlpha == null) {
            // Get country code
            var cmpTarget = this.portalCountry;
            
            // Format phone number based on country code
            let phonenum = inputVal;// new libphonenumber.AsYouType(cmpTarget).input(inputVal);
            
            // Set value on input field
           this.completeMobileNumber = phonenum.replaceAll(" ", "");
           
        }
 
        // Entering mobile number is not required, so set current inputVal even if blank
            else {
               //target.set('v.value', inputVal); 
                this.completeMobileNumber =  inputVal;
                
            }
    
    }
   
    get code_placeholder() {
       // return "* ".concat(code);
       return code;
      }
      get code_label() {
         return phone_label;
       }
    get mobileNumber_placeholder() {
      //  return "* ".concat(mobileNumber);
      return mobileNumber;
      }
      get options() {
        return this.countryCodeList;
    
    }
    getCurrentUserAndContactData(){
        
        getCurrentUserAndContactDetails({})
        .then((result) => {
         // console.log("Calling GC_CA_ManagePaymentMandatesController Controller");
       
          var completeMobileNumber;
           
           if (result != null && result != undefined) {
              
               this.mobileCountryCode = result.mobileCountryCode;
               this.selectedCountryCode = result.mobileCountryCode;
               this.portalCountry = result.portalCountry;
               this.contactId = result.contactId;
               this.contEmail = result.confirmEmail;

               completeMobileNumber = result.mobilePhone;
              
             // Check if user has already set Mobile Country Code
             var defCountryCode = this.mobileCountryCode;
             if (defCountryCode) {
                 //this.selectedCountryCodeValue = defCountryCode;
                 var defCountryOnly = defCountryCode.slice(0, 2);
                 this.portalCountry = defCountryOnly;
                 //component.set("v.portalCountry", defCountryOnly);
                 
             }   
             
             // If user has not set Mobile Country Code, use portal country as default option
             else {
                 // MCF UI: princmr - set default country code in dropdown based on user's portal country
                 var defaultCountry = this.portalCountry;
                 let countryCodeDefault= libphonenumber.getCountryCallingCode(defaultCountry);
                 let countryAndCodeDefault = defaultCountry + ' (+' + countryCodeDefault + ')';	
                 this.portalCountryMap = countryAndCodeDefault;
             }
             
             // Format phone number based on country if num exists
             if (completeMobileNumber) {
    
                 this.completeMobileNumber = completeMobileNumber
                 var phone = this.completeMobileNumber;
                 var country = this.portalCountry;
                 // Format phone number based on country code
                 let phonenum = new libphonenumber.AsYouType(country).input(phone);
                 this.completeMobileNumber = phonenum;
                 this.mobileNumberVariant="";
    
                 this.template.querySelector('.margin_top_input_custom').classList.remove('margin_top_custom_without_value');
                 this.template.querySelector('.margin_top_input_custom').classList.add('margin_top_custom_with_value');
                 this.enableInfo = false;
                 this.isMobileNumSet = true;
                 this.setPhoneFlagInParentAttribute();
                 
             }
             
             else {
                
                this.template.querySelector('.margin_top_input_custom').classList.remove('margin_top_custom_with_value');
                 this.template.querySelector('.margin_top_input_custom').classList.add('margin_top_custom_without_value');
    
                 this.completeMobileNumber = completeMobileNumber;
                 this.mobileNumberVariant="label-hidden";
                 this.enableInfo = true;
                 this.isMobileNumSet = false;
                 this.setPhoneFlagInParentAttribute();
                // console.log('this.isMobileNumSet on load>> '+this.isMobileNumSet);
             }
    
           
    
            let countriesList = libphonenumber.getCountries();        
            /*initialize new list to combine country with country code */
            let countryAndCodeList = []; 
            /* Loop through country list and append country code */
            countriesList.forEach(function(item) {
                let countryCode = libphonenumber.getCountryCallingCode(item);
                let countryAndCode = item + ' (+' + countryCode + ')';
                
                countryAndCodeList.push(countryAndCode);
            });
    
            for (var j = 0; j < countryAndCodeList.length; j++) {
                  const option = {
                    label: countryAndCodeList[j],
                    value: countryAndCodeList[j]
                };
                this.countryCodeList = [ ...this.countryCodeList, option ];
                 }
            // End newly added to get county code list 
         }
        })
        .catch((error) => {
          console.log("Error in GC_CA_ManagePaymentMandatesController Controller");
          console.log(error);
          //this.isSpinner=true;
        });
         }
 
     checkValidity(event){
        var inputVal = event.target.value;        
       var inputName = event.target.name;
        var country = this.portalCountry;

        // Check if user is typing alphabetic chars in mobile num field
        var regex = /[a-zA-Z]/g;
        var containsAlpha = inputVal.match(regex);
        if (inputName == "phone" && inputVal.length > 4 && inputVal.length != 6 && containsAlpha == null) {
            // Get country code
            var cmpTarget = this.portalCountry;
            
            // Format phone number based on country code
            let phonenum = new libphonenumber.AsYouType(cmpTarget).input(inputVal);
            
            // Set value on input field
            this.completeMobileNumber = phonenum;
        }

        // Entering mobile number is not required, so set current inputVal even if blank
            else { 
                this.completeMobileNumber = inputVal;
            }

        // Start Newly added for validation 
        var portalCountry = this.portalCountry;
        //console.log('get country ' + portalCountry);
        //SP ALM3022
        var phoneInput = event.target.name;
        if(phoneInput){ 
                        
        	var value = event.target.value;
 
            if(value != null && value != undefined &&  value != '') {
            
            let isValidPhone = new libphonenumber.parsePhoneNumberFromString(value, portalCountry);
           
            if(isValidPhone.country){
                // use the method below to check type of phone entered for use with libphonenumberjsmax
                let phoneNumType = isValidPhone.getType();
                
                let phoneNum = isValidPhone.isValid();
               
                var regex = /[a-zA-Z]/g;
                var containsAlpha = value.match(regex);
               
                // Added  for validating type.
                if (!phoneNum || (phoneNumType != "FIXED_LINE_OR_MOBILE" && phoneNumType != "MOBILE" && phoneNumType != "PAGER") || containsAlpha != null) {


                   let searchCmp = this.template.querySelector(".check_valid");
                   searchCmp.setCustomValidity(errorMobileNumberMessageOnManagePaymentMandates);
                   searchCmp.reportValidity();
                   this.isMobileNumSet = false;
                   this.setPhoneFlagInParentAttribute();
                   //console.log('Not Valid '+ this.isMobileNumSet);
                }
                else{
                   let searchCmp = this.template.querySelector(".check_valid");
                   searchCmp.setCustomValidity("");
                   searchCmp.reportValidity();
                   this.isMobileNumSet = true;
                   this.setPhoneFlagInParentAttribute();
                    //console.log('Valid ' + this.isMobileNumSet);
                }
            }else{

               let searchCmp = this.template.querySelector(".check_valid");
                   searchCmp.setCustomValidity(errorMobileNumberMessageOnManagePaymentMandates);
                   searchCmp.reportValidity();
                   this.isMobileNumSet = false;
               //console.log('Not Valid ' + this.isMobileNumSet);
            }
            phoneInput.reportValidity();
        }
        }
        else{
            // because the code will flow to else only when phone input is undefined.
             this.isMobileNumSet = true;
             this.setPhoneFlagInParentAttribute();
             //console.log(' Valid In LAst Else ' + this.isMobileNumSet);
            
        }
           // end for validation 
     }
     handleOnfocus(event){
        var inputName=event.target.name;
        var inputValue = event.target.value;
        this.completeMobileNumber = inputValue.replaceAll(" ", "");
      }
     handleOnFcusOut(event){
        var inputName=event.target.name;
        var inputValue = event.target.value;
        this.completeMobileNumber = inputValue;
     }



     setPhoneFlagInParentAttribute(){
         const selectedEvent = new CustomEvent("getphoneflag", {
            detail: {
                phoneFlagValue:this.isMobileNumSet,
                mobileNumber:this.completeMobileNumber,
                mobileCode:this.selectedCountryCode,
                contactId:this.contactId,
                contactEmail:this.contEmail
            } 
          });
            this.dispatchEvent(selectedEvent);
     }
     
   @api
     checkValiditiyForMobile(){
        const allTextInputValid = [
            ...this.template.querySelectorAll("lightning-input")
          ].reduce((validSoFar, inputCmp) => {
            inputCmp.reportValidity();
            return validSoFar && inputCmp.checkValidity();
          }, true);

          const allComboboxValid = [

            ...this.template.querySelectorAll("lightning-combobox")
      
          ].reduce((validSoFar, inputCmp) => {
      
            inputCmp.reportValidity();
      
            return validSoFar && inputCmp.checkValidity();
      
          }, true);
     }
}