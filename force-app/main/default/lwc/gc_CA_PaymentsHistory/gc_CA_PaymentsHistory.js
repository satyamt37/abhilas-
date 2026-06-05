import { LightningElement, api, track } from "lwc";
import pageTitle from "@salesforce/label/c.GC_CA_PaymentHistory";
import btnLabel from "@salesforce/label/c.GC_CA_AllCard";
import Payments_may_take_48_hours from "@salesforce/label/c.GC_CA_Payments_may_take_48_hours";
import cp_SupportNum_CommAcct from "@salesforce/label/c.GC_CA_SupportNum_CommAcct";
import Payments_may_take_48_hours2 from "@salesforce/label/c.GC_CA_Payments_may_take_48_hours2";

import paymentDate from "@salesforce/label/c.GC_CA_Payment_Date";
import paymentAmount from "@salesforce/label/c.GC_CA_Payment_Amount";
import confirmation from "@salesforce/label/c.GC_CA_Confirmation";
import source from "@salesforce/label/c.GC_CA_Source";
import status from "@salesforce/label/c.GC_CA_Status";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

import start_date from "@salesforce/label/c.GC_CA_StartDate";
import end_date from "@salesforce/label/c.GC_CA_EndDate";
import reset from "@salesforce/label/c.GC_CA_Reset";
import apply_filter from "@salesforce/label/c.GC_CA_ApplyFilter";
import please_choose_date_range from "@salesforce/label/c.GC_CA_PleaseChooseDateRangeForDateFiltering";

import getAccountAndPayHistoryData from "@salesforce/apex/GC_CA_PaymentHistoryController.getAccountAndPayHistoryData";
import export_to_spreadsheet from "@salesforce/label/c.GC_CA_ExportToSpreadsheet";
import account from "@salesforce/label/c.GC_CA_PaymentsHistoryAccount";
import accountNumber from "@salesforce/label/c.GC_CA_PaymentsHistoryAccountNumber";
import postDate from "@salesforce/label/c.GC_CA_PaymentsHistoryPostDate";
import paymentType from "@salesforce/label/c.GC_CA_PaymentsHistoryPaymentType";
import StartDate_EndDate_validation_message from "@salesforce/label/c.GC_CA_ErrorMessageForStartAndEndDateValidation";
import StartDate_EndDate_blank_value_validation_message from "@salesforce/label/c.GC_CA_PleaseEnterBothStartDateAndEndDate";

const statementColumns = [
  {
    label: account,
    fieldName: "Account__r.Name",
    type: "text",
    sortable: true,
    cellAttributes: {
      alignment: "center"
    }
  },
  {
    label: accountNumber,
    fieldName: "Transacting_Account_Number_TSYS__c",
    type: "text",
    sortable: true,
    cellAttributes: {
      alignment: "center"
    }
  },
  {
    label: postDate,
    fieldName: "Transaction_Date__c",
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
    label: paymentAmount,
    fieldName: "Original_Amount_TSYS__c",
    type: "currency",
    sortable: true,
    typeAttributes: {
      currencyCode: {
        fieldName: "CurrencyIsoCode"
      },
      currencyDisplayAs: "code",
      style: "currency"
    },
    cellAttributes: {
      alignment: "center"
    }
  },
  {
    label: paymentType,
    fieldName: "GC_CA_Payment_Type__c",
    type: "text",
    sortable: true,
    cellAttributes: {
      alignment: "center"
    }
  }

  
];

const invoiceColumns =  statementColumns;

export default class Gc_CA_PaymentsHistory extends LightningElement {
  label = {
    pageTitle,
    btnLabel,
    Payments_may_take_48_hours,
    cp_SupportNum_CommAcct,
    Payments_may_take_48_hours2,
    start_date,
    end_date,
    reset,
    apply_filter,
    please_choose_date_range,
    export_to_spreadsheet
  };

  @api recordId;
  @api accNumber;
  @api catCardListUrl = "gc-ca-list-cca";
  @api paymentHistoryData = [];
  //paymentHistoryData =[{'Id':'1234','PaymentDate': '12/11/2020','PaymentAmount': 10000,'Confirmation': '2-2-2-2','Source': 'Internet','Status': 'Pending'},{'Id':'1235','PaymentDate': '12/4/2020','PaymentAmount': 25000,'Confirmation': '2-2-3-3','Source': 'offline','Status': 'Returned'}];
  staementColumnsList=statementColumns;
  invoiceColumnsList=invoiceColumns;
  isInvoiceCall=false;
  @api isSearch = false;
  isSearch = true;
  @api loadSpinners = false;
  loadSpinners = true;
  @track accName;
  startDate;
  endDate;
  startDateTemp;
  endDateTemp;
  @track hrefdata;
  @track exportFileName; 
  @track isSpinner = true;
  connectedCallback() {
    var accId = new URL(window.location.href).searchParams.get("id");
    var accNo = new URL(window.location.href).searchParams.get("accNo");
    //console.log("id from url in payment history");
    //console.log(accId);
    this.recordId = accId;
    this.accNumber = accNo;

    /*START Set Default Date Range  */
    //Start Date
    var startDate= new Date();
    startDate.setDate(startDate.getDate() - 60);
    var dd = String(startDate.getDate()).padStart(2, '0');
    var mm = String(startDate.getMonth() + 1).padStart(2, '0');
    var yyyy = startDate.getFullYear();
    //2020-12-02
    startDate = yyyy+"-"+mm+"-" + dd ;
    this.startDate=startDate;
    this.startDateTemp=startDate;

    ///end date
    var today = new Date();
    var dd = String(today.getDate()).padStart(2, '0');
    var mm = String(today.getMonth() + 1).padStart(2, '0');
    var yyyy = today.getFullYear();
    //2020-12-02
    today = yyyy+"-"+mm+"-" + dd ;
    this.endDate=today;
    this.endDateTemp=today;
    /*END Set Default Date Range  */

    //this.handleGetAccountName();
    this.getPaymentHistoryResp();
  }

  getPaymentHistoryResp() {
    var mapDetails = {
      accId: this.recordId,
      startDate: this.startDate,
      endDate: this.endDate
      
    };

    var paramStr = JSON.stringify(mapDetails);
    getAccountAndPayHistoryData({ filterDates: paramStr })
      .then((result) => {
        if (result != undefined && result != null) {
          this.accName = result.accList[0].Name;
          var isInvoice = result.isInvoice;
           
          this.exportFileName=this.accName+ " " +this.accNumber+".csv";

          //for Statement
          if (!isInvoice) {
            this.isInvoiceCall = false;
            var payHisResp = result.statementPaymentHistoryResp;
            //var payHistoryRecords = payHisResp.resp.paymentHistory;  commented by Amol
            var payHistoryRecords = payHisResp.paymentTransactionHistoryResp;
            
            if (!payHisResp.isSuccess) {
              this.showErrorToast(payHisResp.message);
            } else {
              if (payHistoryRecords) {
                //this is the final array into which the flattened response will be pushed.
                let transactionResp = [];
                for (let row of payHistoryRecords) {
                     //to convert account number to four digit
                  if(row.Transacting_Account_Number_TSYS__c!=null && row.Transacting_Account_Number_TSYS__c!=undefined){
                    row.Transacting_Account_Number_TSYS__c = row.Transacting_Account_Number_TSYS__c.replace(/\d(?=\d{4})/g, "");
                  }
                  const flattenedRow = {};
                  let rowKeys = Object.keys(row);
                  
                  //iterate
                  rowKeys.forEach((rowKey) => {
                    const singleNodeValue = row[rowKey];
                    if (singleNodeValue.constructor === Object) {
                      this._flatten(singleNodeValue, flattenedRow, rowKey);
                    } else {
                      
                      flattenedRow[rowKey] = singleNodeValue;
                    }
                  });
                  transactionResp.push(flattenedRow);
                }
                this.paymentHistoryData = transactionResp;
                this.loadDatatable();
                this.isSpinner=true;
              } else if (error) {
               // console.log("error> " + error);
              }
              ///////////////////////////
            }
          } else if (isInvoice) {
            
            //for Invoice
            this.isInvoiceCall = true;
            var payHisResp = result.invoicePaymentHistoryResp;
            //var payHistoryRecords = payHisResp.resp.paymentHistory;  commented by Amol
            var payHistoryRecords = payHisResp.paymentTransactionHistoryResp; 
           
            if (!payHisResp.isSuccess) {
              this.showErrorToast(payHisResp.message);
            } else {

              if (payHistoryRecords) {
                //this is the final array into which the flattened response will be pushed.
                let transactionResp = [];
                for (let row of payHistoryRecords) {
                    //to convert account number to four digit
                    if(row.Transacting_Account_Number_TSYS__c!=null && row.Transacting_Account_Number_TSYS__c!=undefined){
                      row.Transacting_Account_Number_TSYS__c = row.Transacting_Account_Number_TSYS__c.replace(/\d(?=\d{4})/g, "");
                    }
                  const flattenedRow = {};
                  let rowKeys = Object.keys(row);
                  //iterate
                  rowKeys.forEach((rowKey) => {
                    const singleNodeValue = row[rowKey];
                    if (singleNodeValue.constructor === Object) {
                      this._flatten(singleNodeValue, flattenedRow, rowKey);
                    } else {
                      flattenedRow[rowKey] = singleNodeValue;
                    }
                  });
                  transactionResp.push(flattenedRow);
                }
                this.paymentHistoryData = transactionResp;
                this.loadDatatable();
                this.isSpinner=true;
              } else if (error) {
               // console.log("error> " + error);
              }
            }
          }
        }
        this.isSpinner=true;
      })
      .catch((error) => {
       // console.log("In getPaymentHistoryResp ");
       // console.log(error);
        this.isSpinner = true;
        //this.isLoaded = true;
      });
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

  _flatten = (nodeValue, flattenedRow, nodeName) => {
    let rowKeys = Object.keys(nodeValue);
    rowKeys.forEach((key) => {
      let finalKey = nodeName + "." + key;
      flattenedRow[finalKey] = nodeValue[key];
    });
  };
  loadDatatable() {
   // console.log("in loadDatatable");
    this.template
      .querySelector("c-gc-_-c-a-_-data-table-generic")
      .initDataLoad(this.paymentHistoryData, true);
  }

  onStartDateChange(event) {
    this.startDate = event.target.value;
  }

  onEndDateChange(event) {
    this.endDate = event.target.value;
  }
  resetDates() {
    this.isSpinner = false;
    this.startDate = this.startDateTemp;
    this.endDate = this.endDateTemp;
    this.isInvoiceCall = true;
    this. getPaymentHistoryResp();
    this.loadDatatable();
    
  }
  exportToExcel(event){
   
    let columnHeader=[];
    let jsonKeys=[];

    columnHeader = [account,accountNumber,postDate,paymentAmount,paymentType];  // This array holds the Column headers to be displayd
    jsonKeys = ["Account__r.Name","Transacting_Account_Number_TSYS__c","Transaction_Date__c","Original_Amount_TSYS__c","GC_CA_Payment_Type__c"];// This array holds the keys in the json data  
    
    var jsonRecordsData = this.paymentHistoryData;  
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
        if (counter > 0) { 
           csvIterativeData += csvSeperator; 
           }  
        if (  jsonRecordsData[i][dataKey] !== null &&  
          jsonRecordsData[i][dataKey] !== undefined  
        ) {

           if(dataKey==="Original_Amount_TSYS__c"){
            let amt=this.currencyFormat(parseFloat(jsonRecordsData[i][dataKey]));
            if(isNaN(amt)){
              
              csvIterativeData += '"' +jsonRecordsData[i]["CurrencyIsoCode"]+" "+ this.currencyFormat(parseFloat("0")) + '"'; 
            }
            else{
              csvIterativeData += '"' +jsonRecordsData[i]["CurrencyIsoCode"]+" "+ amt + '"'; 
            }
          } else if(dataKey==="Transacting_Account_Number_TSYS__c"){
            csvIterativeData  +='"' + jsonRecordsData[i][dataKey] + '"'+ "\t";
          }
          else{
            csvIterativeData += '"' + jsonRecordsData[i][dataKey] + '"';
          }

        } else { 
           csvIterativeData += '""';  
        }  
        counter++;  
      }  
      csvIterativeData += newLineCharacter;  
    }   
    this.hrefdata = "data:text/csv;charset=utf-8," + encodeURI(csvIterativeData);  
  
  }
  currencyFormat(num) {
    return num.toFixed(2).replace(/(\d)(?=(\d{9})+(?!\d))/g, "$1,");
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
     
      this.isSpinner = false;
      this.isInvoiceCall = true;
      this.getPaymentHistoryResp();
     
    }
  }
  applyFilter() {
    this.checkEndDateGreaterThanStartDate();
  }
}