import { LightningElement,wire,api,track } from 'lwc';

import getAccountAndPayHistoryData from "@salesforce/apex/GC_CA_PaymentHistoryController.getAccountAndPayHistoryData";

import account from "@salesforce/label/c.GC_CA_PaymentsHistoryAccount";
import accountNumber from "@salesforce/label/c.GC_CA_PaymentsHistoryAccountNumber";
import postDate from "@salesforce/label/c.GC_CA_PaymentsHistoryPostDate";
import paymentType from "@salesforce/label/c.GC_CA_PaymentsHistoryPaymentType";
import paymentAmount from "@salesforce/label/c.GC_CA_Payment_Amount"; 
import pendingtransactions from "@salesforce/label/c.GC_CA_Pending_Transactions";

const statementColumns1 = [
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
  
  const invoiceColumns1 =  statementColumns1;

export default class Gc_CA_PaymentsHistorytable extends LightningElement {

    labels={pendingtransactions};
  staementColumnsList1=statementColumns1; 
  invoiceColumnsList1=invoiceColumns1;
  isInvoiceCall=false;
  @api isSearch = false;
  isSearch = true;
  @api loadSpinners = false;
  loadSpinners = true;
  @track accName;
  @api paymentHistoryData = [];
  @api sdate;
  @api edate;
  @api acrecordid;

    _flatten = (nodeValue, flattenedRow, nodeName) => {
        let rowKeys = Object.keys(nodeValue);
        rowKeys.forEach((key) => {
          let finalKey = nodeName + "." + key;
          flattenedRow[finalKey] = nodeValue[key];
        });
      };
      loadDatatablePaymentHistory() {
        //console.log("in loadDatatable");
        this.template
          .querySelector("c-gc-_-c-a-_-data-table-generic")
          .initDataLoad(this.paymentHistoryData, true);
      }
    @api
  getPaymentHistoryResp() {
    this.recordId= this.acrecordid;
    this.startDate=this.sdate;
    this.endDate=this.edate;
    // console.log('189 child '+this.recordId+' '+this.startDate+' '+this.endDate);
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
                // console.log("check Payment hosyrtu data:::"+JSON.stringify(transactionResp));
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
               // console.log("Line 256::::"+JSON.stringify(transactionResp));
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

}