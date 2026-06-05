import { LightningElement, api } from 'lwc';
import Start_Date_Label from "@salesforce/label/c.GC_CPC_Order_Reporting_Start_Date";
import End_Date_Label from "@salesforce/label/c.GC_CPC_Order_Reporting_End_Date";
import Close_Label from "@salesforce/label/c.GC_POS_Close";
import Export_Label from "@salesforce/label/c.CPC_POS_Export";
import Month_Label from "@salesforce/label/c.GC_Month";
import Select_Month_Label from "@salesforce/label/c.CPC_POS_SelectMonth";
import January_Label from "@salesforce/label/c.GC_January";
import February_Label from "@salesforce/label/c.GC_February";
import March_Label from "@salesforce/label/c.GC_March";
import April_Label from "@salesforce/label/c.GC_April";
import May_Label from "@salesforce/label/c.GC_May";
import June_Label from "@salesforce/label/c.GC_June";
import July_Label from "@salesforce/label/c.GC_July";
import August_Label from "@salesforce/label/c.GC_August";
import September_Label from "@salesforce/label/c.GC_September";
import October_Label from "@salesforce/label/c.GC_October";
import November_Label from "@salesforce/label/c.GC_November";
import December_Label from "@salesforce/label/c.GC_December";
import Year_Label from "@salesforce/label/c.GC_Year";
import Select_Year_Label from "@salesforce/label/c.CPC_POS_SelectYear";
import Start_Date_Required_Label from "@salesforce/label/c.CPC_POS_Start_Date_Required";
import End_Date_Required_Label from "@salesforce/label/c.CPC_POS_End_Date_Required";
import Start_And_End_Date_Required_Label from "@salesforce/label/c.CPC_POS_Start_And_End_Date_Required";
import Date_Range_Future_Error_Label from "@salesforce/label/c.CPC_POS_Date_Range_Future_Error";
import Date_Range_90_Day_Error_Label from "@salesforce/label/c.CPC_POS_Date_Range_90_Day_Error";
import Start_Date_Before_End_Date_Label from "@salesforce/label/c.CPC_POS_Start_Date_Before_End_Date";
import Month_Required_Label from "@salesforce/label/c.CPC_POS_Month_Required";
import Year_Required_Label from "@salesforce/label/c.CPC_POS_Year_Required";
import Month_And_Year_Required_Label from "@salesforce/label/c.CPC_POS_Month_And_Year_Required";
import Month_And_Year_Future_Error_Label from "@salesforce/label/c.CPC_POS_Month_And_Year_Future_Error";
import Export_Report_Label from "@salesforce/label/c.CPC_POS_Export_Report";
import Funding_Total_File_Label from "@salesforce/label/c.CPC_POS_FundingTotalFileName";
import Financing_Offer_Fee_File_Label from "@salesforce/label/c.CPC_POS_FinancingOfferFeeFileName";
import Transaction_Fee_File_Label from "@salesforce/label/c.CPC_POS_TransactionFeeFileName";
import Success_Label from "@salesforce/label/c.GBL_FileUpload_Success";
import Error_Label from "@salesforce/label/c.GC_CA_ErrorTitle";
import Report_Export_Error_Label from "@salesforce/label/c.CPC_POS_Report_Export_Error";
import Report_Export_Callout_Error_Label from "@salesforce/label/c.CPC_POS_Report_Export_Callout_Error";
import Merchant_Account_Number_Column_Label from "@salesforce/label/c.CPC_POS_Report_Merchant_Account_Number_Column";
import Approval_Code_Column_Label from "@salesforce/label/c.CPC_POS_Report_Approval_Code_Column"; 
import DealerInvoice_Type_Column_Label from "@salesforce/label/c.CPC_POS_Report_DealerInvoice_Type_Column"; 
import Transaction_Type_Column_Label from "@salesforce/label/c.CPC_POS_Report_Transaction_Type_Column"; 
import Association_Id_Column_Label from "@salesforce/label/c.CPC_POS_Report_Association_Id_Column";
import Transaction_Code_Column_Label from "@salesforce/label/c.CPC_POS_Report_Transaction_Code_Column";
import Reference_Number_Column_Label from "@salesforce/label/c.CPC_POS_Report_Reference_Number_Column";
import Transaction_Amount_Column_Label from "@salesforce/label/c.CPC_POS_Report_Transaction_Amount_Column";
import CH_Account_Number_Column_Label from "@salesforce/label/c.CPC_POS_Report_CH_Account_Number_Column";
import Authorization_Number_Column_Label from "@salesforce/label/c.CPC_POS_Report_Authorization_Number_Column";
import Currency_Code_Column_Label from "@salesforce/label/c.CPC_POS_Report_Currency_Code_Column";
import ACH_Posting_Date_Column_Label from "@salesforce/label/c.CPC_POS_Report_ACH_Posting_Date_Column";
import Discount_Rate_Column_Label from "@salesforce/label/c.CPC_POS_Report_Discount_Rate_Column";
import Discount_Amount_Column_Label from "@salesforce/label/c.CPC_POS_Report_Discount_Amount_Column";
import Customer_Credit_Plan_Column_Label from "@salesforce/label/c.CPC_POS_Report_Customer_Credit_Plan_Column";
import Transaction_Fee_Column_Label from "@salesforce/label/c.CPC_POS_Report_Transaction_Fee_Column";
//US 61676 Start: Clay Phillips 
import Store_Number_Column_Label from "@salesforce/label/c.CPC_POS_Report_Store_Number_Column";
import Authorization_Code_Column_Label from "@salesforce/label/c.CPC_POS_Report_Authorization_Code_Column";
import Transaction_Account_Num_Column_Label from "@salesforce/label/c.CPC_POS_Report_Transaction_Account_Num_Column";
import Dealer_Customer_Num_Column_Label from "@salesforce/label/c.CPC_POS_Report_Dealer_Customer_Num_Column";
import Dealer_Invoice_Num_Column_Label from "@salesforce/label/c.CPC_POS_Report_Dealer_Invoice_Num_Column";
//US 61676 End: Clay Phillips

import Toast from 'lightning/toast';
import getReportDetails from '@salesforce/apex/GC_POS_Export_Report_Details.getReportDetails';

export default class Gc_CPC_POS_CatCard_Reports_Export extends LightningElement {
    @api modalId;
    @api title;
    @api subtitle;
    @api showDateRange = false;
    isLoading = false;//US:76406

    labels = {
        Start_Date_Label,
        End_Date_Label,
        Close_Label,
        Export_Label,
        Month_Label,
        Select_Month_Label,
        Year_Label,
        Select_Year_Label,
        Start_Date_Required_Label,
        End_Date_Required_Label,
        Start_And_End_Date_Required_Label,
        Date_Range_Future_Error_Label,
        Date_Range_90_Day_Error_Label,
        Start_Date_Before_End_Date_Label,
        Month_Required_Label,
        Year_Required_Label,
        Month_And_Year_Required_Label,
        Month_And_Year_Future_Error_Label,
        Export_Report_Label,
        Funding_Total_File_Label,
        Financing_Offer_Fee_File_Label,
        Transaction_Fee_File_Label,
        Success_Label,
        Report_Export_Error_Label,
        Report_Export_Callout_Error_Label,
        Error_Label,
        Merchant_Account_Number_Column_Label,
        Approval_Code_Column_Label,
        DealerInvoice_Type_Column_Label,
        Transaction_Type_Column_Label,
        Association_Id_Column_Label,
        Transaction_Code_Column_Label,
        Reference_Number_Column_Label,
        Transaction_Amount_Column_Label,
        CH_Account_Number_Column_Label,
        Authorization_Number_Column_Label,
        Currency_Code_Column_Label,
        ACH_Posting_Date_Column_Label,
        Discount_Rate_Column_Label,
        Discount_Amount_Column_Label,
        Customer_Credit_Plan_Column_Label,
        Transaction_Fee_Column_Label,
        //US 61676 Start: Clay Phillips
        Store_Number_Column_Label,
        Authorization_Code_Column_Label,
        Transaction_Account_Num_Column_Label,
        Dealer_Customer_Num_Column_Label,
        Dealer_Invoice_Num_Column_Label
        //US 61676 Ebd: Clay Phillips
    }

    monthLabels = [
        January_Label,
        February_Label, 
        March_Label,
        April_Label,
        May_Label,
        June_Label,
        July_Label,
        August_Label,
        September_Label,
        October_Label,
        November_Label,
        December_Label
    ];

    startDate;
    endDate;
    month;
    year;

    monthOptions;
    /*yearOptions = [
        {
            label: '2024',
            value: '2024'
        }
    ];*/
    //62933
    get yearOptions() {
        const currentYear = new Date().getFullYear();
        const years = [];
        const rangeBack = 100;  // 100 years back
        const rangeForward = 100;  // 100 years forward
        const startYear = currentYear - rangeBack;
        const endYear = currentYear + rangeForward;
        
        for (let year = endYear; year >= startYear; year--) {
            years.push({
                label: year.toString(),
                value: year.toString()
            });
        }
        
        return years;
    }        

    // Defaults the start and end dates to yesterday's date
    connectedCallback() {
        let today = new Date();
        this.startDate = this.getDateString(today, 1);
        
        // Needed to reset today to today's date since getDateString changes it
        today = new Date();
        this.endDate = this.getDateString(today, null);
        this.setMonthOptions();
        // 62933 - Set default year to current year
        this.year = today.getFullYear().toString();
    }

    /* Handles Start Date change event */
    setStartDate(event){
        this.startDate = event.target.value;
        // console.log('updated start date', this.startDate);
    }

    /* Handles the Start Date change event */
    setEndDate(event){
        this.endDate = event.target.value;
        // console.log('updated end date', this.endDate);
    }

    /* Handles the Month change event */
    setMonth(event){
        this.month = event.detail.value;
        // console.log('updated month', this.month);
    }

    /* Handles the Year change event */
    setYear(event){
        this.year = event.detail.value;
        // console.log('updated year', this.year);
    }

    /* Closes the export modal */
    closeModal(){
        const closeModalEvent = new CustomEvent('closemodal', {
            detail: 'close',
            bubbles: false,
            composed : false 
        });
        this.dispatchEvent(closeModalEvent);
    }

    /* Fires a toast message if there are errors. In a future story, the export feature will be built out. */
    /* The errors displayed depend on whether the modal uses a date range or a month and year picker */
    exportReport(){
         this.isLoading=true;//US:76406
        this.exportReport=true;
        
        let errorMessage;
        let startDateString;
        let endDateString;
        if(this.showDateRange){
            if(!this.startDate && this.endDate){
                errorMessage = this.labels.Start_Date_Required_Label;
            }
            else if(this.startDate && !this.endDate){
                errorMessage = this.labels.End_Date_Required_Label;
            }
            else if(!this.startDate && !this.endDate){
                errorMessage = this.labels.Start_And_End_Date_Required_Label;
            } else{
                let startDate = new Date(this.startDate);
                let endDate = new Date(this.endDate);
                const today = new Date();
                if(startDate > today || endDate > today){
                    errorMessage = this.labels.Date_Range_Future_Error_Label;
                } else{
                    if(startDate > endDate){
                        errorMessage = this.labels.Start_Date_Before_End_Date_Label;
                    } else{
                        //calculate time difference  
                        let timeDifference = endDate.getTime() - startDate.getTime();  
        
                        //calculate days difference by dividing total milliseconds in a day  
                        let daysDifference = timeDifference / (1000 * 60 * 60 * 24);
                        if(daysDifference > 90){
                            errorMessage  = this.labels.Date_Range_90_Day_Error_Label;
                        } else{
                            startDateString = this.getDateString(startDate, null);
                            endDateString = this.getDateString(endDate, null);
                        }
                    }
                }
            }
        } else{
            if(!this.month && this.year){
                errorMessage = this.labels.Month_Required_Label;
            } else if(this.month && !this.year){
                errorMessage = this.labels.Year_Required_Label;
            } else if(!this.month && !this.year){
                errorMessage = this.labels.Month_And_Year_Required_Label;
            } else {
                const today = new Date();
                let currentMonth = today.getMonth();
                let currentYear = today.getFullYear();
                if(parseInt(this.year) === currentYear && (currentMonth < parseInt(this.month))){
                    errorMessage = this.labels.Month_And_Year_Future_Error_Label;
                } else{
                    let monthString = (parseInt(this.month) + 1).toString();
                    if(parseInt(this.month) + 1 < 10){
                        monthString = '0' + (parseInt(this.month) + 1).toString();
                    }
                    startDateString = this.year + '-' + monthString + '-' + '01';
                    endDateString = this.year + '-' + monthString + '-' + this.getLastDayOfMonth();
                }
            }
        }

        if(errorMessage){
            this.isLoading=false;//US:76406
            this.showToast(this.labels.Error_Label, errorMessage, 'sticky','error');
            return;
        } else{
            let hasDiscount = false;
            if(this.modalId === 'financingOffer'){
                hasDiscount = true;
            }
            this.getReportDetails(startDateString, endDateString, hasDiscount);
        }
    }

    /* Calls the apex controller to make a callout to grab the report details from the middleware system */
    getReportDetails(startDateString, endDateString, hasDiscount){
        // console.log('hasDiscount', hasDiscount, 'startDateString', startDateString, 'endDateString', endDateString);
		//this.isLoaded=true;
        getReportDetails({
            startDate: startDateString,
            endDate: endDateString,
            hasDiscount
        }).then(result => {
			// console.log('getReportDetails result', result);
            if(result.responseBody){
                let responseObject = JSON.parse(result.responseBody);
                // console.log('responseObject', responseObject);
                if(responseObject.dailyFundingDetail){
                    // Transaction fee is returned as a standard decimal so it must be converted to a percentage by dividing it by 100
                    this.exportToCSVTSYS(responseObject.dailyFundingDetail, result.transactionFeePercentage / 100, result.currencyCode); 
                } else if(responseObject.dailyFundingDetailFS){
                    // Transaction fee is returned as a standard decimal so it must be converted to a percentage by dividing it by 100
                    this.exportToCSVFISERV(responseObject.dailyFundingDetailFS, result.transactionFeePercentage / 100, result.currencyCode);
                } else if(responseObject?.status?.message.includes("No matching records")){
                    this.isLoading=false;//US:76406
                    this.showToast(this.labels.Error_Label, this.labels.Report_Export_Error_Label, 'sticky','error');
                } else{
                     this.isLoading=false;//US:76406
                    this.showToast(this.labels.Error_Label, this.labels.Report_Export_Callout_Error_Label, 'sticky','error');
                    this.closeModal();
                }
                
            } else if(result.errorMessage && result.errorMessage.includes('Generic error')){
                 this.isLoading=false;//US:76406
                this.showToast(this.labels.Error_Label, this.labels.Report_Export_Callout_Error_Label, 'sticky','error');
                this.closeModal();
            }
             this.exportReport=true;
		}).catch(error => {
			// console.log('getReportDetails error', error);
		});
	}

    /* Creates a CSV file and downloads it to the user's computer using the transactions returned from getReportDetails() */
    exportToCSVTSYS(transactions, transactionFee, currencyCode) {
        // console.log('transactions', transactions);
        const csvSeparator = ",";
        const newLineCharacter = "\n";
        let csvIterativeData = "";
        let columnHeaders = [
            {
                label: this.labels.Merchant_Account_Number_Column_Label,
                fieldName: 'merchAcctNum',
                type: 'text'
            },
            {
                label: this.labels.Association_Id_Column_Label,
                fieldName: 'assocID',
                type: 'text'
            },
            {
                label: this.labels.Transaction_Code_Column_Label,
                fieldName: 'transactionCode',
                type: 'text'
            },
            {
                label: this.labels.Reference_Number_Column_Label,
                fieldName: 'referenceNumber',
                type: 'text'
            },
            {
                label: this.labels.Transaction_Amount_Column_Label,
                fieldName: 'transactionAmount',
                type: 'currency'
            },
            {
                label: this.labels.CH_Account_Number_Column_Label,
                fieldName: 'cardholderAcctNum',
                type: 'text'
            },
            {
                label: this.labels.Authorization_Number_Column_Label,
                fieldName: 'authNum',
                type: 'text'
            },
            {
                label: this.labels.Currency_Code_Column_Label,
                fieldName: 'currencyCode',
                type: 'text'
            },
            {
                label: this.labels.ACH_Posting_Date_Column_Label,
                fieldName: 'achPostingDate',
                type: 'date'
            },
            {
                label: this.labels.Discount_Rate_Column_Label,
                fieldName: 'discountRate',
                type: 'percent'
            },
            {
                label: this.labels.Discount_Amount_Column_Label,
                fieldName: 'discountAmount',
                type: 'currency'
            },
            {
                label: this.labels.Customer_Credit_Plan_Column_Label,
                fieldName: 'custCreditPlan',
                type: 'text'
            }
        ];
        if(this.modalId === 'transactionFeeTotal'){
            let columnHeadersNew = [...columnHeaders];
            columnHeadersNew.push({
                label: this.labels.Transaction_Fee_Column_Label,
                fieldName: 'transactionFee',
                type: 'currency'
            });
            columnHeaders = [...columnHeadersNew];
        }
        csvIterativeData += columnHeaders.map(header => `"${header.label}"`).join(csvSeparator); // Wrap columnHeaders in double quotes
        csvIterativeData += newLineCharacter;

        csvIterativeData = this.createCSVRows(columnHeaders, csvIterativeData, transactions, transactionFee, currencyCode);
        this.downloadCSV(csvIterativeData);
    }

    exportToCSVFISERV(transactions, transactionFee, currencyCode) {
        const csvSeparator = ",";
        const newLineCharacter = "\n";
        let csvIterativeData = "";
        let columnHeaders = [
            {
                label: this.labels.Merchant_Account_Number_Column_Label,
                fieldName: 'merchantNumber',
                type: 'text'
            },
            {
                label: this.labels.Store_Number_Column_Label,
                fieldName: 'storeNumber',
                type: 'text'
            },
            {
                label: this.labels.Transaction_Code_Column_Label,
                fieldName: 'transactionCode',
                type: 'text'
            },
            {
                label: this.labels.Transaction_Type_Column_Label,
                fieldName: 'transactionType',
                type: 'text'
            },
            {
                label: this.labels.Transaction_Amount_Column_Label,
                fieldName: 'transactionAmount',
                type: 'currency'
            },
            {
                label: this.labels.Currency_Code_Column_Label,
                fieldName: 'currencyCode',
                type: 'text'
            },
            {
                label: this.labels.Authorization_Code_Column_Label,
                fieldName: 'authorizationCode',
                type: 'text'
            },
            {
                label: this.labels.ACH_Posting_Date_Column_Label,
                fieldName: 'postDate',
                type: 'date'
            },
            {
                label: this.labels.Transaction_Account_Num_Column_Label,
                fieldName: 'transactionAccountNumber',
                type: 'text'
            },
            {
                label: this.labels.Dealer_Customer_Num_Column_Label,
                fieldName: 'dealerCustomerNumber',
                type: 'text'
            },
            {
                label: this.labels.DealerInvoice_Type_Column_Label,
                fieldName: 'dealerInvoiceType',
                type: 'text'
            },
            {
                label: this.labels.Dealer_Invoice_Num_Column_Label,
                fieldName: 'dealerInvoiceNumber',
                type: 'text'
            },
             {
                label: this.labels.Approval_Code_Column_Label,
                fieldName: 'approvalCode',
                type: 'text'
            }
        ];
        if(this.modalId === 'transactionFeeTotal'){
            let columnHeadersNew = [...columnHeaders];
            columnHeadersNew.push({
                label: this.labels.Transaction_Fee_Column_Label,
                fieldName: 'transactionFee',
                type: 'currency'
            });
            columnHeaders = [...columnHeadersNew];
        }
        csvIterativeData += columnHeaders.map(header => `"${header.label}"`).join(csvSeparator); // Wrap columnHeaders in double quotes
        csvIterativeData += newLineCharacter;

        csvIterativeData = this.createCSVRows(columnHeaders, csvIterativeData, transactions, transactionFee, currencyCode);
        this.downloadCSV(csvIterativeData);
    }

    createCSVRows(columnHeaders, csvIterativeData, transactions, transactionFee, currencyCode){
        const csvSeparator = ",";
        const newLineCharacter = "\n";
        for (const row of transactions) {
            let rowData = columnHeaders.map((columnHeader, index) => {
                const fieldType = columnHeader.type;
                let fieldValue = row[columnHeader.fieldName];
                
                // Does the calculation for the transaction fee
                if(columnHeader.fieldName === 'transactionFee' && transactionFee){
                    fieldValue = (parseFloat(row['transactionAmount']) * transactionFee).toFixed(2).toString();
                }
                if (fieldType == 'text') {
                    if(fieldValue) {
                        fieldValue = `"${fieldValue}"`; // Wrap fieldValue in double quotes
                    } else {
                        fieldValue = '';
                    }
                    return  fieldValue;
                } else if(fieldType === 'date') {
                    return fieldValue !== undefined ? '="' + fieldValue + '"':'';
                } else if(fieldType === 'percent') {
                    return fieldValue !== undefined ? fieldValue + '%':'';
                } else if (fieldType === 'currency') {
                    if(fieldValue){
                        const formattedCurrency = new Intl.NumberFormat(
                            undefined,
                            {
                                style: 'currency',
                                currency: currencyCode,
                                currencyDisplay: "narrowSymbol",
                                useGrouping: false
                            }
                        ).format(fieldValue);
                        return formattedCurrency;
                    } else{
                        return '';
                    }
                }
            });
            csvIterativeData += rowData.join(csvSeparator);
            csvIterativeData += newLineCharacter;
        }
        
        return csvIterativeData;
    }

    downloadCSV(csvIterativeData){
        // Since the export action is a button and not a link, we need to create a link element with the CSV data and then click it to download the CSV
        let downloadLink = document.createElement("a");
        downloadLink.href = "data:text/csv;charset=utf-8,%EF%BB%BF" + encodeURI(csvIterativeData);
        let fileName;
        if(this.modalId === 'fundingTotal'){
            fileName = this.labels.Funding_Total_File_Label;
        } else if(this.modalId === 'financingOffer'){
            fileName = this.labels.Financing_Offer_Fee_File_Label;
        } else if(this.modalId === 'transactionFeeTotal'){
            fileName = this.labels.Transaction_Fee_File_Label;
        }
        fileName += '.csv';
        downloadLink.download = fileName;
        downloadLink.click();
        this.isLoading=false; //US:76406
        this.showToast(this.labels.Success_Label, this.labels.Export_Report_Label, 'dismissible','success');
        this.closeModal();
    }

    /* Shows a toast message */
    showToast(label, message, mode, variant){
        Toast.show({
            label,
            message,
            mode,
            variant
        }, this);
    }

    /* Returns an ISO date string without time */
    getDateString(date, daysBeforeToday){
        if(daysBeforeToday){
            date.setDate(date.getDate() - daysBeforeToday);
        }
        return date.toISOString().substring(0, 10);
    }

    /* Uses the imported month labels to create the month dropdown options */
    setMonthOptions(){
        let monthOptions = [];
        let i = 0;
        this.monthLabels.forEach((monthLabel) => {
            let monthOption = {
                label: monthLabel,
                value: i.toString()
            }
            monthOptions.push(monthOption);
            i++;
        });
        this.monthOptions = monthOptions;
    }

    // Gets the last day of the month of the selected month, accouting for leap years as well
    // Month values start at 0 so 0 is January, 1 is February, etc.
    getLastDayOfMonth(){
        if(this.month === '0' || this.month === '2' || this.month === '4' || this.month === '6' || this.month === '7' || this.month === '9' || this.month === '11'){
            return '31';
        } else if(this.month === '1' && (this.year % 4) !== 0){
            return '28';
        } else if(this.month === '1' && (this.year % 4) === 0){
            return '29';
        } else{
            return '30';
        }
    }
}