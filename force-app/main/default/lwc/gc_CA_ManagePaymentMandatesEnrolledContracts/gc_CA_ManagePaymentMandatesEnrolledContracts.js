import {
  LightningElement,
  api
} from 'lwc';

import contract from "@salesforce/label/c.GC_CA_Contract";
import commencement_date from "@salesforce/label/c.GC_CA_CommencementDate";
import payment_due_date from "@salesforce/label/c.GC_CA_PaymentDueDate";
import contract_balance from "@salesforce/label/c.GC_CA_ContractBalance";
import mandate_number from "@salesforce/label/c.GC_CA_MandateNumber";
import mandate_status from "@salesforce/label/c.GC_CA_MandateStatus";
import mandate_cancel_info_message from "@salesforce/label/c.GC_CA_PaymentMandatedCancellationInfoMessage";
import confirm_payment_mandate from "@salesforce/label/c.GC_CA_ConfirmPaymentMandateCancellation";
import mandate_model_cancel_message from "@salesforce/label/c.GC_CA_MandateCancellationModelMessage";
import contract_numbers from "@salesforce/label/c.GC_CA_MandateContractNumber";
import enrolled_contracts from "@salesforce/label/c.GC_CA_EnrolledContracts";
import cancel_button_label from "@salesforce/label/c.GC_CA_CancelBtn";
import submit_button_label from "@salesforce/label/c.GC_CA_SubmitLabel";
import confirm_button_label from "@salesforce/label/c.GC_CA_ConfirmBtn";
import reset_button_label from "@salesforce/label/c.GC_CA_ResetLabel";
import mandate_cancel_success_message from "@salesforce/label/c.GC_CA_MandateCancellationSuccessMessage";
import search_value_placeholder from "@salesforce/label/c.GC_CA_SearchValue";
import please_select_contract from "@salesforce/label/c.GC_CA_ContractSelectionValidationMessage";
import auto_pay_contract_error from "@salesforce/label/c.GC_CA_AutopayMandateErrorMessage";
import auto_pay_contract_pending_error from "@salesforce/label/c.GC_CA_ContractSelectionPendingValidationMessage";

import getManagePaymentMandates from "@salesforce/apex/GC_CA_ManagePaymentMandatesController.getManagePaymentMandates";
import cancellAutoPayMandates from "@salesforce/apex/GC_CA_ManagePaymentMandatesController.updateCancelPaymentMandatesStatus";
import {
  loadStyle
} from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import {
  ShowToastEvent
} from "lightning/platformShowToastEvent";


const enrolledContractsColumns = [

  {
    label: contract,
    fieldName: "Name",
    type: "text",
    sortable: true,
    cellAttributes: {
      alignment: "center",
      class: "cellWrapClass"
    }
  },
  {
    label: payment_due_date,
    fieldName: "Next_Invoice_Date__c",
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
    fieldName: "Commencement_Date__c",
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
    label: mandate_number,
    fieldName: "Mandate_Number__c",
    type: "text",
    sortable: true,
    cellAttributes: {
      alignment: "center",
      class: "cellWrapClass"
    }
  },
  {
    label: mandate_status,
    fieldName: "Mandate_Status__c",
    type: "text",
    sortable: true,
    cellAttributes: {
      alignment: "center",
      class: "cellWrapClass"
    }
  },
];
const PENDING = "Pending";
export default class Gc_CA_ManagePaymentMandatesEnrolledContracts extends LightningElement {
  mandatePaymentLabels = {
    contract,
    commencement_date,
    payment_due_date,
    contract_balance,
    mandate_number,
    mandate_status,
    mandate_cancel_info_message,
    confirm_payment_mandate,
    mandate_model_cancel_message,
    contract_numbers,
    enrolled_contracts,
    cancel_button_label,
    submit_button_label,
    confirm_button_label,
    reset_button_label,
    mandate_cancel_success_message,
    search_value_placeholder,
    please_select_contract,
    auto_pay_contract_error,
    auto_pay_contract_pending_error
  };

  //Generic main table
  setBigHeaderFlag = false;
  pageSizeVisibleInDataTable = true;
  peginationVisibleInDataTable = true;
  isSearch = true;
  loadSpinners = true;
  isSpinner = false;
  emptymessage = false;
  columnList = enrolledContractsColumns;
  hideCheckboxColumn = false;

  managePaymentsMandatesData = [];
  @api isMobileNumSet;
  isSubmitModalOpen = false;
  rowSelectionFor = "EnrolledContacts";
  selectedContractsData = [];

  cancellationSuccessMessage = mandate_cancel_success_message;
  contractSelectValidationMessage = please_select_contract;
  errorMessageOfAutoPayment = auto_pay_contract_error;
  errorMessageOfPendingStatus = auto_pay_contract_pending_error;
  iSPaymnetInNextTenDays = false;
  iSPaymnetInPending = false;

  //for contact Update in login user contact's mobile contact
  mobileNumber;
  contactId;
  mobileCode;

  connectedCallback() {
    loadStyle(this, gC_Ca_Css + "/managepaymentMandates.css");
    this.getManagePayMandates();

  }

  //to get all mandates related to user
  getManagePayMandates(event) {

    getManagePaymentMandates({})
      .then((result) => {

        if (result != undefined && result != null) {
          this.managePaymentsMandatesData = result;
          //console.log("IN getManagePaymentMandates result");
          //console.log(result);
          this.setDisabledEnabledCheckbox(event);
        }
        this.isSpinner = true;
      })
      .catch((error) => {
        //console.log("Error in getManagePaymentMandates");
        //console.log(error);
        this.isSpinner = true;
      });
  }
  //to submit cancellation mandates to cancel
  submitCancellAutoPayMandates() {

    var contactDetails = {
      mobileNumber: this.mobileNumber,
      contactId: this.contactId,
      mobileCode: this.mobileCode,
    };
    var contactDetailMap = JSON.stringify(contactDetails);
    cancellAutoPayMandates({
        contractPaymentMandatesList: this.selectedContractsData,
        contactDetails: contactDetailMap

      })
      .then((result) => {

        if (result != undefined && result != null) {
          if (result == true) {
            this.selectedContractsData = [];
            this.showToast(this.cancellationSuccessMessage, "success");
            this.getManagePayMandates();
            this.closeSubmitModel();
          }
        }


      })
      .catch((error) => {
       // console.log("Error in cancellAutoPayMandates");
       // console.log(error);
        this.isSpinner = true;
      });
  }

  resetSelection(event) {
    //this.connectedCallback();
    this.template.querySelector('c-gc-_-c-a-_-data-table-generic').resetSelectedRows(event);
    this.selectedContractsData = [];
  }
  openSubmitModel() {
    if (this.iSPaymnetInNextTenDays) {
      this.showToast(this.errorMessageOfAutoPayment, "error");
    } else if (this.iSPaymnetInPending) {
      this.showToast(this.errorMessageOfPendingStatus, "error");
    } else if (this.selectedContractsData.length == 0) {
      this.showToast(this.contractSelectValidationMessage, "error");
    } else {
      this.isSubmitModalOpen = true;
    }

  }

  closeSubmitModel() {
    this.isSubmitModalOpen = false;
  }

  submitCancellationMandates() {
    if (this.selectedContractsData.length > 0) {
      this.submitCancellAutoPayMandates();
      this.isSpinner = false;
    } else {
      this.showToast(this.contractSelectValidationMessage, "error");
    }

  }


  setDisabledEnabledCheckbox(event) {

    if (this.isMobileNumSet) {

      if (this.template.querySelector(".custom-checbox-dummy").classList.contains("custom-checbox-logic-grey")) {
        this.template.querySelector(".custom-checbox-dummy").classList.remove("custom-checbox-logic-grey");
        this.template.querySelector(".custom-checbox-dummy").classList.add("custom-checbox-logic-white");
      }


    } else {

      if (this.template.querySelector(".custom-checbox-dummy").classList.contains("custom-checbox-logic-white")) {
        this.template.querySelector(".custom-checbox-dummy").classList.remove("custom-checbox-logic-white");
        this.template.querySelector(".custom-checbox-dummy").classList.add("custom-checbox-logic-grey");
      }
      if (this.selectedContractsData.length > 0) {
        this.resetSelection(event);
      }


    }

  }

  performRowSeletionAction(event) {
    var selectedRowDetails = event.detail.selectedRowDetails; //selected rows data

    //Next_Invoice_Date__c

    var selectedContracts = [];
    var selectedPaymentDatesWithInTenDays = [];
    var selectedPaymentWithPendingStatus = [];
    if (this.isMobileNumSet) {

      //Date Logic
      var todaysDate = new Date();
      todaysDate.setUTCDate(todaysDate.getDate());
      todaysDate.setHours(0, 0, 0, 0);

      var after10DaysOfTodaysDate = new Date();
      after10DaysOfTodaysDate.setUTCDate(after10DaysOfTodaysDate.getDate() + 10);
      after10DaysOfTodaysDate.setHours(0, 0, 0, 0);
      //console.log('check todays date--'+todaysDate);
      //console.log('check after10DaysOfTodaysDate--'+after10DaysOfTodaysDate);

      for (var i = 0; i < selectedRowDetails.length; i++) {

        selectedContracts.push(selectedRowDetails[i]);

        var nextPaymentDateOfContract = selectedRowDetails[i].Next_Invoice_Date__c;
        var nextPaymentDateOfContractMod =  nextPaymentDateOfContract.replace(/-/g, '\/');
       // console.log('check nextPaymentDateOfContract date11--'+nextPaymentDateOfContract);
        var nextPaymentDate = new Date(nextPaymentDateOfContractMod);
       // console.log('check nextPaymentDate 1112 date--'+nextPaymentDate);
       
        nextPaymentDate.setUTCDate(nextPaymentDate.getDate());
        nextPaymentDate.setHours(0, 0, 0, 0);
        //console.log('check nextPaymentDate date--'+nextPaymentDate);
        if (nextPaymentDate >= todaysDate && nextPaymentDate <= after10DaysOfTodaysDate && selectedRowDetails[i].Mandate_Status__c != PENDING) {
          selectedPaymentDatesWithInTenDays.push(selectedRowDetails[i]);
        }

        if (selectedRowDetails[i].Mandate_Status__c == PENDING) {
          selectedPaymentWithPendingStatus.push(selectedRowDetails[i]);
        }

        //console.log("nextPaymentDateOfContract");
        //console.log(nextPaymentDateOfContract);

      }

      this.selectedContractsData = selectedContracts;


      if (selectedPaymentDatesWithInTenDays.length > 0) {
        this.showToast(this.errorMessageOfAutoPayment, "error");
        this.iSPaymnetInNextTenDays = true;
      } else {
        this.iSPaymnetInNextTenDays = false;
      }

      if (selectedPaymentWithPendingStatus.length > 0) {
        this.showToast(this.errorMessageOfPendingStatus, "error");
        this.iSPaymnetInPending = true;
      } else {
        this.iSPaymnetInPending = false;
      }


    }


  }

  //get value from parnet event
  @api
  setMobileFlagFromParent(event, phoneFlag, mobileNumber, contactId, mobileCode) {
    this.isMobileNumSet = phoneFlag;
    this.setDisabledEnabledCheckbox(event);
    this.mobileNumber = mobileNumber;
    this.contactId = contactId;
    this.mobileCode = mobileCode;
  }

  showToast(message, variant) {

    if (variant == "success") {
      const evt = new ShowToastEvent({
        title: variant,
        message: message,
        variant: variant,
        mode: 'dismissable'
      });
      this.dispatchEvent(evt);
    } else {
      const evt = new ShowToastEvent({
        message: message,
        variant: variant,
        mode: 'dismissable'
      });
      this.dispatchEvent(evt);
    }

  }
}