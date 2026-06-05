//CPC System Import
import {
    LightningElement,
    track,
    api,
    wire
} from 'lwc';
import {
    NavigationMixin
} from "lightning/navigation";
import {
    ShowToastEvent
} from 'lightning/platformShowToastEvent';
import {
    loadStyle
} from "lightning/platformResourceLoader";
import {
    CurrentPageReference
} from 'lightning/navigation';
import LOCALE from '@salesforce/i18n/locale';
//Apex Import
import getProgramNames from '@salesforce/apex/GC_CPC_ProgramSelectionController.getProgramNames'
import getCountryInfo from '@salesforce/apex/GC_CPC_ProgramSelectionController.getCountryInfo'
import getLanguageString from '@salesforce/apex/GC_CPC_ProgramSelectionController.getLanguageStr' //GC_Utility.cls -> getLanguageStr is not Aura Enabled
import getLanguageMap from '@salesforce/apex/GC_CPC_ProgramSelectionController.getLanguageMap' //GC_Utility.cls -> getLanguageStr is not Aura Enabled
import updateAllOrders from '@salesforce/apex/GC_CPC_NewOrderTableController.updateAllOrders'
import getDealerNames from '@salesforce/apex/gc_CPC_OrderReportingController.getDealerNames';
import saveSingleRecord from '@salesforce/apex/gc_CPC_OrderReportingController.saveSingleRecord';
import metaDealerRecordId from '@salesforce/apex/gc_CPC_OrderReportingController.metaDealerRecordId';
import isUserFromIntCountry from '@salesforce/apex/GC_CPC_ProgramSelectionController.isUserFromIntCountry'
//Custom Label Import => Page Functionality
    // security vulnerabilities--> start
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
// security vulnerabilities--> end
import gc_CPC_FileUploadURL from '@salesforce/label/c.gc_CPC_FileUploadURL';
import gc_CPC_OrderHistoryURL from '@salesforce/label/c.gc_CPC_OrderHistoryURL';
//Custom Label Import => Page display
import chooseProgram from '@salesforce/label/c.chooseProgram'
import fileUpload from '@salesforce/label/c.gc_CPC_NewOrderFileUpload'
import addCertificate from '@salesforce/label/c.gc_CPC_NewOrderManual'
import title from '@salesforce/label/c.gc_CPC_NewOrderTitle'
import gc_CPC_SaveLabel from '@salesforce/label/c.gc_CPC_SaveLabel'
import gc_CPC_CancelLabel from '@salesforce/label/c.gc_CPC_CancelLabel'
import gc_CPC_NewOrderHelpMessage from '@salesforce/label/c.gc_CPC_NewOrderHelpMessage'
import gc_CPC_ExpirationDateError from '@salesforce/label/c.gc_CPC_ExpirationDateError'
import gc_CPC_AmountError from '@salesforce/label/c.gc_CPC_AmountError'
import gc_CPC_SuccessTitle from '@salesforce/label/c.gc_CPC_SuccessTitle'
import gc_CPC_SuccessMessage from '@salesforce/label/c.gc_CPC_SuccessMessage'
import GC_CA_SubmitLabel from '@salesforce/label/c.GC_CA_SubmitLabel'
import gc_CPC_SubmittedMessage from '@salesforce/label/c.gc_CPC_SubmittedMessage'
//Custom Label Import => Certificate Fields
import gc_CPC_OrderField_amountIssued from '@salesforce/label/c.gc_CPC_OrderFieldCreate_amountIssued';
import gc_CPC_CatRespField_amountIssued from '@salesforce/label/c.gc_CPC_CAT_Responsibility_c';
import gc_CPC_DealerRespField_amountIssued from '@salesforce/label/c.gc_CPC_Dealer_Responsibility_c';
import gc_CPC_OrderField_branch from '@salesforce/label/c.gc_CPC_OrderFieldCreate_branch';
import gc_CPC_OrderField_city from '@salesforce/label/c.gc_CPC_OrderFieldCreate_city';
import gc_CPC_OrderField_companyName from '@salesforce/label/c.gc_CPC_OrderFieldCreate_companyName';
import gc_CPC_OrderField_firstName from '@salesforce/label/c.gc_CPC_OrderFieldCreate_firstName';
import gc_CPC_OrderField_lastName from '@salesforce/label/c.gc_CPC_OrderFieldCreate_lastName';
import gc_CPC_OrderField_email from '@salesforce/label/c.gc_CPC_OrderFieldCreate_email';
import gc_CPC_OrderField_language from '@salesforce/label/c.gc_CPC_OrderFieldCreate_language';
import gc_CPC_OrderField_country from '@salesforce/label/c.gc_CPC_OrderFieldCreate_country';
import gc_CPC_OrderField_dealerName from '@salesforce/label/c.gc_CPC_OrderFieldCreate_dealerName';
import gc_CPC_OrderField_dealerCode from '@salesforce/label/c.gc_CPC_OrderFieldCreate_dealerCode';
import gc_CPC_OrderField_dealerSalesRep from '@salesforce/label/c.gc_CPC_OrderFieldCreate_dealerSalesRep';
import gc_CPC_Reference_Label_Field from '@salesforce/label/c.gc_CPC_Reference_Label_Field';
import gc_CPC_OrderFieldCreate_phoneNumber2 from '@salesforce/label/c.gc_CPC_OrderFieldCreate_phoneNumber2';
import gc_CPC_OrderField_model from '@salesforce/label/c.gc_CPC_OrderFieldCreate_model';
import gc_CPC_OrderField_serialNumber from '@salesforce/label/c.gc_CPC_OrderFieldCreate_serialNumber';
import gc_CPC_OrderField_phoneNumber from '@salesforce/label/c.gc_CPC_OrderFieldCreate_phoneNumber';
import gc_CPC_OrderField_streetAddress from '@salesforce/label/c.gc_CPC_OrderFieldCreate_streetAddress';
import gc_CPC_OrderField_stateProvince from '@salesforce/label/c.gc_CPC_OrderFieldCreate_stateProvince';
import gc_CPC_OrderField_zipPostalCode from '@salesforce/label/c.gc_CPC_OrderFieldCreate_zipPostalCode';
import gc_CPC_OrderField_programName from '@salesforce/label/c.gc_CPC_OrderFieldCreate_programName';
import gc_CPC_OrderField_expDate from '@salesforce/label/c.gc_CPC_OrderFieldCreate_expDate';
import gc_CPC_OrderFieldCreate_Currency from '@salesforce/label/c.gc_CPC_OrderFieldCreate_Currency';
import GC_CPC_Order_Reporting_Dealer_Search_Input from '@salesforce/label/c.GC_CPC_Order_Reporting_Dealer_Search_Input';
import gc_CPC_Product_Group from '@salesforce/label/c.gc_CPC_Product_Group';
//Custom Label Import => Certificate Error Handling
import gc_CPC_RequiredFieldsSave from '@salesforce/label/c.gc_CPC_RequiredFieldsSave';
import gc_CPC_Emailformat from '@salesforce/label/c.gc_CPC_Emailformat';
import GC_CPC_Company_required from '@salesforce/label/c.GC_CPC_Company_required';
import gc_CPC_FirstNameReq from '@salesforce/label/c.gc_CPC_FirstNameReq';
import gc_CPC_LastNameReq from '@salesforce/label/c.gc_CPC_LastNameReq';
import gc_CPC_AmountIssuedReq from '@salesforce/label/c.gc_CPC_AmountIssuedReq';
import gc_CPC_EmailReq from '@salesforce/label/c.gc_CPC_EmailReq';
import gc_CPC_ExpirationDateReq from '@salesforce/label/c.gc_CPC_ExpirationDateReq';
import gc_CPC_PrimaryLanReq from '@salesforce/label/c.gc_CPC_PrimaryLanReq';
import gc_CPC_EditCertificate from '@salesforce/label/c.gc_CPC_EditCertificate';
import gc_CPC_StateProvReq from '@salesforce/label/c.gc_CPC_StateProvReq';
import GP_English from '@salesforce/label/c.GP_English';
//Static Resource Import
import contractLinkCss from "@salesforce/resourceUrl/GC_CPC_InputStyling";
import gc_CPC_FileUploadRequiredMSG from '@salesforce/label/c.gc_CPC_FileUploadRequiredMSG';
import SystemModstamp from '@salesforce/schema/Account.SystemModstamp';
// VAN Fields
import Split_Party_1_Issued_Amts from '@salesforce/label/c.gc_CPC_Split_Party_1_Issued_Amts';
import Dealer_Eligible_Invoice_Date from '@salesforce/label/c.gc_CPC_Dealer_Eligible_Invoice_Date';
import Dealer_Eligible_Invoice_Number from '@salesforce/label/c.gc_CPC_Dealer_Eligible_Invoice_Number';
import Customer_Number from '@salesforce/label/c.gc_CPC_Customer_Number';
import Account_Rep from '@salesforce/label/c.gc_CPC_Account_Rep';
import Cell_phone from '@salesforce/label/c.gc_CPC_Cell_phone';
import Split_Party_2_Issued_Amts from '@salesforce/label/c.gc_CPC_Split_Party_2_Issued_Amts';
import gc_CPC_OrderFieldBusinessEntity from '@salesforce/label/c.gc_CPC_OrderFieldBusinessEntity';

let i = 0;
const gc_CPC_CatRespField_amountIssued_required = gc_CPC_CatRespField_amountIssued + ' ' + gc_CPC_FileUploadRequiredMSG;
const gc_CPC_DealerRespField_amountIssued_required = gc_CPC_DealerRespField_amountIssued + ' ' + gc_CPC_FileUploadRequiredMSG;
const COUNTRIES_FOR_DISPLAY_DEALER_LOOKUP =['MX', 'AU', 'BR','US','CA'];
export default class Gc_CPC_NewOrderActions extends NavigationMixin(LightningElement) {

    @api isManualModalOpen = false;
    @api isManualEditModalOpen = false;
    @track recordId = '';
    @track programId;
    @track newRecordId = '';
    @track thereIsNoAProgramId;
    @track isValueSelected;
    @track selectedName;
    @track currentLabelLanguage;
    @track programSplitType;
    @track isCatDealerSplit = false;
    // Testign ways of getting recordId
    @track currentPageReferenceId;
    //Field label placement for manual form
    @track fieldVariantCompany = "label-hidden";
    @track fieldVariantFirstName = "label-hidden";
    @track fieldVariantLastName = "label-hidden";
    @track fieldVariantEmail = "label-hidden";
    @track fieldVariantLanguage = "label-hidden";
    @track fieldVariantCountry = "label-hidden";
    @track fieldVariantAmountIssued = "label-hidden";
    @track fieldVariantCatSplit = "label-hidden";
    @track fieldVariantDealerSplit = "label-hidden";
    @track fieldVariantStartDate = "label-hidden";
    @track fieldVariantEndDate = "label-hidden";
    @track fieldVariantDealerName = "label-hidden";
    @track fieldVariantDealerCode = "label-hidden";
    @track fieldVariantDealerSales = "label-hidden";
    @track fieldVariantBranch = "label-hidden";
    @track fieldVariantProductGroup = "label-hidden";
    @track fieldVariantReference = "label-hidden";
    @track fieldVariantModel = "label-hidden";
    @track fieldVariantSerial = "label-hidden";
    @track fieldVariantAmountPer = "label-hidden";
    @track fieldVariantPhone = "label-hidden";
    @track fieldVariantStreet = "label-hidden";
    @track fieldVariantCity = "label-hidden";
    @track fieldVariantState = "label-hidden";
    @track fieldVariantZip = "label-hidden";
    @track fieldVariantProg = "label-hidden";
    @track fieldVariantPhone2 = "label-hidden";
    //Field Value Storage
    @track fieldValueCompany = "";
    @track fieldValueFirstName = "";
    @track fieldValueLastName = "";
    @track fieldValueEmail = "";
    @track fieldValueLanguage = "";
    @track fieldValueCountry = "";
    @track fieldValueCurrency = "";
    @track fieldValueAmountIssued = "";
    @track fieldValueCatResp = "";
    @track fieldValueDealerResp = "";
    @track fieldValueStartDate = "";
    @track fieldValueEndDate = "";
    @track fieldValueDealerName = "";
    @track fieldValueDealerCode = "";
    @track fieldValueDealerSales = "";
    @track fieldValueBranch = "";
    @track fieldValueProductGroup = "";
    @track fieldValueReference = "";
    @track fieldValuePhone2 = "";
    @track fieldValueModel = "";
    @track fieldValueSerial = "";
    @track fieldValueAmountPer = "";
    @track fieldValuePhone = "";
    @track fieldValueStreet = "";
    @track fieldValueCity = "";
    @track fieldValueState = "";
    @track fieldValueZip = "";
    @track fieldValueProg = "";
    @track fieldcountrycode = "";
    @track recId;
    // VAN LEVEL FIELD VALUEs And varient
    @track fieldValueSplitParty1IssuedAmts ="";
    @track fieldValueSplitParty2IssuedAmts ="";
    @track fieldValueDealerEligibleInvoiceDate ="";
    @track fieldValueDealerEligibleInvoiceNumber ="";
    @track fieldValueCustomerNumber ="";
    @track fieldValueAccountRep ="";
    @track fieldValueCellphone ="";
    @track fieldVariantSplitParty1IssuedAmts = "label-hidden";
    @track fieldVariantSplitParty2IssuedAmts = "label-hidden";
    @track fieldVariantDealerEligibleInvoiceDate = "label-hidden";
    @track fieldVariantDealerEligibleInvoiceNumber = "label-hidden";
    @track fieldVariantCustomerNumber = "label-hidden";
    @track fieldVariantAccountRep = "label-hidden";
    @track fieldVariantCellphone = "label-hidden";
    
    @track fieldValueBusinessEntity = "";
    @track fieldVariantBusinessEntity = "label-hidden"

            
    //Prepopulated Values
    @track fullCountry = [];
    @track currentCountry;
    @track currentCurrency;
    @track currentLanguages;
    @track currentCountryCode;
    @track languageOptions = [];
    @track languageOptionsFormat = [];

    //for date

    minDate;
    //for Phone:
    @track isMobileNumSet = false;
    contactNumber;
    contactEmail;
    contactId;
    mobileCode;
    isMobileNumSet;
    isContactCodeDisabled = false;
    isContactNumDisabled = false;
    @track allTextInputValid;
    @track allComboboxValid;
    @track selectedLabel = '';

    //Libphone variables
    @track libphonecodes;

    @track trackSpinner = false;
    //Dealer input variables
    @track dealerComboboxOptions = [];
    @track showDealersResult = false;
    @track dealerInputValue = '';
    @track dealerResultList = [];
    @track selectedDealerData = {};
    @track disableDealerCodeField = false;
    @track showClearInputIcon = false;
    @track thereIsDealerSelected = false;
    @track splitAmountIssuedError = false;

    //Dealer recordtype variable
    dealerRecTypeId;
    label = {
        chooseProgram,
        fileUpload,
        addCertificate,
        title,
        gc_CPC_SaveLabel,
        gc_CPC_CancelLabel,
        gc_CPC_NewOrderHelpMessage,
        gc_CPC_ExpirationDateError,
        gc_CPC_AmountError,
        gc_CPC_Emailformat,
        GC_CPC_Company_required,
        gc_CPC_LastNameReq,
        gc_CPC_FirstNameReq,
        gc_CPC_EmailReq,
        gc_CPC_AmountIssuedReq,
        gc_CPC_ExpirationDateReq,
        gc_CPC_PrimaryLanReq,
        gc_CPC_EditCertificate,
        GC_CA_SubmitLabel,
        gc_CPC_StateProvReq,
        GC_CPC_Order_Reporting_Dealer_Search_Input
    };

    fieldLabel = {
        gc_CPC_OrderField_amountIssued,
        gc_CPC_CatRespField_amountIssued,
        gc_CPC_CatRespField_amountIssued_required,
        gc_CPC_DealerRespField_amountIssued,
        gc_CPC_DealerRespField_amountIssued_required,
        gc_CPC_OrderFieldCreate_Currency,
        gc_CPC_OrderField_branch,
        gc_CPC_OrderField_city,
        gc_CPC_OrderField_companyName,
        gc_CPC_OrderField_firstName,
        gc_CPC_OrderField_lastName,
        gc_CPC_OrderField_email,
        gc_CPC_OrderField_language,
        gc_CPC_OrderField_country,
        gc_CPC_OrderField_dealerName,
        gc_CPC_OrderField_dealerCode,
        gc_CPC_OrderField_dealerSalesRep,
        gc_CPC_Reference_Label_Field,
        gc_CPC_OrderField_model,
        gc_CPC_OrderField_serialNumber,
        gc_CPC_OrderField_phoneNumber,
        gc_CPC_OrderField_streetAddress,
        gc_CPC_OrderField_stateProvince,
        gc_CPC_OrderField_zipPostalCode,
        gc_CPC_OrderField_programName,
        gc_CPC_OrderField_expDate,
        gc_CPC_OrderFieldCreate_phoneNumber2,
        gc_CPC_Product_Group,
        //VAN FEILD LABELS
        Split_Party_1_Issued_Amts,
        Split_Party_2_Issued_Amts,
        Dealer_Eligible_Invoice_Date,
        Dealer_Eligible_Invoice_Number,
        Customer_Number,
        Account_Rep,
        Cell_phone,
        gc_CPC_OrderFieldBusinessEntity
    };
    @track items = []; //this will hold key, value pair
    @track fullProgs = [];
    @track progValue = ''; //initialize combo box value
    @track loadDataTable = false;
    @track selectedProgCountry = '';
    @track chosenValue = '';
    @track lookupFilter = 'recordtype.developername LIKE \'%Unison_Dealer%\'';
    @track showLookup = false;
    @track isProgramFromIntCountry =false;
    @track languageMap ={}

    connectedCallback() {
        loadStyle(this, contractLinkCss);
        loadStyle(this, libphonenumber);

        isUserFromIntCountry().then((res)=>{
                this.isProgramFromIntCountry =res;
        }).catch(()=>{
        
        })
    
        var defaultcurrent = new Date();
        defaultcurrent.setDate(defaultcurrent.getDate() + 1);
        this.minDate = new Intl.DateTimeFormat(LOCALE).format(defaultcurrent);

    }

    showSuccess() {
        this.trackSpinner = true;
        const program ={
            program: this.programId
        };
        getsignedEncryption({
            token:  btoa(JSON.stringify(program))
        }).then((result) => {
            updateAllOrders({
                token: result
            }).then(() => {
                this.trackSpinner = false;
                const event = new ShowToastEvent({
                    title: gc_CPC_SuccessTitle,
                    message: gc_CPC_SubmittedMessage,
                    variant: 'success',
                    mode: 'dismissable'
                });
                    this.dispatchEvent(event);
                try{
                    this.template.querySelector("c-gc_-c-p-c_-new-order-table").changeProgram(this.programId, this.isCatDealerSplit);
                    var NewPageURL = gc_CPC_OrderHistoryURL;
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
                } catch(e){

                }
            })
            .catch(error => {
                this.trackSpinner = false;
                this.error = error;
            })
        }).catch(error => {
                this.trackSpinner = false;
                this.error = error;
        });
    }

    @wire(CurrentPageReference)
    getPageReferenceParameters(currentPageReference) {
        if (currentPageReference) {
            this.currentPageReferenceId = currentPageReference.state.id || null;
        }

        if (this.currentPageReferenceId !== null && this.currentPageReferenceId !== undefined) {
            this.thereIsNoAProgramId = false;
        } else {
            this.thereIsNoAProgramId = true;
        }
    }

    // Handle the event for edit modal from child datatable 
    hanldeSelectedValue(event) {

        this.isManualEditModalOpen = true;
        this.dealerInputValue = '';
        const certificateRec = event.detail;
        this.currentLabelLanguage = certificateRec.language;
        // this.getAvailableLanguages();
        this.recId = certificateRec.Id;
        this.fieldValueCompany = certificateRec.companyName;
        if (certificateRec.companyName !== '') {
            this.fieldVariantCompany = "";
        }
        this.fieldValueFirstName = certificateRec.firstName;
        if (certificateRec.firstName !== '') {
            this.fieldVariantFirstName = "";
        }
        this.fieldValueLastName = certificateRec.lastName;
        if (certificateRec.lastName !== '') {
            this.fieldVariantLastName = "";
        }
        this.fieldValueEmail = certificateRec.email;
        if (certificateRec.email !== '') {
            this.fieldVariantEmail = "";
        }
        if (certificateRec.language !== '') {
            this.fieldVariantLanguage = "";
        }
        this.fieldValueCountry = certificateRec.country;
        if (certificateRec.country !== '') {
            this.fieldVariantCountry = "";
        }
        this.fieldValueCurrency = certificateRec.currency;
        this.fieldValueCatResp = certificateRec.catResponsibility;
        if (certificateRec.catResponsibility !== '') {
            this.fieldVariantCatSplit = "";
        }
        this.fieldValueDealerResp = certificateRec.dealerResponsibility;
        if (certificateRec.dealerResponsibility !== '') {
            this.fieldVariantDealerSplit = "";
        }
        this.fieldValueAmountIssued = certificateRec.amountIssued;
        if (certificateRec.amountIssued !== '') {
            this.fieldVariantAmountIssued = "";
        }
        this.fieldValueEndDate = certificateRec.expirationDate;
        if (certificateRec.expirationDate !== '') {
            this.fieldVariantEndDate = "";
        }
        this.fieldValueDealerName = certificateRec.dealerName;
        if (certificateRec.dealerFormula !== '') {
            this.fieldVariantDealerName = "";
            // Fill dealer Data for editing
            this.selectedDealerData = {
                id: certificateRec.DealerFormID,
                label: certificateRec.dealerFormula,
                addInfo: certificateRec.dealerCode
            }
            this.thereIsDealerSelected = true;
        }
        this.fieldValueDealerCode = certificateRec.dealerCode;
        if (certificateRec.dealerCode !== '') {
            this.fieldVariantDealerCode = "";
        }
        this.fieldValueDealerSales = certificateRec.dealerSalesRep;
        if (certificateRec.dealerSalesRep !== '') {
            this.fieldVariantDealerSales = "";
        }
        this.fieldValueBranch = certificateRec.branch;
        if (certificateRec.branch !== '') {
            this.fieldVariantBranch = "";
        }
        this.fieldValueProductGroup = certificateRec.productGroup;
        if (certificateRec.productGroup !== '') {
            this.fieldVariantProductGroup = "";
        }
        this.fieldValueReference = certificateRec.reference;
        if (certificateRec.reference !== '') {
            this.fieldVariantReference = "";
        }
        this.fieldValueModel = certificateRec.model;
        if (certificateRec.model !== '') {
            this.fieldVariantModel = "";
        }
        this.fieldValueSerial = certificateRec.serialNumber;
        if (certificateRec.serialNumber !== '') {
            this.fieldVariantSerial = "";
        }

        this.fieldValuePhone = certificateRec.mobileNumberEditPhone;
        if (certificateRec.mobileNumber !== '') {
            this.fieldVariantPhone = "";
        }
        this.fieldValueStreet = certificateRec.streetAddress;
        if (certificateRec.streetAddress !== '') {
            this.fieldVariantStreet = "";
        }
        this.fieldValueCity = certificateRec.city;
        if (certificateRec.city !== '') {
            this.fieldVariantCity = "";
        }
        this.fieldValueState = certificateRec.stateProvince;
        if (certificateRec.stateProvince !== '') {
            this.fieldVariantState = "";
        }
        this.fieldValueZip = certificateRec.zipPostalCode;
        if (certificateRec.zipPostalCode !== '') {
            this.fieldVariantZip = "";
        }
        this.fieldValueProg = certificateRec.programName;
        if (certificateRec.programName !== '') {
            this.fieldVariantProg = "";
        }
        this.fieldcountrycode = certificateRec.mobileCountryCode;
        this.fieldValuePhone2 = certificateRec.PhoneNumber2;
        if (certificateRec.PhoneNumber2 !== '') {
            this.fieldVariantPhone2 = "";
        }
        if (certificateRec.dealerId !== '') {
            this.fieldValueDealerName = certificateRec.dealerId;
            this.isValueSelected = true;
            this.selectedName = certificateRec.dealerName;
        }
        if (certificateRec.businessEntity != '') {
            this.fieldValueBusinessEntity = certificateRec.businessEntity;
        }
        this.isManualModalOpen = true;
    }

    @wire(getProgramNames)
    wiredPrograms({
        error,
        data
    }) {
        if (data) {
            //create array with elements which has been retrieved controller
            //here value will be Id and label of combobox will be Name
            data =JSON.parse(JSON.stringify(data));
            for (i = 0; i < data.length; i++) {
                data[i].SOURCE__c= (data[i].Source__c) ? data[i].Source__c : data[i].SOURCE__c; // added to make key(SOURCE__c) for international 
                var programNameLabel = data[i].Name + ((data[i].SOURCE__c) ? (' - ' + data[i].SOURCE__c) : '');
                this.items = [...this.items, {
                    value: data[i].Id,
                    label: programNameLabel
                }];
            }

            this.fullProgs.push(...data);
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.contacts = undefined;
        }
        
        if (this.currentPageReferenceId) {
            for (i = 0; i < this.fullProgs.length; i++) {
                if (this.currentPageReferenceId === this.fullProgs[i].Id) {
                    this.programId = this.fullProgs[i].Id;
                    this.progValue = this.fullProgs[i].Id;
                    this.loadDataTable = true;
                    this.currentCountry = this.fullProgs[i].SOURCE__c; //Extract Country from Program Account record
                    this.currentCurrency = this.fullProgs[i].CurrencyIsoCode;
                    this.programSplitType = this.fullProgs[i].CPC_Split_Billing_Type__c;
                    if(this.programSplitType == 'Standard' || this.programSplitType == '' || this.programSplitType == null){
                       this.isCatDealerSplit = false;
                    } else if(this.programSplitType == 'CAT/Dealer Split'){
                       this.isCatDealerSplit = true;
                    }
                    this.getCountryInformation();
                    if (this.currentCountry == 'US') {
                        this.lookupFilter.concat(' AND Source__c like \'% US_CFSC_OU %\'');
                        this.showLookup = true;
                    } else if (this.currentCountry == 'CA') {
                        this.lookupFilter.concat(' AND Source__c like \'% CA_CFSL_OU %\'');
                        this.showLookup = true;
                    } else {
                        this.showLookup = false;
                    }
                    if(COUNTRIES_FOR_DISPLAY_DEALER_LOOKUP.includes(this.currentCountry)){
                        this.showLookup = true;
                    }
                    // if(this.isProgramFromIntCountry){
                    //     this.showLookup = true;
                    // }
                }
            }
        }
    }

    @wire(getLanguageMap)
    wiredLanguageMap({error,data}){
        if(data){
            this.languageMap = data;
        }
        if(error){
            this.languageMap = {};
        }
    }

    get availableLanguagesOptionsFormat(){
        this.languageOptionsFormat = [];
        for (let y = 0; y < this.languageOptions.length; y++) {
            const langCode = this.languageOptions[y];
            const langString = this.getLanguageMapPropert(langCode);
            this.languageOptionsFormat .push({value: langCode,label: langString});
            
            if (langString === GP_English && this.isManualModalOpen && !this.isManualEditModalOpen) {
                this.fieldValueLanguage = this.languageOptionsFormat[y].value;
                this.selectedLabel = this.languageOptionsFormat[y].label;
            } else if (this.fieldValueLanguage !== GP_English && y === 0 && this.isManualModalOpen && !this.isManualEditModalOpen) {
                this.fieldValueLanguage = this.languageOptionsFormat[y].value;
                this.selectedLabel = this.languageOptionsFormat[y].label;
            }
            if (this.isManualEditModalOpen) {
                if (this.currentLabelLanguage === langString) {
                    this.fieldValueLanguage = this.languageOptions[y];
                    this.selectedLabel = langString;
                }
            }    

        }         
        return this.languageOptionsFormat;
    }

    getLanguageMapPropert(key){
        for( let objKey in this.languageMap){
            if(this.languageMap.hasOwnProperty(objKey) && (objKey+'').toLowerCase() === (key+'').toLocaleLowerCase()){
                return this.languageMap[objKey];
            }
        }  
        return '';  
    }

    //gettter to return items which is mapped with options attribute
    get programOptions() {
       this.items.sort(function(a,b) {return (a.label > b.label) ? 1 : ((b.label > a.label) ? -1 : 0);} );
        return this.items;
    }

    clearPrePopValues = () => {
        this.languageOptionsFormat = [];
        this.currentCountry = "";
        this.currentCurrency = "";
        return true;
    }
    //Reload Datatable on program selection
    async handleProgChange(event) {
        // Get the string of the "value" attribute on the selected option
        //Clear Prepopulated values
        this.languageOptionsFormat = [];
        this.currentCountry = "";
        this.currentCurrency = "";

        const selectedOption = event.detail.value;
        this.thereIsNoAProgramId = false;
        if (this.loadDataTable == false) {
            this.chosenValue = selectedOption;
            this.programId = selectedOption;
            for (let x = 0; x < this.fullProgs.length; x++) {
                if (this.fullProgs[x].Id == this.programId) {
                    this.currentCountry = this.fullProgs[x].SOURCE__c; //Extract Country from Program Account record
                    this.currentCurrency = this.fullProgs[x].CurrencyIsoCode;
                    this.programSplitType = this.fullProgs[x].CPC_Split_Billing_Type__c;
                    if(this.programSplitType == 'Standard' || this.programSplitType == '' || this.programSplitType == null){
                       this.isCatDealerSplit = false;
                    } else if(this.programSplitType == 'CAT/Dealer Split'){
                       this.isCatDealerSplit = true;
                    }
                    if (this.currentCountry == 'US') {
                        this.showLookup = true;
                    } else if (this.currentCountry == 'CA') {
                        this.showLookup = true;
                    } else {
                        this.showLookup = false;
                    }
                    // if(this.isProgramFromIntCountry){
                    //     this.showLookup = true;
                    // }
                    if(COUNTRIES_FOR_DISPLAY_DEALER_LOOKUP.includes(this.currentCountry)){
                        this.showLookup = true;
                    }
                    break;
                }
            }
            this.template.querySelector("c-gc_-c-p-c_-new-order-table").changeProgram(this.programId, this.isCatDealerSplit);
            this.loadDataTable = true;
        } else {
            this.loadDataTable = false;
            const selectedOption = event.detail.value;
            this.chosenValue = selectedOption;
            this.programId = selectedOption;
            for (let x = 0; x < this.fullProgs.length; x++) {
                if (this.fullProgs[x].Id == this.programId) {
                    this.currentCountry = this.fullProgs[x].SOURCE__c;
                    this.currentCurrency = this.fullProgs[x].CurrencyIsoCode;
                    this.programSplitType = this.fullProgs[x].CPC_Split_Billing_Type__c;
                    if(this.programSplitType == 'Standard' || this.programSplitType == '' || this.programSplitType == null){
                       this.isCatDealerSplit = false;
                    } else if(this.programSplitType == 'CAT/Dealer Split'){
                       this.isCatDealerSplit = true;
                    }
                    if (this.currentCountry != "" || this.currentCountry != null) {
                        this.currentCountry = this.fullProgs[x].SOURCE__c;
                        if (this.currentCountry == 'US') {
                            this.lookupFilter.concat(' AND Source__c like \'% US_CFSC_OU %\'');
                            this.showLookup = true;
                        } else if (this.currentCountry == 'CA') {
                            this.lookupFilter.concat(' AND Source__c like \'% CA_CFSL_OU %\'');
                            this.showLookup = true;
                        } else {
                            this.showLookup = false;
                        }
                        // if(this.isProgramFromIntCountry){
                        //     this.showLookup = true;
                        // }
                        if(COUNTRIES_FOR_DISPLAY_DEALER_LOOKUP.includes(this.currentCountry)){
                            this.showLookup = true;
                        }
                        break;
                    }
                }
            }
            this.template.querySelector("c-gc_-c-p-c_-new-order-table").changeProgram(this.programId, this.isCatDealerSplit);
            this.loadDataTable = true;
        }

        this.getCountryInformation(); //Country Information requires additional Apex call
    }

    getCountryInformation() {
        const tokenData = {currentCountry: this.currentCountry};
        getsignedEncryption({
        token: btoa(JSON.stringify(tokenData))
        }).then((result)=>{
            getCountryInfo({token : result})
            .then(results => {
                //this.currentCurrency = results[0].CurrencyIsoCode;
                this.currentLanguages = results[0].GP_Available_Language_Codes__c;
                this.currentCountryCode = results[0].Country_Code__c;
                if (this.currentLanguages !== '' && this.currentLanguages !== null) {
                    this.languageOptions = this.currentLanguages.split(";");
                } else {
                    this.languageOptions = [];
                }
                this.fieldValueCurrency = this.currentCurrency;
                this.fieldValueCountry = this.currentCountryCode;
            })
            .catch(error => {
                this.errors = error;
            });

        }).catch(error =>{
            this.errors = error;
        })
    }

    // async getAvailableLanguages() {
        
    //     for (let y = 0; y < this.languageOptions.length; y++) {
    //         const tokenData ={langCode: this.languageOptions[y]};
    //        await getsignedEncryption({
    //         token:  btoa(JSON.stringify(tokenData))
    //         }).then((result)=>{
    //              getLanguageString({ token : result})
    //             .then(langString => {
    //                 console.log('[langString] => ' + JSON.stringify(langString));
    //                 this.languageOptionsFormat = [...this.languageOptionsFormat, {
    //                     value: this.languageOptions[y],
    //                     label: langString
    //                 }];
    //                 if (langString === GP_English && this.isManualModalOpen && !this.isManualEditModalOpen) {
    //                     this.fieldValueLanguage = this.languageOptionsFormat[y].value;
    //                     this.selectedLabel = this.languageOptionsFormat[y].label;
    //                 } else if (this.fieldValueLanguage !== GP_English && y === 0 && this.isManualModalOpen && !this.isManualEditModalOpen) {
    //                     this.fieldValueLanguage = this.languageOptionsFormat[y].value;
    //                     this.selectedLabel = this.languageOptionsFormat[y].label;
    //                 }
    //                 if (this.isManualEditModalOpen) {
    //                     if (this.currentLabelLanguage === langString) {
    //                         this.fieldValueLanguage = this.languageOptions[y];
    //                         this.selectedLabel = langString;
    //                     }
    //                 }
    //             })
    //             .catch(error => {
    //                 this.errors = error;                    
    //                 console.log('Language Error on 742 => ' + JSON.stringify(error.message));
    //                 console.log('Language Error on 743 => ' + JSON.stringify(error));
    //             });

    //         }).catch(error =>{
    //                 this.errors = error;
    //                 console.log('Language Error on 748 => ' + JSON.stringify(error.message));
    //                 console.log('Language Error on 749 => ' + JSON.stringify(error));
    //         })
            
    //     }
    // }

    get getLookupFilter() {
        return this.currentCountry == "US" ? this.lookupFilter.concat(' AND Source__c like \'%US_CFSC_OU%\'') : (this.currentCountry == "CA" ? this.lookupFilter.concat(' AND Source__c like \'%CA_CFSL_OU%\'') : '')
    }

    //to get contactnumber and email and contact Id 
    getPhoneFlag(event) {
        this.isMobileNumSet = event.detail.phoneFlagValue;
        this.contactNumber = event.detail.mobileNumber;
        this.contactId = event.detail.contactId;
        this.mobileCode = event.detail.mobileCode;
        this.contactEmail = event.detail.contactEmail;
    }

    get availableLanguages() {
        return this.languageOptionsFormat;
    }
    //this value will be shown as selected value of combobox item
    get selectedValue() {
        return this.chosenValue;
    }

    get getCurrentCountry() {
        return this.currentCountry;
    }

    get getCurrentCurrency() {
        return this.currentCurrency;
    }

    handleChange(event) {
        // Get the string of the "value" attribute on the selected option
        this.value = event.detail.value;
    }

    //Modal Functionality
    //Open Model
    enterManually() {
        this.isManualModalOpen = true;
        this.dealerInputValue = '';
        this.thereIsDealerSelected = false;
        this.getCountryInformation();
        // this.getAvailableLanguages();
    }
    //Change Label Display on user input + Validation
    handleLanguageField(event) {
        this.fieldValueLanguage = event.target.value;
        this.selectedLabel = event.target.options.find(opt => opt.value === event.detail.value).label;
    }
    handleFieldChanges(event) {

        var itemName = event.target.name;
        var itemvalue = event.target.value;
       if (itemvalue != "undefined") {
            if (itemName == gc_CPC_OrderField_companyName) {
                this.fieldVariantCompany = "";
                this.fieldValueCompany = itemvalue;
            } else if (itemName == gc_CPC_OrderField_firstName) {
                this.fieldVariantFirstName = "";
                this.fieldValueFirstName = itemvalue;
            } else if (itemName == gc_CPC_OrderField_lastName) {
                this.fieldVariantLastName = "";
                this.fieldValueLastName = itemvalue;
            } else if (itemName == gc_CPC_OrderField_email) {
                this.fieldVariantEmail = "";
                this.fieldValueEmail = itemvalue;
            } else if (itemName == gc_CPC_OrderField_language) {
                this.fieldVariantLanguage = "";
                this.fieldValueLanguage = itemvalue; // 'en_US';
            } else if (itemName == gc_CPC_OrderField_country) {
                this.fieldVariantCountry = "";
                this.fieldValueCountry = itemvalue;
            } else if (itemName == gc_CPC_OrderField_amountIssued) {
                this.fieldVariantAmountIssued = "";
                this.fieldValueAmountIssued = itemvalue;
                this.template.querySelectorAll('.amount').forEach(element => {
                    if (element.name == gc_CPC_OrderField_amountIssued) {
                        if (event.detail.value <= 0) {
                            element.setCustomValidity(gc_CPC_AmountError);
                        } else {

                            element.setCustomValidity("");
                        }
                        element.reportValidity();
                    }
                });
            }else if (itemName == gc_CPC_DealerRespField_amountIssued) {
                this.fieldVariantDealerSplit = "";
                this.fieldValueDealerResp = itemvalue;
                //Update Sum
                if(this.fieldValueDealerResp != '' && this.fieldValueDealerResp != null){
                    if(this.fieldValueCatResp != '' && this.fieldValueCatResp != null){
                        this.fieldValueAmountIssued = parseFloat(this.fieldValueDealerResp) + parseFloat(this.fieldValueCatResp);
                        this.fieldVariantAmountIssued = "";

                        //Validate
                        if (this.fieldValueAmountIssued <= 0) {
                            this.splitAmountIssuedError = true;
                        } else {
                            this.splitAmountIssuedError = false;
                        }
                    } else {
                        this.fieldValueAmountIssued = this.fieldValueDealerResp;
                        this.fieldVariantAmountIssued = "";
                    }
                }
                /*//Validate
                this.template.querySelectorAll('.amount').forEach(element => {
                    if (element.name == gc_CPC_DealerRespField_amountIssued) {
                        if (event.detail.value <= 0) {
                            element.setCustomValidity(gc_CPC_AmountError);//Invalid Amount. Only numbers greater than zero allowed
                        } else {

                            element.setCustomValidity("");
                        }
                        element.reportValidity();
                    }
                });*/
            }else if (itemName == gc_CPC_CatRespField_amountIssued) {
                this.fieldVariantCatSplit = "";
                this.fieldValueCatResp = itemvalue;
                 //Update Sum
                 if(this.fieldValueCatResp != '' && this.fieldValueCatResp != null){
                    if(this.fieldValueDealerResp != '' && this.fieldValueDealerResp != null){
                        this.fieldValueAmountIssued = parseInt(this.fieldValueDealerResp) + parseInt(this.fieldValueCatResp);
                        this.fieldVariantAmountIssued = "";

                        //Validate
                        //Validate
                        if (this.fieldValueAmountIssued <= 0) {
                            this.splitAmountIssuedError = true;
                        } else {
                            this.splitAmountIssuedError = false;
                        }
                    } else {
                        this.fieldValueAmountIssued = this.fieldValueCatResp;
                        this.fieldVariantAmountIssued = "";
                    }
                }
                /*//Validate
                this.template.querySelectorAll('.amount').forEach(element => {
                    if (element.name == gc_CPC_CatRespField_amountIssued) {
                        if (event.detail.value <= 0) {
                            element.setCustomValidity(gc_CPC_AmountError);
                        } else {

                            element.setCustomValidity("");
                        }
                        element.reportValidity();
                    }
                });*/
            } else if (itemName == gc_CPC_OrderField_expDate) {
                this.fieldVariantEndDate = "";
                this.fieldValueEndDate = itemvalue;
            } else if (itemName == gc_CPC_OrderField_dealerName) {
                this.fieldVariantDealerName = "";
                this.fieldValueDealerName = itemvalue;
            } else if (itemName == gc_CPC_OrderField_dealerCode) {
                this.fieldVariantDealerCode = "";
                this.fieldValueDealerCode = itemvalue;
            } else if (itemName == gc_CPC_OrderField_dealerSalesRep) {
                this.fieldVariantDealerSales = "";
                this.fieldValueDealerSales = itemvalue;
            } else if (itemName == gc_CPC_OrderField_branch) {
                this.fieldVariantBranch = "";
                this.fieldValueBranch = itemvalue;
            } else if (itemName == gc_CPC_Product_Group) {
                this.fieldVariantProductGroup = "";
                this.fieldValueProductGroup = itemvalue;
            } else if (itemName == gc_CPC_Reference_Label_Field) {
                this.fieldVariantReference = "";
                this.fieldValueReference = itemvalue;
            } else if (itemName == gc_CPC_OrderFieldCreate_phoneNumber2) {
                this.fieldVariantPhone2 = "";
                this.fieldValuePhone2 = itemvalue;
            } else if (itemName == gc_CPC_OrderField_model) {
                this.fieldVariantModel = "";
                this.fieldValueModel = itemvalue;
            } else if (itemName == gc_CPC_OrderField_serialNumber) {
                this.fieldVariantSerial = "";
                this.fieldValueSerial = itemvalue;
            } else if (itemName == gc_CPC_OrderField_phoneNumber) {
                this.fieldVariantPhone = "";
                this.fieldValuePhone = itemvalue;
            } else if (itemName == gc_CPC_OrderField_streetAddress) {
                this.fieldVariantStreet = "";
                this.fieldValueStreet = itemvalue;
            } else if (itemName == gc_CPC_OrderField_city) {
                this.fieldVariantCity = "";
                this.fieldValueCity = itemvalue;
            } else if (itemName == gc_CPC_OrderField_stateProvince) {
                this.fieldVariantState = "";
                this.fieldValueState = itemvalue;
            } else if (itemName == gc_CPC_OrderField_zipPostalCode) {
                this.fieldVariantZip = "";
                this.fieldValueZip = itemvalue;
            } else if (itemName == gc_CPC_OrderField_programName) {
                this.fieldVariantProg = "";
                this.fieldValueProg = itemvalue;
            } else if (itemName == gc_CPC_OrderFieldCreate_Currency) {
                this.fieldVariantProg = "";
                this.fieldValueProg = itemvalue;
            }
            //VAN Field Change handle 
            
            else if(itemName == Split_Party_1_Issued_Amts){
                this.fieldValueSplitParty1IssuedAmts =itemvalue;
                this.fieldVariantSplitParty1IssuedAmts = "";
                this.template.querySelectorAll('.sp1issuedamount').forEach(element => {
                    if (element.name == gc_CPC_OrderField_amountIssued) {
                        if (event.detail.value <= 0) {
                            element.setCustomValidity(gc_CPC_AmountError);
                        } else {

                            element.setCustomValidity("");
                        }
                        element.reportValidity();
                    }
                });
            }else if(itemName == Split_Party_2_Issued_Amts){
                this.fieldValueSplitParty2IssuedAmts =itemvalue;
                this.fieldVariantSplitParty2IssuedAmts = "";
                this.template.querySelectorAll('.sp2issuedamount').forEach(element => {
                    if (element.name == gc_CPC_OrderField_amountIssued) {
                        if (event.detail.value <= 0) {
                            element.setCustomValidity(gc_CPC_AmountError);
                        } else {

                            element.setCustomValidity("");
                        }
                        element.reportValidity();
                    }
                });
            }
            else if(itemName == Dealer_Eligible_Invoice_Date){
                this.fieldValueDealerEligibleInvoiceDate = itemvalue;
                this.fieldVariantDealerEligibleInvoiceDate = "";
            }else if(itemName == Dealer_Eligible_Invoice_Number){
                this.fieldValueDealerEligibleInvoiceNumber = itemvalue;
                this.fieldVariantSplitParty1IssuedAmts = "";
            }else if(itemName == Customer_Number){
                this.fieldValueCustomerNumber = itemvalue;
                this.fieldVariantCustomerNumber = "";
            }else if(itemName == Account_Rep){
                this.fieldValueAccountRep = itemvalue;
                this.fieldVariantCustomerNumber = "";
            }else if(itemName == Cell_phone){
                this.fieldValueCellphone = itemvalue;
                this.fieldVariantCellphone = "";
            }else if(itemName == gc_CPC_OrderFieldBusinessEntity){
                this.fieldValueBusinessEntity = itemvalue;
                this.fieldVariantBusinessEntity =  ""
            }

        }
    }
    // Save on Edit 
    handleOrderupdated() {
        this.trackSpinner = true;
        const amountIssuedValid = !this.splitAmountIssuedError;
        const allInputValid = [
            ...this.template.querySelectorAll("lightning-input")
        ].reduce((validSoFar, inputCmp) => {
            inputCmp.reportValidity();
            return validSoFar && inputCmp.checkValidity();
        }, true);

        const allComboboxValid = [
            ...this.template.querySelectorAll("lightning-combobox")
        ].reduce((validSoFar, inputCmp) => {
            inputCmp.reportValidity();
            return validSoFar && inputCmp.checkValidity();
        }, true);
        const mobileCheckUpate = this.template.querySelector("c-gc_-c-p-c_-generic-cell-phone");
        mobileCheckUpate?.checkValiditiyForMobile();
        if (amountIssuedValid && allInputValid && allComboboxValid && mobileCheckUpate?.allComboboxValid && mobileCheckUpate?.allTextInputValid) {
            let recordInputToUpdate = [];
            try{
                var matchtempPhone = this.getValue(this.fieldValuePhone2).match(/^(1|)?(\d{3})(\d{3})(\d{4})$/);
                if (matchtempPhone) {
                    var intlCodematchtempPhone = (matchtempPhone[1] ? '+1 ' : '');
                    matchtempPhone =  [intlCodematchtempPhone, '(', matchtempPhone[2], ') ', matchtempPhone[3], '-', matchtempPhone[4]].join('');
                } else{
                    matchtempPhone = this.getValue(this.fieldValuePhone2);
                }
                
                let dealerEligibleInvoiceDateValue =null
                if(this.fieldValueDealerEligibleInvoiceDate === null || this.fieldValueDealerEligibleInvoiceDate=== undefined || this.fieldValueDealerEligibleInvoiceDate ===''){
                  dealerEligibleInvoiceDateValue =null;
                }else{
                   dealerEligibleInvoiceDateValue = this.getValue(this.fieldValueDealerEligibleInvoiceDate) 
                }
                let tempOrder ={
                    Id: this.recId,
                    Name: this.getValue(this.fieldValueCompany),
                    Order_status__c: 'New',
                    Company_Name__c: this.getValue(this.fieldValueCompany),
                    First_Name__c: this.getValue(this.fieldValueFirstName),
                    Last_Name__c: this.getValue(this.fieldValueLastName),
                    Email__c: this.getValue(this.fieldValueEmail),
                    Mobile_Country_Code__c: this.getValue(this.mobileCode),
                    Phone_Number__c: this.getValue(this.contactNumber),
                    CAT_Responsibility__c: this.getValue(this.fieldValueCatResp),
                    Dealer_Responsibility__c: this.getValue(this.fieldValueDealerResp),
                    AmountIssued__c: this.getValue(this.fieldValueAmountIssued),
                    Certificate_Total__c: this.getValue(this.fieldValueAmountIssued),
                    Expiration_Date__c: this.getValue(this.fieldValueEndDate),
                    Dealer__c: this.getValue(this.fieldValueDealerName),
                    Dealer_Code__c: this.getValue(this.fieldValueDealerCode),
                    //Branch__c: this.getValue(this.fieldValueBranch),
                    //Dealer_Sales_Rep__c: this.getValue(this.fieldValueDealerSales),
                    Model__c: this.getValue(this.fieldValueModel),
                    Serial_Number__c: this.getValue(this.fieldValueSerial),
                    Product_Group__c: this.getValue(this.fieldValueProductGroup),
                    Reference__c: this.getValue(this.fieldValueReference),
                    StreetAddress__c: this.getValue(this.fieldValueStreet),
                    City__c: this.getValue(this.fieldValueCity),
                    State_Province__c: this.getValue(this.fieldValueState),
                    Zip_Postal_Code__c: this.getValue(this.fieldValueZip),
                    Country__c: this.getValue(this.currentCountry),
                    CurrencyIsoCode: this.getValue(this.currentCurrency),
                    // Program__c: this.getValue(this.programId),
                    PhoneNumber2__c: matchtempPhone,
                    Selected_Language__c: JSON.stringify(this.fieldValueLanguage).replace(/\"/g, ""),
                    Primary_Language__c: this.getValue(this.selectedLabel),
                    Split_Party_1_Issued_Amts__c : this.getValue(this.fieldValueSplitParty1IssuedAmts),
                    Split_Party_2_Issued_Amts__c : this.getValue(this.fieldValueSplitParty2IssuedAmts),
                    Dealer_Eligible_Invoice_Date__c : dealerEligibleInvoiceDateValue,
                    Dealer_Eligible_Invoice_Number__c : this.getValue(this.fieldValueDealerEligibleInvoiceNumber),
                    RR_CCID__c : this.getValue(this.fieldValueCustomerNumber),
                    Dealer_Sales_Rep__c : this.getValue(this.fieldValueAccountRep),
                    // Phone_Number__c : this.getValue(this.fieldValueCellphone)
                };

                if(this.isProgramFromIntCountry){
                    tempOrder['Business_Entity__c'] =this.getValue(this.fieldValueBusinessEntity);
                    tempOrder['Cat_Credit_Program_ID__c'] = this.getValue(this.programId);
                }else{
                    tempOrder['Program__c'] = this.getValue(this.programId);  
                }
                recordInputToUpdate.push(tempOrder);   
            } catch(e){
                
            }

            const tokenData ={
                record: recordInputToUpdate, 
                action: 'Update'
            };

            /*getsignedEncryption({
                token: btoa(JSON.stringify(tokenData))
            }).then((result)=>{*/
                saveSingleRecord({token : JSON.stringify(tokenData)})
                .then(() => {
                    this.trackSpinner = false;
                    this.closeModal();
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: gc_CPC_SuccessTitle,
                            message: gc_CPC_SuccessMessage,
                            variant: 'success',
                        }),
                    );
                    this.template.querySelector("c-gc_-c-p-c_-new-order-table").changeProgram(this.programId, this.isCatDealerSplit);
                })
                .catch(error => {
                    this.trackSpinner = false;
                    this.error = error;
                });
            /*}).catch(error =>{
                this.trackSpinner = false;
                this.error = error;
            });*/

            
        } else {
            this.trackSpinner = false;
            this.showErrorNotification(gc_CPC_RequiredFieldsSave, '', 'error');
        }
        //this.isManualEditModalOpen = false;
    }
    popMobValues(event) {
        this.fieldValuePhone = event.detail.mobileNumber;
        this.fieldcountrycode = event.detail.mobileCode;
    }

    getValue(field){
        return (field) ? field : '';
    }

    @wire(metaDealerRecordId)
        wiredDealerRecordId({ error, data }){
            if(data){
                this.dealerRecTypeId = data;
                error = undefined;
            }else if(error){
                this.dealerRecTypeId = undefined;
            }
        }

    //Save Button
    handleOrderCreated() {
        this.trackSpinner = true;
        const amountIssuedValid = !this.splitAmountIssuedError;
        const allInputValid = [
            ...this.template.querySelectorAll("lightning-input")
        ].reduce((validSoFar, inputCmp) => {
            inputCmp.reportValidity();
            return validSoFar && inputCmp.checkValidity();
        }, true);

        const allComboboxValid = [
            ...this.template.querySelectorAll("lightning-combobox")
        ].reduce((validSoFar, inputCmp) => {
            inputCmp.reportValidity();
            return validSoFar && inputCmp.checkValidity();
        }, true);
        const mobileCheck = this.template.querySelector("c-gc_-c-p-c_-generic-cell-phone");
        mobileCheck?.checkValiditiyForMobile();

        if (amountIssuedValid && allInputValid && allComboboxValid && mobileCheck?.allComboboxValid && mobileCheck?.allTextInputValid) {
            let recordInputToCreate = [];
            try{
                var matchtempPhone = this.getValue(this.fieldValuePhone2).match(/^(1|)?(\d{3})(\d{3})(\d{4})$/);
                if (matchtempPhone) {
                    var intlCodematchtempPhone = (matchtempPhone[1] ? '+1 ' : '');
                    matchtempPhone =  [intlCodematchtempPhone, '(', matchtempPhone[2], ') ', matchtempPhone[3], '-', matchtempPhone[4]].join('');
                } else{
                    matchtempPhone = this.getValue(this.fieldValuePhone2);
                }
                let dealerEligibleInvoiceDateValue =null
                if(this.fieldValueDealerEligibleInvoiceDate === null || this.fieldValueDealerEligibleInvoiceDate=== undefined || this.fieldValueDealerEligibleInvoiceDate ===''){
                  dealerEligibleInvoiceDateValue =null;
                }else{
                   dealerEligibleInvoiceDateValue = this.getValue(this.fieldValueDealerEligibleInvoiceDate) 
                }
                 let tempOrder = {
                    Name: this.getValue(this.fieldValueCompany),
                    RecordTypeId: this.dealerRecTypeId,
                    Order_status__c: 'New',
                    Company_Name__c: this.getValue(this.fieldValueCompany),
                    First_Name__c: this.getValue(this.fieldValueFirstName),
                    Last_Name__c: this.getValue(this.fieldValueLastName),
                    Email__c: this.getValue(this.fieldValueEmail),
                    Mobile_Country_Code__c: this.getValue(this.mobileCode),
                    Phone_Number__c: this.getValue(this.contactNumber),
                    CAT_Responsibility__c: this.getValue(this.fieldValueCatResp),
                    Dealer_Responsibility__c: this.getValue(this.fieldValueDealerResp),
                    AmountIssued__c: this.getValue(this.fieldValueAmountIssued),
                    Certificate_Total__c: this.getValue(this.fieldValueAmountIssued),
                    Expiration_Date__c: this.getValue(this.fieldValueEndDate),
                    Dealer__c: this.getValue(this.fieldValueDealerName),
                    Dealer_Code__c: this.getValue(this.fieldValueDealerCode),
                    //Branch__c: this.getValue(this.fieldValueBranch),
                    //Dealer_Sales_Rep__c: this.getValue(this.fieldValueDealerSales),
                    Model__c: this.getValue(this.fieldValueModel),
                    Serial_Number__c: this.getValue(this.fieldValueSerial),
                    Product_Group__c: this.getValue(this.fieldValueProductGroup),
                    Reference__c: this.getValue(this.fieldValueReference),
                    StreetAddress__c: this.getValue(this.fieldValueStreet),
                    City__c: this.getValue(this.fieldValueCity),
                    State_Province__c: this.getValue(this.fieldValueState),
                    Zip_Postal_Code__c: this.getValue(this.fieldValueZip),
                    Country__c: this.getValue(this.currentCountry),
                    CurrencyIsoCode: this.getValue(this.currentCurrency),
                    // Program__c: this.getValue(this.programId),
                    PhoneNumber2__c: matchtempPhone,
                    Selected_Language__c: JSON.stringify(this.fieldValueLanguage).replace(/\"/g, ""),
                    Primary_Language__c: this.getValue(this.selectedLabel),
                    Split_Party_1_Issued_Amts__c : this.getValue(this.fieldValueSplitParty1IssuedAmts),
                    Split_Party_2_Issued_Amts__c : this.getValue(this.fieldValueSplitParty2IssuedAmts),
                    Dealer_Eligible_Invoice_Date__c : dealerEligibleInvoiceDateValue,
                    Dealer_Eligible_Invoice_Number__c : this.getValue(this.fieldValueDealerEligibleInvoiceNumber),
                    RR_CCID__c : this.getValue(this.fieldValueCustomerNumber),
                    Dealer_Sales_Rep__c : this.getValue(this.fieldValueAccountRep),
                    // Phone_Number__c : this.getValue(this.fieldValueCellphone)
                };

                if(this.isProgramFromIntCountry){
                    tempOrder['Business_Entity__c'] =this.getValue(this.fieldValueBusinessEntity);
                    tempOrder['Cat_Credit_Program_ID__c'] = this.getValue(this.programId);
                }else{
                    tempOrder['Program__c'] = this.getValue(this.programId);  
                }
                recordInputToCreate.push(tempOrder);   

             } catch(e){
                
             }
            
            const tokenData ={
                record: recordInputToCreate, 
                action: 'Create'
            };
            /*getsignedEncryption({
                token: btoa(JSON.stringify(tokenData))
            }).then((result)=>{*/
                saveSingleRecord({token : JSON.stringify(tokenData)})
                .then(result => {
                    //this.newRecordId = result.id;
                    this.trackSpinner = false;
                    this.closeModal();
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: gc_CPC_SuccessTitle,
                            message: gc_CPC_SuccessMessage,
                            variant: 'success',
                        }),
                    );
                    this.template.querySelector("c-gc_-c-p-c_-new-order-table").changeProgram(this.programId, this.isCatDealerSplit);
                })
                .catch(error => {
                    this.trackSpinner = false;
                    this.error = error;
                });
            /*}).catch(error => {
                    this.trackSpinner = false;
                    this.error = error;
            });*/
            
        } else {
            this.trackSpinner = false;
            this.showErrorNotification(gc_CPC_RequiredFieldsSave, '', 'error');
        }
    }
    // Toast message on error 

    showErrorNotification(title, message, variant) {
        this.trackSpinner = false;
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(evt);
    }

    //Exit Modal method
    closeModal() {
        //reseting field values
        this.fieldValueCompany = '';
        this.fieldValueFirstName = '';
        this.fieldValueLastName = '';
        this.fieldValueEmail = '';
        this.fieldValueLanguage = '';
        this.selectedLabel = '';
        this.fieldValueCountry = '';
        this.fieldValueAmountIssued = '';
        this.fieldValueCatResp= '';
        this.fieldValueDealerResp ='';
        this.fieldValueEndDate = '';
        this.fieldValueDealerName = '';
        this.fieldValueDealerCode = '';
        this.fieldValueDealerSales = '';
        this.fieldValueBranch = '';
        this.fieldValueProductGroup = '';
        this.fieldValueReference = '';
        this.fieldValueModel = '';
        this.fieldValueSerial = '';
        this.fieldValuePhone = '';
        this.fieldValuePhone2 = '';
        this.fieldValueStreet = '';
        this.fieldValueCity = '';
        this.fieldValueState = '';
        this.fieldValueZip = '';
        this.fieldValueProg = '';
        this.fieldcountrycode = '';
        this.selectedName = '';
        this.isValueSelected = false;
        this.languageOptionsFormat = [];
        this.selectedDealerData = {};
        this.thereIsDealerSelected = false;
        this.disableDealerCodeField = false;

        //reseting label variants
        this.fieldVariantCompany = "label-hidden";
        this.fieldVariantFirstName = "label-hidden";
        this.fieldVariantLastName = "label-hidden";
        this.fieldVariantEmail = "label-hidden";
        this.fieldVariantLanguage = "label-hidden";
        this.fieldVariantCountry = "label-hidden";
        this.fieldVariantAmountIssued = "label-hidden";
        this.fieldVariantCatSplit = "label-hidden";
        this.fieldVariantDealerSplit = "label-hidden";
        this.fieldVariantStartDate = "label-hidden";
        this.fieldVariantEndDate = "label-hidden";
        this.fieldVariantDealerName = "label-hidden";
        this.fieldVariantDealerCode = "label-hidden";
        this.fieldVariantDealerSales = "label-hidden";
        this.fieldVariantBranch = "label-hidden";
        this.fieldVariantProductGroup = "label-hidden";
        this.fieldVariantReference = "label-hidden";
        this.fieldVariantPhone2 = "label-hidden";
        this.fieldVariantModel = "label-hidden";
        this.fieldVariantSerial = "label-hidden";
        this.fieldVariantAmountPer = "label-hidden";
        this.fieldVariantPhone = "label-hidden";
        this.fieldVariantStreet = "label-hidden";
        this.fieldVariantCity = "label-hidden";
        this.fieldVariantState = "label-hidden";
        this.fieldVariantZip = "label-hidden";
        this.fieldVariantProg = "label-hidden";
        //reseting page view values

        // VAN Field value Reset and set variant
        this.fieldValueSplitParty1IssuedAmts ="";
        this.fieldValueSplitParty2IssuedAmts ="";
        this.fieldValueDealerEligibleInvoiceDate ="";
        this.fieldValueDealerEligibleInvoiceNumber ="";
        this.fieldValueCustomerNumber ="";
        this.fieldValueAccountRep ="";
        this.fieldValueCellphone ="";
        this.fieldVariantSplitParty1IssuedAmts = "label-hidden";
        this.fieldVariantSplitParty2IssuedAmts = "label-hidden";
        this.fieldVariantDealerEligibleInvoiceDate = "label-hidden";
        this.fieldVariantDealerEligibleInvoiceNumber = "label-hidden";
        this.fieldVariantCustomerNumber = "label-hidden";
        this.fieldVariantAccountRep = "label-hidden";
        this.fieldVariantCellphone = "label-hidden";

        this.isManualModalOpen = false;
        this.isManualEditModalOpen = false;


    }
    redirectToFileUpload(event) {
        var NewPageURL = gc_CPC_FileUploadURL;
        var progID = this.programId;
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
        /*
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                recordId: this.programId,
                url: window.location.origin + gc_CPC_FileUploadURL + this.programId
            }
        });*/
    }

    get stateProvince_placeholder() {
        if(this.isProgramFromIntCountry){
            return "".concat(gc_CPC_OrderField_stateProvince);   
        }
        return "* ".concat(gc_CPC_OrderField_stateProvince);
    }
    get companyName_placeholder() {
        return "* ".concat(gc_CPC_OrderField_companyName);
    }
    get firstName_placeholder() {
        return "* ".concat(gc_CPC_OrderField_firstName);
    }
    get lastName_placeholder() {
        return "* ".concat(gc_CPC_OrderField_lastName);
    }
    get email_placeholder() {
        return "* ".concat(gc_CPC_OrderField_email);
    }
    get amountIssued_placeholder() {
        if(!this.isCatDealerSplit){
            return "* ".concat(gc_CPC_OrderField_amountIssued);
        } else {
            return gc_CPC_OrderField_amountIssued;
        }
        
    }
    get catSplit_placeholder() {
        return "* ".concat(gc_CPC_CatRespField_amountIssued);
    }
    get dealerSplit_placeholder() {
        return "* ".concat(gc_CPC_DealerRespField_amountIssued);
    }
    get expDate_placeholder() {
        return "* ".concat(gc_CPC_OrderField_expDate);
    }

    handleAccountSelection(event) {
        this.fieldValueDealerName = event.detail;
    }
//Custom dealer lookup input
async handleLoadDealers(countryCode, searchText){
const tokenData ={
    programsCountryCodes: [countryCode], searchTerm: searchText
};
getsignedEncryption({
  token: btoa(JSON.stringify(tokenData)),
}).then((result)=>{
    getDealerNames({token : result}).then(dealers => {
    this.dealerComboboxOptions = [];
    this.dealerResultList = [];
    dealers.forEach(dealer => {
        var singleOption = {};
        singleOption['id'] = dealer.Id;
        singleOption['label'] = dealer.Name;
        singleOption['addInfo'] = dealer.Dealer_Code_del__c || '';

        if(!this.dealerComboboxOptions.includes(singleOption)){
        this.dealerComboboxOptions.push(singleOption);
        }

        if(!this.dealerResultList.includes(singleOption)){
        this.dealerResultList.push(singleOption);
        }
    });
    this.dealerResultList = Array.from(new Set(this.dealerResultList));
    });
}).catch(error=>{

});
}

async handleShowDealer(event) {
this.dealerInputValue = event.target.value;

if(this.dealerInputValue !== '') {
    this.showClearInputIcon = true;
} else {
    this.showClearInputIcon = false;
}

if(this.dealerInputValue.length >= 3) {
  await this.handleLoadDealers(this.fieldValueCountry, this.dealerInputValue);
  this.showDealersResult = true;
} else {
  this.showDealersResult = false;
}
}

handleReOpenDealerresults(event) {
if(this.dealerInputValue !== null && this.dealerInputValue !== '') {
    this.showDealersResult = true;
}
}

handleleave() {

let sddcheck = this.showDealersResult;

if (sddcheck) {
  this.showDealersResult = false;
}
}

handleSelectedDealers(event) {
var selectedDealer = event.currentTarget.dataset.id;
this.dealerResultList.forEach(dealer => {
  if(dealer.id === selectedDealer) {
    this.selectedDealerData = dealer;
    this.fieldValueDealerCode = this.selectedDealerData.addInfo || '';
    this.fieldValueDealerName = this.selectedDealerData.id || '';
    this.fieldVariantDealerCode = "";
    this.fieldVariantDealerName = "";

    if(this.fieldValueDealerCode === '') {
        this.disableDealerCodeField = false;
    } else{
        this.disableDealerCodeField = true;
    }

    this.showDealersResult = false;
    this.thereIsDealerSelected = true;
  }
});
}

handleResetDealerInput(event) {
this.dealerInputValue = "";
this.selectedDealerData = {};
this.fieldValueDealerCode = "";
this.fieldVariantDealerCode = "label-hidden";
this.disableDealerCodeField = false;
this.showDealersResult = false;
this.showClearInputIcon = false;
this.thereIsDealerSelected = false;
this.fieldValueDealerName = '';
}
}