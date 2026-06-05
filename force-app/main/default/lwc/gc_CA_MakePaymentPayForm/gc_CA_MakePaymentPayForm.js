import { LightningElement, track, api } from "lwc";

import pay_from from "@salesforce/label/c.GC_CA_PayForm";
import no_bank_account_is_setup from "@salesforce/label/c.GC_CA_NoBankAccountIsSetUp";
import add_new_bank_account from "@salesforce/label/c.GC_CA_AddNewBankAccount";
import manage_bank_account from "@salesforce/label/c.GC_CA_ManageBankAccount";
import choose_bank_account from "@salesforce/label/c.GC_CA_ChooseBankAccount";  
//import showAccounts from "@salesforce/apex/GC_CA_BankInfoController.showBankAccounts";
import payment_date from "@salesforce/label/c.GC_CA_PaymentDate";
import payment_due_date_heading from "@salesforce/label/c.GC_CA_PaymentDueSubHeading";
import { NavigationMixin  } from 'lightning/navigation';

import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import paymentDatePayFrom from "@salesforce/label/c.GC_CA_PaymentDatePayFrom";
import duePayFrom from "@salesforce/label/c.GC_CA_DuePayFrom";
import paymentDuePayFrom from "@salesforce/label/c.GC_CA_PaymentDuePayFrom";
import paymentDueMessagePayFrom from "@salesforce/label/c.GC_CA_PaymentDueMessagePayFrom";
 

export default class Gc_CA_MakePaymentPayForm extends NavigationMixin(LightningElement) {
  @api accountData;
  @track paymentDate;
  @track selectedPaymentDate;
  @track paymentDateLabel; 
  @track addBankAccountPage='gc-ca-addnewbankaccount';
  @track manageBankAccountPage='gc-ca-managebankaccounts';
  @track selectedAccountValue;
  @track showAddBankInfoLink=true;
  @track isSpinnerLoaded=false;
  @api accountList=[];
  @api selectAccountList=[];
  @track paymentDateVariant;
  @track chooseBankAccountVariant;
  @track isPaymentDateValueSelected=false;
  makePaymentLables = {
    pay_from,
    no_bank_account_is_setup,
    add_new_bank_account,
    manage_bank_account,
    payment_date,
    payment_due_date_heading,
    choose_bank_account,
    paymentDatePayFrom,
    duePayFrom,
    paymentDuePayFrom,
    paymentDueMessagePayFrom
  };
  @api allPayorsData;
  connectedCallback() {
    //console.log("In gc_CA_MakePaymentPayForm");
    loadStyle(this, gC_Ca_Css + "/makeapayment.css");
    this.paymentDateVariant = "label-hidden";

    if (this.accountData) {
      // to assign value to date field
      this.paymentDate = this.accountData.Minimum_Payment_Date__c;
    
    }

    if (this.accountList != null && this.accountList != undefined) {
      if (this.accountList.length > 0) {

        if(this.accountList.length ==1){
          this.chooseBankAccountVariant="";
          this.selectedAccountValue=this.accountList[0].accountNumber;
          const selectedEvent = new CustomEvent("selectpayaccount", {
            detail: {
                accNum:this.selectedAccountValue,
                accDetails:this.allPayorsData.get(this.selectedAccountValue)
            } 
          });
            this.dispatchEvent(selectedEvent);
          
         }
         else{
              this.chooseBankAccountVariant = "label-hidden";
         }
         
         this.showAddBankInfoLink = false;
       this.isSpinnerLoaded=true;
      }
      else{
        this.chooseBankAccountVariant = "label-hidden";
        this.showAddBankInfoLink = true;
       this.isSpinnerLoaded=true;
      }
    }else{
      this.showAddBankInfoLink = true;
     this.isSpinnerLoaded=true;
    }
    
   this.isSpinnerLoaded=true;
  }
  addBankAccount(event) {
    event.preventDefault();
  this[NavigationMixin.Navigate]({
    type: 'comm__namedPage',
    attributes: {
        pageName: this.addBankAccountPage
    },
    state: { show: "GC_CA_MakePayment", id: this.accountData.Id, accNo: this.accountData.Comm_Acct_Num__c.substr(this.accountData.Comm_Acct_Num__c.length - 4), isAddBankInfo:"true" }
});
  }

  manageBankAccount(event) {
    event.preventDefault();
    this[NavigationMixin.Navigate]({
      type: 'comm__namedPage',
      attributes: {
          pageName: this.manageBankAccountPage
      },
      state: { show: "GC_CA_MakePayment", id: this.accountData.Id, accNo: this.accountData.Comm_Acct_Num__c.substr(this.accountData.Comm_Acct_Num__c.length - 4) }
  });
  
  }
  // new added start
  get bankAccountOptions() {
    //console.log("this.selectAccountList>"+this.selectAccountList);
    return this.selectAccountList;
}
itemsValueChange(event){
  this.chooseBankAccountVariant="";
this.selectedAccountValue=event.target.value;

const selectedEvent = new CustomEvent("selectpayaccount", {
  detail: {
      accNum:this.selectedAccountValue,
      accDetails:this.allPayorsData.get(this.selectedAccountValue)
  } 
});
  this.dispatchEvent(selectedEvent);
}
// new added end
@api
validateAccountSelected(){
  const accountSelect = [
    ...this.template.querySelectorAll("lightning-combobox")
  ].reduce((validSoFar, inputCmp) => {
    inputCmp.reportValidity();
    return validSoFar && inputCmp.checkValidity();
  }, true);

  const selectedPayDate = [
    ...this.template.querySelectorAll("lightning-input")
  ].reduce((validSoFar, inputCmp) => {
    inputCmp.reportValidity();
    return validSoFar && inputCmp.checkValidity();
  }, true);

}

handleSelectedPaymentDate(event){
 
  this.selectedPaymentDate=event.target.value;
  if (this.selectedPaymentDate != null && this.selectedPaymentDate != "" && this.selectedPaymentDate != "undefined") {
    this.paymentDateVariant = "";
    this.isPaymentDateValueSelected=true;
  }
  else{
    this.paymentDateVariant = "label-hidden";
    this.isPaymentDateValueSelected=false;
  }

  const selectedEvent = new CustomEvent("selectpaymentdate", {
    detail: {
        selectedDate:this.selectedPaymentDate,
    } 
  });
    this.dispatchEvent(selectedEvent);
}

get paymentDuePayFrom_placeholder() {
  return "* ".concat(paymentDuePayFrom);
}

get choose_bank_account_placeholder() {
  return "* ".concat(choose_bank_account);
}
}