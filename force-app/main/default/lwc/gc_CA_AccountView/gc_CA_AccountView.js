import { LightningElement,api, track,wire } from 'lwc';
import {
    getRecord,
    getFieldValue
} from 'lightning/uiRecordApi';
import ACCOUNT_OBJECT from '@salesforce/schema/Account';
import NAME_FIELD from '@salesforce/schema/Account.Name';
import CURRENT_BAL_FIELD from '@salesforce/schema/Account.Outstanding_Balance__c';
import AVAILABLE_CREDIT_FIELD from '@salesforce/schema/Account.Aggregate_Available_Credit_TSYS__c';//Available_Credit_Comm_Acct__c chnage to Aggregate_Available_Credit_TSYS__c
import CREDIT_LIMIT_FIELD from '@salesforce/schema/Account.Credit_Limit__c';
import MIN_PAYMENT_FIELD from '@salesforce/schema/Account.Minimum_Payment_Due__c';
import PAYMENT_DUE_FIELD from '@salesforce/schema/Account.Minimum_Payment_Date__c';
import CurrencyIsoCode  from '@salesforce/schema/Account.CurrencyIsoCode';
import ProductType from '@salesforce/schema/Account.Product_Type_TSYS__c';

import PAST_DUE_FIELD from '@salesforce/schema/Account.Past_Due_TSYS__c';
import DIRECT_DEBIT_FIELD from '@salesforce/schema/Account.Direct_Debit__c';
import SOURCE_FIELD from '@salesforce/schema/Account.SOURCE__c';
import AGG_OUTSTANDING_BAL_FIELD from '@salesforce/schema/Account.Outstanding_Balance_CAFI_TSYS__c';

//import ACC_NUMBBER_FIELD from '@salesforce/schema/Account.Comm_Acct_Num__c';

import payNowBtn from '@salesforce/label/c.GC_CA_Pay_Now';
import pastDueAmount from '@salesforce/label/c.Past_Due_Amount';
import currentBalance from '@salesforce/label/c.GC_CA_CurrentBalance';
import availableCredit from '@salesforce/label/c.GC_CA_AvailableCredit';
import creditLimit from '@salesforce/label/c.GC_CA_CreditLimit';
import minimumPayment from '@salesforce/label/c.GC_CA_MinimumPayment';
import paymentDueDate from '@salesforce/label/c.GC_CA_Payment_Due_Date';
import GC_CA_PaymentOptions from '@salesforce/label/c.GC_CA_PaymentOptions';

//Kevin Added 51540
import GC_CA_Account_Name from '@salesforce/label/c.GC_CA_Account_Name';
import GC_CA_CurrentCreditLimit from '@salesforce/label/c.GC_CA_CurrentCreditLimit';
import GC_CA_AuthorizeRequest from '@salesforce/label/c.GC_CA_AuthorizeRequest';
import GC_CA_NewCreditLimit from '@salesforce/label/c.GC_CA_NewCreditLimit';
import GC_CA_PleaseDescribeOther from '@salesforce/label/c.GC_CA_PleaseDescribeOther';
import GC_CA_Close from '@salesforce/label/c.GC_CA_Close';
import GC_CA_Request_Submitted from '@salesforce/label/c.GC_CA_Request_Submitted';
import GC_CA_Processing  from '@salesforce/label/c.GC_CA_Processing'; 
import GC_CA_Decision from '@salesforce/label/c.GC_CA_Decision';
import GC_POS_Void_Success from '@salesforce/label/c.GC_POS_Void_Success';
import GC_CA_Case_Created from '@salesforce/label/c.GC_CA_Case_Created';
import GC_CA_ErrorTitle from '@salesforce/label/c.GC_CA_ErrorTitle';
import GC_CA_ErrorMsg from '@salesforce/label/c.GC_CA_ErrorMsg';
import GC_CVA_Processing_Error from '@salesforce/label/c.GC_CVA_Processing_Error';
import GC_CA_CharactersRemaining from '@salesforce/label/c.GC_CA_CharactersRemaining';
import GC_CA_IncreaseRequested from '@salesforce/label/c.GC_CA_IncreaseRequested';
import GC_CA_MaxCharacters from '@salesforce/label/c.GC_CA_MaxCharacters';
import GC_CA_PleaseCompleteField from '@salesforce/label/c.GC_CA_PleaseCompleteField';

import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import {NavigationMixin} from 'lightning/navigation';

import CATCARD from "@salesforce/resourceUrl/GC_CA_CatCardPromotionalImage";  // Added for Auto Pay Enrolled Flag indicator - 16042
import ACCOUNTSUMMARYICONS from "@salesforce/resourceUrl/AccountSummaryIcons"; // Added for Auto Pay Enrolled Flag indicator - 16042
import past_due from "@salesforce/label/c.GC_CA_PastDue"; // Added for Auto Pay Enrolled Flag indicator - 16042
import auto_pay_enrolled from "@salesforce/label/c.GC_CA_Auto_Pay_Enrolled"; // Added for Auto Pay Enrolled Flag indicator - 16042
import manage_auto_pay from "@salesforce/label/c.GC_CA_Enroll_Auto_Pay"; // Added for Auto Pay Enrolled Flag indicator - 16042
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import CASE_OBJECT from '@salesforce/schema/Case';
import REASON_FOR_INCREASE_FIELD from '@salesforce/schema/Case.Reason_For_Increase__c';
// START: Added for Creadit Limit Increase - 20760
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getCountryData from "@salesforce/apex/GC_PaymentOptionsController.getCountrySettings";
// import createCreaditApp from '@salesforce/apex/GC_CA_CreditLimitIncreases.CreateCreditApp';
import createCase from '@salesforce/apex/GC_CA_CreditLimitIncreases.CreateCase';
import getCaseDetails from '@salesforce/apex/GC_CA_CreditLimitIncreases.getCaseDetails';
import DEALER_NAME_FIELD from '@salesforce/schema/Account.Dealer_Name__c';
import DEALER_CODE_DEL_FIELD from '@salesforce/schema/Account.Dealer_Code_del__c';
import Id from '@salesforce/user/Id';
import userEmail from '@salesforce/schema/User.Email';
import userContactId from '@salesforce/schema/User.ContactId';
import userContactEmail from '@salesforce/schema/User.Contact.Email';
import userCountry from '@salesforce/schema/User.Portal_Country__c';
import REQUEST_AN_INCREASE from "@salesforce/label/c.GC_CA_Request_an_Increase";
import REQUESTED_INCREASE_AMOUNT from "@salesforce/label/c.GC_CA_Requested_Increase_Amount";
import REASON_FOR_INCREASE from "@salesforce/label/c.GC_CA_Reason_for_Increase";
import CANCEL from "@salesforce/label/c.GC_CA_Cancel";
import SUBMIT from "@salesforce/label/c.GC_CA_Submit";
import VALIDATION_MESSAGE from "@salesforce/label/c.GC_CA_Validation_Message";
import GC_CA_AccountsLabel from "@salesforce/label/c.GC_CA_AccountsLabel";
// END: Added for Creadit Limit Increase - 20760
//Us-63071 starts
import CurrentbalanceTooltipContent from "@salesforce/label/c.GC_CA_CurrentbalanceTooltipContent";
import gettooltipDisplay from "@salesforce/apex/GC_CA_AccountSummaryCatCardController.showToolTip";//Us- 63071 ends

const fields =[NAME_FIELD,CURRENT_BAL_FIELD,AVAILABLE_CREDIT_FIELD,CREDIT_LIMIT_FIELD,MIN_PAYMENT_FIELD,PAYMENT_DUE_FIELD,CurrencyIsoCode,ProductType,DIRECT_DEBIT_FIELD,PAST_DUE_FIELD,DEALER_NAME_FIELD,DEALER_CODE_DEL_FIELD,AGG_OUTSTANDING_BAL_FIELD,SOURCE_FIELD];// Added 2 fields for Auto Pay Enrolled Flag indicator - 16042
export default class Gc_CA_AccountView extends NavigationMixin(LightningElement) {
    passDueicon=CATCARD + "/passDueIconImage.png"; // Added for Auto Pay Enrolled Flag indicator - 16042
    autoPayicon=CATCARD + "/autopayIconImage.png"; // Added for Auto Pay Enrolled Flag indicator - 16042
    manageAutoPayIcon = ACCOUNTSUMMARYICONS + "/AutopayEnrollnow.png"; // Added for Auto Pay Enrolled Flag indicator - 16042
    @api recordId;
    @api cardNumber;
    @track isloading=true;
    @track record;
    accountObject = ACCOUNT_OBJECT;
    label = {GC_CA_AccountsLabel, 
      GC_CA_PaymentOptions, 
      payNowBtn, 
      currentBalance, 
      availableCredit,
      creditLimit,
      minimumPayment, 
      paymentDueDate, 
      past_due, 
      auto_pay_enrolled, 
      manage_auto_pay, 
      REQUEST_AN_INCREASE, 
      REQUESTED_INCREASE_AMOUNT, 
      REASON_FOR_INCREASE, 
      CANCEL, 
      SUBMIT,
      VALIDATION_MESSAGE,
      GC_CA_Account_Name,
      GC_CA_CurrentCreditLimit,
      GC_CA_AuthorizeRequest,
      GC_CA_NewCreditLimit,
      GC_CA_PleaseDescribeOther,
      GC_CA_Close,
      GC_CA_Request_Submitted,
      GC_CA_Processing,
      GC_CA_Decision,
      GC_CVA_Processing_Error,
      GC_CA_ErrorTitle,
      GC_CA_CharactersRemaining,
      GC_CA_IncreaseRequested,
      GC_CA_MaxCharacters,
      CurrentbalanceTooltipContent//63071
    }
    
    @track accNum;
    @track accId;
    @track makePaymentLabel='GC_CA_MakePayment';
    @track makePaymentPage='gc-ca-makepayment';
    @track paymentOptionsPage= 'gc-ca-paymentoptions';
    @track showLabelPaymentOptions = "GC_CA_PaymentOptions";

    @track productTypeCheck= false;
    @track pastDueCheck = false;  // Added for Auto Pay Enrolled Flag indicator - 16042
    @track autoPayEnrolledCheck = false;  // Added for Auto Pay Enrolled Flag indicator - 16042
    @track manageAutoPayCheck = false;  // Added for Auto Pay Enrolled Flag indicator - 16042
    
    @api productTypeValue;
    @api pastDueValue; // Added for Auto Pay Enrolled Flag indicator - 16042
    @api directDebitValue; // Added for Auto Pay Enrolled Flag indicator - 16042
    manageAutoPayPage = "gc-autopay-ccasummary"; // Added for Auto Pay Enrolled Flag indicator - 16042
    
    // START: Added for Creadit Limit Increase - 20760
    @track enableCreditLimitIncrease = false;
    @track showLink = false;
    inputRequestedIncreaseAmount;
    inputReasonforIncrease;
    isShowModal = false;
    userId = Id;
    currentUserContactId;
    currentUserContactEmail;
    currentUserEmailId;
    userCountryValue;
    isNewView = false;
    disableAutoPayView = true;
    reasonForIncrease;
    options;
    disableBtn=true;
    consentCheckbox=false;
    otherDetails;
    infoScreenVis=false;
    infoScreenError=false;
    enableRequestForIncrease=true;
    caseRequestedDate;
    //Kevin 36849
    currentDate= new Date().toLocaleDateString("en-US");
    autoIndicatorView ="";
    paymentOptionButton = false;
    makePaymentButton=false;
    isManageAutoPaydisabled = false;
    @track requiredRequestedIncreaseAmount = false;
    @track requiredReasonForIncrease = false;
    remainingChar = GC_CA_MaxCharacters;
     /**start us:63071 */
  showTooltip = false;
  @track accountViewTooltip=false
  /** end us:63071 */
   isFISVview = false;
    error;
    @wire(getRecord, { recordId: Id, fields: [userEmail,userCountry,userContactId,userContactEmail]})
    userDetails({error, data}) {
        if (data) {
            this.currentUserEmailId = data.fields.Email.value;
            this.userCountryValue = data.fields.Portal_Country__c.value;
            this.currentUserContactId = data.fields.ContactId.value;
            this.currentUserContactEmail = data.fields.Contact.value.fields.Email.value;
        } else if (error) {
            this.error = error ;
        }
    }
    // END: Added for Creadit Limit Increase - 20760
    @wire(getObjectInfo, { objectApiName: CASE_OBJECT })
    objectInfo;
    @wire(getPicklistValues, {
      recordTypeId: '$objectInfo.data.defaultRecordTypeId',
      fieldApiName: REASON_FOR_INCREASE_FIELD
    })
    picklistResults({error, data}){
      if(data){
        this.options=data.values;
          // console.log('options::'+ JSON.stringify(this.options));
        this.error=undefined;
      }
      else if (error){
        this.options=undefined;
        
      }
    }

    @wire(getCaseDetails, { accId: '$recordId' }) 
    cases({data,error}) {
      //console.log('data:: '+data);
        if(data) {

          if(data !=null && data!=undefined && data!=''){

            this.caseRequestedDate=data;
            this.enableRequestForIncrease= false;
          }
          

        }
        else if(error){
          this.error=error;
        }
    }

    //'gc-validate-contract?catcard=true'; 
    /* Load Account.Name for custom rendering */
    @wire(getRecord, {
        recordId: '$recordId',
        fields: fields
    })
    wiredAccount({ error, data }) {
        if (data) {
            // console.log('Data in getrecord Account'+JSON.stringify(data));
            this.record = data;
            this.productTypeValue=data.fields.Product_Type_TSYS__c.value;
            // Start added code for Auto Pay Enrolled Flag indicator (for Statement) - 16042
            this.pastDueValue = data.fields.Past_Due_TSYS__c.value;
            this.directDebitValue = data.fields.Direct_Debit__c.value;
            this.isFISVview = data.fields.SOURCE__c.value.includes('FISV');

            if(this.productTypeValue=='Statement Bill')
            {
                this.pastDueCheck = false;
                this.autoPayEnrolledCheck = false;
                this.manageAutoPayCheck = false;
                // console.log('[#] Direct Debit Value: ' + this.directDebitValue + '\n'+'[#] Past Due Value: ' + this.pastDueValue );
                if(this.pastDueValue){
                    this.pastDueCheck = true;
                }else if(this.directDebitValue && !this.pastDueValue){
                    this.autoPayEnrolledCheck = true;
                }else if(!this.directDebitValue && !this.pastDueValue){
                    this.manageAutoPayCheck = true;
                }
            }
            // End added code for Auto Pay Enrolled Flag indicator (for Statement) - 16042
            if(this.productTypeValue=='Invoice Bill')
            {
                this.productTypeCheck=true;
            }
            this.isloading=false;
        } else if (error) {
            // console.log('Error in getrecord Account'+JSON.stringify(error));
            this.record = undefined;
            this.isloading=false;
        }
    }
    
    reasonForIncreaseChange(event) {
      this.reasonForIncrease = event.target.value;
    }

    get renderOptionalField() {
      return this.reasonForIncrease === 'Other' ? true : false;
    }
    get nameValue() {
        return this.record ? getFieldValue(this.record, NAME_FIELD) : '';
    }
    get currentBalValue() {
        return this.record ? getFieldValue(this.record, CURRENT_BAL_FIELD) : '';
    }
    get availableCreditValue() {
       return this.record ? getFieldValue(this.record, AVAILABLE_CREDIT_FIELD) : '';
    }
    get creditLimitValue() {
        return this.record ? getFieldValue(this.record, CREDIT_LIMIT_FIELD) : '';
     }
     get minPaymentValue() {
        return this.record ? getFieldValue(this.record, MIN_PAYMENT_FIELD) : '';
     }
     get paymentDueDateValue() {
        return this.record ? getFieldValue(this.record, PAYMENT_DUE_FIELD) : '';
     }
     get currencyIsocodeValue() {
       // return Currency ISO Code Field Value from Account
        return this.record ? getFieldValue(this.record, CurrencyIsoCode) : '';
     }
     get dealerNameValue() {
       // return Dealer_Name__c Field Value from Account
      return this.record ? getFieldValue(this.record, DEALER_NAME_FIELD) : '';
     }
     get dealerCodeDelValue() {
      // return Dealer_Code_del__c Field Value from Account
     return this.record ? getFieldValue(this.record, DEALER_CODE_DEL_FIELD) : '';
    }
    get sourceValue() {
      // return SOURCE__c Field Value from Account
     return this.record ? getFieldValue(this.record, SOURCE_FIELD) : '';
    }
    get aggOutstandingBalValue() {
      // return Outstanding_Balance_CAFI_TSYS__c Field Value from Account
     return this.record ? getFieldValue(this.record, AGG_OUTSTANDING_BAL_FIELD) : '';
    }

     connectedCallback(){
      this.checkCountySetting();
      this.getTooltipData();//63071
        loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
        loadStyle(this, gC_Ca_Css + '/userprofile.css');
     }
     
     //This will rederect to Make a Payment Page
     handlePayNowBtn(){
      this.parameters = this.getQueryParameters();
      if (this.parameters) {
         if (this.parameters.id) {
           this.accId = this.parameters.id;
          }
          if (this.parameters.accNo) {
            this.accNum = this.parameters.accNo;
          }
      }
      this[NavigationMixin.Navigate]({
          type: 'comm__namedPage',
          attributes: {
              pageName: this.makePaymentPage
          },
          state: {  
              'id': this.accId,
              'accNo': this.accNum,
              'show': this.makePaymentLabel
          }
      });
     }
     //Redirected to Payment Options Page
     handlePaymentOptions(){
        this.parameters = this.getQueryParameters();
        if (this.parameters) {
           if (this.parameters.id) {
             this.accId = this.parameters.id;
            }
            if (this.parameters.accNo) {
              this.accNum = this.parameters.accNo;
            }
        }
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                pageName: this.paymentOptionsPage
            },
            state: {  
                'id': this.accId,
                'accNo': this.accNum,
                'show': this.showLabelPaymentOptions
            }
        });
     }
     getQueryParameters() {
        var params = {};
        var search = location.search.substring(1);
     
        if (search) {
          params = JSON.parse(
            '{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}',
            (key, value) => {
              return key === "" ? value : decodeURIComponent(value);
            }
          );
        }
     
        return params;
      }
    // Start added code to navigate Mange Auto Pay Page - 16042
    redirectToManageAutoPayPage(event) {
        this[NavigationMixin.Navigate]({
          type: "comm__namedPage",
          attributes: {
            pageName: this.manageAutoPayPage
          },
           state: { show: 'GC_AutoPay_CCASummary' }
        });
      }
  // End added code to navigate Mange Auto Pay Page - 16042
  // START: Added for 'Request an Increase' story - 20760

  // This is in use to handle Modal
  handleRequestIncreaseModal(){
    this.count=0;
    this.inputRequestedIncreaseAmount=null;
    this.reasonForIncrease=null;
    this.consentCheckbox=false;
    this.otherDetails=null;
    this.disableBtn=true;
    this.otherDetails = '';
    this.remainingChar = GC_CA_MaxCharacters;
    if(this.isShowModal == false){
        this.isShowModal = true;
    }else if(this.isShowModal == true){
        this.isShowModal = false;
    }
  }
  validateInputs() {
    // console.log('validateinput::'+this.inputRequestedIncreaseAmount+ this.reasonForIncrease+ this.consentCheckbox+ this.otherDetails )
    if( ((this.inputRequestedIncreaseAmount!='' && this.inputRequestedIncreaseAmount!=null && this.inputRequestedIncreaseAmount!=undefined) && (this.reasonForIncrease!='' && this.reasonForIncrease!=null && this.reasonForIncrease!=undefined) && this.consentCheckbox==true ) && (this.reasonForIncrease !=='Other' || (this.reasonForIncrease ==='Other' && (this.otherDetails!='' && this.otherDetails!=null && this.otherDetails!=undefined) ) ) ){
      this.disableBtn=false;
    }
    else this.disableBtn=true;
  }
  // This is in use to handle user input for Requested Increase Amount 
  handleRequestedIncreaseAmount(event){
    
      this.inputRequestedIncreaseAmount =event.target.value;
      this.validateInputs();
    
  }
    currencyFormat(num) {
    return num.toFixed(2).replace(/(\d)(?=(\d{3})+(?!\d))/g, "$1,");
  }

  removeCurrencyCodeFromOtherAmount(event) {
    this.inputRequestedIncreaseAmount = event.target.value;
    this.inputRequestedIncreaseAmount = this.inputRequestedIncreaseAmount.replace(
      this.currencyIsocodeValue,
      ""
    );
  }

  removeCharFromOtherAmount(event) {
    this.inputRequestedIncreaseAmount = event.target.value;
    this.inputRequestedIncreaseAmount=this.inputRequestedIncreaseAmount.replace(/\,/g,'');
     this.validateInputs();
      let amount = this.inputRequestedIncreaseAmount;
      let lastChar = amount.slice(-1);
      let checkDot=lastChar.indexOf('.') !== -1?true:false;
        if (!isFinite(lastChar) && !checkDot) {
        
          this.other_amount_value = amount.slice(0,-1);
          this.template.querySelector("[data-entry]").value = amount.slice(0,-1);

        } else {
         
          this.inputRequestedIncreaseAmount=amount;
        }    
        
  }

  getOtherAmountValue(event) {
    this.inputRequestedIncreaseAmount = event.target.value;
      this.inputRequestedIncreaseAmount=this.inputRequestedIncreaseAmount.trim();
      if(this.inputRequestedIncreaseAmount!=undefined && this.inputRequestedIncreaseAmount!=null && this.inputRequestedIncreaseAmount!=""){
      this.inputRequestedIncreaseAmount=this.inputRequestedIncreaseAmount.replace(/\,/g,'');
      
     
      var converted=this.inputRequestedIncreaseAmount.toString();
      converted=converted.trim();
      var amountValue=this.currencyIsocodeValue+" "+this.currencyFormat(parseFloat(converted));
     
      if(isNaN(converted)){
        this.inputRequestedIncreaseAmount ==this.currencyIsocodeValue+" "+this.currencyFormat(parseFloat("0"));
      }
      else{
      this.inputRequestedIncreaseAmount =amountValue;
      }
  } 
  }
  
  // This is in use to handle user input for Reason for Increase
  handleReasonforIncrease(event){
    this.reasonForIncrease =event.target.value;
    // console.log('reasonForIncrease value >>' + this.reasonForIncrease);
    this.validateInputs();
  }

  handleOtherDetails(event){
    this.otherDetails = event.target.value;
    let max=GC_CA_MaxCharacters;
    this.remainingChar= max-this.otherDetails.length;

    var inputCmp = this.template.querySelector(".customVal1");
    if (this.otherDetails==undefined || this.otherDetails==null || this.otherDetails=='') {
      inputCmp.setCustomValidity(GC_CA_PleaseCompleteField);
    }else {
      inputCmp.setCustomValidity(''); // if there was a custom error before, reset it
    }
    inputCmp.reportValidity();

    this.validateInputs();
  }
  handleConsentCheckbox(event){
    this.consentCheckbox =event.target.checked;
    var inputCmp = this.template.querySelector(".customVal");
    if (this.consentCheckbox === false) {
      inputCmp.setCustomValidity(GC_CA_PleaseCompleteField);
    }else {
      inputCmp.setCustomValidity(''); // if there was a custom error before, reset it
    }
    inputCmp.reportValidity(); 
    this.validateInputs();
  }
  handleInformationScreenClose(){
    this.infoScreenVis =false;
    this.isShowModal = false;
    this.infoScreenError=false;
    this.otherDetails = '';
    this.remainingChar = GC_CA_MaxCharacters;
  }
  handleSubmit(event){
    this.count=0;
    this.disableBtn=true;
    if(this.reasonForIncrease == 'Other'){
      this.inputReasonforIncrease = this.otherDetails;
    }else{
      this.inputReasonforIncrease = this.reasonForIncrease;
    }
   // console.log('this.inputReasonforIncrease>>' + this.inputReasonforIncrease);
    
    this.handleCreateCase();
  }

    // This is in use to create case
    handleCreateCase(){
        createCase({
        customerName: this.recordId,
        countryCode: this.userCountryValue,
        increaseReason: this.inputReasonforIncrease,
        contactId: this.currentUserContactId,
        contactEmail: this.currentUserContactEmail,
        dealerCode: this.dealerCodeDelValue,
        requestedAmount: this.inputRequestedIncreaseAmount
        }).then(result => {
          //  console.log('[#] result: ' + JSON.stringify(result));
          if(result == 'Success'){
            this.infoScreenVis=true;
            this.infoScreenError=false;
            this.enableRequestForIncrease=false;
            this.caseRequestedDate=this.currentDate;
          }else{
            this.infoScreenVis=false;
            this.infoScreenError=true;
            this.errors = error;
          }

        })
        
        .catch(error => {
          //console.log("Error in Create Case for Credit Limit Increases");
          this.infoScreenVis=false;
          this.infoScreenError=true;
          this.errors = error;
       });
    }

  // This is in use to get Flag setting from Country Object
  checkCountySetting(){
    getCountryData({
      countryName : this.userCountryValue
    }).then(result => {
      this.enableCreditLimitIncrease = result.GC_Enable_CreditLimitIncrease__c;
      this.isNewView = result.New_Cat_Card_Summary_View__c; 
      this.disableAutoPayView = result.Disable_Auto_Pay_Icons__c;
      this.isManageAutoPaydisabled = result.Disable_Manage_Pay__c;
      //Kevin 36849
      this.autoIndicatorView = result.Auto_Pay_Indicator_View__c;    
      this.paymentOptionButton = result.CatCard_Enable_PaymentOptions__c;
      this.makePaymentButton=result.CatCard_Enable_MakeAPayment__c;
    })
    .catch(error => {
      //console.log("Error in get Country Data for Credit Limit Increases");
      this.errors = error;
    });



  }
  // END: Added for 'Request an Increase' story - 20760
  /**start us:63071 */
  getTooltipData(){
       gettooltipDisplay({  })
       .then((result) => {
         if (result != undefined && result != null) {
            this.accountViewTooltip=result;
           
         }
         this.isloading = false;
       })
       .catch((error) => {
         //console.log("In tooltipaccounts");
         //console.log(error);
         this.isloading = false;
       });
   }
  mouseActionOnIcon(){
        this.toggleToolTip();
  }
toggleToolTip(){
  if(this.showTooltip){
      this.showTooltip = false;
  } else{
      this.showTooltip = true;
  }
}
 /**end us:63071 */

  
}