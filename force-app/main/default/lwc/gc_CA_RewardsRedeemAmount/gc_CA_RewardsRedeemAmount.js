import { api, LightningElement,track } from 'lwc';
import rewards_balance from "@salesforce/label/c.GC_CA_RewardsBalance";
import redeem_Btn_label from "@salesforce/label/c.GC_CA_Redeem";
import minimum_required_amt_message from "@salesforce/label/c.GC_CA_MinimumRedeemAmountMessage";
import enter_redeem_amount_placeholder from "@salesforce/label/c.GC_CA_EnterAmountToRedeem";

import please_enter_amount from "@salesforce/label/c.GC_CA_PleaseEnterRedeemAmount";
import redeem_amount_cannot_exceed from "@salesforce/label/c.GC_CA_RedeemAmountCannotExceed";
import enter_minimum_redeem_amount from "@salesforce/label/c.GC_CA_PleaseEnterMinimumAmount";

import cancel_button from '@salesforce/label/c.GC_CA_CancelBtn';
import confirm_button from '@salesforce/label/c.GC_CA_ConfirmBtn';
import redemptionConfirmation from '@salesforce/label/c.GC_CA_RedemptionConfirmation';
import redemptionAmount from '@salesforce/label/c.GC_CA_RedemptionAmount'; 
import rewardsEmail from '@salesforce/label/c.GC_CA_RewardsEmail';  
import redeem_success_message from '@salesforce/label/c.GC_CA_AmountRedeemSuccessMessage';
import rewardsFixedAmount  from '@salesforce/label/c.GC_CA_RewardsFixedAmount';
import { loadStyle } from "lightning/platformResourceLoader";
import redeemAmountCss from "@salesforce/resourceUrl/GC_CA_CSS";

import redeem from "@salesforce/apex/GC_CA_RewardRedeemController.redeem";
import updateRewardBalance from "@salesforce/apex/GC_CA_RewardRedeemController.updateRewardsBalance";
import {ShowToastEvent} from "lightning/platformShowToastEvent";

import catPrepaidCredits from '@salesforce/label/c.GC_CA_CatPrepaidCredits';
import contactEmailBlankPopupMessage from '@salesforce/label/c.GC_CA_ContactEmailBlankPopupMessage';
import contactEmailBlankPopupNote from '@salesforce/label/c.GC_CA_ContactEmailBlankPopupNote';

export default class Gc_CA_RewardsRedeemAmount extends LightningElement {
rewards_lable={
    rewards_balance,
    redeem_Btn_label,
    enter_redeem_amount_placeholder,
    cancel_button,
    confirm_button,
    redemptionConfirmation,
    redemptionAmount,
    rewardsEmail,
    catPrepaidCredits,
    rewardsFixedAmount,
    contactEmailBlankPopupMessage,
    contactEmailBlankPopupNote

}
@api
rewardsBalValue=0;
redeemAmount="";
redeemAmountValue;
redeemVariant = "label-hidden";
isSpinner = false;
redeemPlaceholder;
@api accountData;
@track currencyIsocodeValue;
keyCodeValue;
mimAmtRequired="";
minAmountForRedeem=25;
redeem_amount;
redeemAmountPopUp;
@api email;
currecny_code;
enter_key_code_flag=false;
@track isRedemptionModalOpen = false;
@track isAccContactEmailAdded=false;
conformModelSpinner=false;
connectedCallback() {
    //Used to Import external css
    loadStyle(this, redeemAmountCss + "/redeemrewards.css");
    this.redeemPlaceholder=enter_redeem_amount_placeholder;
    this.currencyIsocodeValue = this.accountData.CurrencyIsoCode;   

    // for contact Email

          if(this.email!= undefined && this.email != null  && this.email != ''){
            this.isAccContactEmailAdded=true;
          }else{
            this.isAccContactEmailAdded=false;
          }
  
}
renderedCallback(){
  try{
    var accData=this.accountData;
    this.mimAmtRequired= minimum_required_amt_message+" "+accData.CurrencyIsoCode+" "+rewardsFixedAmount;
   // this.email=accData.GC_CA_Account_Email_Address__c;
    this.currecny_code=accData.CurrencyIsoCode
    
  }catch(e){
   // console.log("Account Data is not load");
   // console.log(e);
  }
  
}
 //check required data on form is missing or not
 isDataMissing() {
    var missingDataCheck = false;
    var redeemAmountCheck = this.template.querySelector(".checkRedeemAmount");

    // Check for Redeem Amount
    if (
      this.redeemAmount == "" ||
      this.redeemAmount == null ||
      this.redeemAmount == undefined
    ) {
      missingDataCheck = true;
     // redeemAmountCheck.showHelpMessageIfInvalid();
     redeemAmountCheck.setCustomValidity(please_enter_amount);
     redeemAmountCheck.reportValidity();
    }
    else{
      redeemAmountCheck.setCustomValidity("");
      redeemAmountCheck.reportValidity();
    }
    
    missingDataCheck = missingDataCheck;
    return missingDataCheck;
  }

  onRedeemInputFocusIn(event){
    this.removeCurrencyCodeFromRedeemAmount(event);
    var itemName = event.target.name;
    //console.log("onRedeemInputFocusIn");
    //console.log(itemName);

    if (itemName == enter_redeem_amount_placeholder) {
        this.redeemVariant = "";
        this.redeemPlaceholder="";
        this.template.querySelector(".redeemrewardsbtnDiv").classList.add("shift-redeem-button");

        this.template.querySelector(".addon").classList.remove("addon-before-shift");
        this.template.querySelector(".addon").classList.add("addon-after-shift");
      
    }
  }
  onRedeemInputFocusout(event){
    var itemName = event.target.name;
    //console.log("onRedeemInputFocusout");
    //console.log(itemName);
    if (itemName == enter_redeem_amount_placeholder) {
      if(this.redeemAmount == null  || this.redeemAmount=="" || this.redeemAmount == "undefined"){
        this.redeemVariant = "label-hidden";
        this.redeemPlaceholder=enter_redeem_amount_placeholder;
        this.template.querySelector(".redeemrewardsbtnDiv").classList.remove("shift-redeem-button");
        
        this.template.querySelector(".addon").classList.remove("addon-after-shift");
        this.template.querySelector(".addon").classList.add("addon-before-shift");
        
      }else{
        this.isDataMissing()
      }
    }
    if(this.keyCodeValue!=13){
      this.getRedeemAmountValue(event);
      }
      this.handleValidationAfterFocusOut();
    
      
  }
itemsChange(event) {
    this.removeCharFromRedeemAmount(event);
    this.enter_key_code_flag=false;
    var itemName = event.target.name;
    var itemvalue = event.target.value;

    if (itemvalue != null && itemvalue != "" && itemvalue != "undefined") {
      if (itemName == enter_redeem_amount_placeholder) {
        this.redeemVariant = "";
        this.redeemAmount = itemvalue;
        this.template.querySelector(".redeemrewardsbtnDiv").classList.add("shift-redeem-button");
        
        this.template.querySelector(".addon").classList.remove("addon-before-shift");
        this.template.querySelector(".addon").classList.add("addon-after-shift");
       

      }
    } else {
      if (itemName == enter_redeem_amount_placeholder) {
        this.redeemVariant = "label-hidden";
        this.template.querySelector(".redeemrewardsbtnDiv").classList.remove("shift-redeem-button");

        this.template.querySelector(".addon").classList.remove("addon-after-shift");
        this.template.querySelector(".addon").classList.add("addon-before-shift");
        
        
      } 
    }
  }

  handleRedeemSubmit() {
    this.showSpinner();
    //console.log("Submit Clicked");
    //console.log(this.isDataMissing());
    if (!this.isDataMissing()) {
      var isRedeemAmountValidate=this.validateRedeemAmount();
      //console.log("isRedeemAmountValidate");
      //console.log(isRedeemAmountValidate);
      if(isRedeemAmountValidate){
        //put logice of redeem
        this.openRedemptionModal();
        //console.log('this.redeemAmount>>'+this.redeemAmount);
      }
      this.hideSpinner();
    }
    else {
        this.hideSpinner();
        console.log("Data is Missing");
      }
   }

     //to show spinner
  showSpinner() {
    this.isSpinner = true;
  }

  //to hide spinner
  hideSpinner() {
    this.isSpinner = false;
  }
validateRedeemAmount(){
 
  var accData=this.accountData;
  var redeemAmountCheck = this.template.querySelector(".checkRedeemAmount");
if(this.redeemAmountValue>this.rewardsBalValue){
  redeemAmountCheck.setCustomValidity(redeem_amount_cannot_exceed);
  redeemAmountCheck.reportValidity();
  return false;
}else if(this.redeemAmountValue<parseInt(this.minAmountForRedeem)){
 
  redeemAmountCheck.setCustomValidity(enter_minimum_redeem_amount+" "+accData.CurrencyIsoCode+" "+rewardsFixedAmount);
  redeemAmountCheck.reportValidity();
  return false;
}
else{
  redeemAmountCheck.setCustomValidity("");
  redeemAmountCheck.reportValidity();
  return true;
}
  
}
  getRedeemAmountValue(event) {
    var accData=this.accountData;
    //console.log("In getOtherAmountValue");
    this.redeemAmount = event.target.value;
    //console.log(">"+this.redeemAmount);
    //console.log(">"+typeof this.redeemAmount);
      this.redeemAmount=this.redeemAmount.trim();
      if(this.redeemAmount!=undefined && this.redeemAmount!=null && this.redeemAmount!=""){
      this.redeemAmount=this.redeemAmount.replace(/\,/g,'');
      this.redeemAmountValue = this.redeemAmount;
     
      var converted=this.redeemAmount.toString();
      converted=converted.trim();
      this.redeemAmountPopUp=parseInt(converted);
      var amountValue=accData.CurrencyIsoCode+" "+this.currencyFormat(parseInt(converted));
     
      if(isNaN(converted)){
        this.redeemAmount =accData.CurrencyIsoCode+" "+this.currencyFormat(parseInt("0"));
        this.redeemAmountValue=0;
      }
      else{
      this.redeemAmount =amountValue;
    }

    }
}

  currencyFormat(num) {
    return (num.toFixed(2).replace(/(\d)(?=(\d{3})+(?!\d))/g, "$1,")).replace(".00", "" );
  }


  
  removeCurrencyCodeFromRedeemAmount(event) {
    var accData = this.accountData;
    this.redeemAmount = event.target.value;
    this.redeemAmount = this.redeemAmount.replace(
      accData.CurrencyIsoCode,
      ""
    );
    this.redeemAmount = this.redeemAmount.replace(
      ".00",
      ""
    );
  }

  removeCharFromRedeemAmount(event) {
    this.redeemAmount = event.target.value;
    this.redeemAmount=this.redeemAmount.replace(/\,/g,'');
    //this.redeemAmount=this.redeemAmount.replaceAll(".", "");
      let amount = this.redeemAmount;
      let lastChar = amount.slice(-1);
      
        if (!isFinite(lastChar)) {
        
          this.redeemAmount = amount.slice(0,-1);
          this.template.querySelector("[data-entry]").value = amount.slice(0,-1);

        } else {
         
          this.redeemAmount=amount;
        }
           
        
  }
  setKeyCode(event){
    this.keyCodeValue=event.keyCode;
    var enterKeycode= (event.keyCode == 8 || event.keyCode == 0) ? null : event.keyCode >= 48 && event.keyCode <= 57;
if(enterKeycode==null)
{
  return null;
}
else{


    if(this.keyCodeValue==13 && !this.enter_key_code_flag){
      this.enter_key_code_flag=true;
      //console.log('event.target.value');
     // console.log(event.target.value);
      this.onRedeemInputFocusout(event);
      this.getRedeemAmountValue(event)
      this.handleRedeemSubmit();
      
    }
  }
  }
  handleValidationAfterFocusOut() {
    this.showSpinner();
    //console.log("Submit Clicked");
    //console.log(this.isDataMissing());
    if (!this.isDataMissing()) {
      var isRedeemAmountValidate=this.validateRedeemAmount();
      //console.log("isRedeemAmountValidate");
      //console.log(isRedeemAmountValidate);
      if(isRedeemAmountValidate){
        //console.log('this.redeemAmount>>'+this.redeemAmount);
      }
      this.hideSpinner();
    }
    else {
        this.hideSpinner();
       // console.log("Data is Missing");
      }
   }
  openRedemptionModal() {
    // to open modal set openRedemptionModal tarck value as true
    this.isRedemptionModalOpen = true;
}
  closeEditModal() {
    // to close modal set isRedemptionModalOpen tarck value as false
    this.isRedemptionModalOpen = false;
   // this.selectedAccountValue="";
}
submitRedeemDetails() {
  // to close modal set submitRedeemDetails tarck value as false
//console.log('redeem amount:' + this.redeemAmountValue);
    this.isSpinner = true;
    redeem({
        accId: this.accountData.Id,
        amount: this.redeemAmountValue
    })
    .then((result) => {
        let message = redeem_success_message;
        let variant = 'success'
        if (result != null){
            message = result;
            variant = 'error';
        }
       this.showToast(message,variant);
        this.isSpinner = false;


        if (result == null) {
            // raise redeem event after the apex call completed
            const redeemEvent = new CustomEvent('redeem');

            // Dispatches the event.
            this.dispatchEvent(redeemEvent);
        }

        //to clear value after Redeem
        this.redeemAmount="";
        this.redeemVariant = "label-hidden";
        this.redeemPlaceholder=enter_redeem_amount_placeholder;
        this.template.querySelector(".redeemrewardsbtnDiv").classList.remove("shift-redeem-button");

        this.template.querySelector(".addon").classList.remove("addon-after-shift");
        this.template.querySelector(".addon").classList.add("addon-before-shift");

        
    })
    .catch((error) => {
       // console.log("Error in redeem");
       // console.log(error);
        this.isSpinner = false;
    });


  this.isRedemptionModalOpen = false;
}
//update Reward Balance
updateRewardBalance() {
    this.conformModelSpinner = true;
    updateRewardBalance({
      cardNum: this.accountData.CCAN__c,
      redeemAmount: this.redeemAmountValue
    })
    .then((result) => {
        if (result != null && result!=undefined){
         // console.log("Rewards update Balance result");
          //console.log(result);

          if(result.isSuccess){
            this.conformModelSpinner = false;
            this.isSpinner = true;
            this.submitRedeemDetails();
          }else{
            this.conformModelSpinner = false;
            this.showToast(result.message,'error');
          }
        }
       
    })
    .catch((error) => {
      //  console.log("Error in updateRewardBalance");
      //  console.log(error);
        this.conformModelSpinner = false;
    });

}

showToast(message,variant){
  const evt = new ShowToastEvent({
    message: message,
    variant: variant,
    mode: 'dismissable'
});
this.dispatchEvent(evt);
}




}