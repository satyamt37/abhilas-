import { LightningElement, track,api } from 'lwc';  
import code from "@salesforce/label/c.GC_CVA_Code"; 
import mobileNumber  from "@salesforce/label/c.GC_CVA_Mobile_Number";
import errorMobileNumberMessageOnManagePaymentMandates from "@salesforce/label/c.GC_OCA_PhoneInvalid";
import phone_label  from "@salesforce/label/c.GC_CVA_Phone";
import getCurrentUserAndContactDetails from "@salesforce/apex/GC_ModificationRequestController.getUserInfo";
import { booleanValue } from 'c/gc_CVA_Utilities';
import { loadStyle } from "lightning/platformResourceLoader";
import gc_oca_css from "@salesforce/resourceUrl/GC_OCA_CSS";


export default class Gc_CVA_GenericPhoneField extends LightningElement {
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
	_phoneFieldReady = true;
	countryCodeSizeSet = false;
	passedInPhoneHandled = false;

	// phone number variables
    @api phone_variant = "label-hidden";
	_phone_class = "";
	@api phone_placeholder = mobileNumber;
	@api phone_name = "phone";
	@api phone_required = false;
    @api isPhoneNumberDisabled;
	@api defaultCountry;
	@track mobileNumberVariant;
	@track isRequiredPhone;
	@api guestuser;

	@api 
	get passedInPhone(){
		return this._passedInPhone;
	}
	set passedInPhone(value){
		//console.log(`~~~ set value ${value}`);
		if(value){
			this._passedInPhone = value;
		} else {
			this._passedInPhone = "";
		}
		if(this.currentContactLoaded){
			this.handlePassedInPhone();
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
	@api completeMobileNumber;
    isMobileNumSet;
    @api selectedCountryCode;
    contactId;
    contEmail;
	currentContactLoaded = false;

    connectedCallback() {
		    // console.log('>> PhoneField connected. Default Country:', this.defaultCountry);
			// console.log('>> PhoneField connected. selected Country:', this.selectedCountryCode);
		//loadStyle(this, gC_Ca_Css + "/managepaymentMandates.css");
       loadStyle(this, gc_oca_css + "/phone_number.css");
	   	if(this.guestuser){
			// console.log('coming here@@@1')
	   	this.guestUserPhone();
		}
		else{
			// console.log('coming here@@@2')
        this.getCurrentUserAndContactData();
		}
		
		this.mobileNumberVariant="label-hidden";
		this.isRequiredPhone = this.code_required; 
		if(this.completeMobileNumber != '' && this.completeMobileNumber != null){
			this.handlePassedInPhone();
		}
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
				phoneField.style.width = 'calc(100% - 110px)';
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
		let evt = {
			target: {
				name: "phone",
				value: this._passedInPhone
			}
		};
		//console.log(`~~~ passed in phoen `);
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
		// this.checkValidity(evt);
		if(!this.isMobileNumSet){
			//this.completeMobileNumber = "";
			this._passedInPhone = "";
		}

		// let searchCmp = this.template.querySelector(".check_valid");
		// if(searchCmp){
		// 	console.log('in 147'+ evt.value);
		// 		searchCmp.setCustomValidity("");
		// 		searchCmp.reportValidity();
			
		// }
		
}
    
    itemsValueChange(event){
        this.selectedCountryCode = event.target.value;
		//console.log(' this.selectedCountryCode' + this.selectedCountryCode);
        var countryMobileCode = event.target.value;
		//this.mobileNumberVariant="label-hidden";
        this.portalCountry=countryMobileCode.split(" ")[0];
        this.completeMobileNumber="";
        this.template.querySelector('.margin_top_input_custom').classList.remove('margin_top_custom_with_value');
       this.template.querySelector('.margin_top_input_custom').classList.add('margin_top_custom_without_value');
         
        this.isMobileNumSet = false;
        this.setPhoneFlagInParentAttribute();
    
    }
    itemsPhoneValueChange(event){
		//console.log(`~~~ phone value change handler`);
        var itemvalue = event.target.value;
		let country = (this.portalCountry) ? this.portalCountry : this.defaultCountry;
		if (itemvalue != null && itemvalue != "" && itemvalue != "undefined") {
			this.mobileNumberVariant="";
			this.completeMobileNumber = event.target.value;
			if(this.template.querySelector('.margin_top_input_custom')){
				this.template.querySelector('.margin_top_input_custom').classList.remove('margin_top_custom_without_value');
				this.template.querySelector('.margin_top_input_custom').classList.add('margin_top_custom_with_value');
			}
			this.completeMobileNumber = this.completeMobileNumber.replace(/\,/g,'');
			let phone = this.completeMobileNumber.trim();
			if (this.portalCountry === 'US') {
				const digitsOnly = phone.replace(/\D/g, '');
				if (digitsOnly.length > 10) {
					phone = digitsOnly.slice(0, 10);
					this.completeMobileNumber = phone;
					this.template.querySelector("[data-entry]").value = phone;
				}
			}
			let lastChar = phone.slice(-1);
			let checkDot=lastChar.indexOf('.') !== -1?true:false;
			if (!isFinite(lastChar) && !checkDot) {
				this.completeMobileNumber = phone.slice(0,-1);
				this.template.querySelector("[data-entry]").value = phone.slice(0,-1);
			} else {
				this.completeMobileNumber = phone;
			}
			//console.log('this.completeMobileNumber'+ this.completeMobileNumber);
			//console.log('phone.slice(0,-1)'+ phone.slice(0,-1));
			//console.log('this._passedInPhone'+ this._passedInPhone);
			this.passedInPhoneHandled = false;
			if(itemvalue===this._passedInPhone && ! this.passedInPhoneHandled){	
				let countryCode;
				let isValidPhone = {};
				try {
					isValidPhone = new libphonenumber.parsePhoneNumberFromString(this.completeMobileNumber, country);
				} catch(e){
					// not a valid phone number
				}
				// console.log('isValidPhone'+ JSON.stringify(isValidPhone));
				if(isValidPhone.country){
				// Added by AK for USER STORY: 64237
				// Restoring the leading 0 for AU numbers. isValidPhone.nationalNumber was returning the value without the 0,
				// which caused the phone format to break for AU number's. Added back the zero.
					if (isValidPhone.country == 'AU' && isValidPhone.nationalNumber.length == 9) {
						this.completeMobileNumber = '0' + isValidPhone.nationalNumber;
					} else {
						this.completeMobileNumber = isValidPhone.nationalNumber;
					}
					this.selectedCountryCode = isValidPhone.country + ' (+' + isValidPhone.countryCallingCode + ')';
					this.portalCountry = isValidPhone.country;
					this._passedInPhone = this.completeMobileNumber;
					event.target.value = this.completeMobileNumber;
					this.isMobileNumSet = true;
				} 
				else {
					let searchCmp = this.template.querySelector(".check_valid");
					if(searchCmp){
						searchCmp.setCustomValidity(errorMobileNumberMessageOnManagePaymentMandates);
						searchCmp.reportValidity();
					}
					this.isMobileNumSet = false;

					// Call this method to validate the phone field internally
				}
				return;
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
           //console.log('phonenum.replaceAll(" ", "")'+ phonenum.replaceAll(" ", ""));
        }
 
        // Entering mobile number is not required, so set current inputVal even if blank
		else {
			//console.log('inputVal is '+ inputVal);
			//target.set('v.value', inputVal); 
			this.completeMobileNumber =  inputVal;
		}
    
    }

    
    get options() {
        return this.countryCodeList;
    
    }

	guestUserPhone(){
		this.portalCountry = this.defaultCountry;
		//console.log('complete mobilenumber 289@@@ ~~~' +this.passedInPhone);
		var completeMobileNumber;
		this.selectedCountryCode = this.defaultCountry + ' (+' + libphonenumber.getCountryCallingCode(this.defaultCountry) + ')';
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
					//console.log('complete mobilenumber 305@@@' +completeMobileNumber);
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
				// completeMobileNumber = result.mobilePhone;

		   	}
			   //console.log('complete mobilenumber 289@@@' +this.passedInPhone);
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
		//console.log('In checkValidity phone' );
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
				//console.log('phonenum>1>>>'+ isValidPhone);
				var searchCmp = this.template.querySelector(".check_valid");
				if(isValidPhone.country){
					// use the method below to check type of phone entered for use with libphonenumberjsmax
					let phoneNumType = isValidPhone.getType();
					
					let phoneNum = isValidPhone.isValid();
				
					var regex = /[a-zA-Z]/g;
					var containsAlpha = value.match(regex);
					// console.log('In containsAlpha--' +containsAlpha);
					// console.log('In phoneNum--' +phoneNum);

					// Added  for validating type.
					//US: 54671 - Updated this condition for AU - phoneNumType var was causing the issue for AU
					if (!phoneNum || (this.mobileonly && ! this.isMobile(phoneNumType)) || (phoneNumType != "FIXED_LINE_OR_MOBILE" && phoneNumType != "MOBILE" && phoneNumType != "PAGER" && phoneNumType != "FIXED_LINE" && phoneNumType != "VOIP" && phoneNumType != "PREMIUM_RATE" && phoneNumType != "TOLL_FREE" && phoneNumType != "SHARED_COST" && phoneNumType != "PERSONAL_NUMBER" && phoneNumType != "UAN" && phoneNumType != "VOICEMAIL") || containsAlpha != null) {
						// console.log('In if 410' );
						// let searchCmp = this.template.querySelector(".check_valid");
						if(searchCmp){
							searchCmp.setCustomValidity(errorMobileNumberMessageOnManagePaymentMandates);
							searchCmp.reportValidity();
						}
						this.isMobileNumSet = false;
						this.setPhoneFlagInParentAttribute();
					} else {
						// console.log('In else 418' );
						// let searchCmp = this.template.querySelector(".check_valid");
						// console.log('In else 418--' +JSON.stringify(isValidPhone));
						if(searchCmp){
							searchCmp.setCustomValidity("");
							searchCmp.reportValidity();
						}
						this.isMobileNumSet = true;
						this.setPhoneFlagInParentAttribute();
						//console.log('phonenum>>3>>');
					}
				} else {
					//console.log('phonenum>>>>'+ searchCmp);
					// console.log('In else 432' );
					// let searchCmp = this.template.querySelector(".check_valid");
					if(searchCmp){
						searchCmp.setCustomValidity(errorMobileNumberMessageOnManagePaymentMandates);
						searchCmp.reportValidity();
					}
					this.isMobileNumSet = false;
				}
			}
        } else {
			//console.log('phonenum>>7>>'+ phonenum);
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
				contactEmail:this.contEmail,
				selectedCountryCode: this.selectedCountryCode
			} 
		});
		this.dispatchEvent(selectedEvent);
	}
     
   @api
     reportValidity(){
		let isValid = true;
		if(this.code_required){
			isValid = this.template.querySelector("lightning-combobox").reportValidity();
			//console.log('Phone LWC reportValidity 1 --' + isValid);
		}
		if(isValid && this.phone_required){
			//isValid = this.template.querySelector("lightning-primitive-input-simple").reportValidity();

			isValid = this.template.querySelector("lightning-input").reportValidity();
			//isValid = this.template.querySelector(".check_valid").reportValidity();
			//console.log('Phone LWC reportValidity 2 --' + isValid);
		}
		//console.log('Phone LWC reportValidity 3 --' + isValid);
		return isValid;
     }
}