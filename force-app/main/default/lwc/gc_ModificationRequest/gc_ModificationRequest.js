import { LightningElement,track } from 'lwc';

import modification_request from "@salesforce/label/c.GC_ModificationRequestLabel";
import view_all from '@salesforce/label/c.GP_View_All';
import modification_note from '@salesforce/label/c.GC_ModificationRequestNoteLabel';
import important_label from '@salesforce/label/c.GC_ImportantLabel';
import select_contract_label from '@salesforce/label/c.GC_SelectContractToModifyLabel';


import contract from "@salesforce/label/c.GC_CA_Contract";
import assets from "@salesforce/label/c.GP_Assets";
import payment_due_date from "@salesforce/label/c.GC_CA_PaymentDueDate";
import contract_balance from "@salesforce/label/c.GC_CA_ContractBalance";
import commencement_date from "@salesforce/label/c.GC_CA_CommencementDate";
import email_label from "@salesforce/label/c.GC_EmailLabel";
import partial_payments from "@salesforce/label/c.GC_PartialPaymentsAndDescription";
import interest_only_payments from "@salesforce/label/c.GC_InterestOnlyPaymentsAndDescription";
import seasonal_annual_skip_payments from "@salesforce/label/c.GC_SeasonalAnnualPaymentsAndDescription";
import one_time_skip_payments from "@salesforce/label/c.GC_OneTimeSkipPaymentsAndDescription";
import refinance from "@salesforce/label/c.GC_RefinanceAndDescription";
import provide_detail_explanation from "@salesforce/label/c.GC_ProvideDetailedExplanation";
import provide_time_frame from "@salesforce/label/c.GC_ProvideTimeFrame";
import provide_year_business from "@salesforce/label/c.GC_ProvideYearsBusiness";

import modification_request_submit from "@salesforce/label/c.GC_ModificationRequestSubmitted";
import forster_Customer_only from "@salesforce/label/c.GC_ForestryCustomersOnly";
import email_us_driver from "@salesforce/label/c.GC_EmailUsYourDriver_sLicens";
import email_us_financials_statement from "@salesforce/label/c.GC_EmailUsYourFinancialStatements";
import email_receive_shortyl_message from "@salesforce/label/c.GC_CompleteYourRequestEmailReceiveShortlyMessage";

import select_option_below_label from "@salesforce/label/c.GC_SelectOneOptionBelow";
import close_label from "@salesforce/label/c.GC_CA_CloseLabel";

import getAssociatedContractDetails from "@salesforce/apex/GC_ModificationRequestController.getAssoicatedContractDetails";
import { NavigationMixin  } from 'lightning/navigation';

import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

/* Start For Section 3 */
import pleaseCompleteBelowSection from '@salesforce/label/c.GC_PleaseCompleteBelowSection';
import anyAccountReceivables  from '@salesforce/label/c.GC_AnyAccountReceivables';
import anyworkOnHand from '@salesforce/label/c.GC_AnyworkOnHand';
import listAllWorkOnHand  from '@salesforce/label/c.GC_ListAllWorkOnHand';
import whatPercentageOfEquipment from '@salesforce/label/c.GC_WhatPercentageOfEquipment';
import otherCreditorsForAnyRestructuring  from '@salesforce/label/c.GC_OtherCreditorsForAnyRestructuring';
import monthlyFixedExpense  from '@salesforce/label/c.GC_MonthlyFixedExpense';
import importantLabel from '@salesforce/label/c.GC_ImportantLabel';
import additionalStepsToComplete  from '@salesforce/label/c.GC_AdditionalStepsToComplete';
import listYourAccount  from '@salesforce/label/c.GC_ListYourAccount';
import customerLabel from '@salesforce/label/c.GC_CustomerLabel';
import dollarvalue from '@salesforce/label/c.GC_Dollarvalue';
import customerJobDescription from '@salesforce/label/c.GC_CustomerJobDescription';
import pleaseDescribe from '@salesforce/label/c.GC_PleaseDescribe';
import completeAllRequiredValidationMessage  from '@salesforce/label/c.GC_CompleteAllRequiredValidationMessage';
import modificationRequestSubmitButton from '@salesforce/label/c.GC_ModificationRequestSubmitButton';
import pleaseSelectContarctMessage from '@salesforce/label/c.GC_PleaseSelectContarctMessage';
import yesOption from '@salesforce/label/c.GP_Yes';
import noOption from '@salesforce/label/c.GP_No';
import contract_number from '@salesforce/label/c.Contract_Number';

import email_credit_app from '@salesforce/label/c.GC_EmailUsCreditApplication';
import credit_application from '@salesforce/label/c.GC_CreditApplicationLabel';

import { ShowToastEvent } from "lightning/platformShowToastEvent";
/*End For Section 3 */

import submitModificationRequest from "@salesforce/apex/GC_ModificationRequestController.createModificationRequestCase";

const accountAssociatedContractsColumns = [

    {
      label: contract,
      fieldName: "contract",
      type: "text",
      sortable: true,
      cellAttributes: {
        alignment: "center",
        class: "cellWrapClass"
      }
    },
    {
        label: assets,
        fieldName: "assets",
        type: "text",
        sortable: true,
        cellAttributes: {
          alignment: "center",
          class: "cellWrapClass"
        }
      },
    {
      label: payment_due_date,
      fieldName: "paymentDueDate",
      type: "date",
      sortable: true,
      wrapText: true,
      typeAttributes: {
        timeZone: "GMT"
      },
      cellAttributes: {
        alignment: "left"
      }
    },
    {
        label: commencement_date,
        fieldName: "commencementDate",
        type: "date",
        sortable: true,
        wrapText: true,
        typeAttributes: {
          timeZone: "GMT"
        },
        cellAttributes: {
          alignment: "left"
        }
      },
      {
        label: contract_balance,
        fieldName: "contractBalance",
        type: "currency",
        sortable: true,
        typeAttributes: {
          currencyCode: {
            fieldName: "CurrencyIsoCode"
          },
          currencyDisplayAs: "code",
          style: "currency",
        },
        cellAttributes: {
          alignment: "center",
        }
      }
  ];
  const SKIP_PAYMENTS = "Skip Payment";
export default class Gc_ModificationRequest extends NavigationMixin(LightningElement) {

    modificationRequestLabels={
        modification_request,
        view_all,
        modification_note,
        important_label,
        select_contract_label,
        contract,
        assets,
        payment_due_date,
        contract_balance,
        commencement_date,
        email_label,
        select_option_below_label,
        partial_payments,
        interest_only_payments,
        seasonal_annual_skip_payments,
        one_time_skip_payments,
        refinance,
        provide_detail_explanation,
        provide_time_frame,
        provide_year_business,
        modification_request_submit,
        forster_Customer_only,
        email_us_driver,
        email_us_financials_statement,
        email_receive_shortyl_message,
        close_label,
        contract_number,

        pleaseCompleteBelowSection,
        anyAccountReceivables,
        anyworkOnHand,
        listAllWorkOnHand,
        whatPercentageOfEquipment,
        otherCreditorsForAnyRestructuring,
        monthlyFixedExpense,
        importantLabel,
        additionalStepsToComplete,
        listYourAccount,
        customerLabel,
        dollarvalue,
        customerJobDescription,
        pleaseDescribe,
        completeAllRequiredValidationMessage,
        modificationRequestSubmitButton,
        pleaseSelectContarctMessage,
        yesOption,
        noOption,
        credit_application,
        email_credit_app

    };
    contractListUrl = 'gc-contracts';
    columnList = accountAssociatedContractsColumns;
    accountAssociatedContractsData = [];
    userData;
    isSearch = true;
    setBigHeaderFlag = true;
    pageSizeVisibleInDataTable = true;
    peginationVisibleInDataTable = true;
    hideCheckboxColumn = false;
    @track isMobileNumSet = false;
     
    loadSpinners = false;
    isSubmitSpinnersLoad = true;
    showViewAllButton="false";
    parameters = {};
    accId;
    contactNumber;
    contactEmail;
    contactId;
    isMobileNumSet;
    mobileCode;
    isContactNumDisabled = false;
    isContactCodeDisabled =false;
    isEmailDisabled = true;
    rowSelectionFor = "ModificationRequestContacts";

    detailExplanationValue;
    timeFrameValue;
    yearBusinessValue;

    checkBoxSelectedValues=[];
    isSubmitModalOpen=false;
    @track selectedRowDetailsData = [];
/* Start For Section 3 */
    @track options = [];
    @track isAnyAccountReceivablesValue;
    @track isWorkOnHandValue;
    @track isOtherCreditorsForAnyRestructuringValue;
    @track listYourAccountCustomerLineOneValue;
    @track listYourAccountCustomerLineTwoValue;
    @track listYourAccountCustomerLineThreeValue;
    @track listYourAccountDollarLineOneValue;
    @track listYourAccountDollarLineTwoValue;
    @track listYourAccountDollarLineThreeValue;
    @track workOnHandValueCustomerLineOneValue;
    @track workOnHandValueCustomerLineTwoValue;
    @track workOnHandValueCustomerLineThreeValue;
    @track workOnHandValueDollarLineOneValue;
    @track workOnHandValueDollarLineTwoValue;
    @track workOnHandValueDollarLineThreeValue;
    @track whatPercentageOfEquipmentValue;
    @track pleaseDescribeValue;
    @track monthlyFixedExpenseValue;
    @track isCheckBoxChecked = false;
    @track monthlyFixedExpenseVariant;
    @track whatPercentageOfEquipmentVariant;
   
/* End For Section 3 */
    connectedCallback(){
        loadStyle(this, gC_Ca_Css + "/prepaidcredittrans.css");
        loadStyle(this, gC_Ca_Css + "/modificationrequest.css");
        this.parameters = this.getQueryParameters();
        if(this.parameters) {
          if(this.parameters.accountId) {
             this.accId=this.parameters.accountId;
             this.getContractsData();
          }
        }
        this.radioOption(); // to set radio button options and default value

        this.monthlyFixedExpenseVariant = "label-hidden";
        this.monthlyFixedExpenseValue = "";
        this.whatPercentageOfEquipmentVariant = "label-hidden";
        this.whatPercentageOfEquipmentValue = "";

    }

  // to get URL parameter
    getQueryParameters() {

      var params = {};
      var search = location.search.substring(1);
  
      if (search) {
          params = JSON.parse('{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}', (key, value) => {
              return key === "" ? value : decodeURIComponent(value)
          });
      }
  
      return params;
  }

  // get all associated contract for given account
  getContractsData() {
    getAssociatedContractDetails({
      accountId: this.accId
    })
      .then((result) => {
        //this.accountAssociatedContractsData = result;
        var contractData = result.contractList;
        var countrySetting = result.countrySetting;
        var  modifiedContractData=[];
        for(var i=0;contractData.length>i; i++){
        var arrayTemp = { 
          Id: contractData[i].Id,
          contract: contractData[i].Name,
          assets: contractData[i].Active_Assets__c, 
          paymentDueDate:(contractData[i].Oldest_Reportable_Open_Billable_Date__c !=null && contractData[i].Oldest_Reportable_Open_Billable_Date__c !='' && contractData[i].Oldest_Reportable_Open_Billable_Date__c !=undefined)? contractData[i].Oldest_Reportable_Open_Billable_Date__c: contractData[i].Next_Invoice_Date__c,
          commencementDate:contractData[i].Commencement_Date__c,
          contractBalance:countrySetting.GC_Enable_Contract_Balance_Remaining__c ? contractData[i].Balance_Remaining__c : contractData[i].Net_Investment__c,
        }
        modifiedContractData.push(arrayTemp);
      }
        this.accountAssociatedContractsData = modifiedContractData;
        this.loadSpinners = true;
      })
      .catch((error) => {
          console.log("Error in Get Side Bar Menu Cntroller");
          console.log(error);
          this.loadSpinners = true;
        });
    }

  //to get contactnumber and email and contact Id 
    getPhoneFlag(event){
      this.isMobileNumSet = event.detail.phoneFlagValue;
      this.contactNumber = event.detail.mobileNumber;
      this.contactId = event.detail.contactId;
      this.mobileCode = event.detail.mobileCode;
      this.contactEmail = event.detail.contactEmail;
  }

  //to get selected contract for modification
  performRowSeletionAction(event) {
    var selectedRowDetails = event.detail.selectedRowDetails; //selected rows data
    this.selectedRowDetailsData = selectedRowDetails;
    
  }


  //to get selected values of checkbox and textarea
  getValuesFromUser(event){
    var eventName=event.target.name;
    var eventValue=event.target.value;
    

    if( eventName == "detailExplanation"){
      this.detailExplanationValue = eventValue;
    }
    if( eventName == "timeFrame"){
      this.timeFrameValue = eventValue;
    }
    if( eventName == "yearBusiness"){
      this.yearBusinessValue = eventValue;
    }
    
     
  }

  //to get selected checkbox value from user
  getCheckBoxValuesFromUser(event){
    var finalCheckedData=[];
    this.isCheckBoxChecked = false;
    let checkboxes = this.template.querySelectorAll('[data-id="modification_checkbox"]');
    for(var i=0; i<checkboxes.length; i++) {
    
      var checkedCheckbox = {
        checkBoxName: checkboxes[i].name,
        isCheck: checkboxes[i].checked
       };

       if(checkboxes[i].checked==true && checkboxes[i].name==event.target.name){
        finalCheckedData.push(checkedCheckbox);
       }
       else{
        checkboxes[i].checked=false;
       }
     }
    this.checkBoxSelectedValues = finalCheckedData;
    
  }

  //to close the success model
   closeSubmitModal(){
    this.isSubmitModalOpen=false;
    this.redirectToAccountSummary();
  }

  //to open the success model
    openSubmitModal(){
     this.isSubmitModalOpen=true;
  }
  //redirect to account summary home page
  redirectToAccountSummary(){
    this[NavigationMixin.Navigate]({
      type: 'standard__namedPage',
      attributes: {
        pageName: 'home'
      }
  });

  }

  /* Start For Section 3 */
  // to get anyAccountReceivables radio group value
  anyAccountReceivablesCheckedRadio(event) {
    var selected = event.target.value;
    this.anyAccountReceivablesValue = selected;
    //console.log("Selected Radio " + selected);
    if(this.anyAccountReceivablesValue == 'Yes'){
        this.isAnyAccountReceivablesValue = true;
    }else{
        this.isAnyAccountReceivablesValue = false;
        // to clear value
        this.listYourAccountCustomerLineOneValue = '';
        this.listYourAccountCustomerLineTwoValue = '';
        this.listYourAccountCustomerLineThreeValue = '';
        this.listYourAccountDollarLineOneValue = '';
        this.listYourAccountDollarLineTwoValue = '';
        this.listYourAccountDollarLineThreeValue = '';
    }    
    
  }
  // to get workOnHandValue radio group value
  workOnHandValueCheckedRadio(event) {
    var selected = event.target.value;
    this.workOnHandValue = selected;
    //console.log("Selected Radio " + selected);  
    if(this.workOnHandValue == 'Yes'){
        this.isWorkOnHandValue = true;
        // to clear value
        this.whatPercentageOfEquipmentValue ='';
        this.whatPercentageOfEquipmentVariant = "label-hidden";
    }else{
        this.isWorkOnHandValue = false;
        // to clear value
        this.workOnHandValueCustomerLineOneValue = '';
        this.workOnHandValueCustomerLineTwoValue = '';
        this.workOnHandValueCustomerLineThreeValue = '';
        this.workOnHandValueDollarLineOneValue = '';
        this.workOnHandValueDollarLineTwoValue = '';
        this.workOnHandValueDollarLineThreeValue = '';
    }     
    
  }
  // to get otherCreditorsForAnyRestructuringValue radio group value
  otherCreditorsForAnyRestructuringValueCheckedRadio(event) {
    var selected = event.target.value;
    this.otherCreditorsForAnyRestructuringValue = selected;
    //console.log("Selected Radio " + selected);  
    if(this.otherCreditorsForAnyRestructuringValue == 'Yes'){
        this.isOtherCreditorsForAnyRestructuringValue = true; 
    }else{
        this.isOtherCreditorsForAnyRestructuringValue = false;
        // to clear value
        this.pleaseDescribeValue ='';
    }     
    
  }

  //to set radio button options and default value
radioOption(){
    this.options.push({ label: yesOption, value: 'Yes' },{ label: noOption, value: 'No' });
    this.anyAccountReceivablesValue = this.options[0].value;
    this.workOnHandValue = this.options[0].value;
    this.otherCreditorsForAnyRestructuringValue = this.options[0].value;
    this.isAnyAccountReceivablesValue = true;
    this.isWorkOnHandValue = true;
    this.isOtherCreditorsForAnyRestructuringValue = true;
}
// to get all input and and text area fields value
getInputValue(event){
    var eventName=event.target.name;
    var eventValue=event.target.value;
    if( eventName == "listYourAccountCustomerLineOne"){
        this.listYourAccountCustomerLineOneValue = eventValue;
      }
      if( eventName == "listYourAccountCustomerLineTwo"){
        this.listYourAccountCustomerLineTwoValue = eventValue;
      }
      if( eventName == "listYourAccountCustomerLineThree"){
        this.listYourAccountCustomerLineThreeValue = eventValue;
      }
      if( eventName == "listYourAccountDollarLineOne"){
        this.listYourAccountDollarLineOneValue = eventValue;
      }
      if( eventName == "listYourAccountDollarLineTwo"){
        this.listYourAccountDollarLineTwoValue = eventValue;
      }
      if( eventName == "listYourAccountDollarLineThree"){
        this.listYourAccountDollarLineThreeValue = eventValue;
      }
      if( eventName == "workOnHandValueCustomerLineOne"){
        this.workOnHandValueCustomerLineOneValue = eventValue;
      }
      if( eventName == "workOnHandValueCustomerLineTwo"){
        this.workOnHandValueCustomerLineTwoValue = eventValue;
      }
      if( eventName == "workOnHandValueCustomerLineThree"){
        this.workOnHandValueCustomerLineThreeValue = eventValue;
      }
      if( eventName == "workOnHandValueDollarLineOne"){
        this.workOnHandValueDollarLineOneValue = eventValue;
      }
      if( eventName == "workOnHandValueDollarLineTwo"){
        this.workOnHandValueDollarLineTwoValue = eventValue;
      }
      if( eventName == "workOnHandValueDollarLineThree"){
        this.workOnHandValueDollarLineThreeValue = eventValue;
      }
      if( eventName == "pleaseDescribe"){
        this.pleaseDescribeValue = eventValue;
      }
      if (eventValue != null && eventValue != "" && eventValue != "undefined")
        {
          if( eventName == "monthlyFixedExpense"){
            this.monthlyFixedExpenseVariant = "";
            this.monthlyFixedExpenseValue = eventValue;
          }
          if( eventName == "whatPercentageOfEquipment"){
            this.whatPercentageOfEquipmentVariant = "";
            this.whatPercentageOfEquipmentValue = eventValue;
          }
        }
      else{
        this.monthlyFixedExpenseVariant = "label-hidden";
        this.whatPercentageOfEquipmentVariant = "label-hidden";
      }
      

}
get whatPercentageOfEquipment_placeholder() {
    return "* ".concat(whatPercentageOfEquipment);
  }
  get monthlyFixedExpense_placeholder() {
    return "* ".concat(monthlyFixedExpense);
  }

  submitRequestHandle(event) {
    const allTextInputValid = [
      ...this.template.querySelectorAll("lightning-input")
    ].reduce((validSoFar, inputCmp) => {
      inputCmp.reportValidity();
      return validSoFar && inputCmp.checkValidity();
    }, true);
  
  const allTextAreaInputValid = [
    ...this.template.querySelectorAll("lightning-textarea")
  ].reduce((validSoFar, inputCmp) => {
    inputCmp.reportValidity();
    return validSoFar && inputCmp.checkValidity();
  }, true);
//|| this.checkBoxSelectedValues.length == 0

  if((allTextInputValid && allTextAreaInputValid) && this.checkBoxSelectedValues.length != 0 && this.selectedRowDetailsData.length != 0 && this.isMobileNumSet){
    // Need to do here Submit button action
    this.submitModificationRequest();
   
  }
  else {
    if(this.checkBoxSelectedValues.length == 0){
        this.isCheckBoxChecked = true;
        this.showErrorToast(completeAllRequiredValidationMessage);
    }
    if(this.selectedRowDetailsData.length == 0){
      this.showErrorToast(pleaseSelectContarctMessage);
    }else{
      this.showErrorToast(completeAllRequiredValidationMessage);
  }

  if(!this.isMobileNumSet || this.mobileCode==null || this.mobileCode==undefined || this.mobileCode==''){
   
    this.showErrorToast(completeAllRequiredValidationMessage);
    this.template.querySelector('c-gc-_-generic-phone-field').checkValiditiyForMobile();
    }
    
  }
    
}
//to show error message
showErrorToast(message) {
  const evt = new ShowToastEvent({
    message: message,
    variant: "error",
    mode: "sticky"//"pester"
  });
  this.dispatchEvent(evt);
}
//to show success message
showSuccessToast(message) {
  const evt = new ShowToastEvent({
    message: message,
    variant: "success",
    mode: "pester"
  });
  this.dispatchEvent(evt);
}
  /* End For Section 3 */


  //Submit Modification Request
  //to submit cancellation mandates to cancel
  submitModificationRequest() {
    this.isSubmitSpinnersLoad=false;

    var listYourAccountReceivables = this.isAnyAccountReceivablesValue? 
    this.listYourAccountCustomerLineOneValue +" "+ this.listYourAccountDollarLineOneValue+" ; "+
    this.listYourAccountCustomerLineTwoValue +" "+ this.listYourAccountDollarLineTwoValue+" ; "+
    this.listYourAccountCustomerLineThreeValue +" "+ this.listYourAccountDollarLineThreeValue
    :'';
    listYourAccountReceivables=listYourAccountReceivables.replaceAll("undefined", "");

    var listOnWorkOnHand =this.isWorkOnHandValue?
    this.workOnHandValueCustomerLineOneValue +" "+ this.workOnHandValueDollarLineOneValue+" ; "+
    this.workOnHandValueCustomerLineTwoValue +" "+ this.workOnHandValueDollarLineTwoValue+" ; "+
    this.workOnHandValueCustomerLineThreeValue +" "+ this.workOnHandValueDollarLineThreeValue
    :'';
    listOnWorkOnHand = listOnWorkOnHand.replaceAll("undefined", "");

    //START Following logic is used to set the Picklist value for SubType1 based on the checkbox selected
    var selectedCheckBoxName=this.checkBoxSelectedValues[0].checkBoxName;
      
    var selectedCheckBox = (selectedCheckBoxName == "seasonalannualskippayments" || selectedCheckBoxName == "onetimeskippayments")? SKIP_PAYMENTS : selectedCheckBoxName;
    //END Following logic is used to set the Picklist value for SubType1 based on the checkbox selected

    var modificationRrquestDetialsData = { 
     contactMobile:this.contactNumber,
     contactEmail:this.contactEmail,
     subType : selectedCheckBox,
     reliefRequestReason : this.detailExplanationValue,
     reliefRequestTimePeriod : this.timeFrameValue,
     yearsInBusiness : this.yearBusinessValue,
     accountsReceivable :listYourAccountReceivables,
     workOnHand:listOnWorkOnHand,
     percentageOfEquipment : this.whatPercentageOfEquipmentValue,
     creditorsForAnyRestructuring : this.pleaseDescribeValue,
     monthlyFixedExpenses : this.monthlyFixedExpenseValue,
     contactId : this.contactId,
     mobileCode : this.mobileCode,
     accountId : this.accId

    };
    
    var modificationRrquestDetialsDataMap = JSON.stringify(modificationRrquestDetialsData);
    console.log(modificationRrquestDetialsDataMap);
    submitModificationRequest({
        modificationContractIdList: this.selectedRowDetailsData,
        modificationRequestData: modificationRrquestDetialsDataMap

      })
      .then((result) => {
        this.isSubmitSpinnersLoad=true;
        this.openSubmitModal();
      })
      .catch((error) => {
        console.log("Error in submitModificationRequest");
        console.log(error);
        this.isSubmitSpinnersLoad = true;
      });
  }

   //redirect to forms page
   redirectToFormsPage(){
    this[NavigationMixin.Navigate]({
      type: 'comm__namedPage',
      attributes: {
        pageName: 'gc-forms'
      }
  });

  }

  //get concat label

  get getEmailCreditLabel(){
    return email_credit_app+" "+credit_application;
  }
}