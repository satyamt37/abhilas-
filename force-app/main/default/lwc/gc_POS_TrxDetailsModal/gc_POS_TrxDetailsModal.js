import { LightningElement, track, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getInvoiceType from "@salesforce/apex/GC_POS_TrxDetailsModalController.getInvoiceType";
import getTransactionDetail from "@salesforce/apex/GC_POS_TrxDetailsModalController.getTransactionDetail"; 
import getTransactionLetter from '@salesforce/apex/gc_POS_ProcessTransactionModalController.getTransactionLetter';
import getOrgInfo from '@salesforce/apex/gc_POS_ProcessTransactionModalController.getSandboxDetails'; // US - 45448
import getcountryData from '@salesforce/apex/GC_POS_TrxDetailsModalController.getcountryData';

//Kevin's Change
import getDealerDetail from "@salesforce/apex/GC_POS_TrxDetailsModalController.getDealerDetail";
/* *32612 */
import reAuthorizeAction from "@salesforce/apex/GC_POS_TrxDetailsModalController.reAuthorize";
import reCaptureReturnAction from "@salesforce/apex/GC_POS_TrxDetailsModalController.reCaptureReturn";
import captureAction from "@salesforce/apex/GC_POS_TrxDetailsModalController.capture";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
/**32612 */
//83902
import captureUpdateAction from "@salesforce/apex/GC_POS_TrxDetailsModalController.captureUpdate";

//32613
import processTrxReturnAction from '@salesforce/apex/GC_POS_TrxDetailsModalController.processTrxReturn';


/**us- 32611 starts*/
import voidTrx from "@salesforce/apex/gc_POS_TrxDetailsModalVoidController.voidTrx";
/**us-32611 ends*/

import POS_TransactionDetails  from "@salesforce/label/c.GC_POS_TransactionDetails"
import POS_Receipt  from "@salesforce/label/c.GC_POS_Receipt"
import POS_CorpAccount  from "@salesforce/label/c.GC_POS_CorpAcc"
import POS_Location  from "@salesforce/label/c.GC_POS_Location"
import POS_TransactionDate  from "@salesforce/label/c.GC_POS_TransactionDate"
import POS_AuthExpiration  from "@salesforce/label/c.GC_POS_AuthExpiration"
import POS_IndivAccount  from "@salesforce/label/c.GC_POS_IndivAccount"
import POS_SubAccount  from "@salesforce/label/c.GC_POS_SubAcc"
import POS_Amount  from "@salesforce/label/c.GC_POS_Amount"
import POS_InvoiceNumber  from "@salesforce/label/c.GC_POS_InvoiceNumber"
import POS_InvoiceType  from "@salesforce/label/c.GC_POS_InvoiceType"
import POS_DealerCustomerNumber  from "@salesforce/label/c.GC_POS_DealerCustomerNumber"
import POS_PONumber  from "@salesforce/label/c.GC_POS_PONumber"
import POS_CreatedBy  from "@salesforce/label/c.GC_POS_CreatedBy"
import POS_TransactionType  from "@salesforce/label/c.GC_POS_TransactionType"
import POS_Close  from "@salesforce/label/c.GC_POS_Close"
import POS_Capture  from "@salesforce/label/c.GC_POS_Capture"
import POS_ReCapture  from "@salesforce/label/c.GC_POS_Re_Capture"
import POS_ReAuthorize  from "@salesforce/label/c.GC_POS_Re_Authorize"
import POS_Clone  from "@salesforce/label/c.GC_POS_Clone"
import POS_Return  from "@salesforce/label/c.GC_POS_Return"
import POS_Void  from "@salesforce/label/c.GC_POS_Void"
//43173 Kevin
import GC_POS_Print  from "@salesforce/label/c.GC_POS_Print"	
import GC_POS_email  from "@salesforce/label/c.GC_POS_email"
import Envelope_Icon from "@salesforce/resourceUrl/POS_Envelope_Icon";
import Print_Icon from "@salesforce/resourceUrl/POS_Printer_Icon";	
//end 43173

/**32612 Custom Labels */
import GBL_FileUpload_Failed  from "@salesforce/label/c.GBL_FileUpload_Failed";
/**32612 Labels end */

/**32613 Trasnaction Return Labels */
import GC_CA_OriginalAmount  from "@salesforce/label/c.GC_CA_OriginalAmount";
import GC_POS_Original_Invoice_Number  from "@salesforce/label/c.GC_POS_Original_Invoice_Number";
import GC_POS_Credit_Invoice_Amount  from "@salesforce/label/c.GC_POS_Credit_Invoice_Amount";
import CPC_POS_CreditInvoiceNumber  from "@salesforce/label/c.CPC_POS_CreditInvoiceNumber";
import GC_POS_Eligible_for_Return  from "@salesforce/label/c.GC_POS_Eligible_for_Return";
import GC_POS_Return_Amount_Error  from "@salesforce/label/c.GC_POS_Return_Amount_Error";
import CPC_POS_RequierdFieldMsg  from "@salesforce/label/c.CPC_POS_RequierdFieldMsg";
import GP_Unable_to_process  from "@salesforce/label/c.GP_Unable_to_process";
import GC_POS_Submit_Return from "@salesforce/label/c.GC_POS_Submit_Return";
import GC_POS_Process_Return from "@salesforce/label/c.GC_POS_Process_Return";
import GC_POS_Invalid_Credit_Invoice_Amount from "@salesforce/label/c.GC_POS_Invalid_Credit_Invoice_Amount";
import GC_POS_InvalidIncrementError from "@salesforce/label/c.GC_POS_InvalidIncrementError";//US-91107 
import TIME_ZONE from '@salesforce/i18n/timeZone';
import LOCALE from '@salesforce/i18n/locale'
//import Longitude from '@salesforce/schema/Asset.Longitude';
/**32613 Changes Ends */

/* START: Added for 47294 */
import POS_RequiredField from "@salesforce/label/c.GC_POS_RequiredField";
import gc_CPC_POS_UnableToVoid from "@salesforce/label/c.gc_CPC_POS_UnableToVoid";
/* END: Added for 47294 */
export default class Gc_POS_TrxDetailsModal extends NavigationMixin(LightningElement)  {
    labels = {
        POS_TransactionDetails,
        POS_Receipt,
        POS_CorpAccount,
        POS_Location,
        POS_TransactionDate,
        POS_AuthExpiration,
        POS_IndivAccount,
        POS_SubAccount,
        POS_Amount,
        POS_InvoiceNumber,
        POS_InvoiceType,
        POS_DealerCustomerNumber,
        POS_PONumber,
        POS_CreatedBy,
        POS_TransactionType,
        POS_Close,
        POS_Capture,
        POS_ReCapture,
        POS_ReAuthorize,
        POS_Clone,
        POS_Return,
        POS_Void,
        GC_POS_Print,
        GC_POS_email,
        GBL_FileUpload_Failed,//32612

        /**32613 adding custom labels to labels object to show them in MCF UI */
        GC_CA_OriginalAmount,
        GC_POS_Original_Invoice_Number,
        GC_POS_Credit_Invoice_Amount,
        CPC_POS_CreditInvoiceNumber,
        GC_POS_Eligible_for_Return,
        GC_POS_Return_Amount_Error,
        CPC_POS_RequierdFieldMsg,
        GP_Unable_to_process,
        GC_POS_Submit_Return,
        GC_POS_Process_Return,
        GC_POS_Invalid_Credit_Invoice_Amount,
        GC_POS_InvalidIncrementError,////US-91107
        /**32613 Changes Ends*/
        /* START: Added for 47294 */
        POS_RequiredField,
        /* END: Added for 47294 */
        gc_CPC_POS_UnableToVoid,
    
    }

    imagesIcon = {
        Envelope_Icon,
        Print_Icon
      };
    @track btnShow = 'slds-var-m-left_x-small slds-float_right';
    @track btnHide = 'btnHide';
    @track amountFieldStyle = 'slds-input slds-p-left_none inputStyle'
    @track isoBoxStyle = 'isoCodeBoxHide';

    @track transactionDetails = [];
    @track corpAccount;
    @track location;
    @track transactionDate;
    @track authExpiration;
    @track indivAccount;
    @track subAccount;
    @track createdBy;
    @track transactionType;
    @track transactionStatus;
    @track batchStatus;
    @track transactionId = '';
    @track loaded = false;
    @track error = '';

    @track valAmount = '';
    @track valInvoiceNumber = '';
    @track valInvoiceType = '';
    @track valDealerCustomerNumber = '';
    @track valPoNumber = '';
    /**32612 - Stores the default values when trx details loaded initially and before user modifies the data. */
    @track defaultValAmount = '';
    @track defaultValInvoiceNumber = '';
    @track defaultValInvoiceType = '';
    @track defaultValDealerCustomerNumber = '';
    @track defaultValPoNumber = '';
    /**32612 Changes ends */
    @track valFinancingOffer = '';
    @track valCurrencyCode = '';

    @track requiredFlagA = false;
    @track requiredFlagIN = false;
    @track requiredFlagDCN = false;
    @track requiredFlagPON = false;
    @track requiredFlagTT = false;
    @track isEditable = false;
    @track isReceiptHide = false;

    @track showAuthExpiration = false;
    @track showSubAccount = false;
    @track showOffer = false;

    @track btnCapture = this.btnHide;
    @track btnReCapture = this.btnHide;
    @track btnReAuthorize = this.btnHide;
    @track btnClone = this.btnHide;
    @track btnReturn = this.btnHide;
    @track btnVoid = this.btnHide;

    @track badgeStyle = this.btnHide;
    @track badgeIcon = '';
    @track badgeValue = '';
    @track badgeCapture = this.btnHide;
    @track badgeReCapture = this.btnHide;
    @track badgeReAuthorize = this.btnHide;
    @track badgeClone = this.btnHide;
    @track badgeReturn = this.btnHide;
    @track badgeVoid = this.btnHide;
    @track receiptdrpDwnFlag = false;

    @track invoiceTypeOptions = [];
    @api rowTransactionDetails = [];

     /**us-32611 starts*/
     @track processsTransactionModal=false;
     @track trxmodal=true;
     canceleventValue=false;
     nobanner=false;
    /** us- 32611 ends*/

    /**32613 Return Transaction Properties For UI Changes */
    isSubmitReturn = false;
    disableSubmitReturn = true;
    errorCreditInvoiceAmount = false;
    invalidCreditInvoiceAmount = false;
    invalidDecimalDigits = false; //US-86503 used this variable to hide return button if the decimal digits exceeds more than 2
    valCreditInvoiceAmount;
    valAmountSpent;
    valAmountSpentUnaltered; //Added for US 64723
    valCreditInvoiceNumber = '';
    requiredFlagCreditInvoiceAmount = false;
    requiredFlagCreditInvoiceNumber = false;
    // Kevin's Change 33628
    dealerLocationCode = '';
    posActions = [];
    posNewTransactionView1Enabled = false;
    /**32613 Changes Ends */
    isShowOriginalAmountLabel = false; //US-86503  used to show original Amount label 
    showAmountEligibleForReturn = true; //US 64723

    /**45080 Return Type Transaction */
    isRetunTypeTransactionEditable = false;
    isRetunTypeTransactionReadOnly = false;
    //45080 Changes ends.
    trxdetailid;//45075
    /**us - 45488 changes starts */
    @track isSandbox; 
    @track docId;
    /** us - 45488 ends */
    
    /**US - 85154 Starts */
    returnTrxDetailId='';
    returnTrxStatus='';
    returnPosTrxNumber='';
    /** US-85154 Ends */

    actionName='';
    trxDetailNumber;

    /**US- 98942 starts */
    sourceDB='';
    creditAmountReadOnly=false;
    /**US- 98942 Ends */

    /* START: Added for 47294 */
    validationErrMsg = this.labels.POS_RequiredField;
    /* END: Added for 47294 */

    isVoided = false;
    userTimeZone = TIME_ZONE;
    formattedTrxDate;
    connectedCallback(){
        this.getInvoiceTypePicklist();
        this.getTransactionDetails();
        this.getSandboxInfomethod(); // US - 45448
        this.getCountryDataMethod();
    }

    /* This is in use to get picklist value from Invoice_Type__c field from POS_Transaction__c object */
    getInvoiceTypePicklist() {
        getInvoiceType({}).then((result) => {
            this.invoiceTypeOptions = result;
        }).catch((error) => {
            this.error = error;
        }); 
    }

    
    /* This is in use to get record level data from POS_Transaction_Details__c object */
    getTransactionDetails(){
        getTransactionDetail({
            transactionDetailId: this.rowTransactionDetails.Id
        }). then(  (result) => {
            // console.log('result >>' + JSON.stringify(result));
            //console.log('result[0].Account__r.AccountNumber' + result[0].Account__c);
            let corpAccountNumber = result[0].Account__c != undefined? result[0].Account__r.AccountNumber:''; // US 43294
            let trxAccountNumber = result[0].Transacting_Account_Number__c;
            let subAccountNumber = result[0].Sub_Account_Number__c;
            //Kevin's Change 33628
            this.dealerLocationCode = result[0].Dealer_Location_Code__c;
            this.sourceDB=result[0].Source_Database__c;//US- 98942
            getDealerDetail({
                dealerLocCode: this.dealerLocationCode
            }).then((dealerResult) => {
                //console.log('In results: '+dealerResult);
                //Start: US 80637
                this.posActions = dealerResult[0].POS_Actions__c != undefined ? dealerResult[0].POS_Actions__c : ''; //dealerResult[0].POS_Actions__c;
                //End: US 80637
                this.posActions = this.posActions.split(';');
                //console.log('POS Actions: '+this.posActions);
                
                if(corpAccountNumber == null || corpAccountNumber == undefined) {
                    corpAccountNumber = '';
                }else if (corpAccountNumber.length >= 4) {
                    corpAccountNumber = ' (' + corpAccountNumber.substring(corpAccountNumber.length - 4) + ')';
                }else{
                    corpAccountNumber = ' (' + corpAccountNumber + ')';
                } 
                if (trxAccountNumber == null || trxAccountNumber == undefined) {
                    trxAccountNumber = '';
                } else if (trxAccountNumber.length >= 4) {
                    trxAccountNumber = ' (' + trxAccountNumber.substring(trxAccountNumber.length - 4) + ')';
                }else{
                    trxAccountNumber = ' (' + trxAccountNumber + ')';
                }
                if (subAccountNumber == null || subAccountNumber == undefined) {
                    subAccountNumber = '';
                } else if (subAccountNumber.length >= 4) {
                    subAccountNumber = ' (' + subAccountNumber.substring(subAccountNumber.length - 4) + ')';
                }else{
                    subAccountNumber = ' (' + subAccountNumber + ')';
                }
                this.corpAccount = result[0].Account__c != undefined ? result[0].Account__r.Name + corpAccountNumber : '';  // US 43294
                this.location = result[0].Dealer_Location_Name__c;
                this.transactionDate = result[0].Transaction_Date__c;
                this.trxDetailNumber = result[0].Name; //US 86690
                // this.formattedTrxDate = this.convertDateToUserTimeZone(this.transactionDate).replace(',', ' '); 
                let trxDateTimeParts = this.convertDateToUserTimeZone(this.transactionDate).split(',', 2);
                this.formattedTrxDate = trxDateTimeParts[0] + '\n' + trxDateTimeParts[1]; 
                
                this.authExpiration = result[0].Auth_Expiration__c != '' ? result[0].Auth_Expiration__c : '';
                //this.indivAccount = result[0].Transacting_Account_Name__c + trxAccountNumber;
                this.indivAccount = result[0].Transacting_Account_Name__c != undefined? (result[0].Transacting_Account_Name__c + trxAccountNumber) : trxAccountNumber; // US 43294
                this.subAccount = result[0].Sub_Account_Name__c != undefined ? result[0].Sub_Account_Name__c + subAccountNumber : '';
                this.createdBy = result[0].CreatedBy.Name;
                this.transactionType = result[0].Transaction_Type__c;
                this.trxTypeValue = result[0].trxType; //US 50716
                this.transactionStatus = result[0].Transaction_Status__c;
                this.transactionStatusValue = result[0].trxStatus;
                this.batchStatus = result[0].Batch_Status__c;
                /**32612 added properties to save the default values when component loaded initially. 
                 * these properties and their data will be useful to show default values when user modifies original data and decided to do nothing and simply closes modal */
                this.valAmount = this.defaultValAmount = result[0].Tender_Amount__c;
                this.valInvoiceNumber = this.defaultValInvoiceNumber = result[0].Dealer_Invoice_Number__c;
                this.valInvoiceType = this.defaultValInvoiceType = result[0].Dealer_Invoice_Type__c;
                this.valInvoiceType1 = result[0].dealerInvoice; //DR US 50716
                this.valDealerCustomerNumber = this.defaultValDealerCustomerNumber = result[0].Dealer_Customer_Number__c;
                this.valPoNumber = this.defaultValPoNumber = result[0].Purchase_Order_Number__c;
                /**32612 changes ends */
                this.valCurrencyCode = result[0].CurrencyIsoCode;
    
                /**32613 Mapping Amount Spent from POS Transaction */
                this.valAmountSpent = result[0].POS_Transaction_Number__r.POS_Transaction_Amount_Spent__c;
                this.valAmountSpentUnaltered = this.valAmountSpent;
                /**32613 Changes Ends */
    
                this.checkCurrencyField();
    
                if(this.subAccount != '' && this.subAccount != undefined){
                    this.showSubAccount = true;
                }
                if(this.transactionType == 'Financing Offer'){
                    this.valFinancingOffer = result[0].Financing_Offer__r.Name != undefined ? result[0].Financing_Offer__r.Name : '';
                    this.showOffer = true;
                }
    
                if(this.transactionStatus != null){
                    if(this.transactionStatus == 'Open Auth'){
                        this.badgeStyle = 'slds-badge blueBadge';
                        this.badgeIcon = 'blueBadgeIcon';
                        this.showAuthExpiration = true;
                    }
                    if(this.transactionStatus == 'Approved'){
                        if(this.batchStatus == 'Pending Capture' || this.batchStatus == 'Capturing'){
                            this.badgeStyle = 'slds-badge yellowBadge';
                            this.badgeIcon = 'yellowBadgeIcon';
                        }
                        if(this.batchStatus == 'Captured'){
                            this.badgeStyle = 'slds-badge greenBadge';
                            this.badgeIcon = 'greenBadgeIcon';
                        }
                    }
                    if(this.transactionStatus == 'Returned'){
                        this.badgeStyle = 'slds-badge greyBadge';
                        this.badgeIcon = 'greyBadgeIcon';
                    }
                    if(this.transactionStatus == 'Declined' || this.transactionStatus == 'Voided' || this.transactionStatus == 'Expired Auth'){
                        this.badgeStyle = 'slds-badge redBadge';
                        this.badgeIcon = 'redBadgeIcon';
                    }
                    this.badgeValue = this.transactionStatusValue; //US 50716
                }
    
                /* Display fields will be editable and display button (Re-Capture, Void) */
                if((this.transactionType == 'Sale' || this.transactionType == 'Financing Offer' || this.transactionType == 'Return') && this.transactionStatus == 'Approved' && this.batchStatus == 'Pending Capture'){
                     //Kevin's Change 33628
                     if (this.posActions.indexOf('Re-Capture') > 0) {
                        this.btnReCapture = this.btnShow;
                    }
                     if (this.posActions.indexOf('Void') > 0) {
                        this.btnVoid = this.btnShow;
                    }
                    this.isEditable = true;
                }
                // Kevin change 33628
                 if((this.transactionType == 'Sale' || this.transactionType == 'Financing Offer' || this.transactionType == 'Return') && this.transactionStatus == 'Void' && this.batchStatus == 'Pending Capture'){
                     if (this.posActions.indexOf('Capture') > 0) {
                        this.btnCapture = this.btnShow;
                    }
                     if (this.posActions.indexOf('Void') > 0) {
                        this.btnVoid = this.btnShow;
                    }
                    this.isEditable = true;
                }
    
                /* Display fields will be editable and display button (Void, Re-Authorize, Capture) */
                if((this.transactionType == 'Sale' || this.transactionType == 'Financing Offer') && this.transactionStatus == 'Open Auth' && this.batchStatus == null){
                     //Kevin's Change 33628
                    if (this.posActions.indexOf('Void') > 0) {
                        this.btnVoid = this.btnShow;
                    }
                    if (this.posActions.indexOf('Re-Auth') > 0) {
                        this.btnReAuthorize = this.btnShow;
                    }
                    if (this.posActions.indexOf('Capture') > 0) {
                        this.btnCapture = this.btnShow;
                    }
                    this.isEditable = true;
                }
                /* Display fields will be read only with prepopulate data and display button (Return) */
                if((this.transactionType == 'Sale' || this.transactionType == 'Financing Offer') && this.transactionStatus == 'Approved' && this.batchStatus == 'Captured'){
                    //Kevin's Change 33628
                    if (this.posActions.indexOf('Return') > 0) {
                        this.btnReturn = this.btnShow;
                    }
                }
                /* Display fields will be read only with prepopulate data and display button (Clone) */
                if((this.transactionType == 'Sale' || this.transactionType == 'Financing Offer') && this.transactionStatus == 'Expired Auth' && this.batchStatus == null){
                     //Kevin's Change 33628
                     if (this.posActions.indexOf('Clone') > 0) {
                        this.btnClone = this.btnShow;
                    }
                }
                
                /* This conditions may be use in future... 
                
                // Display fields will be read only with prepopulate data and all button will hide
                if((this.transactionType == 'Sale' || this.transactionType == 'Financing Offer' || this.transactionType == 'Return') && this.transactionStatus == 'Approved' && this.batchStatus == 'Capturing'){
                }
                // Display fields will be read only with prepopulate data and all button will hide
                if((this.transactionType == 'Sale' || this.transactionType == 'Financing Offer' || this.transactionType == 'Return') && (this.transactionStatus == 'Declined' || this.transactionStatus == 'Voided') && this.batchStatus == null){
                }
                // Display fields will be read only with prepopulate data and all button will hide
                if((this.transactionType == 'Sale' || this.transactionType == 'Financing Offer') && this.transactionStatus == 'Returned' && this.batchStatus == 'Captured'){
                }
                // Display fields will be read only with prepopulate data and all button will hide
                if((this.transactionType == 'Return' || this.transactionType == 'Approved') && this.transactionStatus == 'Captured' && this.batchStatus == 'Capturing'){
                }*/
    
                /**45080 - Fields will be read only for return type transaction. */
                if(this.transactionType == 'Return' && this.transactionStatus == 'Approved'){
                    this.isEditable = false;//for Return Type Transaction most of the fields are read only except credit invoice amount and credit invoice number.
                    this.isReceiptHide = false;//Enables receipt
    
                    /** Mapping Original Amount and multiplied with -1 to show Amount as Postive Number instead of Negative number stored in DB for Return type Transaction. */
                    this.valAmount = -1 * result[0].Tender_Amount__c;
    
                    /** Mapping Credit Invoice Amount, Credit Invoice Number to show in Read Only Mode for Return type Transaction. */
                    /**Multiplied with -1 to show Amount as Postive Number instead of Negative number stored in DB for Return type Transaction. */
                    this.valCreditInvoiceAmount = -1 * result[0].Tender_Amount__c;
                    this.valCreditInvoiceNumber = result[0].Credit_Invoice_Number__c;
    
                    if(this.batchStatus == 'Pending Capture') {
                        this.isRetunTypeTransactionEditable = true;//shows credit invoice amount and credit invoice number as editable.
                        this.isRetunTypeTransactionReadOnly = false;
    
                        //In Edit Mode - Adding Existing Return Type Transaction Detail's Credit Invoice Amount back to Total Amount Spent (Amount Eligible for Return)
                        this.valAmountSpent = this.valAmountSpent + this.valCreditInvoiceAmount;
    
                        this.btnReCapture = this.btnShow;
                        this.btnVoid = this.btnShow;
                    } else {
                        //US-86503 Starts - When type='Return' and status='Approved', batch ='Capturing' (in story image yellow approved based ), we have to show negative Credit Invoice amount and change amount label as original amount.
                        if(this.batchStatus == 'Capturing'){
                           this.valCreditInvoiceAmount=result[0].Tender_Amount__c;
                           this.isShowOriginalAmountLabel =true;
                        }
                        //US-86503 Ends
                        this.isRetunTypeTransactionEditable = false;//shows credit invoice amount and credit invoice number as read only.
                        this.isRetunTypeTransactionReadOnly = true;
    
                        this.btnReCapture = this.btnHide;
                        this.btnVoid = this.btnHide;
                    }
                }
                /**45080 - Changes Ends. */
                else if(this.transactionType == 'Return' && this.transactionStatus == 'Voided'){     //US-86503 Starts When type='Return' and status='voided', we have to show credit invoice amount negitive amount and change amount label as original amount and original amount as positive
                    this.isShowOriginalAmountLabel = true;
                    this.valAmount = -1*result[0].Tender_Amount__c
                    this.valCreditInvoiceAmount =  result[0].Tender_Amount__c;
                    this.valCreditInvoiceNumber = result[0].Credit_Invoice_Number__c;
    
                      this.isRetunTypeTransactionEditable = false;//shows credit invoice amount and credit invoice number as read only.
                        this.isRetunTypeTransactionReadOnly = true;
                }
                                 //US-86503 Ends
                /**64723 - Changes Start */
                if(this.valAmountSpentUnaltered < 0){
                    this.showAmountEligibleForReturn = false;
                }

                this.validateData();
                /**64723 - Changes End */

                this.loaded = true;
            });

           
        }).catch((error) => {
            this.error = error;
        }); 
    }

    /**45080 Shows Original Amount, Original Invoice Number field labels. */
    get showOriginalAmountLabel() {
        return this.isSubmitReturn || this.isRetunTypeTransactionEditable || this.isShowOriginalAmountLabel;   //US-86503 If the transaction Status is voided, type ='Return', we have to show original amount
    }
    get showOriginalInvoiceNumberLabel() {
       return this.isSubmitReturn || this.isRetunTypeTransactionEditable;
       //         return true;

    }
    /**45080 Changes ends. */

    /* This to handle dispatch event to parent to contolling modal */
    handleClose(){
        //32612 - When user updates transaction details and then Close - Should take User back into the same transaction detail record's modal, should show original transaction details 
        // & the Receipt button should be enabled
        if(this.isTrxDetailsDataUpdated()) {
            this.isReceiptHide = false;
            this.showTrxDetailsDefaultData();
        } else {
            const selectedEvent = new CustomEvent("close", {
                detail: {
                    flag:'close'
                } 
              });
                this.dispatchEvent(selectedEvent);
        }
    }
   
    /*Chnage by kevin 43173*/

    handleEmailOpen(){
        //console.log('Email event fired!');
        const selectedEvent = new CustomEvent("email", {
            detail: {
                flag:'email',
                trxId: this.rowTransactionDetails.Id
            } 
          });
          this.dispatchEvent(selectedEvent);
    }

    /* This is to handle change event of editable fields */
    handleChange(event){
        this.isReceiptHide = true;

        const value = event.target.value;
        const name = event.target.name;

        this.valAmount = name == 'amount' ? value:this.valAmount;
        this.valInvoiceNumber = name == 'invoicenumber' ? value:this.valInvoiceNumber;
        this.valInvoiceType = name == 'transactiontype' ? value:this.valInvoiceType;
        this.valDealerCustomerNumber = name == 'dealercustomernumber' ? value:this.valDealerCustomerNumber;
        this.valPoNumber = name == 'ponumber' ? value:this.valPoNumber;

        this.requiredFlagA = this.valAmount == '' ? true:false;
        this.requiredFlagIN = this.valInvoiceNumber == '' ? true:false;
        this.requiredFlagTT = this.valInvoiceType == '' ? true:false;
        /* START: Modified under 47294 */
        this.requiredFlagDCN = this.valDealerCustomerNumber == '' ? true:false;
        // this.requiredFlagPON = this.valPoNumber == '' ? true:false; 
        /* END: Modified under 47294 */
        this.checkCurrencyField();

        this.validateData(); // US - 64723
    }

    /* This is to check currency field to show currencyISOCode beside amount */
    checkCurrencyField(){
        if(this.valAmount == ''){
            this.isoBoxStyle = 'isoCodeBoxHide';
            this.amountFieldStyle = 'slds-input slds-p-left_none inputStyle'
        }else{
            this.isoBoxStyle = 'isoCodeBox';
            this.amountFieldStyle = 'slds-input slds-p-left_none inputStyle currencyInput'
        }
    }

    /* This is to handle currencyISOCode container beside amount */
    handleIsoBox(){
        this.isoBoxStyle = 'isoCodeBoxHide';
        this.amountFieldStyle = 'slds-input slds-p-left_none inputStyle'
    }

    /* This is to handle action on Receipt button */
    handleReceipt(){
        this.receiptdrpDwnFlag = !this.receiptdrpDwnFlag;
        /*var node = this.template.querySelector('[data-id="drpdwn_reciept"]');
        if ()*/
    }

    /* *32612 Begins*/
    isTrxDetailsDataUpdated() {
        if(this.transactionType == 'Return') {//45080 - Return False for Return Trype Transaction. So that Close button will Close Modal with one click.
            return false;
        }
        if(this.valAmount !== this.defaultValAmount ||
            this.valInvoiceNumber !== this.defaultValInvoiceNumber ||
          //  this.valInvoiceType !== this.defaultValInvoiceType ||
            this.valInvoiceType1 !== this.valInvoiceType1 || //DR US 50716
            this.valDealerCustomerNumber !== this.defaultValDealerCustomerNumber ||
            this.valPoNumber !== this.defaultValPoNumber )
        {
            return true;
        } 
        return false;
    }
    showTrxDetailsDefaultData() {
        this.valAmount = this.defaultValAmount;
        this.valInvoiceNumber = this.defaultValInvoiceNumber;
        // this.valInvoiceType = this.defaultValInvoiceType;
        this.valInvoiceType = this.valInvoiceType1; //DR US 50716
        this.valDealerCustomerNumber = this.defaultValDealerCustomerNumber;
        this.valPoNumber = this.defaultValPoNumber;
    }
    fetchUpdatedTrxDetails() {
        let updatedTrxDetails = {};
        /**32613 Added CreditInvoiceNumber, Credit Invoice Amount (Tender Amount) to map for Trx Return Only */
        if(this.isSubmitReturn || this.isRetunTypeTransactionEditable) {//45080 updated condition and included OR isRetunTypeTransactionEditable to send updated Credit Invoice Number, Credit Invoice Amount When Re Capture Button Clicked For Return type Trx Similar to Sale type Trx when Return button clicked.
            updatedTrxDetails.CreditInvoiceNumber = this.valCreditInvoiceNumber;
            updatedTrxDetails.TenderAmount = this.isRetunTypeTransactionEditable ? -1 * this.valCreditInvoiceAmount :  this.valCreditInvoiceAmount; //45080 Updating Credit Invoice Amount from MCF POS Return UI as Inverse Amount (-) for Approved Transaction Status and Return Type Transaction Details
        } else {
            updatedTrxDetails.TenderAmount = this.valAmount;
            updatedTrxDetails.DCN = this.valDealerCustomerNumber;
            updatedTrxDetails.InvoiceNumber = this.valInvoiceNumber;
            updatedTrxDetails.InvoiceType = this.valInvoiceType;
            updatedTrxDetails.PONumber = this.valPoNumber;
        }

        let updatedTrxDetailsStr = JSON.stringify(updatedTrxDetails);
        return updatedTrxDetailsStr;
    }
    /**45075 Commeted out as no longer needed. 
     * This is used to show updated transaction details modal after Capture, Re-capture, Re-auth actions are successful on Existing Transaction details
     * and New transaction details created succssfully. */
    /*updateTrxDetailsModal(newTrxDetailsId) {
        let trxDetails = JSON.parse(JSON.stringify(this.rowTransactionDetails));
        trxDetails.Id = newTrxDetailsId;
        this.rowTransactionDetails = trxDetails;
        this.isReceiptHide = false;
        this.getLatestTrxDetails();
    }
    getLatestTrxDetails() {
        this.getInvoiceTypePicklist();
        this.getTransactionDetails();
    }*/
    showToastMessage(title, message, variant, mode) {
       // console.log('show toast', title, message, variant, mode);
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant,
                mode: mode
            })
        );
      //  console.log('show toast fired test12');
    }
    
    handleReAuth() {
        this.loaded=false;
        if(this.valAmount == '' || this.valInvoiceNumber == '' || this.valInvoiceType == '' || this.posNewTransactionView1Enabled == true? (this.valDealerCustomerNumber == '' || this.valDealerCustomerNumber == null):false){
            this.showToastMessage(this.validationErrMsg,'{0}','error','dismissable');
        }
        else{
            let updatedTrxDetailsStr = this.fetchUpdatedTrxDetails();
            reAuthorizeAction({
                trxId: this.rowTransactionDetails.Id,
                updatedTrxDetails : updatedTrxDetailsStr
            }).then((result) => {
                let responseObj = result.startsWith('Unable') ? result : JSON.parse(result);
                // Check if re-authorization is successful and new POS_Transaction_Details__c  with keyPrefix is a5p is created or not.
                //if (result && result.startsWith('a5p')) {
                
                if (typeof responseObj === 'object' && responseObj[0].posTrxDetailId.startsWith('a5p') && responseObj[0].systemError !='SystemError') { 
                    this.trxdetailid = responseObj[0].posTrxDetailId;    
                    /**45075 Shows Transaction Recipt Modal */
                    //this.updateTrxDetailsModal(result);
                   // this.trxdetailid = result;
                    this.showTransactionReceiptModal();
                }else if(typeof responseObj === 'object' && responseObj[0].posTrxDetailId.startsWith('a5p') && responseObj[0].systemError ==='SystemError'){
                //Show Return Error Toast Message
                    this.showToastMessage(`${this.labels.POS_ReAuthorize} ${this.labels.GP_Unable_to_process} ${responseObj[0].integrationLog}`, ``, 'error', 'sticky');
                    this.reloadData();
                }else {
                    //Show Re-Auth Error Toast Message
                    this.showToastMessage(`${this.labels.POS_ReAuthorize} ${this.labels.GBL_FileUpload_Failed}`, `${responseObj}`, 'error', 'sticky');
                    this.reloadData();
                }
                this.loaded = true;
            }).catch((error) => {
                // console.log('catch condition 1' + error);
                this.loaded = true;
                this.error = error;
            });
        }
    }

    handleReCapture() {
       
        if(this.valAmount == '' || this.valInvoiceNumber == '' || this.valInvoiceType == '' || this.posNewTransactionView1Enabled == true? (this.valDealerCustomerNumber == '' || this.valDealerCustomerNumber == null):false){
            this.showToastMessage(this.validationErrMsg,'{0}','error','dismissable');
        }else{
            if(this.transactionType === 'Return') {
                this.handleReCaptureReturn();
            }
            /**US - 83902 starts */
            else if(this.transactionType == 'Sale' || this.transactionType == 'Financing Offer') {  //Transaction Type is either Sale or Finance Offer
                let reCapture = true;
                 this.actionName=this.labels.POS_ReCapture;
                this.handleCaptureUpdate(reCapture,this.actionName);
            }
            /**US - 83902 Ends */
        }
        
    }

    handleReCaptureReturn() {
        this.loaded = false;
        let updatedTrxDetailsStr = this.fetchUpdatedTrxDetails();
        reCaptureReturnAction({
            trxId: this.rowTransactionDetails.Id,
            updatedTrxDetails : updatedTrxDetailsStr
        }).then((result) => {
            // Check if re-capture is successful for returned pos transaction details and new POS_Transaction_Details__c  with keyPrefix is a5p is created or not.
            if (result && result.startsWith('a5p')) {
                /**45075 Shows Transaction Recipt Modal */
                //this.updateTrxDetailsModal(result);
                this.trxdetailid = result; // US 45448
                this.showTransactionReceiptModal();
            } else {
                //Show Re-Capture Return Error Toast Message
                this.showToastMessage(`${this.labels.POS_ReCapture} ${this.labels.GBL_FileUpload_Failed}`, `${result}`, 'error', 'dismissable');
            }
            this.loaded = true;
        }).catch((error) => {
            this.loaded = true;
            this.error = error;
        });
    }

    handleCapture(){
        if(this.valAmount == '' || this.valInvoiceNumber == '' || this.valInvoiceType == '' || this.posNewTransactionView1Enabled == true? (this.valDealerCustomerNumber == '' || this.valDealerCustomerNumber == null):false){
            this.showToastMessage(this.validationErrMsg,'{0}','error','dismissable');
        }
         /**US - 83902 starts */
        else{
            if(this.transactionType == 'Sale' || this.transactionType == 'Financing Offer') {
                let reCapture = false;
                this.actionName=this.labels.POS_Capture;
                this.handleCaptureUpdate(reCapture,this.actionName);
            }
            else{
            let reCapture = false;
            this.capture(reCapture);
            }
        }
    }
    handleCaptureUpdate(reCapture,actionName){                
        this.loaded = false;
        let updatedTrxDetailsStr = this.fetchUpdatedTrxDetails();
        let message = reCapture ? this.labels.POS_ReCapture : this.labels.POS_Capture;
         if(!reCapture){
            let updatedTrxDetails = JSON.parse(updatedTrxDetailsStr);
            updatedTrxDetails.TrxStatus = 'Approved';
            updatedTrxDetails.TrxBatchStatus = 'Pending Capture';
            updatedTrxDetailsStr = JSON.stringify(updatedTrxDetails);
        }
        
         captureUpdateAction({
            trxId: this.rowTransactionDetails.Id,
            updatedTrxDetails : updatedTrxDetailsStr,
            actionName:actionName
        }).then((result) => {
            // console.log('result captureUpdateAction 1>>' + result);
          let responseObj = result.startsWith('Unable') ? result : JSON.parse(result);
        //      console.log('this.trxdetailid >>' + responseObj[0].posTrxDetailId);
          
            if (typeof responseObj === 'object' && responseObj[0].posTrxDetailId.startsWith('a5p') && responseObj[0].systemError !='SystemError') { 
                this.trxdetailid = responseObj[0].posTrxDetailId;
                this.showTransactionReceiptModal();
            }
            else if(typeof responseObj === 'object' && responseObj[0].posTrxDetailId.startsWith('a5p') && responseObj[0].systemError ==='SystemError'){
                //Show Return Error Toast Message
                this.showToastMessage(`${message} ${this.labels.GP_Unable_to_process} ${responseObj[0].integrationLog}`, ``, 'error', 'sticky');
                this.reloadData();
            }
            else {
                //Show Error Toast Message
                this.showToastMessage(`${message} ${this.labels.GBL_FileUpload_Failed}`, `${result}`, 'error', 'dismissable');
                this.reloadData();
            }
            this.loaded = true;
        }).catch((error) => {
            this.loaded = true;
            this.error = error;
        });        

    }
    /**US - 83902 ends */

    capture(reCapture) {
        this.loaded = false;
        let updatedTrxDetailsStr = this.fetchUpdatedTrxDetails();
        let message = reCapture ? this.labels.POS_ReCapture : this.labels.POS_Capture;
        //47620 For Capture action - Trx Status should be Approved and Batch Status should be Pending Capture.
        if(!reCapture){
            let updatedTrxDetails = JSON.parse(updatedTrxDetailsStr);
            updatedTrxDetails.TrxStatus = 'Approved';
            updatedTrxDetails.TrxBatchStatus = 'Pending Capture';
            updatedTrxDetailsStr = JSON.stringify(updatedTrxDetails);
        }//47620 changes ends.
        captureAction({
            trxId: this.rowTransactionDetails.Id,
            updatedTrxDetails : updatedTrxDetailsStr
        }).then((result) => {
            //console.log('result' + result);
            // Check if authorization is successful and new POS_Transaction_Details__c  with keyPrefix is a5p is created or not.
            if (result && result.startsWith('a5p')) {
                /**45075 Shows Transaction Recipt Modal */
                //this.updateTrxDetailsModal(result);
                this.trxdetailid = result;
                this.showTransactionReceiptModal();
            } else {
                //Show Error Toast Message
                this.showToastMessage(`${message} ${this.labels.GBL_FileUpload_Failed}`, `${result}`, 'error', 'dismissable');
            }
            this.loaded = true;
        }).catch((error) => {
            this.loaded = true;
            this.error = error;
        });        
    }

    /* *32612 Ends*/
    /**us- 32611 starts*/
    handleVoid()
    {
        this.loaded=false;
        this.isVoided = true;
        voidTrx({
            postrxDetailId: this.rowTransactionDetails.Id
        }).then((result) => {
            if (result == 'Success') {
                //console.log('Success ');
                this.trxdetailid = this.rowTransactionDetails.Id;//us-45448
                this.processsTransactionModal=true;
                this.trxmodal=false;

                /* START: Added under 45078 */
                this.reloadData();
                /* END: Added under 45078 */
            }
            else  {
                //console.log('inside else 524');
                let messageVoid = POS_Void;
                 this.showToastMessage(`${messageVoid} ${this.labels.GBL_FileUpload_Failed}`, `${result}`, 'error', 'sticky');
                 this.trxmodal=false;
                 const selectedEvent = new CustomEvent("close", {
                    detail: {
                        flag:'close'
                    } 
                  });
                    this.dispatchEvent(selectedEvent);
            }
            this.loaded = true;
        })
        .catch((error) => {
            //console.error(`${message} Exception: ${JSON.stringify(JSON.parse(error))}`);
            this.loaded = true;
            this.error = error;
        });        


    }
    cancelevent(event)
    {
      this.canceleventValue=event.detail.value;
      if(this.canceleventValue==true)
      {
        //console.log('inside cancelevent');
    //    this.processsTransactionModal =false; 
       const selectedEvent = new CustomEvent("close", {
        detail: {
            flag:'close'
        } 
      });
        this.dispatchEvent(selectedEvent);
      }
    }
    //us-32611 ends 

    /**32613 Transaction Return Button Logic */
    handleReturn(){
        this.isSubmitReturn = true;
        this.isReceiptHide = true;
        this.disableSubmitReturn = true;
        this.requiredFlagCreditInvoiceAmount = false;
        this.requiredFlagCreditInvoiceNumber = false;
    /**US- 98942 starts */        
        if(this.sourceDB.startsWith('FISV_')&& this.transactionType=='Financing Offer' && this.valAmountSpent != 0){
            this.creditAmountReadOnly=true;
           this.valCreditInvoiceAmount=this.valAmountSpent;
        }
        else{
            this.creditAmountReadOnly=false;
        }
        /** US- 98942 Ends */
    }

    handleSubmitReturn() {
        this.processReturn();
    }
    //Validate Required field checks are passed with no required error and no error in Credit invoice amount
    validateData() {
        // US 64623 Start
        let amount;
        let invoiceNumber;
        if((this.transactionType == 'Return'  || this.transactionType == 'Sale' || this.transactionType == 'Financing Offer') && this.isSubmitReturn){
            amount = this.valCreditInvoiceAmount;
            invoiceNumber = this.valCreditInvoiceNumber;
        } else{
            amount = this.valAmount;
            invoiceNumber = this.valInvoiceNumber;
        }
       
        this.requiredFlagCreditInvoiceAmount = !amount || amount.toString() == '' || amount.toString().trim().length === 0 ? true : false;
        this.requiredFlagCreditInvoiceNumber = !invoiceNumber || invoiceNumber == '' || invoiceNumber?.trim().length === 0? true : false;
        //US 64623 End

        if( ! this.requiredFlagCreditInvoiceAmount &&
            ! this.requiredFlagCreditInvoiceNumber &&
            ! this.errorCreditInvoiceAmount && 
            ! this.invalidCreditInvoiceAmount &&
            ! this.invalidDecimalDigits                          //US-86503 this variable is used to disable return button
        ) {
            this.disableSubmitReturn = false;
        } else {
            this.disableSubmitReturn = true;
        }
    }

    //This function calls apex method processTrxReturn to create Return Type Transaction Details.
    //If Return Trx Detail Created then it shows modal.
    //If Return Trx Detail Creation fails then, it shows Error Toast message.
    processReturn() {
        this.loaded = false;
        //Fetch Credit Invoice Number and Amount
        let updatedTrxDetailsStr = this.fetchUpdatedTrxDetails();
        /**US - 85154 starts */
        processTrxReturnAction({
            trxId: this.rowTransactionDetails.Id,
            updatedTrxDetails : updatedTrxDetailsStr
        }).then(result => {
            this.loaded = true;
            this.returnTrxDetailId=result[0].posTrxDetailId;
            this.returnTrxStatus=result[0].systemError;
            this.returnPosTrxNumber=result[0].posTrxNumber;
           this.trxdetailid = result[0].posTrxDetailId; // US 45448
            this.resetReturnProperties();
            
           //Check Return Trx Created Successfully or not
            if ( this.returnTrxDetailId&&this.returnTrxDetailId.startsWith('a5p')&&this.returnTrxStatus!=='SystemError') {
                this.showTransactionReceiptModal();
            }
            else if( this.returnTrxDetailId&&this.returnTrxDetailId.startsWith('a5p')&&this.returnTrxStatus ==='SystemError'){
                //Show Return Error Toast Message
                this.showToastMessage(`${this.labels.GP_Unable_to_process} ${this.returnPosTrxNumber}`, ``, 'error', 'sticky');
            }
            /**US- 85154 Ends */
             else {
                //Show Return Error Toast Message
                this.showToastMessage(`${this.labels.POS_Return} ${this.labels.GBL_FileUpload_Failed}`, `${result}`, 'error', 'dismissable');
            }
        }).catch(error => {
            this.loaded = true;
            this.resetReturnProperties();
            this.error = error;
            this.showToastMessage(`${this.labels.GP_Unable_to_process}`, ``, 'error', 'dismissable');
        });
    }
    //This shows Transaction Receipt Modal with no banner and Hides Transaction Details modal.
    showTransactionReceiptModal() {
        this.processsTransactionModal = true;
        this.trxmodal=false;
        this.nobanner=false;
        
        /* START: Added under 45078 */
        this.reloadData();
        /* END: Added under 45078 */
    }
    //This function is to reset all return trx details properties used in MCF UI
    resetReturnProperties() {
        this.isSubmitReturn = false;
        this.isReceiptHide = false;
        this.errorCreditInvoiceAmount = false;
        this.invalidCreditInvoiceAmount = false;
        this.requiredFlagCreditInvoiceAmount = false;
        this.requiredFlagCreditInvoiceNumber = false;
        this.invalidDecimalDigits=false; //US-86503 .
    }

    //This controls the Return button disable state Once user clicks on Return button.
    get disableSubmitReturnButton(){
        return this.disableSubmitReturn ? true: false;
    }
    //This function is to fetch Credit Invoice Number and Amount from MCF UI
    handleReturnChange(event){
        this.isReceiptHide = true;

        const value = event.target.value.trim();
        const name = event.target.name;

        this.valCreditInvoiceAmount = name == 'creditInvoiceAmount' ? value : this.valCreditInvoiceAmount;
        this.valCreditInvoiceNumber = name == 'crediInvoiceNumber' ? value : this.valCreditInvoiceNumber;
        
        this.checkCreditInvoiceAmountCurrencyField();
        this.validateCreditInvoiceAmount();
        this.validateData();
    }
    //This function is to validate Credit Invoice Amount
    validateCreditInvoiceAmount() {
        let enteredReturnAmount = parseFloat(this.valCreditInvoiceAmount);
        let actualAmountSpent = parseFloat(this.valAmountSpent);
        const regex = /^\d*(\.\d{0,2})?$/; //US-86503 regex function.

        if(enteredReturnAmount > 0 || this.requiredFlagCreditInvoiceAmount) {
            this.invalidCreditInvoiceAmount = false;
        } else {
            this.invalidCreditInvoiceAmount = true;
        }
   
        //Added amount condition for US 64723 to handle returns
        if(enteredReturnAmount > actualAmountSpent && this.valAmountSpentUnaltered >= 0) {
            this.errorCreditInvoiceAmount = true;
        } else {
            this.errorCreditInvoiceAmount = false;
        }
       
        //US-86503 - Starts: This variable is used to disable return button when decimal digits exceeds >2. 
        if (!regex.test(enteredReturnAmount)) {
            this.invalidDecimalDigits=true;
        } else {
            this.invalidDecimalDigits=false;
        }
        //US-86503 Ends.
    }

    /* This is to check currency field to show currencyISOCode beside amount */
    checkCreditInvoiceAmountCurrencyField(){
        if(this.valCreditInvoiceAmount == ''){
            this.hideCreditInvoiceAmountCurrencyCode();
        }else{
            this.showCreditInvoiceAmountCurrencyCode();
        }
    }

    /* This is to hide Credit Invoice Amount Currency Code container beside amount */
    hideCreditInvoiceAmountCurrencyCode(){
        let currencyCodeFieldName = 'creditInvoiceAmountCode';
        let hideCurrencyCode = true;
        this.handleCurrencyCode(currencyCodeFieldName, hideCurrencyCode);

        this.showAmountFieldWithoutCurrencyCode();
    }
    /* This is to show Credit Invoice Amount Currency Code container beside amount */
    showCreditInvoiceAmountCurrencyCode(){
        let currencyCodeFieldName = 'creditInvoiceAmountCode';
        let hideCurrencyCode = false;
        this.handleCurrencyCode(currencyCodeFieldName, hideCurrencyCode);

        this.showAmountFieldWithCurrencyCode();
    }
    /* This is to show/hide amount field with currency code */
    handleCurrencyCode(currencyCodeFieldName, hideCurrencyCode) {
        let varDataId = `[data-id=${currencyCodeFieldName}]`;
        var amountCurrencyCode = this.template.querySelector(varDataId);
        if(amountCurrencyCode){
            this.template.querySelector(varDataId).className = hideCurrencyCode ? 'isoCodeBoxHide' : 'isoCodeCreditInvoiceAmountBox';
        }
    }
    /* This is to show amount field without currency code */
    showAmountFieldWithoutCurrencyCode() {
        let currencyCodeFieldName = 'creditInvoiceAmount';
        let hideCurrencyCode = true;
        this.handleAmountField(currencyCodeFieldName, hideCurrencyCode);
    }
    /* This is to show amount field with currency code */
    showAmountFieldWithCurrencyCode() {
        let currencyCodeFieldName = 'creditInvoiceAmount';
        let hideCurrencyCode = false;
        this.handleAmountField(currencyCodeFieldName, hideCurrencyCode);
    }
    /* This is to show/hide amount field with currency code */
    handleAmountField(amountFieldName, hideCurrencyCode) {
        let varDataId = `[data-id=${amountFieldName}]`;
        var amountField = this.template.querySelector(varDataId);
        if(amountField){
            this.template.querySelector(varDataId).className = hideCurrencyCode ? 'slds-input slds-p-left_none inputStyle' : 'slds-input slds-p-left_none inputStyle currencyInput';
        }
    }
   /**32613 Changes ends */


    // US - 45448 starts - Print Trx Receipt on click of print button
  handlePrint(){
        this.loaded = false;
        getTransactionLetter({
            trxId: this.rowTransactionDetails.Id
        })
        .then((result) => {
           // this.loaded = true;
            if (result != undefined && result != null) {
            let docCheck = result.length > 3 ? result.substring(0, 3) : 'error';
            if(docCheck == '015'){
                this.docId = result;
                this.handleGenerateQuote();
                this.loaded = true;
                this.trxmodal=false;
                const selectedEvent = new CustomEvent("close", {
                    detail: {
                        flag:'close'
                    } 
                  });
                    this.dispatchEvent(selectedEvent);
            }else{
                this.showToastMessage(DefaultExceptionMsg, 'error');
            }
            }else{
            this.showToastMessage(DefaultExceptionMsg, 'error');
            //console.log('***Error result**'+result);
            }
        })
        .catch((error) => {
            this.loaded = false;
           
            this.showToastMessage(DefaultExceptionMsg, 'error');
            //console.log('--error--'+JSON.stringify(error));
        });
   }

   handleGenerateQuote(event){
    //console.log('**In Print GenerateQuote**');
    let parmString = '';
    let linkUrl = '/apex/GC_POS_TransactionReceipt';
    if (this.isSandbox){
        linkUrl = '/mycatfinancial/apex/GC_POS_TransactionReceipt';
    }
    //console.log('***linkUrl**'+linkUrl);
        parmString = '?id='+this.docId;
        let url = linkUrl+parmString;
       // console.log('***url**'+url);
        this[NavigationMixin.GenerateUrl]({
        type: 'standard__webPage',
        attributes: {
            url: linkUrl+parmString
        }
        }).then(vfURL => {
       // console.log('***vfURL**'+vfURL);
        this.newWin = window.open(vfURL);
        if(!this.newWin || this.newWin.closed || typeof this.newWin.closed === "undefined"){
            this.vfURL = vfURL;
        }
        });
    

    } 
    getSandboxInfomethod()
    {
        getOrgInfo({})
            .then((result) => {
                //console.log('result of get org info '+result);
                this.isSandbox=result;
            
            })
    }

 // US - 45448 ends

    /* START: Added under 45078 */
    /* This is in use to fire event on click of POS Action */
    reloadData(){
        const selectedEvent = new CustomEvent("posaction", {
            detail: {
                flag:'true'
            } 
          });
            this.dispatchEvent(selectedEvent);
    }
    /* END: Added under 45078 */

    convertDateToUserTimeZone(utcTimestamp) {
        const date = new Date(utcTimestamp);
        return new Intl.DateTimeFormat(LOCALE, {
            year: 'numeric',
            month: '2-digit',
            day: '2-digit',
            hour: '2-digit',
            minute: '2-digit',
            second: '2-digit',
            hour12: true, // Use 12-hour format with AM/PM
            timeZone: TIME_ZONE // Convert to user's timezone

        }).format(date).replace(/\s?(am|a\.m\.|a\.m|\bam\b)/gi, ' AM')  // Normalize all "am" variations
        .replace(/\s?(pm|p\.m\.|p\.m|\bpm\b)/gi, ' PM');
    }
    getCountryDataMethod()
    {
             getcountryData({})
            .then((result) => {
                // console.log('result of source country ' +JSON.stringify(result));
                this.posNewTransactionView1Enabled = result.CPC_POS_NewTransactionView1__c;
            
            })
    }
}