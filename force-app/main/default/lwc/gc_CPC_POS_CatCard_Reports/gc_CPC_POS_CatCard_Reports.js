import { LightningElement, api, wire } from 'lwc';
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import fundingTotalIcon from "@salesforce/resourceUrl/POS_Funding_Total_Icon";
import financingOfferIcon from "@salesforce/resourceUrl/POS_Financing_Offer_Total";
import transactionFeeIcon from "@salesforce/resourceUrl/POS_Transaction_Fee";
import CPC_POS_FundingTotal from "@salesforce/label/c.CPC_POS_FundingTotal";
import CPC_POS_Financing_Offer_FeeTotal from "@salesforce/label/c.CPC_POS_Financing_Offer_FeeTotal";
import CPC_POS_Transaction_FeeTotal from "@salesforce/label/c.CPC_POS_Transaction_FeeTotal";
import GC_CA_GetReport from "@salesforce/label/c.GC_CA_GetReport";
import GC_CA_DataCurrent from "@salesforce/label/c.GC_CA_DataCurrent";
import GC_POS_FundingTotal_SubHeading from "@salesforce/label/c.GC_POS_FundingTotal_SubHeading";
import GC_POS_FinancingOffer_SubHeading from "@salesforce/label/c.GC_POS_FinancingOffer_SubHeading";
import GC_POS_TransactionFee_SubHeading from "@salesforce/label/c.GC_POS_TransactionFee_SubHeading";
import gc_CPC_FileUploadNO_DATA_TITLE from "@salesforce/label/c.gc_CPC_FileUploadNO_DATA_TITLE";
import Export_Funding_Report_Label from "@salesforce/label/c.CPC_POS_ExportFundingReport";
import Export_Financing_Offer_Fee_Report_Label from "@salesforce/label/c.CPC_POS_ExportFinancingOfferFee";
import Export_Transaction_Fee_Report_Label from "@salesforce/label/c.CPC_POS_ExportTransactionFee";
import Export_Report_Subtitle_Label from "@salesforce/label/c.CPC_POS_ExportReportSubtitle";
import Export_Report_Subtitle_Two_Label from "@salesforce/label/c.CPC_POS_ExportReportSubtitleTwo"; 
import getReportsData from '@salesforce/apex/GC_POS_Reports_Details.getReportsData';
import getCountryDetails from '@salesforce/apex/GC_POS_Reports_Details.getCountryDetails';
import { getRecord} from 'lightning/uiRecordApi';
import Id from '@salesforce/user/Id';
import userCountry from '@salesforce/schema/User.Portal_Country__c';
import LOCALE from "@salesforce/i18n/locale";

export default class Gc_CPC_POS_CatCard_Reports extends LightningElement {
    fundingTotalImg = fundingTotalIcon;
    financingOfferImg = financingOfferIcon;
    transactionFeeImg = transactionFeeIcon;
    fundingTotalAmount;
    fundingTotalDate;
    financingOfferTotalAmount;
    financingOfferDate;
    transactionFeeTotalAmount;
    transactionFeeDate;
    transactionCurrency;
    formattedDate;

    dailyFundingFail = false;
    financingFundingFail= false;
    transFundingFail = false;

    dailyFundingError = false;
    financingFundingError= false;
    transFundingError = false;

    showFundingTotal = false;
    showFinancingOfferFeeTotal = false;
    showTransactionFeeTotal = false;

    @api userCurrencyIsoCode;

    labels = {
        CPC_POS_FundingTotal,
        CPC_POS_Financing_Offer_FeeTotal,
        CPC_POS_Transaction_FeeTotal,
        GC_CA_GetReport,
        GC_CA_DataCurrent,
        GC_POS_FundingTotal_SubHeading,
        GC_POS_FinancingOffer_SubHeading,
        GC_POS_TransactionFee_SubHeading,
        gc_CPC_FileUploadNO_DATA_TITLE,
        Export_Funding_Report_Label,
        Export_Financing_Offer_Fee_Report_Label,
        Export_Transaction_Fee_Report_Label,
        Export_Report_Subtitle_Label,
        Export_Report_Subtitle_Two_Label
    }

    showExportModal = false;
    modalId;
    modalTitle;
    modalSubtitle;
    modalShowDateRange;
    userCountryValue;
    error;

    connectedCallback(){
        loadStyle(this, gC_Ca_Css + "/accountsummarycatcard.css");
        //console.log('**userCurrencyIsoCode***'+this.userCurrencyIsoCode);
        this.getReportSummaryData();
    }

    @wire(getRecord, { recordId: Id, fields: [userCountry]})
    userDetails({error, data}) {
        if (data) {
            this.userCountryValue = data.fields.Portal_Country__c.value;
            this.getCountryDetails();
        } else if (error) {
            this.error = error ;
        }
    }

    //fetch summary dashboard Data
    getReportSummaryData(){
        //console.log('**reports Data**');
        getReportsData({})
            .then(data => {
                //console.log('**data**', data);
                this.fundingTotalAmount = data.fundingTotalAmount;
                this.fundingTotalDate = data.fundingTotalDate;
                this.financingOfferTotalAmount = data.financingOfferTotalAmount;
                this.financingOfferDate = data.financingOfferDate;
                this.transactionFeeTotalAmount = data.transactionFeeTotalAmount;
                this.transactionFeeDate = data.transactionFeeDate;
                this.transactionCurrency = data.currencyCode;
                // these are callout failures
                this.dailyFundingFail = data.dailyFundingCallFail;
                this.financingFundingFail= data.financingOfferCallFail;
                this.transFundingFail = data.transactionFeeCallFail;
                // callout is success but not able to fetch amount due to error 
                this.dailyFundingError = data.dailyFundingCallError;
                this.financingFundingError= data.financingOfferCallError;
                this.transFundingError = data.transactionFeeCallError;
            })
            .catch(error => {
                //console.log(error);
            });
    }

    getCountryDetails(){
        // console.log('user country 1: '+this.userCountryValue);
        getCountryDetails({countryName: this.userCountryValue}).then((result) => {
            //console.log('country details', result);
            const reportsAvailable = result.GC_POS_Reports_Available__c;
            if(reportsAvailable.includes('Funding Total')){
                this.showFundingTotal = true;
            }

            if(reportsAvailable.includes('Financing Offer Fee Total')){
                this.showFinancingOfferFeeTotal = true;
            }

            if(reportsAvailable.includes('Transaction Fee Total')){
                this.showTransactionFeeTotal = true;
            }
        }).catch((error) => {
            this.error = error;
            //console.log('getCountryDetails error', error);
        });
    }

    // Opens the report export modal
    exportReport(event){
        let buttonPressed = event.detail;
        // console.log('Button Pressed', buttonPressed);
        if(buttonPressed === 'fundingTotal'){
            this.modalId = 'fundingTotal';
            this.modalTitle = this.labels.Export_Funding_Report_Label;
            this.modalSubtitle = this.labels.Export_Report_Subtitle_Label;
            this.modalShowDateRange = true;
        } else if(buttonPressed === 'financingOffer'){
            this.modalId = 'financingOffer';
            this.modalTitle = this.labels.Export_Financing_Offer_Fee_Report_Label;
            this.modalSubtitle = this.labels.Export_Report_Subtitle_Two_Label;
            this.modalShowDateRange = false;
        } else if(buttonPressed === 'transactionFeeTotal'){
            this.modalId = 'transactionFeeTotal';
            this.modalTitle = this.labels.Export_Transaction_Fee_Report_Label;
            this.modalSubtitle = this.labels.Export_Report_Subtitle_Two_Label;
            this.modalShowDateRange = false;
        }

        this.showExportModal = true;
    }

    // Closes the report export modal 
    closeExportModal(){
        this.showExportModal = false;
    } 
}