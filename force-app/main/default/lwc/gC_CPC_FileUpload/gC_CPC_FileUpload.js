//System Import
import { LightningElement, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { loadScript, loadStyle } from 'lightning/platformResourceLoader';
import {CurrentPageReference} from 'lightning/navigation';
import {NavigationMixin} from "lightning/navigation";
// Apex Class
import getColumns from '@salesforce/apex/GC_CPC_FileUpload.getColumns'; //grabs column metadata
import uploadData from '@salesforce/apex/GC_CPC_FileUpload.uploadData'; //ingest JSON string of records and create corresponding records
import getProgramInfo from '@salesforce/apex/GC_CPC_FileUpload.getProgramInfo'; //ingest JSON string of records and create corresponding records
import isUserFromIntCountry from '@salesforce/apex/GC_CPC_FileUpload.isUserFromIntCountry'

// Commented for US-51655 security vulnerabilities--> start
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
// security vulnerabilities--> end
// Custom Labels - page functionality
import GC_CPC_FileUploadTitle from '@salesforce/label/c.GC_CPC_FileUploadTitle';
import GC_CPC_FileUploadCertificateText from '@salesforce/label/c.GC_CPC_FileUploadCertificateText';
import GC_CPC_Intl_FileUploadCertificateText from '@salesforce/label/c.GC_CPC_Intl_FileUploadCertificateText';
import GC_CPC_FileUploadInputHelpText from '@salesforce/label/c.GC_CPC_FileUploadInputHelpText';
import GC_CPC_FileUploadChooseFileButton from '@salesforce/label/c.GC_CPC_FileUploadChooseFileButton';
import GC_CPC_FileUploadBackButton from '@salesforce/label/c.GC_CPC_FileUploadBackButton';
import GC_CPC_FileUploadSaveButton from '@salesforce/label/c.GC_CPC_FileUploadSaveButton';
import GC_CPC_FileUploadFailed from '@salesforce/label/c.gc_cpc_fileuploadfailed';
import GC_CPC_FileUploadDownload from '@salesforce/label/c.gc_cpc_fileduploaddownload';
import gc_CPC_NewOrderURL from '@salesforce/label/c.gc_CPC_NewOrderURL';
import gc_CPC_FileUploadINVALID_FORMAT_TITLE from '@salesforce/label/c.gc_CPC_FileUploadINVALID_FORMAT_TITLE';
import gc_CPC_FileUploadINVALID_FORMAT_MESSAGE from '@salesforce/label/c.gc_CPC_FileUploadINVALID_FORMAT_MESSAGE';
import gc_CPC_FileUploadINVALID_FILE_TITLE from '@salesforce/label/c.gc_CPC_FileUploadINVALID_FILE_TITLE';
import gc_CPC_FileUploadINVALID_FILE_MESSAGE from '@salesforce/label/c.gc_CPC_FileUploadINVALID_FILE_MESSAGE';
import gc_CPC_FileUploadNO_DATA_TITLE from '@salesforce/label/c.gc_CPC_FileUploadNO_DATA_TITLE';
import gc_CPC_FileUploadNO_DATA_MESSAGE from '@salesforce/label/c.gc_CPC_FileUploadNO_DATA_MESSAGE';
import gc_CPC_FileUploadMISSING_COLUMN_TITLE from '@salesforce/label/c.gc_CPC_FileUploadMISSING_COLUMN_TITLE';
import gc_CPC_FileUploadMISSING_COLUMN_MESSAGE from '@salesforce/label/c.gc_CPC_FileUploadMISSING_COLUMN_MESSAGE';
import gc_CPC_FileUploadSuccess_Message from '@salesforce/label/c.gc_CPC_FileUploadSuccess_Message';
//Custom Labels - Error Handling
import gc_CPC_FileUploadInvalidMSG from '@salesforce/label/c.gc_CPC_FileUploadInvalidMSG';
import gc_CPC_FileUploadRequiredMSG from '@salesforce/label/c.gc_CPC_FileUploadRequiredMSG';
import gc_CPC_FileUploadAmountMSG from '@salesforce/label/c.gc_CPC_FileUploadAmountMSG';
import gc_CPC_FileUploadAmountMaxLimitMSG from '@salesforce/label/c.gc_CPC_FileUploadAmountMaxLimitMSG';
import gc_CPC_FileUploadExpirationMSG from '@salesforce/label/c.gc_CPC_FileUploadExpirationMSG';
import gc_CPC_FileUploadFormatMSG from '@salesforce/label/c.gc_CPC_FileUploadFormatMSG';
import gc_CPC_FileUploadEmailFormatMSG from '@salesforce/label/c.gc_CPC_FileUploadEmailFormatMSG';
import gc_CPC_FileUploadValidationError from '@salesforce/label/c.gc_CPC_FileUploadValidationError';
// Static resources
import CatPrepaidTemplate from '@salesforce/resourceUrl/Cat_Prepaid_Credit_Certificate_Template';
import CatPrepaidInternationalTemplate from '@salesforce/resourceUrl/Cat_Credit_Certificate_International_Template';
import CatPrepaidTemplateSplit from '@salesforce/resourceUrl/Cat_Prepaid_Credit_Certificate_Template_SPLIT';
import sheetjs from '@salesforce/resourceUrl/sheetjs';
import fileuploadCSS from "@salesforce/resourceUrl/GC_CPC_FileUploadCSS";
//Global Variables
var XLSX = {};
const SUCCESS_VARIANT = "success";
const ERROR_VARIANT = "error";

export default class GC_CPC_FileUpload extends NavigationMixin(LightningElement) {
    //Label Declaration
    labels = {
        GC_CPC_FileUploadTitle,
        GC_CPC_FileUploadCertificateText,
        GC_CPC_FileUploadInputHelpText,
        GC_CPC_FileUploadChooseFileButton,
        GC_CPC_FileUploadBackButton,
        GC_CPC_FileUploadSaveButton,
        GC_CPC_FileUploadFailed,
        GC_CPC_FileUploadDownload
    }
    errorLabels = {
        gc_CPC_FileUploadRequiredMSG,
        gc_CPC_FileUploadAmountMSG,
        gc_CPC_FileUploadAmountMaxLimitMSG,
        gc_CPC_FileUploadExpirationMSG,
        gc_CPC_FileUploadFormatMSG,
        gc_CPC_FileUploadEmailFormatMSG,
        gc_CPC_FileUploadValidationError,
        gc_CPC_FileUploadINVALID_FORMAT_TITLE,
        gc_CPC_FileUploadINVALID_FORMAT_MESSAGE,
        gc_CPC_FileUploadINVALID_FILE_TITLE,
        gc_CPC_FileUploadINVALID_FILE_MESSAGE,
        gc_CPC_FileUploadNO_DATA_TITLE,
        gc_CPC_FileUploadNO_DATA_MESSAGE,
        gc_CPC_FileUploadMISSING_COLUMN_TITLE,
        gc_CPC_FileUploadMISSING_COLUMN_MESSAGE,
        gc_CPC_FileUploadSuccess_Message
    }
//Current Program Variables
    @track programID;
    @track currentCountry;
    @track currentCurrency;
    @track languageOptions;
    @track countryCode;
    @track isSplitProgram = false;
    @track splitProgramType = 'Standard';
//Error File Variables
    @track errorFileName;
    @track errorFile = [];//[{rowNumber:'Row Number',errorMessage:'Error Messages'}];
    @track errorOutputFile = [];
//File Name Display Variables
    @track fileName = '';
    @track thereIsFile = false;
    @track fileData;
    @track downloadURL;
    @track splitDownloadURL;
    @track loadIntPage = false;
    @track downloadTemplateLink;
//UI Variables
    @track trackSpinner = false;
    @track showErrorDownload = false;
    @track validToastTitle = "Missing File";
    @track validToastMessage = "Please select a file";
    @track validToastVariant = ERROR_VARIANT;
//File Validation Variables
    //File Flags
    @track invalidFileType = false;
    @track missingColumn = false;
    @track recordsCreated;
    @track missingFile = false;
    @track apexErrorMessage = '';
    //Stamdard
    @track acceptableFormats = ['.xls', '.csv', '.xlsx'];
    @track isRendered;
    @track fileData;
    @track records = [];
    @track isValid;
    @track columns = [];
    @track validRows = 0;
    @track invalidRows = 0;
    @track errorMessage = '';
    @track numericTypes = [
        'Currency',
        'Number',
        'percent',
        'double',
        'integer',
        'long'
    ];
    @track stringTypes = [
        'boolean',
        'Date',
        'datetime',
        'Email',
        'Phone',
        'Text',
        'Lookup',
        'url'
    ];
    @track languageMapping = [
        {label: 'English', code: 'en_us'},
        {label: 'English', code: 'en_ca'},
        {label: 'English', code: 'en_gb'},
        {label: 'English', code: 'en_au'},
        {label: 'English', code: 'en_nz'},
        {label: 'Spanish', code: 'es_mx'},
        {label: 'Spanish', code: 'es_us'},
        {label: 'French', code: 'fr_ca'},
        {label: 'French', code: 'fr'},
        {label: 'French', code: 'fr_fr'},
    ];
    @track catResponsibilityAmount;
    @track catResponsibilityAmountParsed;
    @track dealerResponsibilityAmount;
    @track dealerResponsibilityAmountParsed;
//<==Functions Start==>
//Page Load
      renderedCallback() {
        if (this.isRendered) {
            return;
        }
        loadScript(this, sheetjs).then(()=>{
            XLSX = window.XLSX;
        }).catch((e)=>{

        });
        this.isRendered = true;
    }
    connectedCallback(){
        loadStyle(this, fileuploadCSS);
        this.getTemplateDoc();
    }

    @wire(CurrentPageReference)
    getPageReferenceParameters(currentPageReference) {
        if (currentPageReference) {
            this.programID = currentPageReference.state.id || null;
        }
        //start-security vulnerabilities
        const programIdData = {
            recordID : this.programID,
        };
        // this.programID = btoa(JSON.stringify(programIdData));
        getsignedEncryption({
          token: btoa(JSON.stringify(programIdData))
        }).then((result)=>{
            getProgramInfo({token: result})
            .then((data) => {
                if(data){
                    if(!this.loadIntPage){
                        this.currentCountry = data[0].SOURCE__c;
                    }
                    else{
                        this.currentCountry = data[0].Source__c;
                    }
                    this.currentCurrency = data[0].CurrencyIsoCode;
                    this.isSplitProgram = data[0].CPC_Split_Billing_Type__c == 'CAT/Dealer Split' ? true : false;
                    this.splitProgramType = data[0].CPC_Split_Billing_Type__c == 'Standard' ? data[0].CPC_Split_Billing_Type__c : this.splitProgramType + ',' + data[0].CPC_Split_Billing_Type__c;
                    const splitProgramTypeData ={
                        splitBillingType : this.splitProgramType, 
                    };
                    getsignedEncryption({
                        token: btoa(JSON.stringify(splitProgramTypeData))
                    }).then((result)=>{
                        getColumns({token : result})
                            .then((data) => {
                                if(data){
                                    this.columns = data;
                                }
                            });
                        });

                }
            });
        });
        //end-security vulnerabilities
    }

//Buttons ==> Submit
    async handleFileValidation(){
        if(!this.thereIsFile){
        }
        else if(this.missingColumn){
            this.showToastMessage(gc_CPC_FileUploadMISSING_COLUMN_TITLE, gc_CPC_FileUploadMISSING_COLUMN_MESSAGE, ERROR_VARIANT);
        } else	if(this.invalidFileType){
            this.thereIsFile = false;
            this.showToastMessage(gc_CPC_FileUploadINVALID_FILE_TITLE, gc_CPC_FileUploadINVALID_FILE_MESSAGE, ERROR_VARIANT);
            this.showErrorDownload = true;
            var headers = []
        }else if(!this.isValid){
            this.thereIsFile = false;
            this.showToastMessage(gc_CPC_FileUploadValidationError, GC_CPC_FileUploadFailed, ERROR_VARIANT);
            this.showErrorDownload = true;
            var headers = []
        } else if(this.isValid){
            this.handlesubmit();
        }
    }
    async handlesubmit(){
        this.trackSpinner = true;
        let apexFormatData = [];
        for (var i = 0; i < this.records.length; i++) {
            //JSON.desiralize in apex requries ONLY date format, time information needs to be removed.
                //Performing this action earlier will get reset when Javascript recognizes the value as a Date object and reformats
            try{
                //Expiration Date Reformatting
                let recordDate = JSON.stringify(this.records[i]['*Expiration Date of Cat Credit']).replace(/\"/g, "");
                let dateArray = recordDate.toString().split('T');
                if(recordDate.split('/').length == 3){
                    let altDateArray = recordDate.replace(/\s/g,'').split('/');
                    if(altDateArray[0].length != 2){
                        altDateArray[0] = '0'+altDateArray[0];
                    }
                    if(altDateArray[1].length != 2){
                        altDateArray[1] = '0'+altDateArray[1];
                    }
                    dateArray[0] = altDateArray[2] + '-' + altDateArray[0] + '-' + altDateArray[1];
                }
                this.records[i]['*Expiration Date of Cat Credit'] = dateArray[0];
               
                let recordIDealerInvoiceDate = JSON.stringify(this.records[i]['Dealer Eligible Invoice Date']).replace(/\"/g, "");
                let dateArrayrecordIDealerInvoiceDate = recordIDealerInvoiceDate.toString().split('T');
                if(recordIDealerInvoiceDate.split('/').length == 3){
                    let altdateArrayrecordIDealerInvoiceDate = recordIDealerInvoiceDate.replace(/\s/g,'').split('/');
                    if(altdateArrayrecordIDealerInvoiceDate[0].length != 2){
                        altdateArrayrecordIDealerInvoiceDate[0] = '0'+altdateArrayrecordIDealerInvoiceDate[0];
                    }
                    if(altdateArrayrecordIDealerInvoiceDate[1].length != 2){
                        altdateArrayrecordIDealerInvoiceDate[1] = '0'+altdateArrayrecordIDealerInvoiceDate[1];
                    }
                    dateArrayrecordIDealerInvoiceDate[0] = altdateArrayrecordIDealerInvoiceDate[2] + '-' + altdateArrayrecordIDealerInvoiceDate[0] + '-' + altdateArrayrecordIDealerInvoiceDate[1];
                }
                this.records[i]['Dealer Eligible Invoice Date'] = dateArrayrecordIDealerInvoiceDate[0];
               
               
               
                //Phone Number Reformatting
                // var tempMobile = ('' + this.records[i]['Mobile Number']).replace(/\D/g, '');
                // var matchtempMobile = tempMobile.match(/^(1|)?(\d{3})(\d{3})(\d{4})$/);
                // if (matchtempMobile) {
                //     var intlCodematchtempMobile = (matchtempMobile[1] ? '+1 ' : '');
                //     this.records[i]['Mobile Number']  =  [intlCodematchtempMobile, '(', matchtempMobile[2], ') ', matchtempMobile[3], '-', matchtempMobile[4]].join('');
                // }

                var tempPhone = ('' + this.records[i]['Phone Number']).replace(/\D/g, '');
                var matchtempPhone = tempPhone.match(/^(1|)?(\d{3})(\d{3})(\d{4})$/);
                if (matchtempPhone && !loadIntPage) {
                    var intlCodematchtempPhone = (matchtempPhone[1] ? '+1 ' : '');
                    this.records[i]['Phone Number']  =  [intlCodematchtempPhone, '(', matchtempPhone[2], ') ', matchtempPhone[3], '-', matchtempPhone[4]].join('');
                }

                var tempPhone = ('' + this.records[i]['Mobile']).replace(/\D/g, '');
                var matchtempPhone = tempPhone.match(/^(1|)?(\d{3})(\d{3})(\d{4})$/);
                if (matchtempPhone && !loadIntPage) {
                    var intlCodematchtempPhone = (matchtempPhone[1] ? '+1 ' : '');
                    this.records[i]['Mobile']  =  [intlCodematchtempPhone, '(', matchtempPhone[2], ') ', matchtempPhone[3], '-', matchtempPhone[4]].join('');
                }
            }catch(e){
                this.trackSpinner = false;
            }
            let fullCompanyName = this.getValue(this.records[i]['*Company']);
            let truncatedName = fullCompanyName;
            if (fullCompanyName && fullCompanyName.length > 80) {
                truncatedName = fullCompanyName.substring(0, 80);
            }
            let rawSplit1 = parseFloat(this.getValue(this.records[i]['Split Party 1 Issued Amts']));
            let roundedSplit1 = (isNaN(rawSplit1) ? 0.00 : rawSplit1).toFixed(2);
            let rawSplit2 = parseFloat(this.getValue(this.records[i]['Split Party 2 Issued Amts']));
            let roundedSplit2 = (isNaN(rawSplit2) ? 0.00 : rawSplit2).toFixed(2);
            if(this.isSplitProgram){
                let dealerEligibleInvoiceDateValue =null
                if(this.records[i]['Dealer Eligible Invoice Date'] === null || this.records[i]['Dealer Eligible Invoice Date'] === undefined || this.records[i]['Dealer Eligible Invoice Date']  ===''){
                  dealerEligibleInvoiceDateValue =null;
                }else{
                   dealerEligibleInvoiceDateValue = this.getValue(this.records[i]['Dealer Eligible Invoice Date'] ) 
                }
                let catResponsibility = this.getValue(this.records[i]['*Cat Responsibility']);
                let catResponsibilityCleaned = catResponsibility == '' ? '0' : catResponsibility;
                let dealerResponsibility = this.getValue(this.records[i]['*Dealer Responsibility']);
                let dealerResponsibilityCleaned = dealerResponsibility == '' ? '0' : dealerResponsibility;

                let totalSplitAmount = parseFloat(catResponsibilityCleaned) + parseFloat(dealerResponsibilityCleaned);
                let roundedSplitTotal = totalSplitAmount.toFixed(2); // Fixes to 2 decimals
                apexFormatData.push({//Needs Country, Currency, Mobile Code,  and programID added
                    Order_Status__c: 'New',
                    Company_Name__c: fullCompanyName,
                    name: truncatedName,
                    First_Name__c: this.getValue(this.records[i]['*First Name']),
                    Last_Name__c: this.getValue(this.records[i]['*Last Name']),
                    Email__c: this.getValue(this.records[i]['*Email Address']),
                    // Phone_Number__c: this.getValue(this.records[i]['Mobile Number']),
                    CAT_Responsibility__c: catResponsibilityCleaned,//Split Field
                    Dealer_Responsibility__c: dealerResponsibilityCleaned,//Split Field
                    AmountIssued__c: roundedSplitTotal,
                    Certificate_Total__c:  roundedSplitTotal,
                    Expiration_Date__c:  this.records[i]['*Expiration Date of Cat Credit'] != "" ? this.getValue(this.records[i]['*Expiration Date of Cat Credit']):null,
                    Dealer_Name_Text__c:this.getValue(this.records[i]['Dealer Name']),
                    Dealer_Code__c: this.getValue(this.records[i]['Dealer Code']),
                    // Branch__c: this.getValue(this.records[i]['Branch']),
                    // Dealer_Sales_Rep__c: this.getValue(this.records[i]['Dealer Sales Rep']),
                    Model__c: this.getValue(this.records[i]['Model']),
                    Serial_Number__c: this.getValue(this.records[i]['Serial Number']),
                    Product_Group__c: this.getValue(this.records[i]['Product Group']),
                    Reference__c: this.getValue(this.records[i]['DCN']),
                    PhoneNumber2__c: this.getValue(this.records[i]['Phone Number']),
                    StreetAddress__c: this.getValue(this.records[i]['Address']),
                    City__c: this.getValue(this.records[i]['City']),
                    State_Province__c: this.getValue(this.records[i]['*State/Province']),
                    Zip_Postal_Code__c: this.getValue(this.records[i]['Zip/Postal Code']),
                    Primary_Language__c: this.getValue(this.records[i]['*Primary Language']),
                    //Dealer__c: this.getValue(this.records[i]['Dealer Salesforce ID']),
                    // Country__c: this.currentCountry,
                    // CurrencyIsoCode: this.currentCurrency,
                    Country__c: this.getValue(this.records[i]['*Country']),
                    CurrencyIsoCode: this.getValue(this.records[i]['Currency']),
                    Language__c:this.getValue(this.records[i]['Language']),
                    Program__c: this.programID,
                    Split_Party_1_Issued_Amts__c : roundedSplit1,
                    Split_Party_2_Issued_Amts__c : roundedSplit2,
                    Dealer_Eligible_Invoice_Date__c : dealerEligibleInvoiceDateValue,
                    Dealer_Eligible_Invoice_Number__c : this.getValue(this.records[i]['Dealer Eligible Invoice Number']),
                    RR_CCID__c : this.getValue(this.records[i]['Customer Number (CCID)']),
                    Dealer_Sales_Rep__c : this.getValue(this.records[i]['Account Rep']),
                    Phone_Number__c : this.getValue(this.records[i]['Mobile'])
                });
            } else {
                let dealerEligibleInvoiceDateValue =null
                if(this.records[i]['Dealer Eligible Invoice Date'] === null || this.records[i]['Dealer Eligible Invoice Date'] === undefined || this.records[i]['Dealer Eligible Invoice Date']  ===''){
                  dealerEligibleInvoiceDateValue =null;
                }else{
                   dealerEligibleInvoiceDateValue = this.getValue(this.records[i]['Dealer Eligible Invoice Date'] ) 
                }

                let rawAmount = parseFloat(this.getValue(this.records[i]['*Amount Issued']));
                let roundedAmount = (isNaN(rawAmount) ? 0.00 : rawAmount).toFixed(2);
                
                let record = {//Needs Country, Currency, Mobile Code,  and programID added
                    Order_Status__c: 'New',
                    Company_Name__c: fullCompanyName,
                    name: truncatedName,
                    First_Name__c: this.getValue(this.records[i]['*First Name']),
                    Last_Name__c: this.getValue(this.records[i]['*Last Name']),
                    Email__c: this.getValue(this.records[i]['*Email Address']),
                    //Mobile_Country_Code__c: this.getValue(this.records[i]['Country Code']),
                    // Phone_Number__c: this.getValue(this.records[i]['Mobile Number']),
                    AmountIssued__c: roundedAmount,
                    Certificate_Total__c: roundedAmount,
                    Expiration_Date__c: this.getValue(this.records[i]['*Expiration Date of Cat Credit']),
                    Dealer_Name_Text__c:this.getValue(this.records[i]['Dealer Name']),
                    Dealer_Code__c: this.getValue(this.records[i]['Dealer Code']),
                    // Branch__c: this.getValue(this.records[i]['Branch']),
                    // Dealer_Sales_Rep__c: this.getValue(this.records[i]['Dealer Sales Rep']),
                    Model__c: this.getValue(this.records[i]['Model']),
                    Serial_Number__c: this.getValue(this.records[i]['Serial Number']),
                    Product_Group__c: this.getValue(this.records[i]['Product Group']),
                    Reference__c: this.getValue(this.records[i]['DCN']),
                    PhoneNumber2__c: this.getValue(this.records[i]['Phone Number']),
                    StreetAddress__c: this.getValue(this.records[i]['Address']),
                    City__c: this.getValue(this.records[i]['City']),
                    Zip_Postal_Code__c: this.getValue(this.records[i]['Zip/Postal Code']),
                    Primary_Language__c: this.getValue(this.records[i]['*Primary Language']),
                    //Dealer__c: this.getValue(this.records[i]['Dealer Salesforce ID']),
                    // Country__c: this.currentCountry,
                    CurrencyIsoCode: this.currentCurrency,
                    Country__c: this.getValue(this.records[i]['*Country']),
                    // CurrencyIsoCode: this.getValue(this.records[i]['Currency']),
                    // Language__c:this.getValue(this.records[i]['Language']),
                    Split_Party_1_Issued_Amts__c : roundedSplit1,
                    Split_Party_2_Issued_Amts__c : roundedSplit2,
                    Dealer_Eligible_Invoice_Number__c : this.getValue(this.records[i]['Dealer Eligible Invoice Number']),
                    RR_CCID__c : this.getValue(this.records[i]['Customer Number (CCID)']),
                    Dealer_Sales_Rep__c : this.getValue(this.records[i]['Account Rep']),
                    Phone_Number__c : this.getValue(this.records[i]['Mobile']),
                };

                if(this.loadIntPage){
                    record.State_Province__c = this.getValue(this.records[i]['State/Province']);
                    record.Business_Entity__c = this.getValue(this.records[i]['Business Entity']);
                    record.Cat_Credit_Program_ID__c = this.programID;
                }
                else{
                    record.State_Province__c = this.getValue(this.records[i]['*State/Province']);
                    record.Program__c = this.programID;
                }
                if(dealerEligibleInvoiceDateValue != null){
                    record['Dealer_Eligible_Invoice_Date__c'] = dealerEligibleInvoiceDateValue;
                }
                apexFormatData.push(record);
            }
        }
        let apexExceptionMet = false;
        try{
            this.recordsCreated = false;
            const dataToBeUploaded = {
                lwcData: apexFormatData, 
                action: 'Create',
            };
            /*await getsignedEncryption({
                token: btoa(JSON.stringify(dataToBeUploaded))
            }).then((result)=>{*/
                uploadData({token : JSON.stringify(dataToBeUploaded)})
                .then(resultsString => {
                    this.apexErrorMessage = resultsString;
                    //this.trackSpinner = false;
                    
                    if(this.apexErrorMessage === 'Success'){
                        this.recordsCreated = true;
                    } else if(this.apexErrorMessage  != '' && this.apexErrorMessage != null){
                        this.recordsCreated = false;
                        this.errorFile.push({errorMessage: this.apexErrorMessage});
                    } else{
                        this.recordsCreated = false;
                    }
                }).catch(error => {
                    apexExceptionMet = true;
                    this.errorFile.push({errorMessage: error.body.message});
                    this.recordsCreated = false;
                    this.trackSpinner = false;
                }).finally(()=>{
                    if(!apexExceptionMet){
                        this.errorFile.push({errorMessage: 'An error has occurred when processing your request. Please contact your Salesforce Administrator for assistance.'});
                    }
                    if(this.recordsCreated !== false && this.recordsCreated !== null ){
                        this.showToastMessage(this.validToastTitle, gc_CPC_FileUploadSuccess_Message, SUCCESS_VARIANT);
                        var NewPageURL = gc_CPC_NewOrderURL;
                        var progID = this.programID;
                        try{
                            this[NavigationMixin.Navigate]({
                            type: "comm__namedPage",
                            attributes: {
                                pageName: NewPageURL
                            },
                            state: {
                                id: progID
                            }
                            });
                            this.trackSpinner = false;
                        } catch(e){
                        }
                    } else {
                            this.showToastMessage(gc_CPC_FileUploadValidationError, GC_CPC_FileUploadFailed, ERROR_VARIANT);
                            this.showErrorDownload = true;
                    }
                });
            /*.catch((err)=>{
            });*/
            
        } catch(e){
            this.recordsCreated = false;
            this.trackSpinner = false;
          /*})*/  this.showToastMessage(gc_CPC_FileUploadValidationError, GC_CPC_FileUploadFailed, ERROR_VARIANT);
            this.showErrorDownload = true;
        }
        // if(this.recordsCreated !== false && this.recordsCreated !== null ){
        //     this.showToastMessage(this.validToastTitle, gc_CPC_FileUploadSuccess_Message, SUCCESS_VARIANT);
        //     var NewPageURL = gc_CPC_NewOrderURL;
        //     var progID = this.programID;
        //     try{
        //         this[NavigationMixin.Navigate]({
        //         type: "comm__namedPage",
        //         attributes: {
        //             pageName: NewPageURL
        //         },
        //         state: {
        //             id: progID
        //         }
        //         });
        //         this.trackSpinner = false;
        //     } catch(e){
        //
        //     }
        // } else {
        //     this.showToastMessage(gc_CPC_FileUploadValidationError, GC_CPC_FileUploadFailed, ERROR_VARIANT);
        //     this.showErrorDownload = true;
        // }
    }

    getValue(field){
        if(field && typeof field === "string"){
            field = this.removeSpaces(field).trim();
        }
        return (field) ? field : '';
    }
//Buttons ==> Cancel
    cancelRedirect(event){
        var NewPageURL = gc_CPC_NewOrderURL;
        var progID = this.programID;
        try{
            this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: {
                pageName: NewPageURL
            },
            state: {
                id: progID
            }
            });
        } catch(e){
        }
    }

    handleCancel(){
        //UI Reset
        this.showErrorDownload = false;
        this.trackSpinner = false;
        this.thereIsFile = false;
        //File Parsing Reset
        this.fileName = '';
        this.fileData = {};
        this.validRows = 0;
        this.invalidRows = 0;
        this.validToastTitle = "Missing File";
        this.validToastMessage = "Please select a file";
        this.validToastVariant = ERROR_VARIANT;
        //Error File Reset
        this.errorFile = [];
        this.errorMessage = '';
        this.missingColumn = true;
    }
//Buttons ==> Download Template
    getTemplateDoc(){
        isUserFromIntCountry().then((res)=>{
            this.loadIntPage = res;
            if(this.loadIntPage){
                this.downloadTemplateLink = GC_CPC_Intl_FileUploadCertificateText;
                this.downloadURL = encodeURI(window.location.origin + CatPrepaidInternationalTemplate);
            }
            else{
                this.downloadTemplateLink = GC_CPC_FileUploadCertificateText;
                this.downloadURL = encodeURI(window.location.origin + CatPrepaidTemplate);
            }
        }).catch(()=>{

        })
        this.splitDownloadURL = encodeURI(window.location.origin + CatPrepaidTemplateSplit);
    }
    //Buttons ==> Download Error File
    async download(){
        try{
            var headers = [ 'Row Number', 'Error Message' ];
            // create AOA and assign to 'aoa' property
            var aoa = [headers].concat(this.errorFile.map(record => [
            record.rowNumber,
            record.errorMessage,
            ]));
            aoa = this.removeDuplicates(aoa);
            var wb = XLSX.utils.book_new();
            var ws = XLSX.utils.aoa_to_sheet(aoa);
            XLSX.utils.book_append_sheet(wb, ws, "Data");
            // export
            XLSX.writeFile(wb, 'ErrorFile.xlsx');
        } catch(error){
        }

    }
    //Duplicate Issue Handling
    removeDuplicates = (arr = []) => {
        const map = new Map();
        arr.forEach((x) => map.set(JSON.stringify(x), x));
        arr = [...map.values()];
        return arr;
    }
    clearPrevFiles(event){
        event.target.value = '';
    }
    //Buttons ==> File Upload
     docSelected(event){
        //Clear Error File
        this.showErrorDownload = false;
        this.errorFile = [];
        this.errorMessage = '';
        this.missingColumn = true;
        //Updating Page Load
        this.trackSpinner = true;
        //Add File Type Security Check before Proceeding
        const allowedFileNames = ['xls', 'xlsx'];
        //File Name Display
        if(!(event.target.files[0] == null || event.target.files[0] == undefined ) && (allowedFileNames.includes(event.target.files[0].name.split('.').pop().toLowerCase()))){
            let fileName = event.target.files[0].name;
            const fileExtIndex = fileName.indexOf('.');
            this.fileName = fileName.slice(0, fileExtIndex);
            this.thereIsFile = true;
            this.missingColumn = false;
            //File Validation Beign
                //File information storage for sheetJS
            var file = event.target.files[0];
            this.isValid = false;
            this.fileData = {
                name : file.name,
                type : file.type,
                size : file.size,
                base64 : null,
                sheet : []
            };
            this.records = [];

        /***Start SheetJS Parsing***/
        var reader = new FileReader();
        var readerBase64 = new FileReader();
        var instance = this;
        reader.onload = function(e) {
            var data = e.target.result;
            try {
                var workbook = XLSX.read(data, {
                    type: 'binary',
                    cellDates: true
                });
                if(workbook && workbook.SheetNames && workbook.SheetNames.length){ //If the file has been successfully opened and contains at least one sheet
                    var sheetName = workbook.SheetNames[0];
                    //Getting Headers
                    var ws = workbook.Sheets[sheetName];
                    const header = []
                    const columnCount = XLSX.utils.decode_range(ws['!ref']).e.c + 1
                    for (let i = 0; i < columnCount; ++i) {
                        header[i] = ws[`${XLSX.utils.encode_col(i)}1`].v;
                    }
                    if (header.length) {
                        // Iterate over our columns as defined in the custom metadata to confirm all required columns are in Excel sheet
                        for (const column of instance.columns) { // For each column
                            let headerFound = false;
                            for (const singleHeader of header) { // loop through our header
                                if (singleHeader.trim() == column.Label.trim()) {
                                    headerFound = true;
                                    break; // [Sean] Founding once is enough
                                }
                            }
                            if (!headerFound) {
                                instance.missingColumn = true;
                                return; // [Sean] We can return early at this point
                            }
                        }
                    }

                    var XL_row_object = XLSX.utils.sheet_to_json(workbook.Sheets[sheetName]);
                    //var XL_rows_html = XLSX.utils.sheet_to_html(workbook.Sheets[sheetName]);
                    instance.validRows = 0;
                    instance.invalidRows = 0;
                    if(XL_row_object && Array.isArray(XL_row_object) && XL_row_object.length){ //If the file contains data
                        let sheet = [];
                        let isValid = true;
                        let excelrowNumber = 0;
                        for(let i = 0; i < XL_row_object.length; i++){ //For each row
                            excelrowNumber = i + 2;
                            instance.errorMessage = '';
                            let rowData = XL_row_object[i];
                            //instance.errorOutputFile[i+1].Row = i+1;
                            let row = {};
                            let rowIsValid = true;
                            //confirming all required columns are present
                            for(let x = 0; x < instance.columns.length; x++){ //For each column
                                let column = instance.columns[x];
                                if(!rowData.hasOwnProperty(column.Label) && column.Required__c == true){ //Iterate over our columns as defined in the custom metadata to confirm all required columns are there
                                    isValid = false;
                                    let matchisFound = false;
                                    try{
                                        if(instance.errorFile && instance.errorFile.length){
                                            for(let x = 0; x < instance.errorFile.length; x++){

                                                if(instance.errorFile[x].rowNumber === excelrowNumber.toString()){
                                                    if(instance.errorFile[x].errorMessage){
                                                        instance.errorFile[x].errorMessage = instance.errorFile[x].errorMessage +' - ' +  column.Label+ ' ' + gc_CPC_FileUploadRequiredMSG;
                                                    } else {
                                                        instance.errorFile[x].errorMessage = column.Label + ' ' + gc_CPC_FileUploadRequiredMSG;
                                                    }
                                                    matchisFound = true;
                                                    break;
                                                }
                                            }
                                            if(!matchisFound){

                                                var singleError = {rowNumber:excelrowNumber.toString(),errorMessage: column.Label + ' ' + gc_CPC_FileUploadRequiredMSG};
                                                instance.errorFile.push(singleError);
                                                matchisFound = false;
                                            }
                                        } else{
                                            var singleError = {rowNumber:excelrowNumber.toString(),errorMessage: column.Label + ' ' + gc_CPC_FileUploadRequiredMSG};
                                            instance.errorFile.push(singleError);
                                        }
                                    }catch(e){
                                        var singleError = {rowNumber:excelrowNumber.toString(),errorMessage: column.Label + ' ' + gc_CPC_FileUploadRequiredMSG};
                                        instance.errorFile.push(singleError);
                                    }
                                }
                            }

                            for(let j = 0; j < instance.columns.length; j++){ //For each column with a value in the current row. Columns without data are not included
                                try {

                                    let column = instance.columns[j];
                                    ('Column DATA = ' + JSON.stringify(column))
                                    if(rowData.hasOwnProperty(column.Label)){
                                        let cleanValue = instance.cleanValue(column, rowData[column.Label]);
                                        if (column.Required__c == false && (cleanValue == null || cleanValue == '' || cleanValue.toString()?.trim()==='')) {
                                            continue;
                                        }
                                        row[column.id] = {
                                            value: cleanValue,
                                            valid: instance.validateColumn(column, cleanValue, excelrowNumber)
                                        };
                                        if(!row[column.id].valid){
                                            rowIsValid = false; // the data passed for this column is invalid
                                            //Update toast messaging and add error to output file
                                            instance.invalidRows+=1;
                                        }

                                    }
                                } catch (e) {
                                }
                            }
                            if(isValid){
                                //Data table update only
                                //row.key = instance.generateKey();
                                sheet.push(rowData);
                                if(rowIsValid){
                                    instance.validRows+=1;
                                // } else {
                                // 	instance.invalidRows+=1;
                                }
                            }
                        }
                        if(isValid && instance.invalidRows == 0){
                            instance.fileData.sheet = sheet;
                            instance.records = sheet;
                            instance.isValid = true;
                            instance.isLoading = false;
                            //on Save
                            instance.validToastTitle = "Success";
                            instance.validToastMessage = "Success";
                            instance.validToastVariant = SUCCESS_VARIANT;
                        } else {
                            //instance.showToastMessage(MISSING_COLUMN_TITLE, MISSING_COLUMN_MESSAGE, ERROR_VARIANT);
                            //on Save
                            instance.validToastTitle = gc_CPC_FileUploadMISSING_COLUMN_TITLE;
                            instance.validToastMessage = gc_CPC_FileUploadMISSING_COLUMN_MESSAGE;
                            instance.validToastVariant = ERROR_VARIANT;
                        }
                    } else if(XL_row_object && !Array.isArray(XL_row_object)) {
                        //instance.showToastMessage(INVALID_FORMAT_TITLE, INVALID_FORMAT_MESSAGE, ERROR_VARIANT);
                        //on Save
                        instance.validToastTitle = gc_CPC_FileUploadINVALID_FORMAT_TITLE;
                        instance.validToastMessage = gc_CPC_FileUploadINVALID_FORMAT_MESSAGE;
                        instance.validToastVariant = ERROR_VARIANT;
                    } else {
                        //instance.showToastMessage(NO_DATA_TITLE, NO_DATA_MESSAGE, ERROR_VARIANT);
                        //on Save
                        instance.validToastTitle = gc_CPC_FileUploadNO_DATA_TITLE;
                        instance.validToastMessage = gc_CPC_FileUploadNO_DATA_MESSAGE;
                        instance.validToastVariant = ERROR_VARIANT;
                    }
                } else {
                    instance.handleInvalidFileType();
                }
            } catch(e){
                instance.handleInvalidFileType();
            }
        };
        readerBase64.onload = function(e){
            try{
            instance.fileData.base64 = e.target.result.split(',')[1];
            } catch(e){
            instance.handleInvalidFileType();
            }
        }
        reader.readAsArrayBuffer(file);
        readerBase64.readAsDataURL(file);
        } else{
            this.handleCancel();
        }
        this.trackSpinner = false;
        $("#menu-open-file")[0].value = '';

    }
    //File Parsing ==> Error Handling
    validateColumn(column, value, i){
        let isValid = true;
        //Check Types==>
            //if empty
            if((column.Label == '*Cat Responsibility' || column.Label == '*Dealer Responsibility') && typeof value == 'number' && value == 0){
                value = value.toString();
            }
            if((value == '' || value == null || value.toString()?.trim()==='') && column.Required__c == true)
            {
                isValid = false;
                this.errorMessage = column.Label + ' ' + gc_CPC_FileUploadRequiredMSG;
            }

            //If phone number
            else if(column.Label === "Mobile" || column.Label === "Mobile Number" || column.Label === "Phone Number" || column.Label === "Cell Phone"){
                // [SB]: Reusing `match` regex as it is already used here.
                // Consider utilizing `libphonenumberjsmax` library.
                let validationNeeded= column.Required__c == true || value.toString()?.trim()!='';
                // const isValidPhoneNumber = value.toString().replace(/\D/g, '').match(/^(1|)?(\d{3})(\d{3})(\d{4})$/);
                const isValidPhoneNumber = value.toString().replace(/\D/g, '').match(/^(\d{1})?(\d{3})(\d{3})(\d{4})$/);
                if(!isValidPhoneNumber && validationNeeded){
                    isValid = false;
                    this.errorMessage = column.Label + ' ' + gc_CPC_FileUploadInvalidMSG;
                }
            }

            //If type = string
            else if(column.Field_Type__c === "string" || this.stringTypes.indexOf(column.Field_Type__c) > -1){
                //If column is date type
                if(column.Field_Type__c == 'Date'){
					value = value.replace(/\s/g,'');
                    //check against date and update value
                    var dateValid = value.split('-');
                    if(dateValid.length==3){//checking YYYY-MM-DD
						dateValid[0] = dateValid[0].trim();
						dateValid[1] = dateValid[1].trim();
						dateValid[2] = dateValid[2].trim();
                        if((dateValid[0].length==4) && (dateValid[1].length==2)){//checking the year and month
                            dateValid[2] = dateValid[2].split('T')[0]//Remove Time Information if it is included
                            if(dateValid[2].length==2){
                                //convert dateValids to number and compare with current Year, Month, and Date
                                var currentYear = new Date().getFullYear();
                                var currentMonth = new Date().getMonth()+1;
                                var currentDate = new Date().getDate()
                                if(column.Label==='*Expiration Date of Cat Credit'){
                                    if(Number(dateValid[0]) < currentYear){ //Check if the current year is after the year entered
                                        isValid = false;
                                        this.errorMessage = gc_CPC_FileUploadExpirationMSG;
                                    } else if((Number(dateValid[0]) == currentYear)&&(Number(dateValid[1]) < currentMonth)){ //If the current year is the same as the year entered, repeat for month
                                        isValid = false;
                                        this.errorMessage = gc_CPC_FileUploadExpirationMSG;
                                    } else if((Number(dateValid[0]) == currentYear)&&(Number(dateValid[1]) == currentMonth) && (Number(dateValid[2]) < currentDate)){
                                        isValid = false;
                                        this.errorMessage = gc_CPC_FileUploadExpirationMSG;
                                    }
                                }
                            }else{
                                isValid = false;
                                this.errorMessage = column.Label+' '+gc_CPC_FileUploadFormatMSG;
                            }
                        }else{
                            isValid = false;
                            this.errorMessage = column.Label+' '+gc_CPC_FileUploadFormatMSG;
                        }
                    } else{
                            dateValid = value.trim().split('/');
                            if(dateValid.length==3){
								dateValid[0] = dateValid[0].trim();
								dateValid[1] = dateValid[1].trim();
								dateValid[2] = dateValid[2].trim();
                                if(((dateValid[0].length== 1) || (dateValid[0].length== 2)) && ((dateValid[1].length== 1) || (dateValid[1].length== 2)) && (dateValid[2].length==4)){
                                    //convert dateValids to number and compare with current Year, Month, and Date
                                    var currentYear = new Date().getFullYear();
                                    var currentMonth = new Date().getMonth()+1;
                                    var currentDate = new Date().getDate()
                                    if(column.Label==='*Expiration Date of Cat Credit'){
                                        if(Number(dateValid[2]) < currentYear){ //Check if the current year is after the year entered
                                            isValid = false;
                                            this.errorMessage = gc_CPC_FileUploadExpirationMSG;
                                        } else if((Number(dateValid[2]) == currentYear)&&(Number(dateValid[0]) < currentMonth)){ //If the current year is the same as the year entered, repeat for month
                                            isValid = false;
                                            this.errorMessage = gc_CPC_FileUploadExpirationMSG;
                                        } else if((Number(dateValid[2]) == currentYear)&&(Number(dateValid[0]) == currentMonth) && (Number(dateValid[1]) < currentDate)){
                                            isValid = false;
                                            this.errorMessage = gc_CPC_FileUploadExpirationMSG;
                                        }
                                    }
                                }
                            } else{
                                isValid = false;
                                this.errorMessage = column.Label+' '+gc_CPC_FileUploadFormatMSG;
                            }
                    }
                }
                else{
                    //Check string length
                    if(column.Maximum__c && value.length > column.Maximum__c){
                        isValid = false;
                    }
                    if(column.Minimum__c && value.length < column.Minimum__c){
                        isValid = false;
                    }
                }
            }
            //If type = numeric
            else if(this.numericTypes.indexOf(column.Field_Type__c) > -1){
                //Check min/max value
                isValid = (parseFloat(value) == value) ? true : false;
                if(isValid){
                    try{
                        if(column.Label == '*Cat Responsibility' || column.Label == '*Dealer Responsibility'){
                            if(column.Label == '*Cat Responsibility'){
                                this.catResponsibilityAmount = parseFloat(value);
                                this.catResponsibilityAmountParsed = true;
                            }

                            if(column.Label == '*Dealer Responsibility'){
                                this.dealerResponsibilityAmount = parseFloat(value);
                                this.dealerResponsibilityAmountParsed = true;
                            }

                            if(this.catResponsibilityAmountParsed && this.catResponsibilityAmount <= 0 && 
                                this.dealerResponsibilityAmountParsed && this.dealerResponsibilityAmount <= 0){
                                isValid = false;
                                this.catResponsibilityAmountParsed = false;
                                this.dealerResponsibilityAmountParsed = false;
                                this.errorMessage =  '*Cat Responsibility Or *Dealer Responsibility ' + gc_CPC_FileUploadRequiredMSG;
                            }
                        } else {
                            if(column.Maximum__c != undefined && value > column.Maximum__c){
                                isValid = false;
                                this.errorMessage = gc_CPC_FileUploadAmountMaxLimitMSG;
                            }
                            if(column.Minimum__c != undefined && value < column.Minimum__c){
                                    isValid = false;
                                    this.errorMessage = gc_CPC_FileUploadAmountMSG;
                            } 
                        }
                    }catch(e){
                    }
                }
            }
            //Check regex
            if(isValid && column.Pattern__c){
                const exp = new RegExp(column.Pattern__c);
                isValid = exp.test(value);
                if(!isValid){
                    this.errorMessage = gc_CPC_FileUploadEmailFormatMSG;
                }
            }

        if(!isValid){
            if(this.errorMessage != '' && this.errorMessage != undefined){
                let matchFound = false;
                for(let x = 0; x < this.errorFile.length; x++){
                    if(this.errorFile[x].rowNumber === i.toString()){
                        this.errorFile[x].errorMessage = this.errorFile[x].errorMessage +' - ' +  this.errorMessage.replace(/\"/g, "");
                        matchFound = true;
                        break;
                    }
                }
                if(!matchFound){
                    var singleError = {rowNumber:i.toString(),errorMessage: this.errorMessage.replace(/\"/g, "")};
                    this.errorFile.push(singleError);
                    matchFound = false;
                }
            }
        }
        console.log('Entering Line 993 - exiting validation on value = ' + value + ' || is Valid = ' + isValid);
        return isValid;
    }
    handleInvalidFileType(){
        //this.showToastMessage(INVALID_FILE_TITLE, INVALID_FILE_MESSAGE, ERROR_VARIANT);
        instance.validToastTitle = gc_CPC_FileUploadINVALID_FILE_TITLE;
        instance.validToastMessage = gc_CPC_FileUploadINVALID_FILE_MESSAGE;
        instance.validToastVariant = ERROR_VARIANT;
        this.clearUpload();
    }

    removeSpaces(str) {
         // Define the characters to remove: 
         // No-break space (U+00A0),
         // Thin space (U+2009), 
         //Hair space (U+200A),
         // Zero-width space (U+200B), 
         //Zero-width no-break space (U+FEFF)
         const regex = /[\u00A0\u2009\u200A\u200B\uFEFF]/g;
         return str.replace(regex, '');
    }   

    cleanValue(column, value){
        if((typeof value === "function" || typeof value === "object" || typeof value === "undefined") && column.Field_Type__c != 'Date'){
            value = null;
        }
        if(column.Field_Type__c == 'Date'){
            try{
                value = JSON.stringify(value).replace(/\"/g, "");
            } catch(error){
                value = null;
            }
        }else if(typeof value === "string"){
            value = this.removeSpaces(value).trim();
        }
        return value;
    }
//UI Functions
    showToastMessage(title, message, variant){
            const toastMsg = new ShowToastEvent({
                title: title,
                message: message,
                variant: variant,
                mode: 'dismissible'
            });
            this.dispatchEvent(toastMsg);
    }
//Messaging
    formatLabels(stringToFormat, ...formattingArguments) {
        if (typeof stringToFormat !== 'string') throw new Error('\'stringToFormat\' must be a String');
        return stringToFormat.replace(/{(\d+)}/gm, (match, index) =>
            (formattingArguments[index] === undefined ? '' : `${formattingArguments[index]}`));
    }
}