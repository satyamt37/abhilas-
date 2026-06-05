import { LightningElement, api, track} from 'lwc';

import CLOSE from "@salesforce/label/c.GC_CA_CloseLabel";
import EXPORT_TO_SPREADSHEET from '@salesforce/label/c.GC_CPC_Export_To_Spreadsheet';

import PAYMENT_DETAILS_LABEL from '@salesforce/label/c.GC_CA_Payment_Details_Label';
import PAYMENT_DATE_LABEL from '@salesforce/label/c.GC_CA_TotalPaymentDateLabel';
import PAYMENT_AMOUNT_LABEL from '@salesforce/label/c.GC_CA_TotalPaymentAmountLabel';
import PAYMENT_CONFIRM_LABEL from '@salesforce/label/c.GC_CA_Confirm_Label';
import PAYMENT_STATUS_LABEL from "@salesforce/label/c.GC_CA_Status";

export default class Gc_CA_MakePaymentModal extends LightningElement {
    // Labels
    modalLabels = {
        PAYMENT_DETAILS_LABEL,
        PAYMENT_DATE_LABEL,
        PAYMENT_AMOUNT_LABEL,
        PAYMENT_CONFIRM_LABEL,
        PAYMENT_STATUS_LABEL,
        CLOSE,
        EXPORT_TO_SPREADSHEET
    };

    // Fields
    paymentDate = '';
    paymentAmount = '';
    paymentStatus = '';
    confirmationNumber = '';

    // APIs for Payment details
    @api modalPaymentDetails = null;

    // APIs for User info
    @api userPortalCountry = 'US';  // default to US
    @api userPortalLocale = 'en-us';  // default to US

    // APIs for DataTableGeneric
    @api modalColumnList = [];
    @api modalPaymentData = [];
    isPageSizeVisible = false;
    isBlankDataFound = false;
    emptyMessage = true;
    loadSpinners = true;
    showTitle = true;
    perPage = 10;

    // APIs for ExportToExcel
    @track csvData; 
    csvFileName;
    columnHeaders;
    columnFieldNames;
    columnFieldTypes;

    connectedCallback() {
        //console.log("[SB] connectedCallback modalPaymentDetails: ", JSON.stringify(this.modalPaymentDetails));
        // console.log("[SB] connectedCallback modalPaymentData: ", JSON.stringify(this.modalPaymentData));

        // [Sean Begna] Since column list is passed from other component, we modify cell properties here
        let columnList = JSON.parse(JSON.stringify(this.modalColumnList));
        columnList.forEach(function (column) {
          if (column.editable != undefined) {
            column.editable = false;
          }
          if (column.cellAttributes != undefined && column.cellAttributes.alignment != undefined) {
            column.cellAttributes.alignment = 'left';
          }
        });
        this.modalColumnList = columnList;

        if (this.modalPaymentDetails != null) {
          this.paymentAmount = new Intl.NumberFormat(
            this.userPortalLocale,
            {
                style: 'currency',
                currency: this.modalPaymentDetails.currencyIsoCode,
                currencyDisplay: "code",
            }
          ).format(this.modalPaymentDetails.paymentAmount);
          this.paymentDate = this.modalPaymentDetails.paymentDate;
          this.paymentStatus = this.modalPaymentDetails.paymentStatus;
          this.confirmationNumber = this.modalPaymentDetails.confirmationNumber;
        }

        this.prepareExport();
    }

    closeModal() {
        const evt = new CustomEvent("closemodalpopup", {});
        this.dispatchEvent(evt);
    }

    prepareExport() {
        // Construct filename for exporting to spreadsheet/pdf
        const today = new Date();
        const YYYY = today.getFullYear().toString();
        const MM = (1 + today.getMonth()).toString().padStart(2, '0');
        const DD = today.getDate().toString().padStart(2, '0');
        const formattedDate = YYYY + MM + DD;
        this.csvFileName = this.confirmationNumber + '_' + formattedDate + '.csv';
        // Get column headers for spreadsheet/pdf from datatable header
        this.columnHeaders = this.modalColumnList.map(column => column.label);
        this.columnFieldNames = this.modalColumnList.map(column => column.fieldName);
        this.columnFieldTypes = this.modalColumnList.map(column => column.type);
      }
    
      exportToExcel(event) {
        if (this.modalPaymentData.length) {
          const csvSeparator = ",";
          const newLineCharacter = "\n";
          let csvIterativeData = "";
          csvIterativeData += this.columnHeaders.join(csvSeparator);
          csvIterativeData += newLineCharacter;
    
          for (const row of this.modalPaymentData) {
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
            csvIterativeData += rowData.join(csvSeparator);
            csvIterativeData += newLineCharacter;
          }
      
          this.csvData = "data:text/csv;charset=utf-8,%EF%BB%BF" + encodeURI(csvIterativeData); 
        }
    }
}