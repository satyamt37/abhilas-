//System Import
    import {
      LightningElement,
      track,
      api
    } from 'lwc';
    import code from "@salesforce/label/c.GC_CA_CountryCode";
    import mobileNumber from "@salesforce/label/c.GC_CA_MobileNumber";
    import notificationOnManagePaymentMandates from "@salesforce/label/c.GC_CA_NotificationOnManagePaymentMandates";
    import managePaymentMandates from "@salesforce/label/c.GC_CA_ManagePaymentMandates";
    import errorMobileNumberMessageOnManagePaymentMandates from "@salesforce/label/c.GC_CA_ErrorMobileNumberMessageOnManagePaymentMandates";
    import getCurrentUserAndContactDetails from "@salesforce/apex/GC_ModificationRequestController.getUserInfo";
    import phone_label from "@salesforce/label/c.GC_PhoneLabel";

    import {
      loadStyle
    } from "lightning/platformResourceLoader";
    import gC_Ca_Css from "@salesforce/resourceUrl/gc_CPC_Genericmobile";

    export default class gc_CPC_GenericMobile extends LightningElement {
      @track chooseCountryCodeVariant;
      @track mobileNumberVariant;
      @track selectedCountryCodeValue;
      @track mobileNumberValue;
      @track countryCodeList = [];
      @api portalCountry;
      @api mobileCountryCode;
      @track portalCountryMap;
      @api completeMobileNumber;
      @api specificCountryMobileCode;
      @api enableInfo = false;
      @track isMobileNumSet;
      @api selectedCountryCode;
      @api contactId;
      @api isCountryCodeDisabled;
      @api isPhoneNumberDisabled;
      @api mobilePhone;
      @api accountCountry;
      contEmail;
      @api countryValue;
      @track phoneLabel = "";
      @api allTextInputValid;
      @api allComboboxValid;

      phoneLables = {
        code,
        mobileNumber, //contains Mobile Number text
        notificationOnManagePaymentMandates,
        managePaymentMandates,
        errorMobileNumberMessageOnManagePaymentMandates,
        phone_label

      };

      connectedCallback() {
        loadStyle(this, gC_Ca_Css);
        this.getCurrentProgramData();
      }



      itemsValueChange(event) {

        this.countryValue = event.target.value;
        // Creates the event with the data.
        const selectedEvent = new CustomEvent("countrycodechangevalue", {
          detail: this.countryValue
        });
        this.chooseCountryCodeVariant = "";
        this.selectedCountryCode = event.target.value;
        var countryMobileCode = event.target.value;
        this.portalCountry = countryMobileCode.split(" ")[0];
        this.completeMobileNumber = "";
        //this.mobileNumberVariant="label-hidden";
        this.template.querySelector('.margin_top_input_custom').classList.remove('margin_top_custom_with_value');
        this.template.querySelector('.margin_top_input_custom').classList.add('margin_top_custom_without_value');

        this.isMobileNumSet = false;
        this.setPhoneFlagInParentAttribute();
        this.dispatchEvent(selectedEvent);
      }
      itemsPhoneValueChange(event) {

        var divblock = this.template.querySelector('[data-id="labelchange"]');
        if (divblock) {
          this.template.querySelector('[data-id="labelchange"]').className = 'custom-class-for-labelshow';
        }
        this.phoneLabel = mobileNumber;
        this.mobilePhone = "";
        var itemName = event.target.name;
        var itemvalue = event.target.value;
        if (itemvalue != "undefined") { //itemvalue != null && itemvalue != "" &&
          //this.mobileNumberVariant = "label-hidden";
          this.completeMobileNumber = event.target.value;

          this.template.querySelector('.margin_top_input_custom').classList.remove('margin_top_custom_without_value');
          this.template.querySelector('.margin_top_input_custom').classList.add('margin_top_custom_with_value');
          this.completeMobileNumber = this.completeMobileNumber.replace(/\,/g, '');

          let phone = this.completeMobileNumber;
          let lastChar = phone.slice(-1);
          let checkDot = lastChar.indexOf('.') !== -1 ? true : false;
          if (!isFinite(lastChar) && !checkDot) {

            this.completeMobileNumber = phone.slice(0, -1);
            this.template.querySelector("[data-entry]").value = phone.slice(0, -1);

          } else {

            this.completeMobileNumber = phone;
          }
          this.setPhoneFlagInParentAttribute();
        } else {

          //this.mobileNumberVariant="label-hidden";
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
          let phonenum = inputVal; // new libphonenumber.AsYouType(cmpTarget).input(inputVal);

          // Set value on input field
          this.completeMobileNumber = phonenum.replaceAll(" ", "");

        }

        // Entering mobile number is not required, so set current inputVal even if blank
        else {
          //target.set('v.value', inputVal); 
          this.completeMobileNumber = inputVal;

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

      //CPC Method
      getCurrentProgramData() {
        var completeMobileNumber;
        //If accountCountry has been passed in
        if (this.accountCountry != null && this.accountCountry != undefined) {
          this.mobileCountryCode = this.accountCountry; //Confirm if needed
          if (this.selectedCountryCode == '') {
            this.selectedCountryCode = this.accountCountry; //Confirm if needed
          }
          this.portalCountry = this.accountCountry; //Needed

          // Grab Country Code from libphonenumber based on the account country which was passed in
          var defaultCountry = this.portalCountry;
          let countryCodeDefault = libphonenumber.getCountryCallingCode(defaultCountry);
          let countryAndCodeDefault = defaultCountry + ' (+' + countryCodeDefault + ')';

          this.portalCountryMap = countryAndCodeDefault;

          //this.template.querySelector('.margin_top_input_custom').classList.remove('margin_top_custom_with_value');
          //this.template.querySelector('.margin_top_input_custom').classList.add('margin_top_custom_without_value');

          //this.mobileNumberVariant="label-hidden";
          this.enableInfo = true;
          this.isMobileNumSet = false;
          this.setPhoneFlagInParentAttribute();

          const option = {
            label: countryAndCodeDefault,
            value: countryAndCodeDefault
          }
          this.selectedCountryCode = option.value;
          this.countryCodeList = [...this.countryCodeList, option];
          // End newly added to get county code list 
        }
      }
      //End CPC Method

      checkValidity(event) {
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
        //SP ALM3022
        var phoneInput = event.target.name;
        if (phoneInput) {

          var value = event.target.value;

          if (value != null && value != undefined && value != '') {

            let isValidPhone = new libphonenumber.parsePhoneNumberFromString(value, portalCountry);

            if (isValidPhone.country) {
              // use the method below to check type of phone entered for use with libphonenumberjsmax
              let phoneNumType = isValidPhone.getType();

              let phoneNum = isValidPhone.isValid();

              var regex = /[a-zA-Z]/g;
              var containsAlpha = value.match(regex);

              // Added  for validating type.
              if (!phoneNum || (phoneNumType != "FIXED_LINE_OR_MOBILE" && phoneNumType != "MOBILE" && phoneNumType != "PAGER") || containsAlpha != null) {


                let searchCmp = this.template.querySelector(".check_valid");
                searchCmp?.setCustomValidity(errorMobileNumberMessageOnManagePaymentMandates);
                searchCmp?.reportValidity();
                this.isMobileNumSet = false;
                this.setPhoneFlagInParentAttribute();
              } else {
                let searchCmp = this.template.querySelector(".check_valid");
                searchCmp?.setCustomValidity("");
                searchCmp?.reportValidity();
                this.isMobileNumSet = true;
                this.setPhoneFlagInParentAttribute();
              }
            } else {

              let searchCmp = this.template.querySelector(".check_valid");
              searchCmp?.setCustomValidity(errorMobileNumberMessageOnManagePaymentMandates);
              searchCmp?.reportValidity();
              this.isMobileNumSet = false;
            }
            phoneInput?.reportValidity();
          }
        } else {
          // because the code will flow to else only when phone input is undefined.
          this.isMobileNumSet = true;
          this.setPhoneFlagInParentAttribute();
        }
        // end for validation 
      }
      handleOnfocus(event) {
        var inputName = event.target.name;
        var inputValue = event.target.value;
        this.completeMobileNumber = inputValue.replaceAll(" ", "");
      }
      handleOnFcusOut(event) {
        var inputName = event.target.name;
        var inputValue = event.target.value;
        this.completeMobileNumber = inputValue;
      }

      setPhoneFlagInParentAttribute() {
        const selectedEvent = new CustomEvent("getphoneflag", {
          detail: {
            phoneFlagValue: this.isMobileNumSet,
            mobileNumber: this.completeMobileNumber,
            mobileCode: this.selectedCountryCode,
            contactId: this.contactId,
            contactEmail: this.contEmail
          }
        });
        this.dispatchEvent(selectedEvent);
      }

      @api
      checkValiditiyForMobile() {
        const allTextInputValid = [
          ...this.template.querySelectorAll("lightning-input")
        ].reduce((validSoFar, inputCmp) => {
          inputCmp?.reportValidity();
          return validSoFar && inputCmp.checkValidity();
        }, true);

        this.allTextInputValid = allTextInputValid;

        const allComboboxValid = [

          ...this.template.querySelectorAll("lightning-combobox")

        ].reduce((validSoFar, inputCmp) => {

          inputCmp?.reportValidity();

          return validSoFar && inputCmp.checkValidity();

        }, true);

        this.allComboboxValid = allComboboxValid;

        this.validateOnSave(allTextInputValid, allComboboxValid);

      }

      validateOnSave(allTextInputValid, allComboboxValid) {
        const phoneEvent = new CustomEvent("validatephone", {
          detail: {
            allTextInputValid: allTextInputValid,
            allComboboxValid: allComboboxValid
          }
        });
        this.dispatchEvent(phoneEvent);
      }
    }