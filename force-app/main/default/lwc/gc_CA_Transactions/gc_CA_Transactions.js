import { LightningElement, track, api, wire } from "lwc";
import getTransactionData from "@salesforce/apex/GC_CA_TransactionsController.getTransactionsData";

import applyCreditsRequestModal from "c/gc_CA_ApplyCreditsRequestModal";
import getApplyCreditsOpenCases from "@salesforce/apex/GC_CA_ApplyCreditsRequestController.fetchApplyCreditsOpenCases";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

import account_number_in from "@salesforce/label/c.GC_CA_Account_Number";
import card_holder_name from "@salesforce/label/c.GC_CA_CardHolderName";
import payments from "@salesforce/label/c.GC_CA_Payments";
import post_date from "@salesforce/label/c.GC_CA_Post_Date";
import description from "@salesforce/label/c.GC_CA_Description";

import allCardBtnLabel from '@salesforce/label/c.GC_CA_AllCard';
import transactions_date from "@salesforce/label/c.GC_CA_TransactionDate";
import amount from "@salesforce/label/c.GC_CA_AmountLabel";
import start_date from "@salesforce/label/c.GC_CA_StartDate";
import end_date from "@salesforce/label/c.GC_CA_EndDate";
import please_choose_date_range from "@salesforce/label/c.GC_CA_PleaseChooseDateRangeForDateFiltering";
import export_to_spreadsheet from "@salesforce/label/c.GC_CA_ExportToSpreadsheet";
import reset from "@salesforce/label/c.GC_CA_Reset";
import apply_filter from "@salesforce/label/c.GC_CA_ApplyFilter";
import transactions from "@salesforce/label/c.GC_CA_Transactions";
import GC_CA_ApplyCreditsRequestSuccessTitleLbl from "@salesforce/label/c.GC_CA_ApplyCreditsRequestSuccessTitle";
import GC_CA_ApplyCreditsRequestSuccessBodyLbl from "@salesforce/label/c.GC_CA_ApplyCreditsRequestSuccessBody";
import StartDate_EndDate_validation_message from "@salesforce/label/c.GC_CA_ErrorMessageForStartAndEndDateValidation";
import search_value_label from "@salesforce/label/c.GC_CA_SearchValue";
import StartDate_EndDate_blank_value_validation_message from "@salesforce/label/c.GC_CA_PleaseEnterBothStartDateAndEndDate";

import account_label from "@salesforce/label/c.GC_CA_PaymentsHistoryAccount";
import invoice_bill_table from "@salesforce/label/c.GC_CA_Invoice_Bill_Table";
import dealer_invoice from "@salesforce/label/c.GC_CA_Dealer_Invoice";	 
import column_invoice from "@salesforce/label/c.GC_CA_InvoiceColumnName"; 	 
import invocie_bill_status from "@salesforce/label/c.GC_CA_InvoiceBillStatus";
import due_date from "@salesforce/label/c.GC_CA_Due_Date";
import original_amount from "@salesforce/label/c.GC_CA_OriginalAmount";
import open_amount from "@salesforce/label/c.GC_CA_Open_Amount";
import InvoiceLabel from "@salesforce/label/c.GC_CA_InvoiceLabel";
import invoice_type_label from '@salesforce/label/c.GC_CA_InvoiceTypeTransModel';
import no_matching_records_label from '@salesforce/label/c.GC_CA_Transactions_No_Matching_Records';
import get_transactions_generic_error_label from '@salesforce/label/c.GC_CA_Transactions_Generic_Error';
import postedTransactions from "@salesforce/label/c.GC_CA_Posted_Transactions"; 

import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

import getOutStandingAuthDetails from "@salesforce/apex/GC_CA_Fiserv_OutStandingAuthInqCtrl.getOutStandingAuthDetails";
import getLevel3TransactionsData from "@salesforce/apex/GC_CA_TransactionsController.getLevel3TransactionsData";
/* START: Added for 31140 */
import getAvialbleCreditFlag from "@salesforce/apex/GC_CPC_POS_AuthInputController.getAvailableCreditFlag";
/* END: Added for 31140 */


const statementColumns = [
  
  {
    label: account_label,
    fieldName: "Account",
    // sortable: true,
    type: "button",
    wrapText: true,
    variant:"base",
    initialWidth: 150,
    typeAttributes: {
      label: {
        fieldName: "Account"
      },
      variant: "base", 
      value: "transStatement",
      class: "buttTransInvoice",
      iconName: 'utility:new_window',
      iconPosition:'right',
      disabled: { fieldName: 'IsL3DataAvailable'}
    },
    cellAttributes: {
      alignment: "left"
    }
  },

  // {
  //   label: account_label,
  //   fieldName: "accountName",
  //   type: "text",
  //   initialWidth:150,
  //   wrapText: true,
  //   sortable: true,
  //   cellAttributes: {
  //     alignment: "left"
  //   }
  // },

  {
    label: invoice_type_label,
    fieldName: "creditTransTypeDesc",
    type: "text",
    wrapText: true,
    sortable: true,
    cellAttributes: {
      alignment: "left"
    }
  },
  {
    label: column_invoice,   //replace payments with  description ALM bug 52
    fieldName: "Invoice",
    type: "text",
    wrapText: true,
    sortable: true,
    cellAttributes: {
      alignment: "left"
    }
  },
  {
    label: description,   //replace payments with  description ALM bug 52
    fieldName: "payments",
    type: "text",
    wrapText: true,
    sortable: true,
    cellAttributes: {
      alignment: "left"
    }
  },
  /*{
    label: post_date,
    fieldName: "postDate",
    type: "date",
    sortable: true,
    wrapText: true,
    typeAttributes: {
      timeZone: "GMT"
    },
    cellAttributes: {
      alignment: "left"
    }
  },*/
  {
    label: transactions_date,
    fieldName: "transactionDate",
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
    label: amount,
    fieldName: "amount",
    type: "currency",
    sortable: true,
    wrapText: true,
    typeAttributes: {
      currencyCode: {
        fieldName: "currencyCode"
      },
      currencyDisplayAs: "code",
      style: "currency"
    },
    cellAttributes: {
      alignment: "left"
    }
  }
];
  
const invoiceColumns = [

  {
    label: account_label,
    fieldName: "Account",
    type: "button",
    wrapText: true,
    variant:"base",
    initialWidth: 150,
    typeAttributes: {
      label: {
        fieldName: "Account"
      },
      variant: "base", 
      value: "transInvoice",
      class: "buttTransInvoice",
      iconName: 'utility:new_window',
      iconPosition:'right',
      disabled: { fieldName: 'IsL3DataAvailable'}
    },
    cellAttributes: {
      alignment: "left"
    }
  },
  {
    label: description,
    fieldName: "creditTransTypeDesc",
    type: "text",
    wrapText: true,
    sortable: true,
    cellAttributes: {
      alignment: "left"
    }
  },
  {
    label: InvoiceLabel,
    fieldName: "Invoice",
    type: "text",
    sortable: true,
    cellAttributes: {
      alignment: "center",
      class: "cellWrapClass"
    }
  },
  {
    label: invocie_bill_status,
    fieldName: "invoiceStatus",
    type: "text",
    sortable: true,
    wrapText: true,
    cellAttributes: {
      alignment: "left"
    }
  },

  {
    label: due_date,
    fieldName: "dueDate",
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
    label: original_amount,
    fieldName: "OriginalAmount",
    type: "currency",
    sortable: true,
    initialWidth: 170,
    typeAttributes: {
      currencyCode: {
        fieldName: "currencyCode"
      },
      currencyDisplayAs: "code",
      style: "currency"
    },
    cellAttributes: {
      alignment: "center",
      class: "cellWrapClass"
    }
  },
  {
    label: open_amount,
    fieldName: "OpenAmount",
    type: "currency",
    sortable: true,
    typeAttributes: {
      currencyCode: {
        fieldName: "currencyCode"
      },
      currencyDisplayAs: "code",
      style: "currency"
    },
    cellAttributes: {
      alignment: "center",
      class: "cellWrapClass"
    }
  }
];
const RENTALS="Rental";
const SALES="Sales";
const SERVICE="Service";
const PARTS="Parts";
const REBUILD="Rebuild";


  
export default class Gc_CA_Transactions extends LightningElement {
  
  @track btnLabel = allCardBtnLabel;
  @api catCardListUrl = "gc-ca-list-cca";
  @track accountId;
  @api accNumber;
  @track accName;
  @track accountDetails;
  @track startDate;
  @track endDate;
  @track startDateTemp;
  @track endDateTemp;
  @api isSpinner = false;
  @api loadSpinners = false;
  @api searchPlaceholderLabel = search_value_label;
  loadSpinners = true;
  parameters = {};
  @api transResponse = [];
  @api transResponseTemp = [];
  @track transResponseAllData=[];
  @api isSearch;
  @api isBlankDataFound;
  @track isInvoice;
  @api setFlag;
  isSearch = true;
  setFlag=true;
  invoiceColumnsList = invoiceColumns;
  statementColumnsList = statementColumns;
  isDisplayingTransactions = true;
  transactionsLables = {
    account_number_in,
    card_holder_name,
    column_invoice,
    payments,
    post_date,
    transactions,
    amount,
    start_date,
    end_date,
    please_choose_date_range,
    export_to_spreadsheet,
    reset,
    apply_filter,
    transactions_date,
    StartDate_EndDate_validation_message,
    search_value_label,
    StartDate_EndDate_blank_value_validation_message,
    account_label,
    invoice_bill_table,
    dealer_invoice,
    invocie_bill_status,
    due_date,
    original_amount,
    open_amount,
    invoice_type_label,
    InvoiceLabel,
    postedTransactions
  };
  @track hrefdata; 
  @track exportFileName; 
  @api isModelPopUpOpen=false;
  isLevel3DataLoded=false;
  popupModelTableColumn=[];
  popupModelTableData=[];
  popupModelTableWholeData=[];
  rentalData=[];
  popRowDetails=[];
  setBigHeaderFlag = false;
  pageSizeVisibleInDataTable = true;
  peginationVisibleInDataTable = true;
  showDatatableHeader = true;
  showDateFilter = true;

  dateFilterEventBubbles = true;
  dateFilterEventComposed = true;
  //54145 added dateFilterSelectedValue property to pass the selected date filter option to data table generic
  //and set it to last_month as default selected date filter option.
  dateFilterSelectedValue = 'LAST_THIRTY_DAYS'; //updated to last thirty days as default selected date filter option per US-96998
  showCustomDateSelection = false;

  /* START: Added under 31140 */
  @track isOpenCredits = false;
  @track enableAvailableCredits = false;
  /* END: Added under 31140 */
  processingApplyCreditsRequestOpenCase = false;
  

  connectedCallback() {
    loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
    loadStyle(this, gC_Ca_Css + "/transaction.css");

    this.parameters = this.getQueryParameters();
    //console.log("check param--" + JSON.stringify(this.parameters));
    if (this.parameters) {
      if (this.parameters.id) {
        this.accountId = this.parameters.id;
      }
    }
    //console.log('***this.accountId ***'+this.accountId );
    if (this.accountId != undefined) {
      //54145
      //this.getTransData();
      this.getDefaultLastMonthTransactionsData();
    }
    if (this.parameters.accNo) {
      this.accNumber = this.parameters.accNo;
    }

    

    /* START: Added for 31140 */
    this.checkAvialbleCreditFlag();
    /* END: Added for 31140 */

  }
  
  showApplyCreditsSuccessModal() {
    let configs = {
      screen : 'Success',
      content : GC_CA_ApplyCreditsRequestSuccessBodyLbl,
      label : GC_CA_ApplyCreditsRequestSuccessTitleLbl
    };
    applyCreditsRequestModal.open({
      // maps to `@api configs`
      configs: configs,
      size: 'small'
    }).then((modalResult) => {
     // console.log(modalResult);
      if(modalResult == 'Cancelled') {
       // console.log('Closed');
      }
    });
  }

  fetchApplyCreditsOpenCases(openInvoiceExist, paymentOrCreditExist){
    try {
        this.isSpinner = false;
        getApplyCreditsOpenCases({
            accountId : this.accountId
        })
        .then((result) => {
           // console.log('Apply Credits Request Open Cases: ', JSON.stringify(result));
            if (result != undefined && result != null) {
              if(result.length > 0){
                //Apply Credits Request Open Case is in Processing
                this.processingApplyCreditsRequestOpenCase = true;
              } else {
                this.processingApplyCreditsRequestOpenCase = false;
              }
            } else {
                this.showErrorToast(result);
            }
            this.isOpenCredits = (openInvoiceExist && paymentOrCreditExist);
           // console.log(`Apply Credit - Open Invoices Exist: ${openInvoiceExist} AND Payment/Credit Available: ${paymentOrCreditExist}`);
           // console.log(`Apply Credit - Open Cases Exist: ${this.processingApplyCreditsRequestOpenCase}`);
            // For testing purpose
            //this.isOpenCredits = true;
            this.isSpinner = true;
        })
        .catch((error) => {
           // console.log("Error in create case");
           // console.log(error);
            this.isSpinner = true;
        });
    } catch(e) {
        //console.log(e);
        this.isSpinner = true;
        this.showErrorToast(e.message);
    }
  }

  getTransData() {
    if(!this.startDate || !this.endDate || this.startDate?.length == 0 || this.endDate?.length == 0){
      return;
    }

    this.isSpinner = false;
    
    var mapDetails = {
      //payor: this.payAccountDetails,
      startDate: this.startDate,
      endDate: this.endDate
    };

    var paramStr = JSON.stringify(mapDetails);
    

    getTransactionData({
      accId: this.accountId,
      filterDates:paramStr,
      dateFilterString: this.dateFilterSelectedValue
    }).then((result) => {
       // console.log("Calling GC_CA_TransactionsController Controller");
       //console.log('posted_transactionsdata:: '+JSON.stringify(result));
      // console.log('result-->'+result);
        if (result != undefined && result != null) {
          var transactionRespData=result.transactionRespData;
          this.accountDetails = result.accList[0];
          this.accName = this.accountDetails.Name;
          // console.log('accName:: '+this.accName);
            //check for invoice or statement
        this.isInvoice =
        this.accountDetails.SIC_Code__c == "IBU" ||
        this.accountDetails.SIC_Code__c == "IBC"
        ? true
        : false;

          this.exportFileName=this.accName+" "+this.accNumber+".csv";
          if (!transactionRespData.isSuccess) {
            //this.showErrorToast(result.message);
            let message;
            if(result.message) {
                message = result.message;
            } else {
                if(result.transactionRespData.error && result.transactionRespData.error.DWHResponse && 
                    (result.transactionRespData.error.DWHResponse.errorCode || result.transactionRespData.error.DWHResponse.errorMessage)){
                    message = result.transactionRespData.error.DWHResponse.errorMessage ? result.transactionRespData.error.DWHResponse.errorMessage : result.transactionRespData.error.DWHResponse.errorCode;
                    message = message.toLowerCase().trim();
                    if(message.includes('no matching records')){
                      message = no_matching_records_label;
                      this.transResponse = [];
                    } else{
                      message = get_transactions_generic_error_label;
                    }
                }
            }
            if(!message){
              message = get_transactions_generic_error_label;
            }
            this.showErrorToast(message);
          } else {
            this.isBlankDataFound = false;
            // console.log("this.isInvoice>>" + this.isInvoice);
            var transRecords= transactionRespData.resp.TransactionsByRangeList.results;
            this.transResponseAllData = transRecords;//contains all original data from webservice. Used wherever you required all data
            var modifiedTransResp=[];
          // console.log('this.transResponseAllData>>> ' + JSON.stringify(this.transResponseAllData));
            //for Statement
            if(!this.isInvoice){
              //console.log("In Statement");

            for(var i=0;transRecords.length>i; i++){
              var key = "MaskAccountNumber";
              transRecords[i][key] = transRecords[
                i
              ]?.accountNumber.replace(/\d(?=\d{4})/g, "");
              // Shankar.V 54146 : filter response with status AMOUNT_INCLUDED, REAL_TIME for pending transactions
             var TransType =transRecords[i].creditTransTypeDesc;
              var arrayTemp = {
                //payor: this.payAccountDetails,
                // MaskAccountNumber: transRecords[i].MaskAccountNumber,
                // MaskAccountNumber: transRecords[i].accountName + " - " + transRecords[i].MaskAccountNumber,
                Account: transRecords[i].accountName + " - " + transRecords[i].MaskAccountNumber,
                accountName: transRecords[i].accountName,
                amount:transRecords[i].amount,
                postDate:transRecords[i].postDate,
                payments:transRecords[i].payments,
                transactionDate:transRecords[i].transactionDate,
                currencyCode:transRecords[i].currencyv,
                creditTransTypeDesc:transRecords[i].creditTransTypeDesc,
                catCode:transRecords[i].catCode,
                Invoice:transRecords[i].invoiceNumber,
                dealerCode:transRecords[i].dealerCode,
                IsL3DataAvailable:(TransType===SALES || TransType===SERVICE ||TransType===RENTALS || TransType===PARTS || TransType === REBUILD)? false:true
                
              }; 
            modifiedTransResp.push(arrayTemp);
            }
            // sorting data
            modifiedTransResp.sort((x, y) => {
              x = x['postDate'] ? x['postDate'] : ''; // handling null values
              y = y['postDate'] ? y['postDate'] : '';

              // sorting values based on direction
              return -1 * ((x > y) - (y > x));
            });
            this.transResponse = modifiedTransResp;
            this.transResponseTemp = modifiedTransResp; 
            // console.log('transResponse', JSON.stringify(this.transResponse));
          }
          //for Invoice
          else if(this.isInvoice){
            
          //  console.log("In Invoice"); 

            if(sessionStorage.getItem('applycredits') !== null && sessionStorage.getItem('applycredits') === 'success'){
              // Remove saved data from sessionStorage
              sessionStorage.removeItem("applycredits");
              this.showApplyCreditsSuccessModal();
            }
            let openInvoiceExist = false;
            let paymentOrCreditExist = false;
            for(var i=0;transRecords.length>i; i++){
              // Shankar.V 54146 : filter response with status AMOUNT_INCLUDED, REAL_TIME for pending transactions
              if(transRecords[i].debitCreditIndicator == 'D' && (transRecords[i].invoiceStatus == 'O' || transRecords[i].invoiceStatus == 'Open')) {
                  openInvoiceExist = true;
              }

              if(transRecords[i].debitCreditIndicator == 'C' && (transRecords[i].invoiceStatus == 'O' || transRecords[i].invoiceStatus == 'Open')) {
                  paymentOrCreditExist = true;
              }

              if(transRecords[i].debitCreditIndicator == 'C' || transRecords[i].debitCreditIndicator == 'P'){
                transRecords[i].debitCreditIndicator = '';
              }
              if(transRecords[i].dueDate == '9999-12-31'){
                transRecords[i].dueDate = '';
              }
              
              var key = "MaskAccountNumber";
              transRecords[i][key] = transRecords[
                i
              ].accountNumber.replace(/\d(?=\d{4})/g, "");
              var TransType =transRecords[i].creditTransTypeDesc;
              var arrayTemp = {
                //payor: this.payAccountDetails,
                Account: transRecords[i].accountName+" - "+transRecords[i].MaskAccountNumber,
                dueDate: transRecords[i].dueDate,
                invoiceStatus:transRecords[i].invoiceStatus,
                postDate:transRecords[i].postDate,
                OriginalAmount:transRecords[i].amount,
                amount:transRecords[i].amount,
                currencyCode:transRecords[i].currencyv,
                OpenAmount:parseFloat(transRecords[i].remainingDueAmount),
                Invoice:transRecords[i].invoiceNumber,
                creditTransTypeDesc:transRecords[i].creditTransTypeDesc,
                transactionDate:transRecords[i].transactionDate,
                catCode:transRecords[i].catCode,
                accountName: transRecords[i].accountName,
                dealerCode:transRecords[i].dealerCode,
                payments:transRecords[i].payments,
                IsL3DataAvailable:(TransType===SALES || TransType===SERVICE ||TransType===RENTALS ||TransType===PARTS || TransType === REBUILD)? false:true
              };
            modifiedTransResp.push(arrayTemp);
            }

            this.fetchApplyCreditsOpenCases(openInvoiceExist, paymentOrCreditExist);

            // sorting data
            modifiedTransResp.sort((x, y) => {
              x = x['postDate'] ? x['postDate'] : ''; // handling null values
              y = y['postDate'] ? y['postDate'] : '';

              // sorting values based on direction
              return -1 * ((x > y) - (y > x));
            });
              
            this.transResponse = modifiedTransResp;
            this.transResponseTemp = modifiedTransResp; 
            //console.log('modifiedTransResp>>> ' + JSON.stringify(modifiedTransResp));
            // console.log('transResponse', this.transResponse);
          }

            //this.loadDatatable(); // Commented out for US 53632
          }
        
        }

        this.isSpinner = true;
      }).catch((error) => {
        // console.log("Error in getTransactionsData");
       // console.log(error);
        this.isSpinner = true;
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

  //to show error message
  showErrorToast(message) {
    //console.log("Error Message");
    //console.log(message);
    const evt = new ShowToastEvent({
      message: message,
      variant: "error",
      mode: "pester"
    });
    this.dispatchEvent(evt);
  }

  // Two methods below commented out for US 53632
   //loadDatatable() {
     //console.log("in loadDatatable");
    // this.template
   //  .querySelector("c-gc-_-c-a-_-data-table-generic")
  //     .initDataLoad(this.transResponse, true);
 //  }
   //resetPeginationInDataTable() {
  //   this.template
   //    .querySelector("c-gc-_-c-a-_-data-table-generic")
   //    .resetPegination();
  // }

  onStartDateChange(event) {
    this.startDate = event.target.value;
  }

  onEndDateChange(event) {
    this.endDate = event.target.value;
  }
  checkEndDateGreaterThanStartDate() {
    if (
      this.endDate == null ||
      this.endDate == undefined ||
      this.endDate == "" ||
      this.startDate == null ||
      this.startDate == undefined ||
      this.startDate == ""
    ) {
      this.showErrorToast(StartDate_EndDate_blank_value_validation_message);
    } else if (Date.parse(this.endDate) <= Date.parse(this.startDate)) {
      this.showErrorToast(StartDate_EndDate_validation_message);
    } else {
      this.transResponse = [];
      this.transResponseTemp = [];
      //this.sortDataOnPostDate();
      // this.isSpinner = false;
      this.getTransData();
     // console.log("In Else of Check Date");
    }
  }
  applyFilter() {
    this.checkEndDateGreaterThanStartDate();
    
  }
  resetDates() {
    // this.isSpinner = false;
    this.startDate = this.startDateTemp;
    this.endDate = this.endDateTemp;
    this.transResponse = this.transResponseTemp;
    
    this.getTransData();
    // this.loadDatatable(); // Commented out for US 53632
    
  }
  sortDataOnPostDate() {
    //console.log("In sortDataOnPostDate ");
    var startDate = this.startDate;
    var endDate = this.endDate;
    //console.log("startDate " + startDate);
    //console.log("endDate " + endDate);
    const filtertransactions = this.transResponse.filter(
      (transaction_postDate) =>
        transaction_postDate.PostDate >= startDate &&
        transaction_postDate.PostDate <= endDate
    );
   // console.log("Len");
   // console.log(filtertransactions.length);
    if (filtertransactions.length > 0) {
      this.isBlankDataFound = false;

      this.transResponse = filtertransactions;

       //this.loadDatatable(); // Commented out for US 53632
       //this.resetPeginationInDataTable(); // Commented out for US 53632
    } else {
      this.isBlankDataFound = true;

      this.transResponse = filtertransactions;

      // this.loadDatatable(); // Commented out for US 53632
     // this.resetPeginationInDataTable(); // Commented out for US 53632
    }
  }
  exportToExcel(event){
    let columnHeader=[];
    let jsonKeys=[];

    if(!this.isInvoice){
      //for statement
      //replace payments from columnHeader to description for  ALM 52 bug
      columnHeader = [account_label, invoice_type_label,column_invoice,description,transactions_date,amount];  // This array holds the Column headers to be displayd
      jsonKeys = ["Account","creditTransTypeDesc","Invoice", "payments","transactionDate","amount",]; // This array holds the keys in the json data  
    
    }else if(this.isInvoice){
      //for invoice
      columnHeader = [account_label,description,InvoiceLabel,invocie_bill_status,due_date,original_amount, open_amount];  // This array holds the Column headers to be displayd
      jsonKeys = ["Account","creditTransTypeDesc","Invoice","invoiceStatus","dueDate","OriginalAmount","OpenAmount"]; // This array holds the keys in the json data  
    
    }
    
   
    var jsonRecordsData = this.transResponse;  
    let csvIterativeData;  
    let csvSeperator  
    let newLineCharacter;  
    csvSeperator = ",";  
    newLineCharacter = "\n";  
    csvIterativeData = "";  
    csvIterativeData += columnHeader.join(csvSeperator);  
    csvIterativeData += newLineCharacter;  
    for (let i = 0; i < jsonRecordsData.length; i++) {  
      let counter = 0;  
      for (let iteratorObj in jsonKeys) {  
        let dataKey = jsonKeys[iteratorObj];  
        if (counter > 0) {  csvIterativeData += csvSeperator;  }  
        if (  jsonRecordsData[i][dataKey] !== null &&  
          jsonRecordsData[i][dataKey] !== undefined  
        ) {
          
            if(dataKey==="amount" && !this.isInvoice){
              let amt=this.currencyFormat(parseFloat(jsonRecordsData[i][dataKey]));
              if(isNaN(amt)){
                
                csvIterativeData += '"' +jsonRecordsData[i]["currencyCode"]+" "+ this.currencyFormat(parseFloat("0")) + '"'; 
              }
              else{
                csvIterativeData += '"' +jsonRecordsData[i]["currencyCode"]+" "+ amt + '"'; 
              }
            }
            else if(dataKey==="MaskAccountNumber" && !this.isInvoice){
             
              csvIterativeData += '"' +jsonRecordsData[i]["MaskAccountNumber"]+" "+ "\t" + '"'; 
            
          }
          else if(dataKey==="creditTransTypeDesc"){
            csvIterativeData += '"' +jsonRecordsData[i][dataKey]+" "+ "\t" + '"';  
          }
            else if(dataKey==="OriginalAmount" && this.isInvoice){
              let amt=this.currencyFormat(parseFloat(jsonRecordsData[i][dataKey]));
              if(isNaN(amt)){
                
                csvIterativeData += '"' +jsonRecordsData[i]["currencyCode"]+" "+ this.currencyFormat(parseFloat("0")) + '"'; 
              }
              else{
                csvIterativeData += '"' +jsonRecordsData[i]["currencyCode"]+" "+ amt + '"'; 
              }
            }
            else if(dataKey==="OpenAmount" && this.isInvoice){
              let amt=this.currencyFormat(parseFloat(jsonRecordsData[i][dataKey]));
              if(isNaN(amt)){
                
                csvIterativeData += '"' +jsonRecordsData[i]["currencyCode"]+" "+ this.currencyFormat(parseFloat("0")) + '"'; 
              }
              else{
                csvIterativeData += '"' +jsonRecordsData[i]["currencyCode"]+" "+ amt + '"'; 
              }
            }
            else{
                csvIterativeData += '"' + jsonRecordsData[i][dataKey] + '"'; 
            }
               

        } else {  csvIterativeData += '""';  
        }  
        counter++;  
      }  
      csvIterativeData += newLineCharacter;  
    }  
    //console.log("csvIterativeData", csvIterativeData);
    const BOM = '\uFEFF';
    this.hrefdata = "data:text/csv;charset=utf-8," + encodeURIComponent(BOM + csvIterativeData);  
  
  }
  currencyFormat(num) {
    return num.toFixed(2).replace(/(\d)(?=(\d{9})+(?!\d))/g, "$1,");
  }


//model pop up methods

openModelPopUp(event){
  this.isModelPopUpOpen=true;
  //console.log("event.rowDetails");
  //console.log(event.detail.rowDetails);
  var rowData=event.detail.rowDetails;
  this.popRowDetails=rowData;
  

  this.level3TransactionData(rowData);
 

}
closeModelPopUp(event){
  this.isModelPopUpOpen=false;
  this.popupModelTableData=[];
  this.rentalData=[];
  this.isLevel3DataLoded=false;
}

level3TransactionData(rowData){
  //console.log("in rowData " + JSON.stringify( rowData  ));  
  var mapDetails = {
    invoicenumber: rowData.Invoice ,
    dealercode: rowData.dealerCode ,
    invoicedate: rowData.transactionDate,
    invoicetype: rowData.creditTransTypeDesc,
    invoiceamount: rowData.amount,
    accountnumber:this.accountDetails.CCAN__c
  };
  
  var paramStr = JSON.stringify(mapDetails);
  //console.log("in paramStr " +  paramStr);  
  getLevel3TransactionsData({ params: paramStr }) 
        .then((result) => {
          if (result != undefined && result != null) {
           // this.popupModelTableData = result.resp;

            //START this is a logic for mapping data added by Amit Amol 2 OCT 2021
              //this.popupModelTableData = result.resp.segments;  //contains segments data
              this.popupModelTableWholeData = result.resp;  //contains whole data
            //END this is a logic for mapping data added by Amit Amol 2 OCT 2021

            //START this is a logic for rental data added by Prajakta Niraj 20 JAN
            // console.log('test-->'+JSON.stringify(this.popupModelTableWholeData));
              if(this.popupModelTableWholeData.invoiceType == 'RENTAL'){
                this.popupModelTableData = result.resp.salesDetails;  //contains sales details data
                this.setRentalData();
              }
              else{
                this.popupModelTableData = result.resp.segments;  //contains segments data
              }
            //END this is a logic for rental data added by Prajakta Niraj 20 JAN 2021
            //console.log(this.popupModelTableData);

            if (!result.isSuccess) {
              this.showErrorToast(result.message);
            }  

           this.isLevel3DataLoded=true;
          }
        })
        .catch((error) => {
        //  console.log("In getLevel3TransactionsData ");
        //  console.log(error);
        });
   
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

//Used to set rental data
setRentalData(){
  for (let i = 0; i < this.popupModelTableWholeData.salesDetails.length; i++){ 
    var rentalDesc = this.popupModelTableWholeData.salesDetails[i].description;
    var rentalQuantity = this.popupModelTableWholeData.salesDetails[i].quantity;
    var rentalPrice = this.popupModelTableWholeData.salesDetails[i].price;
    var finalValue = '';

    if(rentalDesc != '' ){
      if(rentalQuantity != 0 && rentalPrice != 0){
        finalValue = rentalQuantity.toString().concat(" ", rentalDesc, " ", rentalPrice);
      }
      else if(rentalQuantity == 0 && rentalPrice == 0){
        finalValue = rentalDesc;
      }
      else if(rentalQuantity != 0 && rentalPrice == 0){
        finalValue = rentalQuantity.toString().concat(" ", rentalDesc);
      }
      else if(rentalQuantity == 0 && rentalPrice != 0){
        finalValue = rentalDesc.concat(" ", rentalPrice);
      }
    }
    if(rentalDesc.includes('EQUIPMENT RENTAL')){
       this.rentalData.push('<br>');
       this.rentalData.push(finalValue);
    }
    else if(finalValue != ''){
       this.rentalData.push(finalValue);
    }
  }
  //console.log('testResult2-->'+JSON.stringify(this.rentalData));
} 

  /* START: Added for 31140 */
  checkAvialbleCreditFlag(){
    getAvialbleCreditFlag({})
    .then(result =>{
      //console.log('[#] result: ' + result);
      if(result){
        this.enableAvailableCredits = true;
      }else{
        this.enableAvailableCredits = false;
      }
    })
    .catch(error => {
      //console.log(error);
    })
  }
  /* END: Added for 31140 */

  updateDateFilter(event) {
    event.stopPropagation();
    this.soqlDateFilter = 
    //54145
    this.getTransactionsDataForSelectedDateFilterOption(event.detail);
  }
  //54145 begins
  getDefaultLastMonthTransactionsData() {
    this.getTransactionsDataForSelectedDateFilterOption('LAST_THIRTY_DAYS');
  }
  getTransactionsDataForSelectedDateFilterOption(selectedDateFilterOption) {
    // this.isSpinner = false;
    this.setStartAndEndDate(selectedDateFilterOption);
    this.getTransData();
  }
  setStartAndEndDate(dateOptionSelected) {
    // if(dateOptionSelected == 'LAST_WEEK') {
    //   this.dateFilterSelectedValue = 'LAST_WEEK';
    //   // Get the start and end dates of the last week
    //   const lastWeekDates = this.getLastWeekStartAndEndDates();
    //   this.startDate = lastWeekDates.startDate;
    //   this.endDate = lastWeekDates.endDate;
    // }
    // else if(dateOptionSelected == 'LAST_MONTH'){
    //   this.dateFilterSelectedValue = 'LAST_MONTH';
    //   // Get the start and end dates of the last month
    //   const lastMonthDates = this.getLastMonthStartAndEndDates();
    //   this.startDate = lastMonthDates.startDate;
    //   this.endDate = lastMonthDates.endDate;
    // }
    // else if(dateOptionSelected == 'LAST_QUARTER'){
    //   this.dateFilterSelectedValue = 'LAST_QUARTER';
    //   // Get the start and end dates of the last quarter
    //   const lastQuarterDates = this.getLastQuarterStartAndEndDates();
    //   this.startDate = lastQuarterDates.startDate;
    //   this.endDate = lastQuarterDates.endDate;
    // }
    // if(dateOptionSelected == 'LAST_YEAR'){
    //   this.dateFilterSelectedValue = 'LAST_YEAR';
    //   // Get the start and end dates of the last year
    //   const lastYearDates = this.getLastYearStartAndEndDates();
    //   this.startDate = lastYearDates.startDate;
    //   this.endDate = lastYearDates.endDate;
    // }
    if(dateOptionSelected == 'custom'){
      this.dateFilterSelectedValue = 'custom';
      this.displayCustomDateSelection();
    }
    else if(dateOptionSelected == 'LAST_THIRTY_DAYS'){
      this.dateFilterSelectedValue = 'LAST_THIRTY_DAYS';
      const lastThirtyDaysDates = this.getLastThirtyDaysStartAndEndDates();
      this.startDate = lastThirtyDaysDates.startDate;
      this.endDate = lastThirtyDaysDates.endDate;
      console.log('startDate '+this.startDate+ ' endDate '+this.endDate);
    }
    else if(dateOptionSelected == 'LAST_SEVEN_DAYS'){
      this.dateFilterSelectedValue = 'LAST_SEVEN_DAYS';
      const lastSevenDaysDates = this.getLastSevenDaysStartAndEndDates();
      this.startDate = lastSevenDaysDates.startDate;
      this.endDate = lastSevenDaysDates.endDate;
    }
    else if(dateOptionSelected == 'THIS_MONTH_TO_DATE'){
      this.dateFilterSelectedValue = 'THIS_MONTH_TO_DATE';
      const lastSevenDaysDates = this.getLastSevenDaysStartAndEndDates();
      this.startDate = lastSevenDaysDates.startDate;
      this.endDate = lastSevenDaysDates.endDate;
    }
    else if(dateOptionSelected == 'LAST_MONTH'){
        this.dateFilterSelectedValue = 'LAST_MONTH';
        // Get the start and end dates of the last month
        const lastMonthDates = this.getLastMonthStartAndEndDates();
        this.startDate = lastMonthDates.startDate;
        this.endDate = lastMonthDates.endDate;
      }
  }
  handleApplyCustomDateSelection(event){
    event.stopPropagation();
    this.startDate = event.detail.start_date;
    this.endDate = event.detail.end_date;
    // this.isSpinner = false;
    this.getTransData();
  }
  handleCancelCustomDateSelection(event){
    event.stopPropagation();
    this.displayDateFilterOptions();
  }
  //On Selection of Custom Date Filter Option
  displayCustomDateSelection() {
    this.showCustomDateSelection = true;
    this.startDate = "";
    this.endDate = "";
    this.showDateFilter = false;
  }
  //On Cancel of Custom Date Selection, show date filter options and display by default last month transactions.
  displayDateFilterOptions() {
    this.showCustomDateSelection = false;
    this.dateFilterSelectedValue = 'LAST_THIRTY_DAYS';
    this.showDateFilter = true;
    this.getDefaultLastMonthTransactionsData();
  }
  // getLastWeekStartAndEndDates() {
  //   const today = new Date();
    
  //   // First, get to the current week's Sunday
  //   const currentSunday = new Date(Date.UTC(
  //       today.getUTCFullYear(),
  //       today.getUTCMonth(),
  //       today.getUTCDate() - today.getUTCDay(),
  //       12, 0, 0
  //   ));

  //   // Then go back 7 days to get to last week's Sunday
  //   const lastWeekStartDate = new Date(Date.UTC(
  //       currentSunday.getUTCFullYear(),
  //       currentSunday.getUTCMonth(),
  //       currentSunday.getUTCDate() - 7,
  //       12, 0, 0
  //   ));

  //   // Add 6 days to get to Saturday
  //   const lastWeekEndDate = new Date(Date.UTC(
  //       lastWeekStartDate.getUTCFullYear(),
  //       lastWeekStartDate.getUTCMonth(),
  //       lastWeekStartDate.getUTCDate() + 6,
  //       12, 0, 0
  //   ));

  //   return {
  //       startDate: lastWeekStartDate,
  //       endDate: lastWeekEndDate
  //   };
  // }
  getLastMonthStartAndEndDates() {
    const today = new Date();
    const month = today.getUTCMonth();
    let lastMonth;
    let lastYear;
    if(month == 0) {
        lastMonth = 11;
        lastYear = today.getUTCFullYear() - 1;
    } else {
        lastMonth = month - 1;
        lastYear = today.getUTCFullYear();
    }
    // Set the time to noon (12:00:00) to avoid timezone issues
    const lastMonthStartDate = new Date(Date.UTC(lastYear, lastMonth, 1, 12, 0, 0));
    const lastMonthEndDate = new Date(Date.UTC(lastYear, lastMonth + 1, 0, 12, 0, 0));
    
    return {
        startDate: lastMonthStartDate,
        endDate: lastMonthEndDate
    };
  }

  // getLastQuarterStartAndEndDates() {
  //   const today = new Date();
  //   const currentQuarter = Math.floor(today.getUTCMonth() / 3) + 1;
  //   // Calculate the start of the previous quarter
  //   const lastQuarterStartMonth = (currentQuarter - 2) * 3;
  //   // Set the time to noon (12:00:00) to avoid timezone issues
  //   const lastQuarterStartDate = new Date(Date.UTC(today.getUTCFullYear(), lastQuarterStartMonth, 1, 12, 0, 0));
  //   // Calculate the end of the previous quarter
  //   const lastQuarterEndMonth = lastQuarterStartMonth + 2;
  //   const lastQuarterEndDate = new Date(Date.UTC(today.getUTCFullYear(), lastQuarterEndMonth + 1, 0, 12, 0, 0));
  
  //   return {
  //     startDate: lastQuarterStartDate,
  //     endDate: lastQuarterEndDate
  //   };
  // }
  // getLastYearStartAndEndDates() {
  //   const today = new Date();
  //   const currentYear = today.getUTCFullYear();
  //   const lastYear = currentYear - 1;
  //   // First day of last year (January 1st)
  //   // Set the time to noon (12:00:00) to avoid timezone issues
  //   const firstDayOfLastYear = new Date(Date.UTC(lastYear, 0, 1, 12, 0, 0));
  //   // Last day of last year (December 31st)
  //   const lastDayOfLastYear = new Date(Date.UTC(lastYear, 11, 31, 12, 0, 0));
  
  //   return {
  //     startDate : firstDayOfLastYear,
  //     endDate: lastDayOfLastYear
  //   };
  // }
  //54145 Ends

  getLastThirtyDaysStartAndEndDates() {
    const today = new Date();
    const endDate = new Date(Date.UTC(today.getUTCFullYear(), today.getUTCMonth(), today.getUTCDate(), 12, 0, 0));
    const startDate = new Date(endDate);
    startDate.setUTCDate(startDate.getUTCDate() - 30);
    
    return {
        startDate: startDate,
        endDate: endDate
    };
}
  getLastSevenDaysStartAndEndDates() {
    const today = new Date();
    const endDate = new Date(Date.UTC(today.getUTCFullYear(), today.getUTCMonth(), today.getUTCDate(), 12, 0, 0));
    const startDate = new Date(endDate);
    startDate.setUTCDate(startDate.getUTCDate() - 7);
    
    return {
        startDate: startDate,
        endDate: endDate
    };
  }
  getThisMonthToDateStartAndEndDates() {
    const today = new Date();
    const startDate = new Date(Date.UTC(today.getUTCFullYear(), today.getUTCMonth(), 1, 12, 0, 0));
    const endDate = new Date(Date.UTC(today.getUTCFullYear(), today.getUTCMonth(), today.getUTCDate(), 12, 0, 0));
    
    return {
        startDate: startDate,
        endDate: endDate
    };
  }
}