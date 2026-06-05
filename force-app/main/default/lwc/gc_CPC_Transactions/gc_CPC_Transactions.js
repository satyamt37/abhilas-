import { LightningElement, track, wire, api } from "lwc";
import { getRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import CAT_CREDIT_TRANSACTION from '@salesforce/label/c.GC_CPC_CAT_Credit_Transaction';
import ORDER_NUMBER from '@salesforce/label/c.GC_CPC_Order_Number';
import TRANSACTING_ACCOUNT_NUMBER from '@salesforce/label/c.GC_CPC_Transacting_Account_Number';
import DEALER_CUSTOMER_NUMBER from '@salesforce/label/c.GC_CPC_Dealer_Customer_Number';
import DEALER_INVOICE_NUMBER from '@salesforce/label/c.GC_CPC_Dealer_Invoice_Number';
import LOCATION from '@salesforce/label/c.GC_CPC_Location';
import START_DATE from '@salesforce/label/c.GC_CPC_Start_Date';
import END_DATE from '@salesforce/label/c.GC_CPC_End_Date';
import NEED_HELP from '@salesforce/label/c.GC_CPC_Need_Help';
import RESET from '@salesforce/label/c.GC_CPC_Reset';
import APPLY_FILTER from '@salesforce/label/c.GC_CPC_Apply_Filter';
import EXPORT_TO_SPREADSHEET from '@salesforce/label/c.GC_CPC_Export_To_Spreadsheet';
import CAT_CREDIT_NUMBER from '@salesforce/label/c.GC_CPC_Cat_Credit_Number';
import TRANSACTING_ACCT_ENDING_IN from '@salesforce/label/c.GC_CPC_Transacting_Acct_Ending_In';
import TRANSACTION_DATE from '@salesforce/label/c.GC_CPC_Transaction_Date';
import TRANSACTION_AMOUNT from '@salesforce/label/c.GC_CPC_Transaction_Amount';
import VIEW from '@salesforce/label/c.GC_CPC_View';
import PER_PAGE from '@salesforce/label/c.GC_CPC_Per_Page';
import SEARCH_TABLE_VALUE from '@salesforce/label/c.GC_CPC_Search_Table_Value';
import DATE_RANGE_EXCEED_MESSAGE from '@salesforce/label/c.GC_CPC_Date_Range_Exceed_Message';
import please_choose_date_range from "@salesforce/label/c.GC_CA_PleaseChooseDateRangeForDateFiltering";
import StartDate_EndDate_validation_message from "@salesforce/label/c.GC_CA_ErrorMessageForStartAndEndDateValidation";
import StartDate_EndDate_blank_value_validation_message from "@salesforce/label/c.GC_CA_PleaseEnterBothStartDateAndEndDate";
import MY_LOCATIONS from "@salesforce/label/c.GC_CPC_My_Locations";
import ALL_LOCATIONS from "@salesforce/label/c.GC_CPC_All_Locations";

/* START: Added new labels under story 20496 */
import CUSTOMER_NAME from "@salesforce/label/c.GC_CPC_Customer_Name";
import AUTHORIZED_USER from "@salesforce/label/c.GC_CPC_Authorized_User";
import DEALER_REP from "@salesforce/label/c.GC_CPC_Dealer_Rep";
import CREDITS_APPLIED from "@salesforce/label/c.GC_CPC_Credits_Applied";
import INVOICE_REMAINING_AMOUNT from "@salesforce/label/c.GC_CPC_Invoice_Remaining_Amount";
import EXCESS_SPEND from "@salesforce/label/c.GC_CPC_Excess_Spend";
/* END: Added new labels under story 20496 */
import ORIGINATION_SYSTEM from '@salesforce/label/c.GC_CPC_Origination_System';
/* START: Added new labels under story 32458 */
import Transaction_Number from "@salesforce/label/c.GC_CPC_TransactionNumber";
import CUSTOMER_Contact from "@salesforce/label/c.GC_CPC_CustomerContact";
import CatCredit_Number from "@salesforce/label/c.GC_CPC_Cat_Credit_Number";
import CreatedBy from "@salesforce/label/c.GC_CPC_CreatedBy";
/* END: Added new labels under story 32458 */

import getTransactionsData from '@salesforce/apex/GC_CPC_TransactionsController.getTransactionsRecord';
import getLocationData from '@salesforce/apex/GC_CPC_TransactionsController.getLocation';
import getSupportPhoneNumber from '@salesforce/apex/GC_CPC_TransactionsController.getSupportPhoneNumber';

import USER_ID from '@salesforce/user/Id';
import USER_CONTACT_ID from '@salesforce/schema/User.ContactId';
import USER_MY_LOCATION from '@salesforce/schema/User.Contact.Dealer_Location__c';
import USER_ALL_LOCATION from '@salesforce/schema/User.Contact.Account.Dealer_Code_del__c';

import { loadStyle } from "lightning/platformResourceLoader";
import gC_Cpc_Css from "@salesforce/resourceUrl/GC_CPC_CSS1";
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";

const DATATABLE_TEMPLATE = 'c-gc-_-c-a-_-data-table-generic';

const columns = [
  {
      label: CAT_CREDIT_NUMBER,
      fieldName: 'CatPrepaidNumber',
      type: 'text',
        sortable: true,
        cellAttributes: {
            alignment: 'left',
            class:'cellWrapClass'
        }
  },
  {
    label: TRANSACTING_ACCT_ENDING_IN,
    fieldName: 'TransactingAccountNumber',
    type: 'text',
    iconPosition:'right',
        sortable: true,
        cellAttributes: {
            alignment: 'left',
            class:'cellWrapClass'
        }
  },
  {
    label: DEALER_INVOICE_NUMBER,
    fieldName: 'DealerInvoiceNumber',
    type: 'text',
        sortable: true,
        cellAttributes: {
            alignment: 'left',
            class:'cellWrapClass'
        }
  },
  {
    label: DEALER_CUSTOMER_NUMBER,
    fieldName: 'DealerCustomerNumber',
    type: 'text',
        sortable: true,
        cellAttributes: {
            alignment: 'left',
            class:'cellWrapClass'
        }
  },
  {
    label: TRANSACTION_DATE,
    fieldName: 'CPC_Transaction_Date__c',
    type: 'date',
    sortable: true,
    wrapText: true,
    typeAttributes: {
        timeZone: "GMT"
    },
    cellAttributes: {
        alignment: 'left'
    }
  },
  {
    label: TRANSACTION_AMOUNT,
    fieldName: 'CPC_Transaction_Amount__c',
    type: 'currency',
        sortable: true,
        typeAttributes: {
            currencyCode: {
                fieldName: 'CurrencyIsoCode'
            },
            currencyDisplayAs: "code",
            style: "currency",
        },
        cellAttributes: {
            alignment: 'center',
            class:'cellWrapClass'
        }
  },
]; 
const date = new Date();
export default class Gc_CPC_Transactions extends LightningElement {

  encryptedData;
  
  userId = USER_ID;
  contactId = USER_CONTACT_ID;
  
  /* START: Added for 31021 */
  @api showheadertransactionreport = false;
  /* END: Added for 31021 */

  @wire(getRecord, { recordId: "$userId", fields: [USER_CONTACT_ID] })
  userDetails({ error, data }) {
    if (error) {
        this.error = error;
    } else if (data) {
      this.contactId = data.fields.ContactId.value;
      // console.log('ContactId wire : '+data.fields.ContactId.value);
      this.getLocation();
      // if (data.fields.Contact.value != null) {
      //   // this.allLocation = data.fields.Contact.value.fields.Dealer_location__c.value;
      //   // this.allLocation = data.fields.Contact.value;
      // }
      // if (data.fields.Contact.value != null) {
      //     // this.myLocation = data.fields.Contact.value.fields.Account.value.fields.Dealer_Code_Del__c.value;
      //     // this.myLocation = data.fields.Contact.value.fields.Account.value;
      // }
        // Get user portal locale for currency formatting
        if (data.fields.Portal_Locale__c.value != null) {
          this.userPortalLocale = data.fields.Portal_Locale__c.value.replace('_', '-');
        }
        // Get user portal country for support phone number
        if (data.fields.Portal_Country__c.value != null) {
          this.userPortalCountry = data.fields.Portal_Country__c.value;
        }
    }
}

    // APIs for DataTableGeneric
    @track columnList = [];
    @api transactionsData = [];
    searchPlaceholderLabel = 'search_value_label';
    isBlankDataFound = false;
    // NOTE: For existing behavior, keep this field false
    useCustomDataTypes = true;
    supportPhoneNumber = '';
    trackSpinner = true;
    isSearch = false;

    @api isModalPopUpOpen = false;
    @api isConfirmModalPopUpOpen = false;
    modalPopUpData = [];

    // Fields for Data inputs
    todayDate = date.getFullYear()+'-'+(date.getMonth()+1)+'-'+(date.getDate());
    todayDateLess7 = date.getFullYear()+'-'+(date.getMonth()+1)+'-'+(date.getDate());
    inputOrderNumber = null; //a3r78000000EMuYAAW
    inputTransactingAccountNumber = null;
    inputDealerCustomerNumber = null;
    inputDealerInvoiceNumber = null;
    inputStartDate;// = this.todayDateLess7.toString();
    inputEndDate;// = this.todayDate.toString();
    endDateTemp;
    inputLocation;
    myLocationTemp;
    allLocationTemp;
    myLocation = this.myLocationTemp;
    allLocation = this.allLocationTemp;
    value = 'My Location';
    error;

    // Labels
    transactionsLabels = {
      CAT_CREDIT_TRANSACTION,
      ORDER_NUMBER,
      TRANSACTING_ACCOUNT_NUMBER,
      DEALER_CUSTOMER_NUMBER,
      DEALER_INVOICE_NUMBER,
      LOCATION,
      START_DATE,
      END_DATE,
      NEED_HELP,
      RESET,
      APPLY_FILTER,
      EXPORT_TO_SPREADSHEET,
      CAT_CREDIT_NUMBER,
      TRANSACTING_ACCT_ENDING_IN,
      TRANSACTION_DATE,
      TRANSACTION_AMOUNT,
      VIEW,
      PER_PAGE,
      SEARCH_TABLE_VALUE,
      DATE_RANGE_EXCEED_MESSAGE,
      please_choose_date_range,
      StartDate_EndDate_validation_message,
      StartDate_EndDate_blank_value_validation_message,
      MY_LOCATIONS,
      ALL_LOCATIONS,
      Transaction_Number,
      CUSTOMER_Contact,
      CatCredit_Number,
      CreatedBy
    };

    // APIs for ExportToExcel
    @track hrefdata; 
    exportFileName;
    columnHeaders;
    columnFieldNames;
    columnFieldTypes;
    userPortalCountry = 'US';  // default to US
    userPortalLocale = 'en-us';  // default to US

    // APIs for Order Details modal
    orderName = '';
    keepModalOpen = false;

  get options() {
    return [
        { label: MY_LOCATIONS, value: 'My Location' },
        { label: ALL_LOCATIONS, value: 'All Locations'},
    ];
  }

  connectedCallback(){
    loadStyle(this, gC_Cpc_Css + "/datatablegeneric.css");
    loadStyle(this, gC_Cpc_Css + "/transaction.css");
    this.handleDefaultDate();
    //this.getTransactions();
    // console.log('Check 1'+'\n'
    //   + '[#] error: '+this.error+'\n'
    //   + '[#] ID: '+this.userId+'\n'
    //   + '[#] inputLocation: '+this.inputLocation+'\n'
    //   + '[#] myLocation: '+this.myLocation+'\n'
    //   + '[#] allLocation: '+this.allLocation+'\n'
    //   + '[#] Date: '+this.todayDate+'\n'
    //   + '[#] Date cal: '+this.todayDate+'\n'
    // )
    this.getPhoneNumber();
    let tableColumns = [];
    if (this.useCustomDataTypes) {
      tableColumns.push(
        {
          label: ORDER_NUMBER,
          fieldName: 'Name',
          sortable: true,
          cellAttributes: {
            alignment: 'left',
            class:'cellWrapClass'
          },
          type: 'customClickableType',
          typeAttributes: {
            handleClick: this.handleCustomClick,
            value: { fieldName: 'Name' }
          }
        }
      );
    } else {
      tableColumns.push(
        {
          label: ORDER_NUMBER,
          fieldName: 'Name',
          type: 'text',
          sortable: true,
          cellAttributes: {
            alignment: 'left',
            class:'cellWrapClass'
          }
        }
      );
    }

    tableColumns.push(...columns);
    this.columnList = tableColumns;
    // NOTE: [SB] Keep this last
    this.prepareExport();
  }

  renderedCallback() {
    // Using resetData() to set DataTableGeneric's tracked field 'trackSpin' to false
    if (this.trackSpinner) {
      //console.log('[SB] renderedCallback: resetData() for DataTableGeneric');
      this.trackSpinner = false;
      this.reloadDataTableGeneric([]);
    }
  }

  handleCustomClick(event) {
    //console.log('[SB] handleCustomClick event: ', event);
    // [SB] Dispatch another CustomEvent for 'gc_CPC_Transactions' component.
    // This new CustomEvent needs to have 'bubbles' property set to 'true'.
    const newEvent = new event.constructor('cellclick', {
      composed: true,
      bubbles: true,
      cancelable: true,
      detail: event.detail,
    });
    this.dispatchEvent(newEvent);
  }

  handleDefaultDate(){
        /*START Set Default Date Range  */
      //Start Date
      var startDate= new Date();
      startDate.setDate(startDate.getDate() - 7);
      var dd = String(startDate.getDate()).padStart(2, '0');
      var mm = String(startDate.getMonth() + 1).padStart(2, '0');
      var yyyy = startDate.getFullYear();
      //2022-10-02
      startDate = yyyy+"-"+mm+"-" + dd ;
      this.inputStartDate=startDate;
      // this.startDateTemp=startDate;

      ///end date
      var today = new Date();
      var dd = String(today.getDate()).padStart(2, '0');
      var mm = String(today.getMonth() + 1).padStart(2, '0');
      var yyyy = today.getFullYear();
      //2022-10-02
      today = yyyy+"-"+mm+"-" + dd ;
      this.inputEndDate=today;
      // this.endDateTemp=today;
      /*END Set Default Date Range  */
    }

  getLocation(){
    const contactId = this.contactId;
    getLocationData({
      contactId : contactId
    }).then((result) => {
      this.myLocationTemp = result[0].Dealer_Location__r.Name;
      this.allLocationTemp = result[0].Account.Dealer_Code_del__c;
      this.myLocation = this.myLocationTemp;
      // console.log('# capture value: '+this.myLocationTemp+'/'+this.allLocationTemp);
      this.transactionsData = [];
      this.getTransactions();
    }).catch((error) => {
      //console.log("Error in getLocationData: ");
    });
    
  }

  getPhoneNumber() {
    const countryCode = this.userPortalCountry;
    getSupportPhoneNumber({
      countryCode : countryCode
    }).then((result) => {
      // console.log('getSupportPhoneNumber result: ', result);
      this.supportPhoneNumber = result;
    }).catch((error) => {
      //console.log("Error in getSupportPhoneNumber: ");
    }); 
  }

  getTransactions(){
    // console.log('#: '+this.myLocationTemp+'/'+this.allLocationTemp);

    const transactionData = {    
      orderNumber : this.inputOrderNumber,
      transactingAccountNumber : this.inputTransactingAccountNumber,
      dealerCustomerNumber : this.inputDealerCustomerNumber,
      dealerInvoiceNumber : this.inputDealerInvoiceNumber,
      myLocation : this.myLocation,
      allLocation : this.allLocation,
      startDate : this.inputStartDate,
      endDate : this.inputEndDate
    
    }

    this.monthDiff = (this.inputEndDate - this.inputStartDate);

    const rawData = btoa(JSON.stringify(transactionData));

    getsignedEncryption({
      token: rawData
  })
  .then((result) => {
      this.encryptedData = result;
    
    // console.log('Check Input Values' + '\n'
    //             + '[#] orderNumber: '+ orderNumber + '\n'
    //             + '[#] transactingAccountNumber: '+ transactingAccountNumber + '\n'
    //             + '[#] dealerCustomerNumber: '+ dealerCustomerNumber + '\n'
    //             + '[#] dealerInvoiceNumber: '+ dealerInvoiceNumber + '\n'
    //             + '[#] myLocation: '+ myLocation + '\n'
    //             + '[#] allLocation: '+ allLocation + '\n'
    //             + '[#] startDate: '+ startDate + '\n'
    //             + '[#] endDate: '+ endDate + '\n'
    //             );
    /*
     orderNumber : orderNumber,
        transactingAccountNumber : transactingAccountNumber,
        dealerCustomerNumber : dealerCustomerNumber,
        dealerInvoiceNumber : dealerInvoiceNumber,
        myLocation : myLocation,
        allLocation : allLocation,
        startDate : startDate,
        endDate : endDate
    */

    getTransactionsData({
      token : this.encryptedData
      }).then((result) => {
          //console.log('[#] getTransactionsData: '+ JSON.stringify(result));
          this.transactionsData = JSON.parse(JSON.stringify(result));
          this.transactionsData.forEach(function (row) {
            // console.log('[#] rowDataLevel 1: ' + JSON.stringify(row));
            // console.log('[#] rowDataLevel 2: ' + JSON.stringify(row.CPC_Prepaid_Credit_POS_Order__r));
            for(var i=0;result.length>i; i++){
              row.TransactionNumberobj=row.Name;//32458
              if(row.CPC_Transacting_Account_Number__c != undefined){
                row.TransactingAccountNumber = String(row.CPC_Transacting_Account_Number__c).slice(-4);
                // console.log('[#] accNumber: '+row.CPC_Transacting_Account_Number__c);
              }
            }
            if (row.CPC_Prepaid_Credit__r != undefined) {
              row.CatPrepaidNumber= row.CPC_Prepaid_Credit__r.Name;
            }
            if (row.CPC_Prepaid_Credit_POS_Order__r != undefined) {
              // console.log('[#] row: ' + '\n'
              // + 'Name: ' + row.CPC_Prepaid_Credit_POS_Order__r.Name + '\n'
              // + 'DealerInvoiceNumber: ' + row.CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Invoice_Number__c + '\n'
              // + 'DealerCustomerNumber: ' + row.CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Customer_Number__c + '\n'
              // + 'TransactionAccountName: ' + row.CPC_Prepaid_Credit_POS_Order__r.CPC_Transacting_Account_Name__c + '\n'
              // + 'TransactingContactName: ' + row.CPC_Prepaid_Credit_POS_Order__r.CPC_Transacting_Contact_Name__c + '\n'
              // + 'DealerName >> Dealer_Name__c: ' + row.CPC_Prepaid_Credit_POS_Order__r.Dealer_Name__c + '\n'
              // // + 'DealerName >> CreatedBy.Name: ' + JSON.stringify(row.CPC_Prepaid_Credit_POS_Order__r) + '\n' //.CreatedBy.Name
              // + 'DealerInvoiceAmount: ' + row.CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Invoice_Amount__c + '\n'
              // + 'OrderSpentAmount: ' + row.CPC_Prepaid_Credit_POS_Order__r.CPC_POS_Order_Spent_Amount__c + '\n'
              // // + 'invoiceRemainingAmount: ' + row.CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Invoice_Amount__c + row.CPC_Prepaid_Credit_POS_Order__r.CPC_POS_Order_Spent_Amount__c + '\n'
              // )
                row.Name= row.CPC_Prepaid_Credit_POS_Order__r.Name;
                row.DealerInvoiceNumber = row.CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Invoice_Number__c;
                row.DealerCustomerNumber = row.CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Customer_Number__c;
                /* STATRT: map new fileds for array index under story 20496 */
                row.TransactionAccountName = row.CPC_Prepaid_Credit_POS_Order__r.CPC_Transacting_Account_Name__c;
                row.TransactingContactName = row.CPC_Prepaid_Credit_POS_Order__r.CPC_Transacting_Contact_Name__c;
                row.DealerName = row.CPC_Prepaid_Credit_POS_Order__r.Creator_Name__c;
                //row.DealerInvoiceAmount = row.CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Invoice_Amount__c;30176
                row.DealerInvoiceAmount = row.CPC_Transaction_Amount__c;
                row.OrderSpentAmount = row.CPC_Prepaid_Credit_POS_Order__r.CPC_POS_Order_Spent_Amount__c;
                row.invoiceRemainingAmount = row.CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Invoice_Amount__c + row.CPC_Prepaid_Credit_POS_Order__r.CPC_POS_Order_Spent_Amount__c;
                /* END: map new fileds for array index under story 20496 */
            }
          });

          this.reloadDataTableGeneric(this.transactionsData);

          // If data is available, apply default sorted column and direction
          if (this.transactionsData.length) {
            this.template.querySelector(DATATABLE_TEMPLATE).applySortData('CPC_Transaction_Date__c', 'desc');
          }

          // US 26485: When an order is returned, we are reloading all transactions
          // This one keeps Order Details modal open, but updates its data table
          if (this.keepModalOpen && this.orderName != '') {
            this.openModalPopUp({detail : this.orderName});
            this.keepModalOpen = false;
          }          

      }).catch((error) => {
          //console.log("Error in getTransactionsData: "+JSON.stringify(error));
      });
      }).catch((error) => {
      this.showErrorToast(error.message);
      }); 
    
  }
  handleOrderNumber(event){
    this.inputOrderNumber = event.target.value;
    if(this.inputOrderNumber == ''){
      this.inputOrderNumber = null;
    }else{
      this.inputOrderNumber = event.target.value;
    }
  }
  handleTransactingAccountNumber(event){
    this.inputTransactingAccountNumber = event.target.value;
    if(this.inputTransactingAccountNumber == ''){
      this.inputTransactingAccountNumber = null;
    }else{
      this.inputTransactingAccountNumber = event.target.value;
    }
  }
  handleDealerCustomerNumber(event){
    this.inputDealerCustomerNumber = event.target.value;
    if(this.inputDealerCustomerNumber == ''){
      this.inputDealerCustomerNumber = null;
    }else{
      this.inputDealerCustomerNumber = event.target.value;
    }
  }
  handleDealerInvoiceNumber(event){
    this.inputDealerInvoiceNumber  = event.target.value;
    if(this.inputDealerInvoiceNumber == ''){
      this.inputDealerInvoiceNumber = null;
    }else{
      this.inputDealerInvoiceNumber = event.target.value;
    }
  }
  handleLocation(event){
    let selectedLabel = event.target.options.find(opt => opt.value === event.detail.value).value;
    this.inputLocation = selectedLabel;//event.target.value

    // console.log(
    //   'Check location: '+'\n'
    //   + '[#] myLocationTemp: '+this.myLocationTemp+'\n'
    //   + '[#] allLocationTemp: '+this.allLocationTemp+'\n'
    // );

    if(this.inputLocation == 'My Location'){
      this.myLocation =  this.myLocationTemp;
      this.allLocation = null;
    }
    if(this.inputLocation == 'All Locations'){
      this.myLocation =  null;
      this.allLocation = this.allLocationTemp;
    }
  }
  handleStartDate(event){
    this.inputStartDate  = event.target.value;
  }
  handleEndDate(event){
    this.inputEndDate  = event.target.value;
  }
    //to show error message
    showErrorToast(message) {
      const evt = new ShowToastEvent({
        message: message,
        variant: "error",
        mode: "pester"
      });
      this.dispatchEvent(evt);
    }
  checkEndDateGreaterThanStartDate() {
    // console.log(
    //   'Check location: '+'\n'
    //   + '[#] myLocationTemp: '+this.myLocation+'\n'
    //   + '[#] allLocationTemp: '+this.allLocation+'\n'
    // );
    if(this.inputStartDate == null || this.inputEndDate == null){
      this.showErrorToast(please_choose_date_range);
      return;
    }
     /// Temp end date
      var tempEndDate= new Date(this.inputEndDate);
      tempEndDate.setDate(tempEndDate.getDate() - 90);
      var dd = String(tempEndDate.getDate()).padStart(2, '0');
      var mm = String(tempEndDate.getMonth() + 1).padStart(2, '0');
      var yyyy = tempEndDate.getFullYear();
      //2022-10-02
      tempEndDate = yyyy+"-"+mm+"-" + dd ;
      this.endDateTemp=tempEndDate;
      if (Date.parse(this.endDateTemp) >= Date.parse(this.inputStartDate)) {
        this.showErrorToast(DATE_RANGE_EXCEED_MESSAGE);
        return;
      }

    if (
      this.inputEndDate == null ||
      this.inputEndDate == undefined ||
      this.inputEndDate == "" ||
      this.inputStartDate == null ||
      this.inputStartDate == undefined ||
      this.inputStartDate == ""
    ) {
      this.showErrorToast(StartDate_EndDate_blank_value_validation_message_Lable);
    } else if (Date.parse(this.inputEndDate) <= Date.parse(this.inputStartDate)) {
      this.transactionsData = [];
      this.showErrorToast(StartDate_EndDate_validation_message);
    } else {
      this.template.querySelector(DATATABLE_TEMPLATE).applySortData(undefined, undefined);
      this.transactionsData = [];
      // this.transResponseTemp = [];
      //this.sortDataOnPostDate();
      this.getTransactions();
    }
  }
  handleStartDate(event) {
    this.inputStartDate = event.target.value;
    // this.checkEndDateGreaterThanStartDate();
  }

  handleEndDate(event) {
    this.inputEndDate = event.target.value;
    // this.checkEndDateGreaterThanStartDate();
  }
  applyFilter(){
    this.transactionsData = [];
    this.reloadDataTableGeneric(this.transactionsData);
    this.template.querySelector(DATATABLE_TEMPLATE).applySortData(undefined, undefined);
    this.checkEndDateGreaterThanStartDate();
    // this.transactionsData = [];
    // this.getTransactions();
  }

  resetFilter(){
    this.inputOrderNumber = null;
    this.inputTransactingAccountNumber = null;
    this.inputDealerCustomerNumber = null;
    this.inputDealerInvoiceNumber = null;
    this.myLocation = this.myLocationTemp;
    this.allLocation = null;
    this.template.querySelectorAll('lightning-combobox').forEach(each => {
      each.value = 'My Location';
    });
    this.handleDefaultDate();
    this.transactionsData = [];
    this.reloadDataTableGeneric(this.transactionsData);
    this.template.querySelector(DATATABLE_TEMPLATE).applySortData(undefined, undefined);
    this.getTransactions();
  }
  
  reloadDataTableGeneric(data) {
    //console.log('[SB] Reloading DataTableGeneric with: ' + JSON.stringify(data));
    const dataTableGeneric = this.template.querySelector(DATATABLE_TEMPLATE);
    dataTableGeneric.resetData();
    dataTableGeneric.initDataLoad(data, true);
  }

  prepareExport() {
    // Construct filename for exporting to spreadsheet
    const today = new Date();
    const YYYY = today.getFullYear().toString();
    const MM = (1 + today.getMonth()).toString().padStart(2, '0');
    const DD = today.getDate().toString().padStart(2, '0');
    const formattedDate = YYYY + MM + DD;
    this.exportFileName = 'Cat_Credits_Tran_Report_' + formattedDate + '.csv';
    // Get column headers for spreadsheet from datatable header
    let headers = this.columnList.map(column => column.label);
    /* START: Updated new fileds and updated array index under story 20496 */
    let colFieldNames = this.columnList.map(column => column.fieldName);
    let colFieldTypes = this.columnList.map(column => column.type);
    // headers.push('Excess Spend %'); // Disabled this line under story - 20496
      /* START: Updated new fileds and columns under story 32458 */
    headers.splice(0, 0, ORDER_NUMBER);
    headers.splice(1, 1, CatCredit_Number);//32458
    headers.splice(2, 2, TRANSACTING_ACCT_ENDING_IN);//32458
    headers.splice(3, 3, DEALER_INVOICE_NUMBER);
    headers.splice(4, 4, DEALER_CUSTOMER_NUMBER);
    headers.splice(5, 5, CUSTOMER_NAME);
    headers.splice(6, 6,  CUSTOMER_Contact);//32458 
    headers.splice(7, 7, Transaction_Number);//32458 
    headers.splice(8, 8, TRANSACTION_DATE);
    headers.splice(9, 9, TRANSACTION_AMOUNT);
    headers.splice(10, 10, CREDITS_APPLIED);
    headers.splice(11, 11, INVOICE_REMAINING_AMOUNT);
    headers.splice(12,12, EXCESS_SPEND);
    headers.splice(13, 13, CreatedBy);//32458 
    headers.splice(14,14, ORIGINATION_SYSTEM);

    colFieldNames.splice(0, 0,'Name');
    colFieldNames.splice(1, 1,'CatPrepaidNumber');
    colFieldNames.splice(2, 2,'TransactingAccountNumber');
    colFieldNames.splice(3, 3,'DealerInvoiceNumber');
    colFieldNames.splice(4, 4,'DealerCustomerNumber');
    colFieldNames.splice(5, 5,'TransactionAccountName');
    colFieldNames.splice(6, 6,'TransactingContactName');
    colFieldNames.splice(7, 7,'TransactionNumberobj');
    colFieldNames.splice(8, 8,'CPC_Transaction_Date__c');
    colFieldNames.splice(9, 9,'DealerInvoiceAmount');
    colFieldNames.splice(10, 10,'OrderSpentAmount');
    colFieldNames.splice(11, 11,'invoiceRemainingAmount');

    colFieldTypes.splice(0, 0, 'text');
    colFieldTypes.splice(1, 1, 'text');
    colFieldTypes.splice(2, 2, 'Number');
    colFieldTypes.splice(3, 3,'text');
    colFieldTypes.splice(4, 4,'text');
    colFieldTypes.splice(5, 5,'text');
    colFieldTypes.splice(6, 6,'text');
    colFieldTypes.splice(7, 7,'text');
    colFieldTypes.splice(8, 8,'text');
    colFieldTypes.splice(9, 9,'currency');
    colFieldTypes.splice(10, 10,'currency');
    colFieldTypes.splice(11, 11,'currency');
      /* END: Updated new fileds and columns under story 32458 */
    /* END: Updated new fileds and updated array index under story 20496 */

    this.columnHeaders = headers;
    this.columnFieldNames = colFieldNames; //this.columnList.map(column => column.fieldName);
    this.columnFieldTypes = colFieldTypes; //this.columnList.map(column => column.type);
  }

  exportToExcel(event) {
    // console.log("[SB] Export filename: " + this.exportFileName);

    if (this.transactionsData.length) {
      // console.log("[SB] userPortalLocale: " + this.userPortalLocale);
      // console.log("[SB] Transactions: " + JSON.stringify(this.transactionsData));

      const csvSeparator = ",";
      const newLineCharacter = "\n";
      let csvIterativeData = "";
      csvIterativeData += this.columnHeaders.join(csvSeparator);
      csvIterativeData += newLineCharacter;

      for (const row of this.transactionsData) {
        let rowData = this.columnFieldNames.map(
          (field, index) => {
            const fieldType = this.columnFieldTypes[index];
            const fieldValue = row[field];
            if (fieldType == 'text') {
              if (fieldValue != undefined && fieldValue.startsWith('0')) {
                // Preserve leading zeros of Order Number when opening with Excel
                return '="' + fieldValue + '"';
              }
              // Preserve comma in Account names
              return '"' + fieldValue + '"';
            } else if (fieldType == 'currency') {
              const formattedCurrency = new Intl.NumberFormat(
                this.userPortalLocale,
                {
                    style: 'currency',
                    currency: row.CurrencyIsoCode,
                    currencyDisplay: "code",
                }
              ).format(fieldValue);
              // Preserve comma in thousands separator
              return '"' + formattedCurrency + '"';
            }
            return fieldValue;
          }
        );
        
        if (row.CPC_Prepaid_Credit_POS_Order__r != undefined) {
          const invoiceAmount = parseFloat(row.CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Invoice_Amount__c);
          const spentAmount = parseFloat(row.CPC_Prepaid_Credit_POS_Order__r.CPC_POS_Order_Spent_Amount__c);
          
          const invalidAmounts = Number.isNaN(invoiceAmount) || Number.isNaN(spentAmount);
          if (!invalidAmounts) {
            const ratio = invoiceAmount / spentAmount;
            const validRatio = Number.isFinite(ratio);
            if (validRatio) {
              const excessSpendRatio = Math.abs(ratio);
              const formattedPercent = new Intl.NumberFormat(
                this.userPortalLocale,
                {
                    style: 'percent',
                    minimumFractionDigits: 2,
                    maximumFractionDigits: 2,
                }
              ).format(excessSpendRatio);
              // Preserve comma in thousands separator
              rowData.push('"' + formattedPercent + '"');
            } else {
              rowData.push('');
            }
          } else {
            rowData.push('');
          }
          rowData.push(row.DealerName);//32458

          // US 26229: Add Origination System to Transaction report as the last column
          rowData.push(row.CPC_Prepaid_Credit_POS_Order__r.CPC_Origination_System__c);
        }
        csvIterativeData += rowData.join(csvSeparator);
        csvIterativeData += newLineCharacter;
      }
      // console.log('[#]csvIterativeData: ' + csvIterativeData);
      this.hrefdata = "data:text/csv;charset=utf-8,%EF%BB%BF" + encodeURI(csvIterativeData); 
    }
  }

  // Modal pop-up methods
  openModalPopUp(event) {
      //console.log('[SB] openModalPopUp event.detail: ', event.detail);
      this.orderName = event.detail;
      this.modalPopUpData = this.transactionsData.filter(x => x.Name == this.orderName);
      //console.log('[SB] openModalPopUp modalPopUpData: ', JSON.stringify(this.modalPopUpData));
      this.isModalPopUpOpen = true;
  }

  closeModalPopUp(event) {
    this.isModalPopUpOpen = false;
    this.modalPopUpData = [];
  }

  cancelReturn(event) {
    this.isConfirmModalPopUpOpen = false;
    this.isModalPopUpOpen = true;
  }

  confirmReturn(event) {
    this.isModalPopUpOpen = false;
    this.isConfirmModalPopUpOpen = true;
  }

  reloadTransactions(event) {
    this.isConfirmModalPopUpOpen = false;
    this.isModalPopUpOpen = false;
    this.modalPopUpData = [];
    this.keepModalOpen = true;
    this.getTransactions();
  }

}