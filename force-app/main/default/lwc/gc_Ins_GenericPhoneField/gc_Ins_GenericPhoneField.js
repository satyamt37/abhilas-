import { LightningElement, api } from 'lwc';  
import code from "@salesforce/label/c.GC_CVA_Code"; 
import mobileNumber  from "@salesforce/label/c.GC_CVA_Mobile_Number";
import errorMobileNumberMessageOnManagePaymentMandates from "@salesforce/label/c.GC_CVA_Mobile_Number_Is_Invalid";
import phone_label  from "@salesforce/label/c.GC_CVA_Phone";
import getCurrentUserAndContactDetails from "@salesforce/apex/GC_ModificationRequestController.getUserInfo";
import { booleanValue } from 'c/gc_CVA_Utilities';


export default class gc_Ins_GenericPhoneField extends LightningElement {
    // country code variables
    @api code_variant = "label-hidden";
    _code_class = "";
    _passedInPhone;
    @api code_label = phone_label; // the label for the entire fieldset is tied to the code
    @api code_placeholder = code;
    @api code_name = "code";
    @api code_required = false;
    @api isCountryCodeDisabled;
    @api mobileonly = false;
    @api disableUserNumber = false;
    _phoneFieldReady = true;
    countryCodeSizeSet = false;
    passedInPhoneHandled = false;
    hasPassedInPhone = false;

    // phone number variables
    @api phone_variant = "";
    _phone_class = "";
    @api phone_placeholder = mobileNumber;
    @api phone_name = "phone";
    @api phone_required = false;
    @api isPhoneNumberDisabled;
    @api defaultCountry = 'US';

    @api 
    get passedInPhone(){
        return this._passedInPhone;
    }
    set passedInPhone(value){
        if(value){
            this._passedInPhone = value.replace(/(x[ 0-9]{1,})$/,'');
        } else {
            this._passedInPhone = "";
        }
        if(this.currentContactLoaded){
            this.handlePassedInPhone();
            this.passedInPhoneHandled = true;
        }
    }

    @api
    get phoneFieldReady(){
        return this._phoneFieldReady;
    }
    set phoneFieldReady(value){
        if(! this._phoneFieldReady && booleanValue(value)){
            this.resizeCountryCode();
        }
        this._phoneFieldReady = booleanValue(value);
    }

    _base_code_class = "form-field pay_from_custom margin_top_custom managePayment slds-m-right_medium";
    _base_phone_class = "form-field pay_from_custom margin_top_input_custom managePayment check_valid";
    countryCodeList=[];
    portalCountry;
    completeMobileNumber;
    isMobileNumSet;
    selectedCountryCode;
    contactId;
    contEmail;
    currentContactLoaded = false;

    connectedCallback() {
        this.getCurrentUserAndContactData();
    }

    renderedCallback(){
        if(this.phoneFieldReady && !this.countryCodeSizeSet){
            this.resizeCountryCode();
        }
    }

    resizeCountryCode(){
        let countryCode = this.template.querySelector('.country-code');
        let phoneField = this.template.querySelector('.phone-number');
        if(countryCode && phoneField){
            countryCode.removeAttribute('style');
            phoneField.removeAttribute('style');
            if(parseFloat(countryCode.offsetWidth) < 125){
                countryCode.style.width = '125px';
                phoneField.style.width = 'calc(100% - 125px)';
            }
            this.countryCodeSizeSet = true;
        }
    }

    @api 
    set phone_class(value){
        this._phone_class = value;
    }
    get phone_class(){
        return this._base_phone_class + " " + this._phone_class;
    }

    @api
    set code_class(value){
        this._code_class = value;
    }
    get code_class(){
        return this._base_code_class + " " + this._code_class;
    }

    handlePassedInPhone(){
        this.hasPassedInPhone = true;
        let evt = {
            target: {
                name: "phone",
                value: this._passedInPhone
            }
        };
        this.itemsPhoneValueChange(evt);
        var phone = this.completeMobileNumber;
        var country = this.portalCountry;
        
        // Format phone number based on country code
        if(country){
            try{
                let phonenum = new libphonenumber.AsYouType(country).input(phone);
                this.completeMobileNumber = phonenum;
                
                evt.value = phonenum;
            } catch(e){
                // invalid country code
            } 
        }
        this.checkValidity(evt);
        if(!this.isMobileNumSet){
            this.completeMobileNumber = "";
            this._passedInPhone = "";
        }
        let searchCmp = this.template.querySelector(".check_valid");
        if(searchCmp){
            searchCmp.setCustomValidity("");
            searchCmp.reportValidity();
        }
        this.hasPassedInPhone = false;
    }
    
    itemsValueChange(event){
        this.selectedCountryCode = event.target.value;
        var countryMobileCode = event.target.value;
        this.portalCountry=countryMobileCode.split(" ")[0];
        this.completeMobileNumber="";
        if(this.template.querySelector('.margin_top_input_custom')){
            this.template.querySelector('.margin_top_input_custom').classList.remove('margin_top_custom_with_value');
            this.template.querySelector('.margin_top_input_custom').classList.add('margin_top_custom_without_value');
        }
        this.isMobileNumSet = false;
        this.setPhoneFlagInParentAttribute();
    
    }
    itemsPhoneValueChange(event){
        var itemvalue = event.target.value;
        let country = (this.portalCountry) ? this.portalCountry : this.defaultCountry;
        if (itemvalue != null && itemvalue != "" && itemvalue != "undefined") {
            this.completeMobileNumber = event.target.value;
            if(this.template.querySelector('.margin_top_input_custom')){
                this.template.querySelector('.margin_top_input_custom').classList.remove('margin_top_custom_without_value');
                this.template.querySelector('.margin_top_input_custom').classList.add('margin_top_custom_with_value');
            }
            this.completeMobileNumber = this.completeMobileNumber.replace(/\,/g,'');
            let phone = this.completeMobileNumber.trim();
            let lastChar = phone.slice(-1);
            let checkDot=lastChar.indexOf('.') !== -1?true:false;
            if (!isFinite(lastChar) && !checkDot) {
                this.completeMobileNumber = phone.slice(0,-1);
                this.template.querySelector("[data-entry]").value = phone.slice(0,-1);
            } else {
                this.completeMobileNumber = phone;
            }
            if(itemvalue===this._passedInPhone && ! this.passedInPhoneHandled){
                let countryCode;
                let isValidPhone = {};
                try {
                    isValidPhone = new libphonenumber.parsePhoneNumberFromString(this.completeMobileNumber, country);
                } catch(e){
                    // not a valid phone number
                }
                if(isValidPhone.country){
                    this.completeMobileNumber = isValidPhone.nationalNumber;
                    this.selectedCountryCode = isValidPhone.country + ' (+' + isValidPhone.countryCallingCode + ')';
                    this.portalCountry = isValidPhone.country;
                    this._passedInPhone = this.completeMobileNumber;
                    event.target.value = this.completeMobileNumber;
                    this.isMobileNumSet = true;
                } else {
                    let searchCmp = this.template.querySelector(".check_valid");
                    if(searchCmp){
                        searchCmp.setCustomValidity(errorMobileNumberMessageOnManagePaymentMandates);
                        searchCmp.reportValidity();
                    }
                    this.isMobileNumSet = false;
                }
                return;
            }
        }
        else{
            if(this.template.querySelector('.margin_top_input_custom')){
                this.template.querySelector('.margin_top_input_custom').classList.remove('margin_top_custom_with_value');
                this.template.querySelector('.margin_top_input_custom').classList.add('margin_top_custom_without_value');
            }
            this.isMobileNumSet = false;
            this.setPhoneFlagInParentAttribute();
        }
        var inputVal = event.target.value;
        var inputName = event.target.name;
    
if (itemvalue != null && itemvalue != "" && itemvalue != "undefined"){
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
        else{
            this.completeMobileNumber ="";
            this._passedInPhone = this.completeMobileNumber;
            event.target.value = this.completeMobileNumber;
            this.isMobileNumSet = true;
            this.setPhoneFlagInParentAttribute();
        }
    
    }
    
    get options() {
        return this.countryCodeList;
    
    }
    getCurrentUserAndContactData(){
        
        getCurrentUserAndContactDetails({})
        .then((result) => {
            var completeMobileNumber;
            if (result != null && result != undefined) {
                this.selectedCountryCode = result.mobileCountryCode;
                this.portalCountry = result.portalCountry;
                this.contactId = result.contactId;
                this.contEmail = result.confirmEmail;
                if(!this.portalCountry && result.primaryLocSelect){
                    try{
                        const locale = new Intl.Locale(result.primaryLocSelect.replace(/_/g, '-'));
                        if(locale.region && locale.region.length===2){
                            this.portalCountry = locale.region;
                        }
                    } catch(e){
                        this.portalCountry = "";
                    }
                }
                if(this.portalCountry && !this.selectedCountryCode){
                    try {
                        this.selectedCountryCode = this.portalCountry + ' (+' + libphonenumber.getCountryCallingCode(this.portalCountry) + ')';
                    } catch(e){
                        // invalid portal country
                    }
                }
                if(!this.disableUserNumber) {
                    completeMobileNumber = result.mobilePhone;
                } else {
                    completeMobileNumber = "";
                }
            }

            
            if(this.passedInPhone){
                completeMobileNumber = this.passedInPhone;
            }
             
            // Format phone number based on country if num exists
            if (completeMobileNumber) {
    
                 this.completeMobileNumber = completeMobileNumber
                 var phone = this.completeMobileNumber;
                 if(this.portalCountry){
                    try{
                        var country = this.portalCountry;
                        // Format phone number based on country code
                        let phonenum = new libphonenumber.AsYouType(country).input(phone);
                        this.completeMobileNumber = phonenum;
                    } catch(e){
                        // invalid portal country
                    }
                 }
    
                 //this.template.querySelector('.margin_top_input_custom').classList.remove('margin_top_custom_without_value');
                 //this.template.querySelector('.margin_top_input_custom').classList.add('margin_top_custom_with_value');
                 this.isMobileNumSet = true;
                 this.setPhoneFlagInParentAttribute();
                 
            }
             
            else {
                
               // this.template.querySelector('.margin_top_input_custom').classList.remove('margin_top_custom_with_value');
                 //this.template.querySelector('.margin_top_input_custom').classList.add('margin_top_custom_without_value');
    
                 this.completeMobileNumber = completeMobileNumber;
                 this.isMobileNumSet = false;
                 this.setPhoneFlagInParentAttribute();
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
            if(this._passedInPhone && !this.passedInPhoneHandled){
                this.handlePassedInPhone();
                this.passedInPhoneHandled = true;
            }
            // End newly added to get county code list 
            this.currentContactLoaded = true;
        })
        .catch((error) => {
            // console.log(error);
            this.currentContactLoaded=true;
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
            if(this.portalCountry){
                try{
                    var cmpTarget = this.portalCountry;
                    // Format phone number based on country code
                    let phonenum = new libphonenumber.AsYouType(cmpTarget).input(inputVal);
                    // Set value on input field
                    this.completeMobileNumber = phonenum;
                } catch(e){
                    // invalid portal country
                }
            }
        }

        // Entering mobile number is not required, so set current inputVal even if blank
            else { 
                this.completeMobileNumber = inputVal;
            }

        // Start Newly added for validation 
        var portalCountry = this.portalCountry;
        var phoneInput = event.target.name;
        if(phoneInput){ 
                        
            var value = event.target.value;
 
            if(value != null && value != undefined &&  value != '') {
                let isValidPhone = {};
                try{
                    isValidPhone = new libphonenumber.parsePhoneNumberFromString(value, portalCountry);
                } catch(e){
                    // not a valid phone number
                }
                if(isValidPhone.country){
                    // use the method below to check type of phone entered for use with libphonenumberjsmax
                    let phoneNumType = isValidPhone.getType();
                    
                    let phoneNum = isValidPhone.isValid();
                
                    var regex = /[a-zA-Z]/g;
                    var containsAlpha = value.match(regex);
                
                    // Added  for validating type.
                    if (! this.hasPassedInPhone && (!phoneNum || (this.mobileonly && ! this.isMobile(phoneNumType)) || (phoneNumType != "FIXED_LINE_OR_MOBILE" && phoneNumType != "MOBILE" && phoneNumType != "PAGER") || containsAlpha != null)) {
                        let searchCmp = this.template.querySelector(".check_valid");
                        if(searchCmp){
                            searchCmp.setCustomValidity(errorMobileNumberMessageOnManagePaymentMandates);
                            searchCmp.reportValidity();
                        }
                        this.isMobileNumSet = false;
                        this.setPhoneFlagInParentAttribute();
                    } else {
                        let searchCmp = this.template.querySelector(".check_valid");
                        if(searchCmp){
                            searchCmp.setCustomValidity("");
                            searchCmp.reportValidity();
                        }
                        this.isMobileNumSet = true;
                        this.setPhoneFlagInParentAttribute();
                    }
                } else {
                    if(this.hasPassedInPhone) {
                        this.isMobileNumSet = true;
                        this.setPhoneFlagInParentAttribute();
                    } else {
                        let searchCmp = this.template.querySelector(".check_valid");
                        if(searchCmp){
                            searchCmp.setCustomValidity(errorMobileNumberMessageOnManagePaymentMandates);
                            searchCmp.reportValidity();
                        }
                        this.isMobileNumSet = false;
                    }
                }
            }
        } else {
            // because the code will flow to else only when phone input is undefined.
             this.isMobileNumSet = true;
             this.setPhoneFlagInParentAttribute();
        }
           // end for validation 
    }
    handleOnFocus(event){
        var inputValue = event.target.value;
        this.completeMobileNumber = inputValue.replaceAll(" ", "");
    }
    handleOnFocusOut(event){
        var inputValue = event.target.value;
        this.completeMobileNumber = inputValue;
    }

    isMobile(phoneNumType){
        return phoneNumType == "FIXED_LINE_OR_MOBILE" || phoneNumType == "MOBILE";
    }

    setPhoneFlagInParentAttribute(){
        let mobileCode = null;
        try{
            mobileCode = libphonenumber.getCountryCallingCode(this.portalCountry)
        } catch(e){
            // invalid portal country
        }
        const selectedEvent = new CustomEvent("getphoneflag", {
            detail: {
                phoneFlagValue:this.isMobileNumSet,
                mobileNumber:this.completeMobileNumber,
                mobileCode: mobileCode,
                contactId:this.contactId,
                contactEmail:this.contEmail
            } 
        });
        this.dispatchEvent(selectedEvent);
    }
     
   @api
     reportValidity(){
        let isValid = true;
        if(this.code_required){
            isValid = this.template.querySelector("lightning-combobox").reportValidity();
        }
        if(isValid && this.phone_required){
            isValid = this.template.querySelector("lightning-input").reportValidity();
        }
        return isValid;
     }
}