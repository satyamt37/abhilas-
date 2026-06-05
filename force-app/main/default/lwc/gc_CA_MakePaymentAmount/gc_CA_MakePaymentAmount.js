import { LightningElement, api, track } from "lwc";

import minimum_amount from "@salesforce/label/c.GC_CA_MinimumAmount";
import last_statement_balance from "@salesforce/label/c.GC_CA_LastStatementBalance";
import current_balance from "@salesforce/label/c.GC_CA_CurrentBalanace";
import past_payment_amount from "@salesforce/label/c.GC_CA_PastDueAmount";
import enter_valid_amount from "@salesforce/label/c.GC_CA_EnterValidAmountMessage";
import errorTitle from "@salesforce/label/c.GC_CA_ErrorTitle"; 
import other_amount from "@salesforce/label/c.GC_CA_OtherAmount";
import payment_amount from "@salesforce/label/c.GC_CA_PaymentAmount";
import authorization_financial_service from "@salesforce/label/c.GC_CA_AuthorizeFinancialService";
import submit_payment from "@salesforce/label/c.GC_CA_SubmitPayment";
import submitPayment from "@salesforce/apex/GC_CA_MakePayment.makePayment";
import makeapayment from "@salesforce/resourceUrl/GC_CA_CSS";
import account_not_selected from "@salesforce/label/c.GC_CA_Account_Not_Selected";
import makePaymentDateValidationMessage from "@salesforce/label/c.GC_CA_MakePaymentDateValidationMessage";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { loadStyle } from "lightning/platformResourceLoader";

//Payment Confirmation Modal additions
import GC_RR_PaymentConfirmationTitle from "@salesforce/label/c.GC_RR_PaymentConfirmationTitle";
import GC_RR_PaymentConfirmationBody from "@salesforce/label/c.GC_RR_PaymentConfirmationBody";
import GC_RR_PaymentConfirmationAmount from "@salesforce/label/c.GC_RR_PaymentConfirmationAmount";
import GC_RR_PaymentConfirmationNumber from "@salesforce/label/c.GC_RR_PaymentConfirmationNumber";
import Close from "@salesforce/label/c.close";
//us-63071 starts
import CurrentbalanceTooltipContent from "@salesforce/label/c.GC_CA_CurrentbalanceTooltipContent";
import gettooltipDisplay from "@salesforce/apex/GC_CA_AccountSummaryCatCardController.showMakePaymentToolTip";
//us-63071 ends

export default class Gc_CA_MakePaymentAmount extends LightningElement {
  makePaymentLables = {
    minimum_amount,
    last_statement_balance,
    current_balance,
    other_amount,
    payment_amount,
    authorization_financial_service,
    submit_payment,
    past_payment_amount,
    GC_RR_PaymentConfirmationTitle,
    GC_RR_PaymentConfirmationBody,
    GC_RR_PaymentConfirmationAmount,
    GC_RR_PaymentConfirmationNumber,
    Close,
    CurrentbalanceTooltipContent//63071
  };
  @track value = "";
  @api accountData;
  @track radioGroupLits = [];
  @track radioSelectedAmount = 0;
  @track other_amount_value;
  @track isOtherAmountSelect = true;
  @api payAccountNumber;
  @api payAccountDetails;
  @api paymentSelectedDate;
  @track isSpinner=false;
  @track accSource;
  @api title;
  @track showConfirmModal = false;

  @track confirmationNumber = '';
  @track paymentAmount = 0;
  keyCodeValue;
   /**start us:63071 */
   showTooltip = false;
   @track makePaymentTooltip=false
   /**End us:63071 */
  connectedCallback() {
   // console.log("In gc_CA_MakePaymentAmount");
   this.getTooltipData();//63071
    loadStyle(this, makeapayment + "/makeapayment.css");
    loadStyle(this, makeapayment + '/userprofile.css');
    if (this.accountData) {
      var accData = this.accountData;
      if (accData.Past_Due_Total__c && accData.Past_Due_Total__c > 0) {
        var temp =
          " (" +
          accData.CurrencyIsoCode +
          " " +
          this.currencyFormat(accData.Past_Due_Total__c) +
          ")";
        temp = past_payment_amount.concat(temp);
        this.radioGroupLits.push({ label: temp, value: past_payment_amount });
      }
      if (
        accData.Minimum_Payment_Due__c &&
        accData.Minimum_Payment_Due__c > 0
      ) {
        var temp =
          " (" +
          accData.CurrencyIsoCode +
          " " +
          this.currencyFormat(accData.Minimum_Payment_Due__c) +
          ")";
        temp = minimum_amount.concat(temp);
        this.radioGroupLits.push({ label: temp, value: minimum_amount });
      }
      if (accData.Previous_Balance__c && accData.Previous_Balance__c > 0) {
        var temp =
          " (" +
          accData.CurrencyIsoCode +
          " " +
          this.currencyFormat(accData.Previous_Balance__c) +
          ")";
        temp = last_statement_balance.concat(temp);
        this.radioGroupLits.push({
          label: temp,
          value: last_statement_balance
        });
      }

      if (
        accData.Outstanding_Balance__c &&
        accData.Outstanding_Balance__c > 0
      ) {
        var temp =
          " (" +
          accData.CurrencyIsoCode +
          " " +
          this.currencyFormat(accData.Outstanding_Balance__c) +
          ")";
        temp = current_balance.concat(temp);
        this.radioGroupLits.push({ label: temp, value: current_balance });
      }
      this.radioGroupLits.push({ label: other_amount, value: other_amount });
      this.value = this.radioGroupLits[0].value;
      this.getRadioButtonValue(this.value);
    }
    
  }
  checkedRadio(event) {
    var selected = event.target.value;
    this.value=selected;
    //console.log("Selected Radio " + selected);
    this.getRadioButtonValue(selected);
  }

  getRadioButtonValue(selected) {
    var accData = this.accountData;
    if (selected == other_amount) {
      //console.log("other_amount" + selected);
      this.radioSelectedAmount = this.other_amount_value;
      this.isOtherAmountSelect = false;
    }
    if (selected == past_payment_amount) {
      //console.log("past_payment_amount" + selected);
      this.radioSelectedAmount = accData.Past_Due_Total__c;
      this.isOtherAmountSelect = true;
      this.other_amount_value = "";
    }
    if (selected == minimum_amount) {
      //console.log("minimum_amount" + selected);
      this.radioSelectedAmount = accData.Minimum_Payment_Due__c;
      this.isOtherAmountSelect = true;
      this.other_amount_value = "";
    }
    if (selected == last_statement_balance) {
      //console.log("last_statement_balance" + selected);
      this.radioSelectedAmount = accData.Previous_Balance__c;
      this.isOtherAmountSelect = true;
      this.other_amount_value = "";
    }
    if (selected == current_balance) {
     // console.log("current_balance" + selected);
      this.radioSelectedAmount = accData.Outstanding_Balance__c;
      this.isOtherAmountSelect = true;
      this.other_amount_value = "";
    }
    //console.log("this.radioSelectedAmount" + this.radioSelectedAmount);
  }

  getOtherAmountValue(event) {
    var accData=this.accountData;
    //console.log("In getOtherAmountValue");
    this.other_amount_value = event.target.value;
    //console.log(">"+this.other_amount_value);
    //console.log(">"+typeof this.other_amount_value);
    if (this.value == other_amount) {
      this.other_amount_value=this.other_amount_value.trim();
      if(this.other_amount_value!=undefined && this.other_amount_value!=null && this.other_amount_value!=""){
      this.other_amount_value=this.other_amount_value.replace(/\,/g,'');
      this.radioSelectedAmount = this.other_amount_value;
     
      var converted=this.other_amount_value.toString();
      converted=converted.trim();
      var amountValue=accData.CurrencyIsoCode+" "+this.currencyFormat(parseFloat(converted));
     
      if(isNaN(converted)){
        this.other_amount_value =accData.CurrencyIsoCode+" "+this.currencyFormat(parseFloat("0"));
        this.radioSelectedAmount=0;
      }
      else{
      this.other_amount_value =amountValue;
    }

    }
  }
  }
  currencyFormat(num) {
    return num.toFixed(2).replace(/(\d)(?=(\d{3})+(?!\d))/g, "$1,");
  }

  removeCurrencyCodeFromOtherAmount(event) {
    var accData = this.accountData;
    this.other_amount_value = event.target.value;
    this.other_amount_value = this.other_amount_value.replace(
      accData.CurrencyIsoCode,
      ""
    );
  }

  removeCharFromOtherAmount(event) {
    this.other_amount_value = event.target.value;
    this.other_amount_value=this.other_amount_value.replace(/\,/g,'');
     
      let amount = this.other_amount_value;
      let lastChar = amount.slice(-1);
      let checkDot=lastChar.indexOf('.') !== -1?true:false;
        if (!isFinite(lastChar) && !checkDot) {
        
          this.other_amount_value = amount.slice(0,-1);
          this.template.querySelector("[data-entry]").value = amount.slice(0,-1);

        } else {
         
          this.other_amount_value=amount;
        }
           
        
  }
  setKeyCode(event){
    this.keyCodeValue=event.keyCode;
  }
  submitPayment(event){
    
    this.isSpinner= true;
    const allInputValid = [
      ...this.template.querySelectorAll("lightning-input")
    ].reduce((validSoFar, inputCmp) => {
      inputCmp.reportValidity();
      return validSoFar && inputCmp.checkValidity();
    }, true);

    const radioInputValid=[
      ...this.template.querySelectorAll("lightning-radio-group")
    ].reduce((validSoFar, inputCmp) => {
      inputCmp.reportValidity();
      return validSoFar && inputCmp.checkValidity();
    }, true);
    
    const selectedEvent = new CustomEvent("validateselectpayaccount", {
          
    });
    this.isSpinner = false;
      this.dispatchEvent(selectedEvent);

    if(allInputValid && radioInputValid){
      this.isSpinner = true;
      var amountToBePaid=0;
      var accData=this.accountData;
       amountToBePaid=this.radioSelectedAmount;
      
       var today = new Date();
       var date = today.getFullYear()+'/'+(today.getMonth()+1)+'/'+today.getDate();
       var dateNew = new Date(date);
      
      if(this.payAccountDetails!=undefined && this.payAccountDetails!=null && this.payAccountDetails!="" && this.paymentSelectedDate!=undefined && this.paymentSelectedDate!=null && this.paymentSelectedDate!="")
      {
        var mapDetails = {
          //payor: this.payAccountDetails,
          cardNumber: accData.CCAN__c,
          date: this.paymentSelectedDate,
          currency:accData.CurrencyIsoCode,
          value: amountToBePaid
        };
  
        var paramStr = JSON.stringify(mapDetails);
        var paymentSelectedDateMod = this.paymentSelectedDate;
        paymentSelectedDateMod =  paymentSelectedDateMod.replace(/-/g, '\/');
        var newDate = new Date(paymentSelectedDateMod);
       // console.log("check date newDate--" + newDate ); 
        
        this.accSource = JSON.stringify(this.accountData.SOURCE__c);
        var accSourceDb = (this.accSource).replaceAll("\"", "");        //san USER locale to account source db switch

        if(amountToBePaid!=0){
          this.paymentAmount = amountToBePaid;
         //  console.log("check date comparison11-- newDate >= today" + newDate >= dateNew);  
            if(newDate >= dateNew){  
             // console.log("check date comparison55--");  
              submitPayment({ 
                paymentData: paramStr,
                accSourceDb: accSourceDb,
                payor: JSON.stringify(this.payAccountDetails)
              }).then((result) => {
                if (result != undefined && result != null) {
                  if (!result.isSuccess) {
                      this.showErrorToast(result.message);
                      
                      this.isSpinner = false;
                  } else if (result.isSuccess) {
                      this.showSuccessToast(result.message);
                      // Start added code to refresh the Scheduled Payment section data-7661
                      const scheduledPaymentSectionEvent = new CustomEvent("scheduledpaymentsectiondataevent", {});
                      this.dispatchEvent(scheduledPaymentSectionEvent);
                      // End added code to refresh the Scheduled Payment section data-7661
                      this.isSpinner = false;
                      this.showConfirmModal = true;
                      this.confirmationNumber = result.resp.confirmationNumber;
                      //console.log('Confirmation Number = ' + JSON.stringify(result.resp.confirmationNumber) + ', Amount sent =  ' + amountToBePaid);
                  }
                }
              }).catch((error) => {
                //console.log("In submitPayment ");
               // console.log(error);
                this.isSpinner = false;
              });

      }else{
          this.isSpinner=false;
           this.showErrorToast(makePaymentDateValidationMessage);

            }
      }
      else{
        this.showErrorToast(errorTitle,enter_valid_amount);
        //this.showErrorToast(enter_valid_amount);
        this.isSpinner=false;
      }

      }
      else{
        
        if(this.payAccountDetails==undefined)
        {
         // console.log("Account Not Selected");
          this.showErrorToast(account_not_selected);
  
          const selectedEvent = new CustomEvent("validateselectpayaccount", {    
          });
            this.dispatchEvent(selectedEvent);
            
        }
        this.isSpinner=false;
      }
    
    }
   // this.isSpinner=false;
   
  }

  //to show error message
  showErrorToast(title,message) {
    //console.log("Error Message");
    //console.log(message);
    const evt = new ShowToastEvent({
      title: title,
      message: message,
      variant: "error",
      mode: "pester"
    });
    this.dispatchEvent(evt);
  }
  //to show success message
  showSuccessToast(message) {
    //console.log("success Message");
    //console.log(message);
    const evt = new ShowToastEvent({
      message: message,
      variant: "success",
      mode: "pester"
    });
    this.dispatchEvent(evt);
  }

  get PaymentAmountLabel(){
    return GC_RR_PaymentConfirmationAmount + ' ';
  }
  get PaymentAmount(){
    var accData=this.accountData;
    var amountToReturn = accData.CurrencyIsoCode + " " + this.currencyFormat(parseFloat(this.paymentAmount));
    return amountToReturn;
  }

  get PaymentConfirmationNumberLabel(){
   return GC_RR_PaymentConfirmationNumber + ' ';
  }

  get PaymentConfirmationNumber(){
    return this.confirmationNumber;
   }
 
  //Close Confirmation Modal
  closeModal(){
    this.showConfirmModal = false;
  }
  /** start us: 63071 */
getTooltipData(){
  gettooltipDisplay({  })
  .then((result) => {
        if (result != undefined && result != null) {
        this.makePaymentTooltip=result;
    }
    this.isSpinner = false;
  })
  .catch((error) => {
    //console.log("In tooltipaccounts");
    //console.log(error);
    this.isSpinner = false;
  });
//}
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
/** ends us: 63071 */

 
}