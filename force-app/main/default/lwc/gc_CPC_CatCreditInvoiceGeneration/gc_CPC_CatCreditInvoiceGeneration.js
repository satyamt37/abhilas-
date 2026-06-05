/* sldsValidatorIgnore
- @author  CAT FI Perficient
- @date    20 AUG 2025
- @area    Internal User View
- @group
-
- @description
- This Component is used to Generate Cat Credit Invoices and related action to it.
- @log
- =======================================================================================
- Date             Developer                               Description      
- =======================================================================================
- 20 AUG 2025     CAT FI Perficient(Sakshi Sayre)         Initial Creation
*/
import { LightningElement, track } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import GC_CPC_CSS from '@salesforce/resourceUrl/GC_CPC_CSS1';

// Apex
import getProgramsByFilters from "@salesforce/apex/GC_CPC_CatCreditInvoiceGeneration.getProgramsByFilters";
import getCatCreditInvoices from "@salesforce/apex/GC_CPC_CatCreditInvoiceGeneration.getCatCreditInvoices";
import cancelInvoices from "@salesforce/apex/GC_CPC_CatCreditInvoiceGeneration.cancelUnderReviewInvoices";
import generateInvoices from "@salesforce/apex/GC_CPC_CatCreditInvoiceGeneration.generateCatCreditInvoices";
import getInvoiceDataForExport from "@salesforce/apex/GC_CPC_CatCreditInvoiceGeneration.getInvoiceDataForExport";
import updateInvoicesToSent from "@salesforce/apex/GC_CPC_CatCreditInvoiceGeneration.updateInvoicesToSent";

// Custom Labels
import invoiceGeneration from '@salesforce/label/c.GC_CPC_InvoiceGeneration';
import filterOptions from '@salesforce/label/c.GC_CPC_InvoiceFilterOptions';
import month from '@salesforce/label/c.GC_CPC_Month';
import year from '@salesforce/label/c.GC_CPC_Year';
import country from '@salesforce/label/c.gc_CPC_Country';
import countrySelect from '@salesforce/label/c.GC_CPC_CountrySelect'; 
import programSelect from '@salesforce/label/c.GC_CPC_ProgramSelect';
import available from '@salesforce/label/c.GC_CPC_Available';
import selected from '@salesforce/label/c.GC_CPC_Selected';
import retrieve from '@salesforce/label/c.GC_CPC_Retrieve';
import generateInvoicesBtn from '@salesforce/label/c.GC_CPC_GenerateInvoices';
import invoiceNumberSearch from '@salesforce/label/c.GC_CPC_InvoiceNumberSearch';
import invoiceNumber from '@salesforce/label/c.GC_CPC_InvoiceNumber';
import oracleInvoiceNumber from '@salesforce/label/c.GC_CPC_OracleInvoiceNumber';
import invoiceStatus from '@salesforce/label/c.GC_CPC_InvoiceStatus';
import invoiceAmount from '@salesforce/label/c.GC_CPC_InvoiceAmount';
import programName from '@salesforce/label/c.gc_CPC_ProgramName';
import invoicePartyType from '@salesforce/label/c.GC_CPC_InvoicePartyType';
import invoiceLineItemNumber from '@salesforce/label/c.GC_CPC_InvoiceLineItemNumber';
import accountNumber from '@salesforce/label/c.GC_CPC_AccountNumber';
import accountName from '@salesforce/label/c.GC_CPC_AccountName';
import transactionAmount from '@salesforce/label/c.GC_CPC_TransactionAmount';
import splitProportion from '@salesforce/label/c.GC_CPC_SplitProportion';
import billedAmount from '@salesforce/label/c.GC_CPC_BilledAmount';
import generateFile from '@salesforce/label/c.GC_CPC_GenerateInvoiceFile';
import cancelInvoicesBtn from '@salesforce/label/c.GC_CPC_CancelInvoices';
import noDataAvailable from '@salesforce/label/c.GC_CA_No_Data_Available';
import underReviewInvoices from "@salesforce/label/c.GC_CPC_ExistUnderReviewInvoicesError";
import sentInvoices from "@salesforce/label/c.GC_CPC_ExistSentInvoicesError";
import invoicesProcessed from "@salesforce/label/c.GC_CPC_InvoicesProcessed";
import errorMessage from "@salesforce/label/c.GC_CPC_ProcessingError";

export default class Gc_CPC_CatCreditInvoiceGeneration extends NavigationMixin(LightningElement) {
    monthOptions = [
        { label: 'January', value: '01' },
        { label: 'February', value: '02' },
        { label: 'March', value: '03' },
        { label: 'April', value: '04' },
        { label: 'May', value: '05' },
        { label: 'June', value: '06' },
        { label: 'July', value: '07' },
        { label: 'August', value: '08' },
        { label: 'September', value: '09' },
        { label: 'October', value: '10' },
        { label: 'November', value: '11' },
        { label: 'December', value: '12' }
    ];

    @track filtersVisible = true;
    @track yearOptions = [];
    selectedMonth;
    selectedYear;
    @track recordOptions = [];
    @track selectedRecords = [];
    @track dataAvailable = false;
    allInvoices = [];
    @track invoices = [];
    @track searchString = '';
    toggleFilter = '▼';

    labels = {
        noDataAvailable,
        underReviewInvoices,
        sentInvoices,
        invoicesProcessed,
        errorMessage,
        invoiceGeneration,
        filterOptions,
        month,
        year,
        country,
        countrySelect,
        programSelect,
        available,
        selected,
        retrieve,
        generateInvoicesBtn,
        invoiceNumberSearch,
        invoiceNumber,
        oracleInvoiceNumber,
        invoiceStatus,
        invoiceAmount,
        programName,
        invoicePartyType,
        invoiceLineItemNumber,
        accountNumber,
        accountName,
        transactionAmount,
        splitProportion,
        billedAmount,
        generateFile,
        cancelInvoicesBtn
    };

    @track selectedCountry = ''; // Default to no selection
    countryOptions = [
        { label: 'US', value: 'US' },
        { label: 'CA', value: 'CA' },
    ];
    @track isLoading = false;

    connectedCallback(){
        loadStyle(this, GC_CPC_CSS + '/invoices.css');
        this.getMonthYearSelection();
    }

    // Validation function for country selection
    validateCountry() {
        if (!this.selectedCountry) {
            this.showToast('Error', 'Please Select the Country.', 'error');
            return false;
        }
        return true;
    }

    handleCountryChange(event) {
        this.selectedCountry = event.detail.value;
        // Reset dependent data when country changes
        this.recordOptions = [];
        this.selectedRecords = [];
        this.invoices = [];
        this.allInvoices = [];
        this.dataAvailable = false;

        if (this.selectedCountry) {
            this.loadRecords();
        }
    }

    async handleGenerateFile() {
        if (!this.validateCountry()) {
            return;
        }

        if (!this.invoices || this.invoices.length === 0) {
            this.showToast('No Data', 'Please retrieve invoices before generating a file.', 'warning');
            return;
        }
        if (!this.selectedCountry) {
            this.showToast('Validation Error', 'Please select a country.', 'error');
            return;
        }

        this.isLoading = true;
        const invoiceIdsToCheck = this.invoices.map(invoice => invoice.id);

        try {
            // --- FETCH a list of invoice data that matches the criteria ---
            const dataToExport = await getInvoiceDataForExport({
                invoiceIds: invoiceIdsToCheck,
                countryCode: this.selectedCountry
            });

            if (dataToExport && dataToExport.length > 0) {
                // --- GENERATE AND DOWNLOAD the file on the client-side ---
                // We extract the unique parent Invoice IDs from the data we are about to export.
                const uniqueInvoiceIdsExported = [...new Set(dataToExport.map(item => item.invoiceId))];
                const downloadSuccessful = this.generateAndDownloadCSV(dataToExport);

                if (downloadSuccessful) {
                    // --- UPDATE STATUS of the exported invoices ---
                    await updateInvoicesToSent({ sentInvoiceIds: invoiceIdsToCheck });
                    this.showToast('Success', `${uniqueInvoiceIdsExported.length} invoices have been exported and marked all as 'Sent'.`, 'success');
                    // --- REFRESH the UI to remove the processed records ---
                    this.handleRetrive();
                }
            } else {
                this.showToast('No Records Found', 'No invoices matched the required export criteria.', 'info');
                await updateInvoicesToSent({ sentInvoiceIds: invoiceIdsToCheck });
                this.handleRetrive();
            }
        } catch (error) {
            console.error('Error in export process:', error);
            this.showToast('Error', 'An error occurred: ' + error.body.message, 'error');
        } finally {
            this.isLoading = false;
        }
    }

    generateAndDownloadCSV(data) {
        // Define the 36 CSV headers
        const headers = [
            'Invoice Number', 'Oracle Invoice Number', 'Invoice Date', 'Invoice Amount Currency', 'Invoice Amount', 'Due Date',
            'Invoice Header Text', 'Invoice Footer Text', 'Invoice Note', 'Billed To', 'Billed To Account Number', 'Division Name',
            'Remit To', 'Program Owner', 'Invoice To (Email List)', 'Billed To Dealer Code', 'Accounting Distribution Number & Expense',
            'Program Name', 'Oracle Invoice Entry', 'Oracle Source', 'Oracle Operating Unit', 'Oracle Type', 'Print Invoice',
            'Invoice Line Item Number', 'Account Name', 'Account Number', 'Customer Number (CCID)', 'Dealer Customer Number (DCN)',
            'Transaction Date', 'Dealer Invoice Number', 'Serial Number', 'Transaction Amount Currency', 'Transaction Amount',
            'Split Proportion', 'Billed Amount Currency', 'Billed Amount'
        ];
        
        // Helper function to safely format each cell value
        const escapeCSV = (value) => {
            if (value == null) return '""';
            const strValue = String(value).trim();
            if (/[",\n\r]/.test(strValue)) {
                return `"${strValue.replace(/"/g, '""')}"`;
            }
            return `"${strValue}"`;
        };
        
        // Map the data from the Apex wrapper to rows
        const rows = data.map(row => {
            return [
                row.invoiceNumber, row.oracleInvoiceNumber, row.invoiceDate, row.invoiceCurrency, row.invoiceAmount, row.dueDate,
                row.invoiceHeaderText, row.invoiceFooterText, row.invoiceNote, row.billedTo, row.billedToAccountNumber, row.divisionName,
                row.remitTo, row.programOwner, row.emailList, row.billedToDealerCode, row.accountingDistro, row.programName,
                row.oracleInvoiceEntry ? 1 : 0, row.oracleSource, row.oracleOperatingUnit, row.oracleType, row.printInvoice ? 1 : 0,
                row.lineItemNumber, row.accountName, row.accountNumber, row.customerCCID, row.dealerDCN, row.transactionDate,
                row.dealerInvoiceNumber, row.serialNumber, row.transactionCurrency, row.transactionAmount, row.splitProportion,
                row.billedCurrency, row.billedAmount
            ].map(escapeCSV).join(',');
        });

        // Combine header and rows
        const csvContent = [headers.join(','), ...rows].join('\n');
        
        // Naming Convention Logic
        const now = new Date();
        const year = now.getFullYear();
        const month = String(now.getMonth() + 1).padStart(2, '0');
        const day = String(now.getDate()).padStart(2, '0');
        const hours = String(now.getHours()).padStart(2, '0');
        const minutes = String(now.getMinutes()).padStart(2, '0');
        const seconds = String(now.getSeconds()).padStart(2, '0');

        const countryForFile = this.selectedCountry === 'Both' ? 'US_CA' : this.selectedCountry;
        const fileName = `Cat_Credit_Oracle_Invoices_${countryForFile}_${year}_${month}_${day}_${hours}_${minutes}_${seconds}.csv`;

        try {
            // // Encode manually into UTF-16BE
            // function encodeUTF16BE(str) {
            //     const buf = new Uint8Array(str.length * 2);
            //     for (let i = 0; i < str.length; i++) {
            //         const code = str.charCodeAt(i);
            //         buf[i * 2] = code >> 8;      // High byte
            //         buf[i * 2 + 1] = code & 0xFF; // Low byte
            //     }
            //     return buf;
            // }

            // const utf16be_array = encodeUTF16BE(csvContent);

            // // BOM for UTF-16BE
            // const bom = new Uint8Array([0xFE, 0xFF]);

            // // Combine BOM + encoded data
            // const combinedArray = new Uint8Array(bom.length + utf16be_array.length);
            // combinedArray.set(bom);
            // combinedArray.set(utf16be_array, bom.length);

            // // Locker-safe Blob (no MIME type)
            // const blob = new Blob([combinedArray]);

            // // Trigger download
            // const url = URL.createObjectURL(blob);
            // const hiddenElement = document.createElement('a');
            // hiddenElement.href = url;
            // hiddenElement.download = fileName;
            // document.body.appendChild(hiddenElement);
            // hiddenElement.click();
            // document.body.removeChild(hiddenElement);
            // URL.revokeObjectURL(url);

            //Encode into UTF-8
            const encodedUri = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csvContent);
    
            const link = document.createElement('a');
            link.href = encodedUri;
            link.download = fileName;
            link.target = '_self';
            link.style.display = 'none';
    
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);

            return true;
        } catch (e) {
            console.error('Could not generate download file:', e);
            this.showToast('Download Error', 'Could not create the file. Please check the browser console.', 'error');
            return false;
        }
    }

    handleFilterOptions(){
        this.filtersVisible = !this.filtersVisible;
        this.toggleFilter = this.filtersVisible ? '▼' : '▶';
    }
    
    getMonthYearSelection(){
        const today = new Date();
        const oneMonthBack = new Date(today.getFullYear(), today.getMonth() - 1, 1);
       
        const prevMonth = String(oneMonthBack.getMonth() + 1).padStart(2, '0');        
        const prevYear = String(oneMonthBack.getFullYear());

        this.selectedMonth = prevMonth;
        this.selectedYear = prevYear;

        // Populate year options (e.g., last 5 years including previous year)
        this.yearOptions = [];
        const currentYear  = today.getFullYear(); // now correctly reflects previous year if needed
        for (let i = 0; i < 5; i++) {
            const year = currentYear - i;
            this.yearOptions.push({ label: String(year), value: String(year) });
        }
        this.loadRecords();
    }

    /* Need when comboboxes are enabled
    handleMonthChange(event) {
        this.selectedRecords = [];
        this.selectedMonth = event.detail.value;
        this.loadRecords();
    }

    handleYearChange(event) {
        this.selectedRecords = [];
        this.selectedYear = event.detail.value;
        this.loadRecords();
    }*/

    loadRecords() {
        if (!this.selectedCountry) {
            this.recordOptions = [];
            return;
        }
        this.isLoading = true;
        getProgramsByFilters({ 
            month: this.selectedMonth, 
            year: this.selectedYear,
            countryCode: this.selectedCountry 
        })
        .then(result => {
            this.recordOptions = result.map(rec => ({
                label: rec.Name,
                value: rec.Id
            }));
            this.selectedRecords = []; // Leave empty so UI shows all in available pane
        })
        .catch(error => {
            console.error('Error loading records:', error);
        })
        .finally(() => {
            this.isLoading = false;
        });
    }

    handleRecordSelection(event) {
        this.selectedRecords = event.detail.value;
    }

    handleRetrive() {
        if (!this.validateCountry()) {
            return;
        }
        // Fallback: if no selection made, use all available program IDs
        const programIdsToSend = (this.selectedRecords && this.selectedRecords.length > 0) ? this.selectedRecords : this.recordOptions.map(rec => rec.value);
        
        this.isLoading = true; 
        //Call apex
        getCatCreditInvoices({
            month: this.selectedMonth, 
            year: this.selectedYear,
            programIds: programIdsToSend,
            countryCode: this.selectedCountry
        })
        .then(result => {    
            if(result && result.length > 0){
                this.dataAvailable = true;     
                this.invoices = result.map(invc => ({
                    ...invc,
                    invoiceAmount: parseFloat(invc.invoiceAmount).toFixed(2),
                    lineItems: invc.lineItems.map(item => ({
                        ...item,
                        transactionAmount: parseFloat(item.transactionAmount).toFixed(2),
                        billAmount: parseFloat(item.billAmount).toFixed(2),
                        splitProportion: parseFloat(item.splitProportion).toFixed(4)
                    })),   
                    expanded: false,
                    toggleSymbol: '▶'
                }));
            }
            else{
                this.dataAvailable = false;
                this.invoices = []; 
            }
        })
        .catch(error => {
            console.error('Error loading records:', error);
            this.dataAvailable = false; 
        })
        .finally(() => {
            this.isLoading = false;
        });
    }
    
    handleGenerate(){
        if (!this.validateCountry()) {
            return;
        }

        // Fallback: if no selection made, use all available program IDs
        const programIdsToSend = (this.selectedRecords && this.selectedRecords.length > 0) ? this.selectedRecords : null;
        this.isLoading = true;
        //Call apex
        generateInvoices({
            month: this.selectedMonth,
            year: this.selectedYear,
            programIds: programIdsToSend,
            countryCode: this.selectedCountry
        })
        .then(result => {
            result.forEach(label => {
                if(label == underReviewInvoices || label == invoicesProcessed){
                    // Render the data in table
                    this.handleRetrive();
                }
                this.checkAndToast(label);
            });
        })
        .catch(error => {
            console.error('Error loading records:', error);
        })
        .finally(() => {
            if(this.isLoading) this.isLoading = false;
        });
    }

    checkAndToast(label){
        if(label == underReviewInvoices || label == sentInvoices || label == errorMessage){
            this.showToast('Error', label, 'error');
        }
        else if(label == invoicesProcessed){
            this.showToast('Success', label, 'success');
        }
    }

    toggleChildren(event) {
        const invoiceId = event.currentTarget.dataset.id;

        this.invoices = this.invoices.map(invc => {
            if (invc.id === invoiceId) {
            const isExpanded = !invc.expanded;
            return {
                ...invc,
                expanded: isExpanded,
                toggleSymbol: isExpanded ? '▼' : '▶'
            };
        }
        return invc;
        });
    }

    handleSearch(event) {
        this.searchString = event.target.value;
        this.filterTableData();
    }
    
    handleKeyDown(event) {
        if (event.key === 'Enter') {
            this.searchString = event.target.value;
            this.filterTableData();
        }
    }

    filterTableData() {
        if (!this.allInvoices || this.allInvoices.length === 0) {
            this.allInvoices = [...this.invoices]; // store original data once
        }  
       
        if(this.searchString){
            // Otherwise, filter based on search string
            this.invoices = this.allInvoices.filter(record =>
                record.invoiceNumber.includes(this.searchString) ||
                record.name.includes(this.searchString)
            );
        }
        else{
            this.invoices = [...this.allInvoices]; // restore full data
        }
    }

    openInvoiceTab(event) {
        event.preventDefault();
        const invoiceId = event.currentTarget.dataset.id;
        const url = `/lightning/r/CPC_Invoice__c/${invoiceId}/view`;
        window.open(url, '_blank');
    }

    openLineItemTab(event) {
        event.preventDefault();
        const lineItemId = event.currentTarget.dataset.id;
        const url = `/lightning/r/CPC_Invoice_Line_Item__c/${lineItemId}/view`;
        window.open(url, '_blank');
    }

    handleCancel() {
        let invoicesToCancel = [];
        if (this.invoices && Array.isArray(this.invoices)) {
            invoicesToCancel = this.invoices.map(invoice => invoice.id);
        }
        this.isLoading = true;
        cancelInvoices({
            invoices: invoicesToCancel
        })
        .then(result => {
            // Refresh only datatable
            this.handleRetrive();
        })
        .catch(error => {
            console.error('Error cancelling records:', error);
        })
        .finally(() => {
            this.isLoading = false;
        });
    }
    /*
    refreshPage() {
        this[NavigationMixin.Navigate]({
            type: 'standard__navItemPage',
            attributes: {
                apiName: 'Invoice_Generation'
            }
        });
    }*/

    // Generic toast to trigger conditionally
    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant,
                mode: 'dismissable'
            })
        );
    }
}