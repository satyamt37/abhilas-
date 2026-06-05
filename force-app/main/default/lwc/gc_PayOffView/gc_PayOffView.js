import { api, LightningElement, wire, track } from 'lwc';
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import reasonForRequest from "@salesforce/label/c.GP_ReasonForRequest";
import enterBuyoutDat from "@salesforce/label/c.GP_EnterBuyoutDat";
import payoffgoodthroughdate from "@salesforce/label/c.GP_Payoffgoodthroughdate";
import payoffreason from "@salesforce/label/c.GP_Payoffreason";
import tradingIn from "@salesforce/label/c.Trading_In";
import alternateFinancing from "@salesforce/label/c.Alternate_Financing";
import sellingTheEquipment from "@salesforce/label/c.Selling_the_Equipment";
import insuranceClaim from "@salesforce/label/c.Insurance_Claim";
import earlyPayout from "@salesforce/label/c.GP_EarlyPayout";
import other from "@salesforce/label/c.Other";
import payoffquoteView from "@salesforce/label/c.GC_PayOffViewNote";
import submitButtonLabel from "@salesforce/label/c.GC_CA_SubmitLabel";
import email_label from "@salesforce/label/c.GC_EmailLabel";
import code from "@salesforce/label/c.GC_CA_CountryCode"; 
import mobileNumber  from "@salesforce/label/c.GC_CA_MobileNumber"; 
import buyoutDateMustBeGrater from "@salesforce/label/c.Buyout_Date_must_be_greater_than_todays_date";   
import errorMobileNumberMessageOnManagePaymentMandates from "@salesforce/label/c.GC_CA_ErrorMobileNumberMessageOnManagePaymentMandates";
import getCurrentUserAndContactDetail from "@salesforce/apex/GC_PayoffRequestController.getUserInfo";
import getCurrentUserCountrySettings from "@salesforce/apex/GC_PayoffRequestController.getCountrySettings";
import payOffRequest from "@salesforce/apex/GC_PayoffRequestController.createPayRequestCase";
import phone_label  from "@salesforce/label/c.GC_ContactNumber";
import contactName_label  from "@salesforce/label/c.GC_ContactName";
import payoffgoodthroughdateRange from '@salesforce/label/c.GP_Buyout_Date_must_be_greater_than_todays_date';
import caseCreated from '@salesforce/label/c.GC_Case_Created';
import preferedDateforQuotation from '@salesforce/label/c.GC_PreferedDateForQuotation';
import estimatedDateForTerminationFee from '@salesforce/label/c.GC_EstimatedDateForTerminationFee';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { CurrentPageReference } from 'lightning/navigation';
export default class Gc_PayOffView extends LightningElement {

  labels = {
    reasonForRequest,
    enterBuyoutDat,
    payoffgoodthroughdate,
    payoffreason,
    payoffquoteView,
    tradingIn,
    alternateFinancing,
    sellingTheEquipment,
    insuranceClaim,
    earlyPayout,
    other,
    email_label,
    submitButtonLabel,
    code,
    mobileNumber,//contains Mobile Number text
    errorMobileNumberMessageOnManagePaymentMandates,
    phone_label,
    contactName_label,
    payoffgoodthroughdateRange,
    caseCreated,
    buyoutDateMustBeGrater,
    preferedDateforQuotation,
    estimatedDateForTerminationFee

  };

  @track goodThroughDate;
  @track payOffReason;
  @track contactEmail;
  @track chooseCountryCodeVariant;
  @track mobileNumberVariant;
  @track selectedCountryCodeValue;
  @track mobileNumberValue;
  @track countryCodeList=[];
  @api portalCountry;
  @api mobileCountryCode;
  @track portalCountryMap;
  @track completeMobileNumber;
  @api specificCountryMobileCode;
  @api enableInfo=false;
  @track isMobileNumSet;
  @track selectedCountryCode;
  @api contactId;
  @api mobilePhone;
  @track contEmail;
  @track  payoffreasonVariant="label-hidden";
  @track  payoffgoodthroughdateVariant="label-hidden";
  @track  terminationFeeDateVariant="label-hidden";
  @track recordId;
  @api contractNumber;
  @api accountId;
  currentPayOffView = null;
  @track dateForTerminationFee;
  currentPageReference = null; 
  urlStateParameters = null;
  submitButtonDisabled = true;

  minDate;
  maxDate;

  get payoffreasonoptions() {
    return [
      { label:tradingIn, value:tradingIn },
      { label:alternateFinancing, value:alternateFinancing },
      { label:sellingTheEquipment, value:sellingTheEquipment },
      { label:insuranceClaim, value:insuranceClaim },
      { label:earlyPayout, value:earlyPayout },
      { label:other, value:other }
    ];
  }

  connectedCallback() {
    loadStyle(this, gC_Ca_Css + "/payOff.css");
    this.mobileNumberVariant="label-hidden";
    this.getCurrentUserCountryDetails();
    this.getCurrentUserAndContactData();
    this.setMinAndMaxDateForCalendarInput();

  }

  @wire(CurrentPageReference)
  getStateParameters(currentPageReference) {
    if (currentPageReference) {
      this.urlStateParameters = currentPageReference.state;
      this.setParametersBasedOnUrl();
    }
  }

  setParametersBasedOnUrl() {
    this.recordId = this.urlStateParameters.contractId || null;
  }

  onDateChange(event) {
    this.goodThroughDate = event.target.value;
    //this.payoffgoodthroughdateVariant="";
    this.template.querySelector('.labelForDate').classList.remove('labelVisibility');
    this.validateFields(); 
  }
  onTerminationFeeDateChange(event) {
    this.dateForTerminationFee = event.target.value;
    //this.payoffgoodthroughdateVariant="";
    this.template.querySelector('.labelForTerminationDate').classList.remove('labelVisibility');
    this.validateFields(); 
  }
  payOffReasonChange(event) {
    this.payOffReason = event.detail.value;
    //this.payoffreasonVariant ="";
    this.template.querySelector('.labelForReason').classList.remove('labelVisibility');
    this.validateFields(); 
  }
  contactNameChange(event) {
    this.contactNameValue = event.target.value;
    this.validateFields();
  }
  handleEmailChange(event){
    this.contEmail = event.target.value;
    this.validateFields();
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
    this.validateFields();
  }

  itemsPhoneValueChange(event){
      this.mobilePhone="";
      var itemName = event.target.name;
      var itemvalue = event.target.value;
      if (itemvalue != null && itemvalue != "" && itemvalue != "undefined") {
        this.mobileNumberVariant ="label-hidden";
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
    this.validateFields();
  
  }

  get payoffdate_placeholder() {
    return "* ".concat(payoffgoodthroughdate);
  }
  
  get preferedDateforQuotation_placeholder() {
    return "* ".concat(preferedDateforQuotation);
  }
   
  get estimatedDateForTerminationFee_placeholder() {
    return "* ".concat(estimatedDateForTerminationFee);
  }
  
  get payoffreason_placeholder() {
    return "* ".concat(payoffreason);
  }
  
  get code_placeholder() {
    return code;
  }

  get code_label() {
    return phone_label;
  }

  get mobileNumber_placeholder() {
    return mobileNumber;
  }

  get options() {
    return this.countryCodeList;
  }
  get isView2() {
  return this.currentPayOffView?.toLowerCase().replace(/\s+/g, '') === 'view2';
}

get isView3() {
  console.log("this.currentPayOffView here"+this.currentPayOffView);
  return this.currentPayOffView?.toLowerCase().replace(/\s+/g, '') === 'view3';
}
   getCurrentUserCountryDetails(){
    getCurrentUserCountrySettings({}).then((result) => {
     if (result?.GC_PayOffView__c) {
        this.currentPayOffView = result.GC_PayOffView__c.trim();
        console.log("this.currentPayOffView"+this.currentPayOffView);
      }
    })
    .catch((error) => {
      console.log("Error in GC_PayoffRequestController CountrySettings"+ error);
    })
  }
  getCurrentUserAndContactData(){
    getCurrentUserAndContactDetail({}).then((result) => {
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
          this.mobileNumberVariant="label-hidden";

          setTimeout(() => {
            const el = this.template.querySelector('.margin_top_input_custom');
            if (el) {
              el.classList.remove('margin_top_custom_without_value');
              el.classList.add('margin_top_custom_with_value');
            }
          }, 0);
          this.enableInfo = false;
          this.isMobileNumSet = true;
          this.setPhoneFlagInParentAttribute();
        }else { 
          setTimeout(() => {
            const el = this.template.querySelector('.margin_top_input_custom');
            if (el) {
              el.classList.remove('margin_top_custom_with_value');
              el.classList.add('margin_top_custom_without_value');
            }
          }, 0);
          this.completeMobileNumber = completeMobileNumber;
          this.mobileNumberVariant="label-hidden";
          this.enableInfo = true;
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
        // End newly added to get county code list 
      }
    })
    .catch((error) => {
      console.log("Error in GC_PayoffRequestController "+ error);
    })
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
          }
          else{
            let searchCmp = this.template.querySelector(".check_valid");
            searchCmp.setCustomValidity("");
            searchCmp.reportValidity();
            this.isMobileNumSet = true;
            this.setPhoneFlagInParentAttribute();   
          }
        }else{
          let searchCmp = this.template.querySelector(".check_valid");
          searchCmp.setCustomValidity(errorMobileNumberMessageOnManagePaymentMandates);
          searchCmp.reportValidity();
          this.isMobileNumSet = false;
        }
        event.target.reportValidity();
      }
    }else{
      // because the code will flow to else only when phone input is undefined.
      this.isMobileNumSet = true;
      this.setPhoneFlagInParentAttribute(); 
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

  handleClick(event) {
    this.clickedButtonLabel = event.target.label;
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
    var currentDate = new Date();
    var formattedCurrentDate = this.formatDate(currentDate);
    var checkGoodThroughDate = new Date(this.goodThroughDate.replace(/-/g, '\/'));
    console.log("checkGoodThroughDate",checkGoodThroughDate);
    var formattedGoodThroughDate = this.formatDate(checkGoodThroughDate);
    console.log("formattedGoodThroughDate",formattedGoodThroughDate);
    var isInValidDate = this.isMoreThan30DaysAfter(checkGoodThroughDate);
    console.log('isInValidDate::',isInValidDate);
    if(this.goodThroughDate == null || this.goodThroughDate == 'undefined'){
      this.showErrorToast(valueRequired);
    }
    if((checkGoodThroughDate < currentDate && formattedGoodThroughDate !== formattedCurrentDate) || isInValidDate){
        this.showErrorToast(payoffgoodthroughdateRange);
      }
    // Additional View 3 validation
    if (this.isView3) {
      const checkTerminationDate = new Date(this.dateForTerminationFee?.replace(/-/g, '/'));
      const formattedTerminationDate = this.formatDate(checkTerminationDate);
      //const isInvalidTermination = this.isMoreThan30DaysAfter(checkTerminationDate);

      if ((checkTerminationDate < currentDate && formattedTerminationDate !== formattedCurrentDate)) {
        this.showErrorToast(this.labels.buyoutDateMustBeGrater);
        return;
      }
    }

        if((allTextInputValid && allComboboxValid) && this.goodThroughDate!=null  && this.payOffReason!= null){
          this.submitModificationRequest();
        }
  }
  formatDate(inputDate) {
    let date, month, year;
    date = inputDate.getDate();
    month = inputDate.getMonth() + 1;
    year = inputDate.getFullYear();

    date = date
      .toString()
      .padStart(2, '0');

    month = month
      .toString()
      .padStart(2, '0');

    return `${date}/${month}/${year}`;
  }

  isMoreThan30DaysAfter(date) {
    //                   days  hours min  sec  ms
    const thirtyDaysInMs = 30 * 24 * 60 * 60 * 1000;
    const timestampThirtyDaysAgo = new Date().getTime() + thirtyDaysInMs;
  
    if ( date > timestampThirtyDaysAgo) {
      return true;
    } else {
      return false;
    }
  }

  showErrorToast(message) {
    const evt = new ShowToastEvent({
      message: message,
      variant: "error",
      mode: "sticky"//"pester"
    });
    this.dispatchEvent(evt);
  }

  showSuccessToast(message) {
    const evt = new ShowToastEvent({
      message: message,
      variant: "success",
      mode: "pester"
    });
    this.dispatchEvent(evt);
  }

  submitModificationRequest() {

    //adding dailing code
    let dialingCode = "";
    if (this.selectedCountryCode) {
        // Extract the part between "(" and ")"
        const match = this.selectedCountryCode.match(/\(([^)]+)\)/);
        if (match && match[1]) {
            dialingCode = match[1]; // This will be "+1", "+44", etc.
        }
    }
  ////adding dailing code complete
    var payOffRequestDetails = { 
      payoffgoodthroughdate: this.goodThroughDate,
      payoffReason: this.payOffReason,        
      contactName: this.contactNameValue,        
      mobileCode: this.selectedCountryCode,        
      contactNumber: dialingCode +' '  + this.completeMobileNumber,      //added dialing code to the mobile number  
      contactEmail: this.contEmail,
      accountId:this.accountId,
      contractNumber:this.contractNumber
    };
      // Add extra field if in View 3
  if (this.isView3) {
    payOffRequestDetails.dateForTerminationFee = this.dateForTerminationFee;
  }
    var contractIds=[];
    contractIds.push(this.recordId);
    var payOffRequestDetailsDataMap = JSON.stringify(payOffRequestDetails);   
    payOffRequest({
      contractsIds: contractIds,     
      payOffRequestData: payOffRequestDetailsDataMap        
    })        
    .then((result) => {
        if(result.includes('Case Created Successfully')){ 

        this.showSuccessToast(caseCreated);
       
        this.spinnerRunning = false;
        this.goodThroughDate = '';
        this.dateForTerminationFee = '';
        this.payOffReason = '';
        this.contactNameValue = '';
        this.completeMobileNumber = '';
        this.contEmail = '';
        
        this.selectedCountryCode = this.mobileCountryCode; // Reset to default country code
        
       
        this.template.querySelector('.margin_top_input_custom').classList.remove('margin_top_custom_with_value');
        this.template.querySelector('.margin_top_input_custom').classList.add('margin_top_custom_without_value');
        
        
        this.submitButtonDisabled = true;
        this.isMobileNumSet = false;
        
      
        this.template.querySelector('.labelForDate').classList.add('labelVisibility');
        this.template.querySelector('.labelForTerminationDate').classList.add('labelVisibility');
        this.template.querySelector('.labelForReason').classList.add('labelVisibility');
        
       
        this.setPhoneFlagInParentAttribute();
      
        };
    })        
    .catch((error) => {        
      console.log("Error in Request "+error);
    });  
  }

  setMinAndMaxDateForCalendarInput() {
    const today = new Date();
    const thirtyDaysLater = new Date();
    thirtyDaysLater.setDate(today.getDate()+30);
    this.minDate = today.toISOString().split('T')[0];
    this.maxDate = thirtyDaysLater.toISOString().split('T')[0];
  }
  
  validateFields() {
    const allFieldsValid = [
      this.goodThroughDate, 
      this.payOffReason, 
      this.contactNameValue,
      this.completeMobileNumber,
      this.contEmail
    ];
    // For View 3, also validate termination fee date
  if (this.isView3) {
    allFieldsValid.push(this.dateForTerminationFee);
  }

  const allValid = allFieldsValid.every(val => val && val.trim() !== '');
    
    this.submitButtonDisabled = !allValid;
  }
}