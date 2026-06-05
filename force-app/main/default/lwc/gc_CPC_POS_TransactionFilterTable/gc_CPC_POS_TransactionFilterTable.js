import { LightningElement, track, api } from 'lwc';

import Export_Spreadsheet from "@salesforce/label/c.gc_CPC_ExportToSpreadsheet";
import POS_TrxDate from "@salesforce/label/c.POS_TrxDate";
import POS_Location_Name from "@salesforce/label/c.POS_Location_Name";
//import GC_CPC_Order_Reporting_Status from "@salesforce/label/c.GC_CPC_Order_Reporting_Status";
import POS_Corp_Account from "@salesforce/label/c.POS_Corp_Account";
import POS_Ind_Account from "@salesforce/label/c.POS_Ind_Account";
import CPC_POS_InvoiceType from "@salesforce/label/c.POS_InvType";
import GC_CA_Amount from "@salesforce/label/c.GC_CA_Amount";
import CPC_POS_InvoiceNumber from "@salesforce/label/c.POS_InvoiceNum";
//import CPC_POS_CreditInvoiceNumber from "@salesforce/label/c.CPC_POS_CreditInvoiceNumber";
import CPC_POS_DCN from "@salesforce/label/c.CPC_POS_DCN";
import POS_POnumber from "@salesforce/label/c.POS_POnumber";
import POS_AuthExp from "@salesforce/label/c.POS_AuthExp";
import CPC_POS_TransactionType from "@salesforce/label/c.CPC_POS_TransactionType";
import GC_CPC_CreatedBy	from "@salesforce/label/c.GC_CPC_CreatedBy";
//import CPC_POS_CustomerNumber	from "@salesforce/label/c.CPC_POS_CustomerNumber";
import GC_CPC_Existing_Transaction_Header	from "@salesforce/label/c.GC_CPC_Existing_Transaction_Header";

// pos excel header labels 5/5/24
import  POS_Excel_Transaction_Date from"@salesforce/label/c.POS_Excel_Transaction_Date"; 
import  POS_Excel_Dealer_Location from"@salesforce/label/c.POS_Excel_Dealer_Location"; 
import  POS_Excel_Transaction_Status from"@salesforce/label/c.POS_Excel_Transaction_Status"; 
import  POS_Excel_Corporate_Acct from"@salesforce/label/c.POS_Excel_Corporate_Acct"; 
import  POS_Excel_Individual_Acct from"@salesforce/label/c.POS_Excel_Individual_Acct"; 
import  POS_Excel_Invoice_Type from"@salesforce/label/c.POS_Excel_Invoice_Type"; 
import  POS_Excel_Amount from"@salesforce/label/c.POS_Excel_Amount"; 
import  POS_Excel_Invoice_Total_Amount from"@salesforce/label/c.POS_Excel_Invoice_Total_Amount"; 
import  POS_Excel_Amount_Converted from"@salesforce/label/c.POS_Excel_Amount_Converted"; 
import  POS_Excel_Inv_Total_Amount_Converted from"@salesforce/label/c.POS_Excel_Inv_Total_Amount_Converted"; 
import  POS_Excel_Invoice_Number from"@salesforce/label/c.POS_Excel_Invoice_Number"; 
import  POS_Excel_Credit_Invoice_Number from"@salesforce/label/c.POS_Excel_Credit_Invoice_Number"; 
import  POS_Credit_Invoice_Number from"@salesforce/label/c.POS_Credit_Invoice_Number"; 
import  POS_Excel_Dealer_Customer_Number from"@salesforce/label/c.POS_Excel_Dealer_Customer_Number"; 
import  POS_Excel_PO_Number from"@salesforce/label/c.POS_Excel_PO_Number"; 
import  POS_Excel_Financing_Offer from"@salesforce/label/c.POS_Excel_Financing_Offer"; 
import  POS_Excel_Approval_Code from"@salesforce/label/c.POS_Excel_Approval_Code"; 
import  POS_Excel_Auth_Expiration_Date from"@salesforce/label/c.POS_Excel_Auth_Expiration_Date"; 
import  POS_Excel_Transaction_Type from"@salesforce/label/c.POS_Excel_Transaction_Type"; 
import  POS_Excel_Created_By from"@salesforce/label/c.POS_Excel_Created_By"; 
import  POS_Excel_Online_Order_ID from"@salesforce/label/c.POS_Excel_Online_Order_ID";
import  CPC_POS_TransactionStatus from"@salesforce/label/c.CPC_POS_TransactionStatus";
import  POS_TransactionNo from"@salesforce/label/c.POS_TransactionNo";
/* START: Added for under 31783 */
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import  POS_RECEIPT_SENT from"@salesforce/label/c.GC_POS_ReceiptSent";
import  POS_RECEIPT_FAILED_TO_SEND from"@salesforce/label/c.GC_POS_ReceiptFailedtoSend";
/* END: Added for under 31783 */
/**Start: US - 83058 */
import ORIGINATION_SYSTEM from '@salesforce/label/c.GC_CPC_Origination_System';
/**End: US - 83058 */
const columns = [
    {
        label: POS_TransactionNo,
        type: 'button',
        initialWidth: 100,
        typeAttributes: {
            label: {
                fieldName:'posTransactionNumber',
            },
            variant: 'base'
        },
        
    },
    {
        label: POS_TrxDate,
        fieldName: 'posTransactionDate',
        type: 'datetime',
        // typeAttributes: {
        //     timeZone: "GMT"
        // },
        typeAttributes: {
            year: "numeric",
            month: "2-digit",
            day: "2-digit",
            hour: "2-digit",
            minute: "2-digit",
            second: "2-digit",
            hour12: true, // Set to false for 24-hour format 
            //  timeZone: TIME_ZONE
        },
        initialWidth:180
    },
    {
      label: POS_Location_Name,
      fieldName: 'Dealer_Location_Name__c',
      type: 'text',
      wrapText: true,
      initialWidth:180
    },
    {
        label: POS_Excel_Transaction_Status,
        fieldName: 'stautsObject',
        type: 'customTransactionStatus',
        wrapText: true,
        initialWidth:180
    },
    {
        label: POS_Corp_Account,
        fieldName: 'corpAccountName',
        type: 'text',
        wrapText: true,
        initialWidth:180
    },
    {
        label: POS_Ind_Account,
        fieldName: 'indivAccountName',
        type: 'text',
        wrapText: true,
        initialWidth:180
    },
      {
        label: CPC_POS_InvoiceType,
        fieldName: 'Dealer_Invoice_Type__c',
        type: 'text',
        wrapText: true,
        initialWidth:180
    },
    // Clay 64723
    {
        label: GC_CA_Amount,
        fieldName: 'tenderAmountFormatted',
        type: 'text',
        wrapText : true,
        initialWidth:180,
        cellAttributes: { alignment: 'right' }
    },
    // {
    //     label: GC_CA_Amount,
    //     fieldName: 'Tender_Amount__c',
    //     type: 'currency',
    //     wrapText: true,
    //     initialWidth:180,
    //     typeAttributes: {
    //         currencyCode: 'EUR',
    //         currencyDisplayAs: "code"
    //     }
    // },
    {
        label: CPC_POS_InvoiceNumber,
        fieldName: 'Dealer_Invoice_Number__c',
        type: 'text',
        wrapText : true,
        initialWidth:180
    },
    {
        label: POS_Credit_Invoice_Number,
        fieldName: 'Credit_Invoice_Number__c',
        type: 'text',
        wrapText : true,
        initialWidth:180
    },{
        label: CPC_POS_DCN,
        fieldName: 'Dealer_Customer_Number__c',
        type: 'text',
        wrapText : true,
        initialWidth:180
    },{
        label: POS_POnumber,
        fieldName: 'Purchase_Order_Number__c',
        type: 'text',
        wrapText : true,
        initialWidth:180
    },{
        label: POS_AuthExp,
        fieldName: 'Auth_Expiration__c',
        type: 'date',
        typeAttributes: {
            timeZone: "GMT"
        },
        initialWidth:180
    },{
        label: POS_Excel_Transaction_Type,
        fieldName: 'Transaction_Type__c',
        type: 'text',
        wrapText : true,
        initialWidth:180
    },{
        label: GC_CPC_CreatedBy,
        fieldName: 'createdByName',
        type: 'text',
        wrapText : true,
        initialWidth:180
    }
]

const excelSheetColumns = [
    {
        label : POS_TransactionNo,
        fieldName: 'posTransactionNumber',
        type: 'text',
        wrapText: true,
        initialWidth:180
    },
{
    label: POS_Excel_Transaction_Date,
    fieldName: 'posTransactionDate',
    type: 'date',
    // typeAttributes: {
    //     timeZone:"GMT"
    // },
    typeAttributes: {
        year: "numeric",
        month: "2-digit",
        day: "2-digit",
        hour: "2-digit",
        minute: "2-digit",
        second: "2-digit",
        hour12: true, // Set to false for 24-hour format
        // timeZone: timezone 

    },
    initialWidth:180
},
{
    label: POS_Excel_Dealer_Location,
    fieldName: 'Dealer_Location_Name__c',
    type: 'text',
    wrapText: true,
    initialWidth:180
},
{
    label: CPC_POS_TransactionStatus,
    fieldName: 'trxStatusValue', // US 56288
    type: 'text',
    wrapText: true,
    initialWidth:180
},
{
    label: POS_Excel_Corporate_Acct,
    fieldName: 'corpAccountName',
    type: 'text',
    wrapText: true,
    initialWidth:180
},
{
    label: POS_Excel_Individual_Acct,
    fieldName: 'indivAccountName',
    type: 'text',
    wrapText: true,
    initialWidth:180
},
{
    label: POS_Excel_Invoice_Type,
    fieldName: 'Dealer_Invoice_Type__c',
    type: 'text',
    wrapText: true,
    initialWidth:180
},
 // Kevin 42188
 {
    label: POS_Excel_Amount,
    fieldName: 'Transaction_Amount_Formula__c',
    type: 'text',
    wrapText : true,
    initialWidth:180
}
/*{
    label: POS_Excel_Amount,
    fieldName: 'Tender_Amount__c',
     type: 'text',
     wrapText: true,
     initialWidth:180
}*/,
{

    label: POS_Excel_Invoice_Total_Amount,
    fieldName: 'Dealer_Invoice_Total__c',
    type: 'text',
    wrapText : true,
    initialWidth:180
},
{
    label: POS_Excel_Amount_Converted,
    fieldName: 'Tender_Amount_Converted__c',
    type: 'text',
    wrapText : true,
    initialWidth:180
},
{
    label: POS_Excel_Inv_Total_Amount_Converted,
    fieldName: 'Dealer_Invoice_Total_Converted__c',
    type: 'text',
    wrapText : true,
    initialWidth:180
},
{
    label: POS_Excel_Invoice_Number,
    fieldName: 'Dealer_Invoice_Number__c',
    type: 'text',
    wrapText : true,
    initialWidth:180
},
{
    label: POS_Excel_Credit_Invoice_Number,
    fieldName: 'Credit_Invoice_Number__c',
    type: 'text',
    wrapText : true,
    initialWidth:180
},
{
    label: POS_Excel_Dealer_Customer_Number,
    fieldName: 'Dealer_Customer_Number__c',
    type: 'text',
    wrapText : true,
    initialWidth:180
},
{
    label: POS_Excel_PO_Number,
    fieldName: 'Purchase_Order_Number__c',
    type: 'text',
    wrapText : true,
    initialWidth:180
},
{
    label: POS_Excel_Financing_Offer,
    fieldName: 'financingOfferName',
    type: 'text',
    wrapText : true,
    initialWidth:180
},
{
    label: POS_Excel_Approval_Code,
    fieldName: 'Approval_Code__c',
    type: 'text',
    wrapText : true,
    initialWidth:180
},
{
    label: POS_Excel_Auth_Expiration_Date,
    fieldName: 'Auth_Expiration__c',
    type: 'date',
    typeAttributes: {
        timeZone: "GMT"
    },
    initialWidth:180},
{
    label: CPC_POS_TransactionType,
    fieldName: 'Transaction_Type__c',
    type: 'text',
    wrapText : true,
    initialWidth:180
},
{
    label: POS_Excel_Created_By,
    fieldName: 'createdByName',
    type: 'text',
    wrapText : true,
    initialWidth:180
},
{
    label: POS_Excel_Online_Order_ID,
    fieldName: 'Online_Order_ID__c',
    type: 'text',
    wrapText : true,
    initialWidth:180
},
/**Start: US - 83058 */
{
    label: ORIGINATION_SYSTEM,
    fieldName: 'Origination_System__c',
    type: 'text',
    wrapText : true,
    initialWidth:180
},
/**End: US - 83058 */

]

export default class Gc_CPC_POS_TransactionFilterTable extends LightningElement {    
    @track csvData;
    csvFileName;
    columnHeaders;
    columnFieldNames;
    columnFieldTypes;
    showDataTable = false;
    @track columnsList = columns;
    loadSpinners = false;
    showTitle = true;
    @track transactionDetails = [];
    /* START: Added for 33639 */
    isFilterComp = true;
    @track isTrxModal = false;
    @track isEmailModal = false;
    @track transactionDetailsRow = [];
    /* END: Added for 33639 */
    /* STRAT: Added for 31783 */
    @track trxId = '';
    @track isEmailSuccess;
    @track title;
    @track variant;
    @track mode = 'dismissable';
    /* END: Added for 31783 */
    labels = {
        Export_Spreadsheet,
        GC_CPC_Existing_Transaction_Header,
        /* STRAT: Added for 31783 */
        POS_RECEIPT_SENT,
        POS_RECEIPT_FAILED_TO_SEND
        /* END: Added for 31783 */
    }

    @api setTransactionDetails(transactionData, spinner){
         this.transactionDetails = transactionData;
        //    console.log('transactionDetails' + JSON.stringify(this.transactionDetails));
         this.transactionDetails.map(details => {
            details.stautsObject = {
                status : details.Transaction_Status__c,
                trxStatus : details.trxStatusValue, // US 50716
                batchStatus : details.Batch_Status__c 
            }
            //  console.log('setTransactionDetails'+JSON.stringify(details));
         })
         this.template.querySelector("c-gc-_-c-a-_-data-table-generic").resetData();
         this.template.querySelector("c-gc-_-c-a-_-data-table-generic").initDataLoad(transactionData, spinner);
    }
    connectedCallback() {
        this.prepareForExport();
    }
    prepareForExport() {
        // Construct filename for exporting to spreadsheet/pdf
        const today = new Date();
        const YYYY = today.getFullYear().toString();
        const MM = (1 + today.getMonth()).toString().padStart(2, '0');
        const DD = today.getDate().toString().padStart(2, '0');
        const formattedDate = YYYY + MM + DD;
        this.csvFileName = GC_CPC_Existing_Transaction_Header+'_' + formattedDate + '.csv';
        // Get column headers for spreadsheet/pdf from datatable header
        this.columnHeaders = excelSheetColumns.map(column => {
            if(column.label.includes('#')){
                return column.label.replace('#','');
            }
            return column.label;
        });
        this.columnFieldNames = excelSheetColumns.map(column => column.fieldName);
        this.columnFieldTypes = excelSheetColumns.map(column => column.type);
    }

    exportToExcel() {
        if (this.transactionDetails.length) {
          const csvSeparator = ",";
          const newLineCharacter = "\n";
          let csvIterativeData = "";
          csvIterativeData += this.columnHeaders.map(header => `"${header}"`).join(csvSeparator); // Wrap columnHeaders in double quotes
          csvIterativeData += newLineCharacter;
          for (const row of this.transactionDetails) {
            let rowData = this.columnFieldNames.map(
              (field, index) => {
                const fieldType = this.columnFieldTypes[index];
                let fieldValue = row[field];
                // row.view = 'View';
                if(row.Financing_Offer__r != undefined){
                    row.financingOfferName = row.Financing_Offer__r.Name;
                }
                if (fieldType == 'text') {
                    if(fieldValue!==undefined) {
                        fieldValue = `"${fieldValue}"`; // Wrap fieldValue in double quotes
                    } else {
                        fieldValue = '';
                    }
                    return  fieldValue;
                }else if(fieldType== 'date') {
                    return fieldValue!==undefined? '="' + fieldValue + '"':''
                }else if (fieldType == 'currency') {
                  const formattedCurrency = new Intl.NumberFormat(
                    this.userPortalLocale,
                    {
                        style: 'currency',
                        currency: row.CurrencyIsoCode,
                        currencyDisplay: "code",
                    }
                  ).format(fieldValue);
                  // Preserve comma in thousands separator
                  return '="' + formattedCurrency + '"';
                }
                return fieldValue;
              }
            );
            csvIterativeData += rowData.join(csvSeparator);
            csvIterativeData += newLineCharacter;
          }
        //   data:text/csv;charset=utf-8,%EF%BB%BF  added BOM So First hedaer item not removed
          this.csvData = "data:text/csv;charset=utf-8,%EF%BB%BF" + encodeURI(csvIterativeData); 
         }
    }
    

    /* START: Added for 33639 */
    /* This is in use to capture event form child component 'gc_CA_DataTableGeneric' */
    getRowData(event){
        this.transactionDetailsRow = event.detail.rowDetails;
        // console.log('transactionDetailsRow **' + JSON.stringify(this.transactionDetailsRow));
        // console.log('transactionDetailsRow  Transaction_Date__c**' + JSON.stringify(event.detail.rowDetails.Transaction_Date__c));
        // console.log('isTrnModalFlag **' + JSON.stringify(event.detail.isTrnModalFlag));
        if(event.detail.isTrnModalFlag == true){
            this.isTrxModal = true;
        }
        // this.template.querySelector("c-gc-_-p-o-s-_-trx-details-modal").getTransactionDetails(tempdata);
    }

    /* This is to hande close/open Trn Modal */
    handleCloseTrxModal(event){
        if(this.isTrxModal == true || event.detail.flag == 'close'){
            this.isTrxModal = false;
        
        }else{
            this.isTrxModal = true;
        }
        
    }
    /*Change by Kevin*/
    handleOpenEmailModal(event){
        // console.log('[#] event >>> ' + JSON.stringify(event.detail.trxId));
        this.trxId = event.detail.trxId; // added event in param to get TrxId from child component for 31783
        //console.log('Email handler Ran!');
        this.isTrxModal = false;
        this.isEmailModal = true;
    }

    handleCancel(){
        this.isEmailModal = false;
    }
    /* END: Added for 33639 */
    /* START: Added for under 31783 */
    /* Handle event to display 'Toast' on condition basis */
    handeEmailStatus(event){
       // console.log('handeEmailStatus1');
        event.stopPropagation(); //US 45448 
        this.isEmailSuccess = event.detail.status;
        // console.log('[#] isEmailSuccess >>> ' + this.isEmailSuccess);
        if(this.isEmailSuccess == 'success'){
            this.title = this.labels.POS_RECEIPT_SENT;//'Receipt Sent';
            this.variant = 'success';
            this.showEmailToast();
        }else if(this.isEmailSuccess == 'failed'){
            this.title = this.labels.POS_RECEIPT_FAILED_TO_SEND;//'Receipt Failed to Send';
            this.variant = 'error';
            this.showEmailToast();
        }
    }
    
    /* This is to handle 'Toast' */
    showEmailToast() {
        const evt = new ShowToastEvent({
            title: this.title,
            variant: this.variant,
            mode: this.mode
        });
        this.dispatchEvent(evt);
    }
    /* END: Added for under 31783 */

    /* START: Added under 45078 */
    /* This is in use to fire event on parent component to reload data in datatable */
    handleReloadData(event){
        if(event.detail.flag == 'true'){
            const selectedEvent = new CustomEvent("posaction", {
                detail: {
                    flag:'true'
                } 
              });
                this.dispatchEvent(selectedEvent);
        }
    }
    /* END: Added under 45078 */
}