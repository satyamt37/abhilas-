import { LightningElement, api, track} from 'lwc';

import CLOSE from "@salesforce/label/c.GC_CA_CloseLabel";
import RETURN from "@salesforce/label/c.GC_CPC_Return_Button";
import EXPORT_TO_SPREADSHEET from '@salesforce/label/c.GC_CPC_Export_To_Spreadsheet';
import CAT_CREDIT_NUMBER from '@salesforce/label/c.GC_CPC_Cat_Credit_Number';

import ORDER_NUMBER from '@salesforce/label/c.GC_CPC_Order_Number';
import ORDER_TOTAL from '@salesforce/label/c.GC_CPC_Order_Total';
import ORDER_DETAILS_LABEL from '@salesforce/label/c.GC_CPC_Order_Details';
import ORIGINATION_SYSTEM from '@salesforce/label/c.GC_CPC_Origination_System';

import DEALER_INVOICE_NUMBER from '@salesforce/label/c.GC_CPC_Dealer_Invoice_Number';
import DEALER_INVOICE_AMOUNT from '@salesforce/label/c.GC_CPC_Dealer_Invoice_Amount';
import DEALER_INVOICE_TYPE from '@salesforce/label/c.GC_CPC_Dealer_Invoice_Type';
import DEALER_CUSTOMER_NUMBER from '@salesforce/label/c.GC_CPC_Dealer_Customer_Number';
import DEALER_WORK_ORDER_NUMBER from '@salesforce/label/c.GC_CPC_Dealer_Work_Order_Number';

import TRANSACTING_ACCT_ENDING_IN from '@salesforce/label/c.GC_CPC_Transacting_Acct_Ending_In';
import TRANSACTING_ACCT_NAME from '@salesforce/label/c.GC_CPC_Transacting_Acct_Name';
import TRANSACTION_DATE from '@salesforce/label/c.GC_CPC_Transaction_Date';
import TRANSACTION_AMOUNT from '@salesforce/label/c.GC_CPC_Transaction_Amount';
import TRANSACTION_DETAILS from '@salesforce/label/c.GC_CPC_Transaction_Details';
import EXCESS_SPEND from '@salesforce/label/c.GC_CPC_Excess_Spend'; // Added for bug 29333

const DATATABLE_TEMPLATE = 'c-gc-_-c-a-_-data-table-generic';

const columns = [
    {
        label: ORDER_NUMBER,
        fieldName: 'Name',
        type: 'text',
        sortable: true,
        cellAttributes: {
            alignment: 'left',
            class:'cellWrapClass'
        }
    },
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
        sortable: true,
        cellAttributes: {
            alignment: 'left',
            class:'cellWrapClass'
        }
    },
    // {
    //     label: TRANSACTING_ACCT_NAME,
    //     fieldName: 'CPC_Transacting_Account_Name__c',
    //     type: 'text',
    //     sortable: true,
    //     cellAttributes: {
    //         alignment: 'left',
    //         class:'cellWrapClass'
    //     }
    // },
    // {
    //     label: TRANSACTION_TYPE,
    //     fieldName: 'CPC_Transaction_Type__c',
    //     type: 'text',
    //     sortable: true,
    //     cellAttributes: {
    //         alignment: 'left',
    //         class:'cellWrapClass'
    //     }
    // },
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

const ORDER_DETAILS = ORDER_DETAILS_LABEL.toUpperCase();

export default class Gc_CPC_TransactionsModal extends LightningElement {
    // Labels
    modalLabels = {
        ORDER_DETAILS,
        ORDER_TOTAL,
        ORDER_NUMBER,
        TRANSACTING_ACCT_NAME,
        DEALER_INVOICE_NUMBER,
        DEALER_INVOICE_AMOUNT,
        DEALER_INVOICE_TYPE,
        DEALER_WORK_ORDER_NUMBER,
        ORIGINATION_SYSTEM,
        TRANSACTION_DETAILS,
        CLOSE,
        RETURN,
        EXPORT_TO_SPREADSHEET,
        EXCESS_SPEND // Added for bug 29333
    };

    // Fields
    orderTotal = '';
    orderNumber = '';
    accountName = '';
    dealerInvoiceNumber = '';
    dealerInvoiceAmount = '';
    dealerInvoiceType = '';
    dealerWorkOrderNumber = '';
    originationSystem = '';

    // APIs for User info
    @api userPortalCountry = 'US';  // default to US
    @api userPortalLocale = 'en-us';  // default to US

    // APIs for DataTableGeneric
    @api columnList = columns.slice(1, );
    @api transactionsData = [];
    isPageSizeVisible = false;
    isBlankDataFound = false;
    emptyMessage = true;
    loadSpinners = true;
    showTitle = true;
    perPage = 10;

    // APIs for ExportToExcel
    @track hrefdata; 
    exportFileName;
    columnHeaders;
    columnFieldNames;
    columnFieldTypes;

    @track disableReturnbtn=false;

    connectedCallback() {
        //console.log("[SB] connectedCallback transactionsData: ", JSON.stringify(this.transactionsData));
        if (this.transactionsData) {
            const currencyFormatter = new Intl.NumberFormat(
                this.userPortalLocale,
                {
                    style: 'currency',
                    currency: this.transactionsData[0].CurrencyIsoCode,
                    currencyDisplay: "code",
                }
            );
            this.accountName = this.transactionsData[0].CPC_Transacting_Account_Name__c;
            const posOrder = this.transactionsData[0].CPC_Prepaid_Credit_POS_Order__r;
            if (posOrder != undefined) {
                /* START: under story 33549 */
                if(posOrder.CPC_POS_Order_Spent_Amount__c === 0||posOrder.CPC_POS_Order_Spent_Amount__c > 0)
                {
                    this.disableReturnbtn=true;

                }
                /* END: under story 33549 */
                this.orderTotal = currencyFormatter.format(posOrder.CPC_POS_Order_Spent_Amount__c);                   
                this.orderNumber = posOrder.Name;
                this.dealerInvoiceNumber = posOrder.CPC_Dealer_Invoice_Number__c;
                this.dealerInvoiceAmount = currencyFormatter.format(posOrder.CPC_Dealer_Invoice_Amount__c);
                this.dealerInvoiceType = posOrder.CPC_Dealer_Invoice_Type__c;
                this.dealerWorkOrderNumber = posOrder.CPC_Dealer_Work_Order_Number__c;
                this.originationSystem = posOrder.CPC_Origination_System__c;
            }

        }
        this.prepareExport();
    }

    renderedCallback() {
        // If data is available, apply default sorted column and direction
        if (this.transactionsData.length) {
            this.template.querySelector(DATATABLE_TEMPLATE).applySortData('CPC_Transaction_Date__c', 'desc');
        }
    }

    closeModal() {
        const evt = new CustomEvent("closemodalpopup", {});
        this.dispatchEvent(evt);
    }

    returnModal() {
        const evt = new CustomEvent("returnmodalpopup", {});
        this.dispatchEvent(evt);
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
        let headers = columns.map(column => column.label);
        // headers.push('Excess Spend %'); // Removed for bug 29333
        headers.push(this.modalLabels.EXCESS_SPEND); // Added for bug 29333
        this.columnHeaders = headers;
        this.columnFieldNames = columns.map(column => column.fieldName);
        this.columnFieldTypes = columns.map(column => column.type);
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
                  // Preserve leading zeros of Order Number when opening with Excel
                  return '="' + fieldValue + '"';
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
                    }
                }
            }
            csvIterativeData += rowData.join(csvSeparator);
            csvIterativeData += newLineCharacter;
          }
      
          this.hrefdata = "data:text/csv;charset=utf-8,%EF%BB%BF" + encodeURI(csvIterativeData); 
        }
      }
}