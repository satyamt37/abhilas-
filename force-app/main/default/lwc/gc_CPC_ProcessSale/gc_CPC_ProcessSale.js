import { api, LightningElement, track, wire } from 'lwc';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import GC_CPC_invoice_number from "@salesforce/label/c.gc_CPC_POS_InvoiceNumber";
import GC_CPC_invoice_number_required from "@salesforce/label/c.gc_CPC_POS_InvoiceNumberReq";
import GC_CPC_dealer_customer_number from "@salesforce/label/c.gc_CPC_POS_DealerCustomerNumber";
import GC_CPC_dealer_customer_number_required from "@salesforce/label/c.gc_CPC_POS_DealerCustomerNumberReq";
import GC_CPC_invoice_type from "@salesforce/label/c.gc_CPC_POS_InvoiceType";
import GC_CPC_invoice_type_required from "@salesforce/label/c.gc_CPC_POS_InvoiceTypeReq";
import GC_CPC_work_order_number from "@salesforce/label/c.gc_CPC_POS_WorkOrderNumber";
import GC_CPC_work_order_number_required from "@salesforce/label/c.gc_CPC_POS_WorkOrderNumberReq";
import GC_CPC_invoice_amount from "@salesforce/label/c.gc_CPC_POS_InvoiceAmount";
import GC_CPC_invoice_amount_required from "@salesforce/label/c.gc_CPC_POS_InvoiceAmountReq";
import GC_CPC_customer_contact from "@salesforce/label/c.gc_CPC_POS_CustomerContact";
import GC_CPC_customer_contact_required from "@salesforce/label/c.gc_CPC_POS_CustomerContactReq";
import GC_CPC_POS_No_Active_CC_Available from "@salesforce/label/c.gc_CPC_POS_No_Active_CC_Available";

import GC_CPC_Verify_Identity from "@salesforce/label/c.GC_CPC_Verify_Identity";
import GC_CPC_Verify_Identity_Error from "@salesforce/label/c.GC_CPC_Verify_Identity_Error";

import GC_CPC_Process_Sale from "@salesforce/label/c.gc_CPC_Process_Sale";
import GC_CPC_POS_AvailablePrepaidCredits from "@salesforce/label/c.gc_CPC_POS_AvailablePrepaidCredits";
import GC_CPC_POS_PPC_Number from "@salesforce/label/c.gc_CPC_POS_PPC_Number";
import GC_CPC_POS_ExpirationDate from "@salesforce/label/c.gc_CPC_POS_ExpirationDate";
import GC_CPC_POS_ProgramName from "@salesforce/label/c.gc_CPC_POS_ProgramName";
import GC_CPC_POS_AvailableBalance from "@salesforce/label/c.gc_CPC_POS_AvailableBalance";
import GC_CPC_POS_PrepaidCreditsApplied from "@salesforce/label/c.gc_CPC_POS_PrepaidCreditsApplied";
import GC_CPC_POS_InvoiceBalanceRemaining from "@salesforce/label/c.gc_CPC_POS_InvoiceBalanceRemaining";
import GC_CPC_POS_InsufficientCreditBalance from "@salesforce/label/c.gc_CPC_POS_InsufficientCreditBalance";
import GC_CPC_POS_RefreshToViewLatestBalance from "@salesforce/label/c.gc_CPC_POS_RefreshToViewLatestBalance";
import GC_CPC_POS_UnexpectedErrorRefreshPage from "@salesforce/label/c.gc_CPC_POS_UnexpectedErrorRefreshPage";
import GC_CPC_POS_OrderProcessed from "@salesforce/label/c.gc_CPC_POS_OrderProcessed";
import GC_CPC_POS_DealerLocationError from "@salesforce/label/c.gc_CPC_POS_DealerLocationError";
import GC_CPC_POS_None from "@salesforce/label/c.gc_CPC_POS_None";
import GP_Other from "@salesforce/label/c.Gc_pos_other";
import Account_Details_Label from "@salesforce/label/c.CPC_POS_AccountDetails";
import Account_Required_Label from "@salesforce/label/c.CPC_POS_AccountRequired";
import View_Cat_Credits_Label from "@salesforce/label/c.CPC_POS_ViewCatCredits";
import Cat_Credits_Order_Details_Label from "@salesforce/label/c.CPC_POS_CatCreditsOrderDetails";
import Cat_Credits_Amount_to_Apply_Label from "@salesforce/label/c.CPC_POS_CatCreditsAmountToApply";
import Cat_Credits_Amount_to_Apply_Req_Label from "@salesforce/label/c.CPC_POS_CatCreditsAmountToApplyReq";
import Amount_to_Apply_Cant_Exceed_Balance_Label from "@salesforce/label/c.CPC_POS_AmtToApplyCantExceedBalance";
import Amount_to_Apply_Cant_Exceed_Invoice_Amount_Label from "@salesforce/label/c.CPC_POS_AmtToApplyCantExceedInvoiceAmount";
import Apply_Cat_Credits_Label from "@salesforce/label/c.CPC_POS_ApplyCatCredits";
import NO_RESULTS_FOUND_LABEL from "@salesforce/label/c.gc_CPC_POS_no_results_found"; //US 105851

import CPC_PREPAID_CREDIT_POS_ORDER_OBJECT from '@salesforce/schema/CPC_Prepaid_Credit_POS_Order__c';
import CPC_DEALER_INVOICE_TYPE_FIELD from '@salesforce/schema/CPC_Prepaid_Credit_POS_Order__c.CPC_Dealer_Invoice_Type__c';

import createOrder from "@salesforce/apex/GC_CPC_POS_OrderController.createOrder";
import getPrepaidCredits from "@salesforce/apex/GC_CPC_SearchController.getPrepaidCredits";
import getCustomerContacts from "@salesforce/apex/GC_CPC_SearchController.getCustomerContacts";

import USER_ID from '@salesforce/user/Id';
import USER_CONTACT_ID from '@salesforce/schema/User.ContactId';
import USER_PORTAL_LOCALE from '@salesforce/schema/User.Portal_Locale__c';
import USER_CURRENCY_ISO_CODE from '@salesforce/schema/User.DefaultCurrencyIsoCode';
import SLDS_ICONS from '@salesforce/resourceUrl/SLDS_Icons';

const VIEWABLE = 'result';
const CUSTOMER_CONTACT_NONE = '-- ' + GC_CPC_POS_None + ' --';

const SEARCH_CONSTRAINTS = [
    {
        fieldPath: 'AccountNumber',
        operator: '!=',
        value: null
    },
    {
        fieldPath: 'RecordType.Name',
        operator: '=',
        value: {
            type: 'string',
            value: 'Cat Credit Account Type'
        }
    },
];

// [SB]: This is the exact string GC_CPC_POS_TransactionTrigger uses for adding a custom error
const AMOUNT_REMAINING_VALIDATION = 'INSUFFICIENT_CAT_CREDIT_BALANCE';
const EMPTY_DEALER_LOCATION = 'EMPTY_DEALER_LOCATION';

const columns = [
    {
        label: GC_CPC_POS_PPC_Number,
        fieldName: 'Name',
        type: 'text',
        sortable: true,
        cellAttributes: {
            alignment: 'center',
            class:'cellWrapClass'
        }
    },
    {
        label: GC_CPC_POS_ExpirationDate,
        fieldName: 'CPC_Expiration_Date__c',
        type: 'date',
        sortable: true,
        wrapText: true,
        typeAttributes: {
            timeZone: "GMT"
        },
        cellAttributes: {
            alignment: 'center'
        }
    },
    {
        label: GC_CPC_POS_ProgramName,
        fieldName: 'ProgramName',
        type: 'text',
        sortable: true,
        cellAttributes: {
            alignment: 'left',
            class:'cellWrapClass'
        }
    },
    {
        label: GC_CPC_POS_AvailableBalance,
        fieldName: 'CPC_Amount_Remaining__c',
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
    }
]; 

export default class Gc_CPC_ProcessSale extends LightningElement {
    @api object;
    @api fields;
    @api searches;
    @api constraints;

    @api header = '';
    @api viewable = VIEWABLE;

    @track objects;
    @track selection = null;  // Selected result from data table
    resultTablePosition = 'slds-is-absolute'

    @api isPeginationVisible;
    isPeginationVisible=false;
    @api isPageSizeVisible;
    isPageSizeVisible=false;
    perpage= 100;

    userCurrencyDecimalSeparator = '.';
    userCurrencyIsoCode = '';
    userPortalLocale = '';
    userContactId = '';
    isUserDataRetrieved = false;
    
    // Contact Verification Checkbox values
    contactVerificationLabel = GC_CPC_Verify_Identity;
    contactVerificationErrorLabel = GC_CPC_Verify_Identity_Error;

    // Labels
    mandatePaymentLabels = {
        GC_CPC_invoice_number,
        GC_CPC_invoice_number_required,
        GC_CPC_dealer_customer_number,
        GC_CPC_dealer_customer_number_required,
        GC_CPC_invoice_type,
        GC_CPC_invoice_type_required,
        GC_CPC_work_order_number,
        GC_CPC_work_order_number_required,
        GC_CPC_invoice_amount,
        GC_CPC_invoice_amount_required,
        GC_CPC_customer_contact,
        GC_CPC_customer_contact_required,
        CUSTOMER_CONTACT_NONE,
        GC_CPC_Process_Sale,
        GC_CPC_POS_PrepaidCreditsApplied,
        GC_CPC_POS_InvoiceBalanceRemaining,
        GC_CPC_POS_No_Active_CC_Available,
        GP_Other,
        Account_Details_Label,
        Account_Required_Label,
        View_Cat_Credits_Label,
        Cat_Credits_Order_Details_Label,
        Cat_Credits_Amount_to_Apply_Label,
        Cat_Credits_Amount_to_Apply_Req_Label,
        Amount_to_Apply_Cant_Exceed_Balance_Label,
        Amount_to_Apply_Cant_Exceed_Invoice_Amount_Label,
        Apply_Cat_Credits_Label
    };

    // Fields for Data inputs
    inputCustomerContact = CUSTOMER_CONTACT_NONE;
    showCustomerContactOther = false;
    customerNumber = '';
    invoiceNumber = '';
    invoiceType = '';
    workOrderNumber = '';
    customerContactOther = '';
    invoiceAmount = '';
    catCreditAmountApplied = '';
    contactVerified = false;
    showAccountRequiredMessage = false;
    isAccountRequired = false;
    isCustomerContactRequired = false;
    isCustomerContactOtherRequired = false;
    isCustomerNumberRequired = false;
    isInvoiceNumberRequired = false;
    isInvoiceTypeRequired = false;
    isWorkOrderRequired = false;
    isInvoiceAmountRequired = false;
    isCatCreditAmountAppliedRequired = false;
    isContactVerifiedRequired = false;
    ShowLabelForInputDCN = false;
    ShowLabelForInputInum = false;
    ShowLabelForInputItype = false;
    ShowLabelForInputWO = false;
    ShowLabelForInputIA = false;
    ShowLabelForInputCCA = false;
    ShowLabelForCustomerContact = true;  // Always true per Acceptance Criteria
    availableCustomerContacts = [];

    // APIs for DataTableGeneric
    @api columnList = columns;
    @track emptyMessage = true;
    hideCheckboxColumn = true;
    trackSpinner = true;
    showTitle = false;
    useCustomEmptyMessage = true;
    mainTitle = GC_CPC_POS_AvailablePrepaidCredits + ':';
    rowSelectionFor = "AvailablePrepaidCredits";
    availablePrepaidCredits = [];
    selectedRowDetails = [];
    stagedTransactions = [];

    // Summary fields under DataTableGeneric
    accountCurrencyIsoCode = '';
    prepaidCreditsApplied = '0';
    invoiceAmountRemaining = '0';
    currencyFormatter;

   /* START: Added for 31021 */

    @api showheader = false;
    // showSearchResult = 'slds-is-relative slds-show';
    showSearchResult = true;
    _handlerSearchClick;

    switchIcon = SLDS_ICONS + '/utility-sprite/svg/symbols.svg#switch';
    showCreditTableAccordion = false;
    redeemButtonDisabled = true;

    accountSearchInteractedWith = false;
    customerNumberInputInteractedWith = false;
    invoiceNumberInputInteractedWith = false;
    invoiceTypeSelectInteractedWith = false;
    workOrderNumberInputInteractedWith = false;
    invoiceAmountInputInteractedWith = false;
    catCreditAmtAppliedInputInteractedWith = false;
    contactSelectInteractedWith = false;
    contactOtherInputInteractedWith = false;

    accountSearchInpClasses = 'slds-m-bottom_small inputsearchstyle1 search-bar';
    customerNumberInpClasses = 'slds-m-bottom_small inputsearchstyle1';
    invoiceNumberInpClasses = 'slds-m-bottom_small inputsearchstyle1';
    invoiceTypeSelectClasses = 'selectBoxItype';
    workOrderInpClasses = 'slds-m-bottom_small inputsearchstyle1';
    invoiceAmountInpClasses = 'slds-m-bottom_small inputsearchstyle1';
    catCreditAmountAppliedInpClasses = 'slds-m-bottom_small inputsearchstyle1';
    contactSelectClasses = 'selectBoxCustomerContact';
    contactOtherInputClasses = 'slds-m-bottom_small inputsearchstyle1';

    showCreditsExceededError;
    showNegativeInvoiceBalanceRemainingError;
    showSpinner = false;

    @wire(getRecord, {
        recordId: USER_ID,
        fields: [USER_PORTAL_LOCALE, USER_CONTACT_ID, USER_CURRENCY_ISO_CODE]
    })
    wiredRecord({ error, data }) {
         if (data) {
            const localeFromApex = getFieldValue(data, USER_PORTAL_LOCALE);
            if (localeFromApex != null) {
                this.userPortalLocale = localeFromApex.replace('_', '-');
                // console.log('[SB] wiredRecord userPortalLocale: ', this.userPortalLocale);
                this.userContactId = getFieldValue(data, USER_CONTACT_ID);
                // console.log('[SB] wiredRecord userContactId: ', this.userContactId);
                this.userCurrencyIsoCode = getFieldValue(data, USER_CURRENCY_ISO_CODE);
                // console.log('[SB] wiredRecord userCurrencyIsoCode: ', this.userCurrencyIsoCode);
                this.currencyFormatter = new Intl.NumberFormat(
                    this.userPortalLocale,
                    {
                        style: 'currency',
                        currency: this.userCurrencyIsoCode,
                        currencyDisplay: "code",
                    }
                );
                const numberWithDecimalSeparator = 1.1;
                this.userCurrencyDecimalSeparator = Intl.NumberFormat(this.userPortalLocale)
                    .formatToParts(numberWithDecimalSeparator)
                    .find(part => part.type === 'decimal').value;
                this.isUserDataRetrieved = true;
                this.calculateSummaryFields();
            }
        }
    }

    @wire(getObjectInfo, { objectApiName: CPC_PREPAID_CREDIT_POS_ORDER_OBJECT })
    objectInfo;

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: CPC_DEALER_INVOICE_TYPE_FIELD
    })
    invoiceTypes;

    connectedCallback() {
        document.addEventListener('click', this._handlerSearchClick = this.closeSearchResult.bind(this));

        this.object = 'Account';
        this.fields = 'Name, AccountNumber, CPC_Prepaid_Credit_Account_Balance__c, CurrencyIsoCode, SOURCE__c';
        this.searches = ['Name', 'AccountNumber'];
        this.constraints = SEARCH_CONSTRAINTS;
        //console.log('[SB] constraints: ', this.constraints);
    }

    renderedCallback() {
        // console.log('invoiceTypes', this.invoiceTypes);
        // console.log('[SB] renderedCallback: ', JSON.stringify(this.selection));
        
        if (this.selection != null) {
            this.template.querySelector('c-gc-_-c-p-c-_-search-console').reload(false);
            this.template.querySelector('c-gc-_-c-p-c-_-search-data-table').reload(
                [Object.fromEntries([[VIEWABLE, this.selection],])]
            );

            this.showCreditTableAccordion = true;
        } else{
            this.showCreditTableAccordion = false;
        }

        // Using resetData() to set DataTableGeneric's tracked field 'trackSpin' to false
        if (this.trackSpinner) {
            // console.log('[SB] renderedCallback: resetData() for DataTableGeneric');
            this.trackSpinner = false;
            this.reloadDataTableGeneric([]);
        }
    }

    disconnectedCallback(){
        document.removeEventListener('click', this._handlerSearchClick);
    }

    reloadDataTableGeneric(data) {
        // console.log('[SB] Reloading DataTableGeneric with: ' + JSON.stringify(data));
        const dataTableGeneric = this.template.querySelector('c-gc-_-c-a-_-data-table-generic');
        dataTableGeneric?.resetData();
        dataTableGeneric?.initDataLoad(data, true);
    }

    currencyToDecimalFormat(num) {
        let formattedNumber = '';
        if (this.userCurrencyDecimalSeparator == ',') {
            formattedNumber = num.replace(/[^0-9 \,]/g, '')?.trim().replace(',', '.'); 
        } else if (this.userCurrencyDecimalSeparator == '.') {
            formattedNumber = num.replace(/[^0-9 \.]/g, '')?.trim();
        } else {
           // console.log('[SB] currencyToDecimalFormat - unusual decimal separator: ' + this.userCurrencyDecimalSeparator);
        }
        return parseFloat(formattedNumber);
    }

    decimalToCurrencyFormat(num) {
        if (this.currencyFormatter != undefined) {
            return this.currencyFormatter.format(num).replace(this.userCurrencyIsoCode, '')?.trim();
        }
        return num;
    }

    resetFields() {
        // Clear input fields
        this.inputCustomerContact = CUSTOMER_CONTACT_NONE;
        this.customerNumber = '';
        this.invoiceNumber = '';
        this.invoiceType = '';
        this.workOrderNumber = '';
        this.customerContactOther = '';
        this.invoiceAmount = '';
        this.catCreditAmountApplied = '';
        this.contactVerified = false;
        // Clear summary fields
        this.prepaidCreditsApplied = '0';
        this.invoiceAmountRemaining = '0';
        this.calculateSummaryFields();
        // Disable interactions and requirements
        this.accountSearchInteractedWith = false;
        this.customerNumberInputInteractedWith = false;
        this.invoiceNumberInputInteractedWith = false;
        this.invoiceTypeSelectInteractedWith = false;
        this.invoiceAmountInputInteractedWith = false;
        this.catCreditAmtAppliedInputInteractedWith = false;
        this.contactSelectInteractedWith = false;

        this.showAccountRequiredMessage = false;
        this.isCustomerContactRequired = false;
        this.isCustomerContactOtherRequired = false;
        this.isCustomerNumberRequired = false;
        this.isInvoiceNumberRequired = false;
        this.isInvoiceTypeRequired = false;
        this.isWorkOrderRequired = false;
        this.isInvoiceAmountRequired = false;
        this.isCatCreditAmountAppliedRequired = false;
        this.isContactVerifiedRequired = false;
        // Disable label showing
        this.ShowLabelForInputDCN = false;
        this.ShowLabelForInputInum = false;
        this.ShowLabelForInputItype = false;
        this.ShowLabelForInputWO = false;
        this.ShowLabelForInputIA = false;
        this.ShowLabelForInputCCA = false;
        this.showCustomerContactOther = false;
        // Reset select options
        let invoiceTypeCmp = this.template.querySelector(".selectBoxItype");
        invoiceTypeCmp.selectedIndex = 0;
        this.availableCustomerContacts = [];
        let customerContactCmp = this.template.querySelector(".selectBoxCustomerContact");
        customerContactCmp.selectedIndex = 0;
    }

    resetPage() {
        // Reset fields
        this.resetFields();
        // Reset sub-components
        this.template.querySelector('c-gc-_-c-p-c-_-search-console')?.reset();
        this.template.querySelector('c-gc-_-c-p-c-_-search-data-table')?.reload(null);
        this.availablePrepaidCredits = [];
        this.reloadDataTableGeneric(this.availablePrepaidCredits);
        this.template.querySelector('c-gc-_-c-a-_-data-table-generic')?.applySortData(undefined, undefined);
        this.selection = null;
        this.checkIfRequiredFieldsPopulated();
        this.checkIfAccountIsPopulated();
    }

    resetAccountSelection(){
        // this.accountSearchInteractedWith = true;
        this.template.querySelector('c-gc-_-c-p-c-_-search-console')?.reset();
        this.template.querySelector('c-gc-_-c-p-c-_-search-data-table')?.reload(null);
        this.template.querySelector('c-gc-_-c-a-_-data-table-generic')?.applySortData(undefined, undefined);
        this.selection = null;
        this.checkIfAccountIsPopulated();
    }

    handleObjects(event) {
        this.resultTablePosition = 'slds-is-absolute';
        this.selection = null;  // Clear current selected row
        let searchResults = event.detail;
        // console.log('[SB] handleObjects searchResults: ' + JSON.stringify(searchResults));
        if (searchResults === 'NotResultsFound') {
            this.objects = [Object.fromEntries([[VIEWABLE, NO_RESULTS_FOUND_LABEL],])]; //US 105851 - changed from hard coded value to label
        } else {
            const locale = this.userPortalLocale;
            const code = this.userCurrencyIsoCode;
            searchResults = JSON.parse(JSON.stringify(searchResults));
            searchResults.forEach(function (item) {
                item.UserPortalLocale = locale;
                item.UserCurrencyIsoCode = code;
            });
            this.objects = searchResults.map(x => Object.fromEntries([[VIEWABLE, x],]));
        }
    }

    handleRowClick(event) {
        // Reset fields
        this.resetFields();
        this.resultTablePosition = 'slds-is-relative';
        // [SB] This event is dispatched by 'gc_CPC_SearchDataTable' child component
        this.selection = event.detail;
        this.checkIfAccountIsPopulated();
        // console.log('[SB] handleRowClick: ' + JSON.stringify(this.selection));
        // Get Prepaid Credits for the selected Account
        this.accountCurrencyIsoCode = this.selection.CurrencyIsoCode;
        const accountID = this.selection.Id;
        // console.log('Getting Prepaid Credits for Account: ' + accountID);
        getPrepaidCredits({
            accountID : accountID
        }).then((result) => {
            // console.log('getPrepaidCredits result: ', JSON.stringify(result));
            this.availablePrepaidCredits = JSON.parse(JSON.stringify(result));
            this.availablePrepaidCredits.forEach(function (row) {
                if (row.CPC_Prepaid_Program__r != undefined) {
                    row.ProgramName = row.CPC_Prepaid_Program__r.CPC_Program_Short_Name_EXT_ID__c;
                }
                row.AmountApplied = 0; // TODO: Calculate this!!!
            });
            // console.log(this.availablePrepaidCredits);
            this.reloadDataTableGeneric(this.availablePrepaidCredits);
            // If data is available, apply default sorted column and direction
            if (this.availablePrepaidCredits.length) {
                this.template.querySelector('c-gc-_-c-a-_-data-table-generic').applySortData('CPC_Expiration_Date__c', 'asc');
            }
        }).catch((error) => {
           // console.log("Error in getPrepaidCredits: ", error);
        });
        // Get Customer Contacts for the selected Account
        // console.log('Getting Customer Contacts for Account: ' + accountID);
        getCustomerContacts({
            accountID : accountID
        }).then((result) => {
            // console.log('getCustomerContacts result: ', JSON.stringify(result));
            this.availableCustomerContacts = result;
        }).catch((error) => {
           // console.log("Error in getCustomerContacts: ", error);
        });
    }

    handleSubmit(event) {
        this.showSpinner = true;
        this.createStagedTransactions();
        // console.log('Creating POS Order');
        createOrder({
            dealerCustomerNumber : this.customerNumber,
            dealerInvoiceNumber : this.invoiceNumber,
            dealerInvoiceType : this.invoiceType,
            dealerWorkOrderNumber : this.workOrderNumber,
            dealerInvoiceAmount : this.currencyToDecimalFormat(this.invoiceAmount),
            accountID : this.selection.Id,
            contactID : this.userContactId,
            serializedTransactionList : JSON.stringify(this.stagedTransactions),
            customerContactName : this.inputCustomerContact == GP_Other ? this.customerContactOther : this.inputCustomerContact                
        }).then((result) => {
            // console.log('createOrder result: ', result);
            if (result == EMPTY_DEALER_LOCATION) {
                const evt = new ShowToastEvent({
                    message: GC_CPC_POS_DealerLocationError,
                    variant: 'error',
                    mode: 'sticky'
                });
                this.dispatchEvent(evt);
            } else {
                const evt = new ShowToastEvent({
                    message: GC_CPC_POS_OrderProcessed?.trim() + ' ' + result,
                    variant: 'success',
                    mode: 'sticky'
                });
                this.dispatchEvent(evt);
            }
            this.showSpinner = false;
        }).catch((error) => {
            // console.log('createOrder error: ', error);
            let errorMessage = error.body.message;
            let toastMessage = GC_CPC_POS_UnexpectedErrorRefreshPage;
            if (errorMessage.indexOf(AMOUNT_REMAINING_VALIDATION) != -1) {
                let splittedMessages = errorMessage.split('$', 3);
                if (splittedMessages.length > 1) {
                    let ppcNumberFromApex = splittedMessages[1];
                    if (this.stagedTransactions.some(item => item.ppcNumber === ppcNumberFromApex)) {
                        toastMessage = GC_CPC_POS_InsufficientCreditBalance + ' ' + ppcNumberFromApex + '. ' + GC_CPC_POS_RefreshToViewLatestBalance;
                    }
                }
            }
            // console.log(toastMessage);
            const evt = new ShowToastEvent({
                message: toastMessage,
                variant: 'error',
                mode: 'sticky'
            });
            this.dispatchEvent(evt);
            this.showSpinner = false;
        });
        // console.log('Resetting POS Page');
        this.resetPage();
    }

    toggleContactVerification(event) {
        this.contactVerified = event.target.checked;
        this.toggleSubmitButton();
    }

    updateCustomerNumber(event) {
        this.customerNumber = event.target.value;
        this.ShowLabelForInputDCN = this.customerNumber == '' ? false : true;
        this.checkIfRequiredFieldsPopulated();
    }

    updateInvoiceNumber(event) {
        this.invoiceNumber = event.target.value;
        this.ShowLabelForInputInum = this.invoiceNumber == '' ? false : true;
        this.checkIfRequiredFieldsPopulated();
    }

    updateWorkOrderNumber(event) {
        this.workOrderNumber = event.target.value;
        this.ShowLabelForInputWO = this.workOrderNumber == '' ? false : true;
        this.checkIfRequiredFieldsPopulated();
    }

    updateInvoiceAmount(event) {
        let inputValue = event.target.value;
        if (this.userCurrencyDecimalSeparator == ',') {
            inputValue = inputValue.replace(/[^0-9 \,]/g, '')?.trim();
        } else if (this.userCurrencyDecimalSeparator == '.') {
            inputValue = inputValue.replace(/[^0-9 \.]/g, '')?.trim();
        } else {
            // console.log('[SB] Unusual decimal separator: ' + this.userCurrencyDecimalSeparator);
            inputValue = '';
        }
        if (inputValue != '') {
            let inputParts = inputValue.split(this.userCurrencyDecimalSeparator, 2);
            if (this.currencyFormatter != undefined) {
                const formattedValue = this.currencyFormatter.format(inputParts[0]).replace(this.userCurrencyIsoCode, '')?.trim();
                const formattedParts = formattedValue.split(this.userCurrencyDecimalSeparator, 2);
                let constructedValue = formattedParts[0];
                if (inputParts.length > 1) {
                    constructedValue += this.userCurrencyDecimalSeparator;
                    constructedValue += inputParts[1].substring(0, 2);
                }
                this.invoiceAmount = constructedValue;
            } else {
                this.invoiceAmount = '';
            }
        } else {
            this.invoiceAmount = '';
        }
        this.ShowLabelForInputIA = this.invoiceAmount == '' ? false : true;
        this.calculateSummaryFields();
        this.checkIfRequiredFieldsPopulated();
    }

    updateCatCreditAmountApplied(event) {
        let inputValue = event.target.value;
        if (this.userCurrencyDecimalSeparator == ',') {
            inputValue = inputValue.replace(/[^0-9 \,]/g, '')?.trim();
        } else if (this.userCurrencyDecimalSeparator == '.') {
            inputValue = inputValue.replace(/[^0-9 \.]/g, '')?.trim();
        } else {
            // console.log('[SB] Unusual decimal separator: ' + this.userCurrencyDecimalSeparator);
            inputValue = '';
        }
        if (inputValue !== '') {
            let inputParts = inputValue.split(this.userCurrencyDecimalSeparator, 2);
            if (this.currencyFormatter != undefined) {
                const formattedValue = this.currencyFormatter.format(inputParts[0]).replace(this.userCurrencyIsoCode, '')?.trim();
                const formattedParts = formattedValue.split(this.userCurrencyDecimalSeparator, 2);
                let constructedValue = formattedParts[0];
                if (inputParts.length > 1) {
                    constructedValue += this.userCurrencyDecimalSeparator;
                    constructedValue += inputParts[1].substring(0, 2);
                }
                this.catCreditAmountApplied = constructedValue;
            } else {
                this.catCreditAmountApplied = '';
            }
        } else {
            this.catCreditAmountApplied = '';
        }

        if(this.catCreditAmountApplied == ''){
            this.ShowLabelForInputCCA = false;
            this.prepaidCreditsApplied = '0';
        } else{
            this.ShowLabelForInputCCA = true;
            this.prepaidCreditsApplied = this.catCreditAmountApplied;
        }

        this.calculateSummaryFields();
        this.checkIfRequiredFieldsPopulated();
    }

    updateInvoiceType(event) {
        // console.log('[SB] showLabelItype');
        this.invoiceType = event.target.value;
        this.ShowLabelForInputItype = this.invoiceType == '' ? false : true;
        this.checkIfRequiredFieldsPopulated();
    }

    handleCustomerContact(event) {
        // console.log('[SB] handleCustomerContact');
        this.inputCustomerContact = event.target.value;
        this.isCustomerContactRequired = (this.inputCustomerContact == CUSTOMER_CONTACT_NONE) ? true : false;
        if(this.inputCustomerContact == GP_Other){
            this.showCustomerContactOther = true;
        } else{
            this.showCustomerContactOther = false;
            this.customerContactOther = '';
            this.isCustomerContactOtherRequired = false;
        }
        this.contactOtherInputInteractedWith = false;
        this.checkIfRequiredFieldsPopulated();
    }

    updateCustomerContactOther(event) {
        // console.log('[SB] handleCustomerContact Other');
        this.customerContactOther = event.target.value;
        this.isCustomerContactOtherRequired = this.customerContactOther == '' ? true : false;
        this.checkIfRequiredFieldsPopulated();
    }
    
    handleSearchClickEvent(event) {
        if(this.selection){
            document.removeEventListener('click', this._handlerSearchClick);
        }
        event.stopPropagation();
        this.template.querySelector('c-gc-_-c-p-c-_-search-data-table')?.handleSearchSection(true);
        // this.showSearchResult = 'slds-is-relative slds-show';
        this.showSearchResult = true;
        return false;
    }
    
    closeSearchResult() {
        this.template.querySelector('c-gc-_-c-p-c-_-search-data-table')?.handleSearchSection(false);
        // this.showSearchResult = 'slds-is-relative slds-hide';
        this.showSearchResult = false;
    }

    toggleSection(event){
        let sectionElement = event.currentTarget.parentElement; 
        sectionElement.classList.toggle("slds-is-open");
    }

    interactWithAccountSearch(){
        if(!this.accountSearchInteractedWith){
            this.accountSearchInteractedWith = true;
        }
    }

    interactWithCustomerNumberInput(){
        if(!this.customerNumberInputInteractedWith){
            this.customerNumberInputInteractedWith = true;
        }

        //Need to check this separately upon entering this field since we can't use onblur
        //on the account search components
        if(this.accountSearchInteractedWith){
            this.checkIfAccountIsPopulated(); 
        }
    }

    interactWithInvoiceNumberInput(){
        if(!this.invoiceNumberInputInteractedWith){
            this.invoiceNumberInputInteractedWith = true;
        }

        //Need to check this separately upon entering this field since we can't use onblur
        //on the account search components
        if(this.accountSearchInteractedWith){
            this.checkIfAccountIsPopulated(); 
        }
    }

    interactWithInvoiceTypeSelect(){
        if(!this.invoiceTypeSelectInteractedWith){
            this.invoiceTypeSelectInteractedWith = true;
        }

        //Need to check this separately upon entering this field since we can't use onblur
        //on the account search components
        if(this.accountSearchInteractedWith){
            this.checkIfAccountIsPopulated(); 
        }
    }

    interactWithWorkOrderNumberInput(){
        if(!this.workOrderNumberInputInteractedWith){
            this.workOrderNumberInputInteractedWith = true;
        }

        //Need to check this separately upon entering this field since we can't use onblur
        //on the account search components
        if(this.accountSearchInteractedWith){
            this.checkIfAccountIsPopulated(); 
        }
    }

    interactWithInvoiceAmountInput(){
        if(!this.invoiceAmountInputInteractedWith){
            this.invoiceAmountInputInteractedWith = true;
        }

        //Need to check this separately upon entering this field since we can't use onblur
        //on the account search components
        if(this.accountSearchInteractedWith){
            this.checkIfAccountIsPopulated(); 
        }
    }

    interactWithCatCreditAmountAppliedInput(){
        if(!this.catCreditAmtAppliedInputInteractedWith){
            this.catCreditAmtAppliedInputInteractedWith = true;
        }

        //Need to check this separately upon entering this field since we can't use onblur
        //on the account search components
        if(this.accountSearchInteractedWith){
            this.checkIfAccountIsPopulated(); 
        }
    }

    interactWithContactSelect(){
        if(!this.contactSelectInteractedWith){
            this.contactSelectInteractedWith = true;
        }

        //Need to check this separately upon entering this field since we can't use onblur
        //on the account search components
        if(this.accountSearchInteractedWith){
            this.checkIfAccountIsPopulated(); 
        }
    }

    interactWithContactOtherInput(){
        if(!this.contactOtherInputInteractedWith){
            this.contactOtherInputInteractedWith = true;
        }

        //Need to check this separately upon entering this field since we can't use onblur
        //on the account search components
        if(this.accountSearchInteractedWith){
            this.checkIfAccountIsPopulated(); 
        }
    }

    checkIfRequiredFieldsPopulated(){
        if(this.customerNumberInputInteractedWith && this.customerNumber === ''){
            this.isCustomerNumberRequired = true;
            this.customerNumberInpClasses = 'slds-m-bottom_small inputsearchstyle1 input-field-error';
        } else{
            this.isCustomerNumberRequired = false;
            this.customerNumberInpClasses = 'slds-m-bottom_small inputsearchstyle1';
        }

        if(this.invoiceNumberInputInteractedWith && this.invoiceNumber === ''){
            this.isInvoiceNumberRequired = true;
            this.invoiceNumberInpClasses = 'slds-m-bottom_small inputsearchstyle1 input-field-error';
        } else{
            this.isInvoiceNumberRequired = false;
            this.invoiceNumberInpClasses = 'slds-m-bottom_small inputsearchstyle1';
        }

        if(this.invoiceTypeSelectInteractedWith && this.invoiceType === ''){
            this.isInvoiceTypeRequired = true;
            this.invoiceTypeSelectClasses = 'selectBoxItype input-field-error';
        } else{
            this.isInvoiceTypeRequired = false;
            this.invoiceTypeSelectClasses = 'selectBoxItype';
        }

        if(this.invoiceTypeSelectInteractedWith && this.workOrderNumber === '' && (this.invoiceType === 'SERVICE ONLY' || this.invoiceType === 'PARTS AND SERVICE')){
            this.isWorkOrderRequired = true;
            this.workOrderInpClasses = 'slds-m-bottom_small inputsearchstyle1 input-field-error';
        } else{
            this.isWorkOrderRequired = false;
            this.workOrderInpClasses = 'slds-m-bottom_small inputsearchstyle1';
        }

        if(this.invoiceAmountInputInteractedWith && (this.invoiceAmount === '' || this.invoiceAmount === '0')){
            this.isInvoiceAmountRequired = true;
            this.invoiceAmountInpClasses = 'slds-m-bottom_small inputsearchstyle1 input-field-error';
        } else{
            this.isInvoiceAmountRequired = false;
            this.invoiceAmountInpClasses = 'slds-m-bottom_small inputsearchstyle1';
        }

        if(this.catCreditAmtAppliedInputInteractedWith && (this.catCreditAmountApplied === '' || this.catCreditAmountApplied === '0')){
            this.isCatCreditAmountAppliedRequired = true;
            this.catCreditAmountAppliedInpClasses = 'slds-m-bottom_small inputsearchstyle1 input-field-error';
        } else{
            this.isCatCreditAmountAppliedRequired = false;
            this.catCreditAmountAppliedInpClasses = 'slds-m-bottom_small inputsearchstyle1';
        }

        if(this.contactSelectInteractedWith && this.inputCustomerContact === CUSTOMER_CONTACT_NONE){
            this.isCustomerContactRequired = true;
            this.contactSelectClasses = 'selectBoxCustomerContact input-field-error';
        } else{
            this.isCustomerContactRequired = false;
            this.contactSelectClasses = 'selectBoxCustomerContact';
        }

        if(this.contactSelectInteractedWith && this.inputCustomerContact === GP_Other && this.customerContactOther === ''){
            this.isCustomerContactOtherRequired = true;
            this.contactOtherInputClasses = 'slds-m-bottom_small inputsearchstyle1 input-field-error';
        } else{
            this.isCustomerContactOtherRequired = false;
            this.contactOtherInputClasses = 'slds-m-bottom_small inputsearchstyle1';
        }

        this.toggleSubmitButton();
    }

    checkIfAccountIsPopulated(){
        // console.log('account Id', this.selection?.Id, 'accountSearchInteractedWith', this.accountSearchInteractedWith);
        if(this.accountSearchInteractedWith && !this.selection?.Id){
            // console.log('test');
            this.showAccountRequiredMessage = true;
            this.accountSearchInpClasses = 'slds-m-bottom_small inputsearchstyle1 search-bar input-field-error';
        } else{
            this.showAccountRequiredMessage = false;
            this.accountSearchInpClasses = 'slds-m-bottom_small inputsearchstyle1 search-bar';
        }

        this.toggleSubmitButton();
    }

    calculateSummaryFields(){
        if (this.currencyFormatter != undefined) {
            let creditsApplied = this.currencyToDecimalFormat(this.prepaidCreditsApplied);
            let amountRemaining = this.currencyToDecimalFormat(this.invoiceAmount == '' ? '0' : this.invoiceAmount) - creditsApplied;
            this.prepaidCreditsApplied = this.decimalToCurrencyFormat(creditsApplied);
            this.invoiceAmountRemaining = this.decimalToCurrencyFormat(amountRemaining);

            if(creditsApplied > this.selection?.CPC_Prepaid_Credit_Account_Balance__c){
                this.showCreditsExceededError = true;
            } else{
                this.showCreditsExceededError = false;
            }

            if(amountRemaining < 0){
                this.showNegativeInvoiceBalanceRemainingError = true;
            } else{
                this.showNegativeInvoiceBalanceRemainingError = false;
            }
        }
    }

    toggleSubmitButton(){
        if(this.selection?.Id !== '' &&
            this.selection?.Id !== undefined &&
            this.selection?.Id !== null &&
            this.customerNumber !== '' &&
            this.invoiceNumber !== '' &&
            this.invoiceType !== '' &&
            (this.workOrderNumber !== '' || 
            (this.workOrderNumber === '' && this.invoiceType !== 'SERVICE ONLY' && this.invoiceType !== 'PARTS AND SERVICE')) && 
            this.invoiceAmount !== '' && this.invoiceAmount !== '0' &&
            this.catCreditAmountApplied !== '' && this.catCreditAmountApplied !== '0' &&
            ((this.inputCustomerContact !== CUSTOMER_CONTACT_NONE && this.inputCustomerContact !== GP_Other) ||
            (this.inputCustomerContact === GP_Other && this.customerContactOther !== '')) &&
            this.contactVerified === true &&
            this.showCreditsExceededError === false &&
            this.showNegativeInvoiceBalanceRemainingError === false
        ){
            this.redeemButtonDisabled = false;
        } else{
            this.redeemButtonDisabled = true;
        }
    }

    createStagedTransactions(){
        // console.log('availablePrepaidCredits', this.availablePrepaidCredits);
        this.stagedTransactions = [];
        const amountApplied = this.currencyToDecimalFormat(this.prepaidCreditsApplied);
        let amountAppliedRemaining = amountApplied;
        for(let i = 0; i < this.availablePrepaidCredits.length && amountAppliedRemaining > 0; i++){
            let catCreditObj = JSON.parse(JSON.stringify(this.availablePrepaidCredits[i]));
            if(catCreditObj.CPC_Amount_Remaining__c >= amountAppliedRemaining){ //10000 //1000
                this.stagedTransactions.push(this.createStagedTransaction(catCreditObj, amountAppliedRemaining));
                amountAppliedRemaining = 0;
            } else{ //1000 //10000
                this.stagedTransactions.push(this.createStagedTransaction(catCreditObj, catCreditObj.CPC_Amount_Remaining__c));
                amountAppliedRemaining -= catCreditObj.CPC_Amount_Remaining__c;
            }
        }
        // console.log('stagedTransactions', this.stagedTransactions);
    }

    createStagedTransaction(catCreditObj, amountApplied){
        let stagedTransaction = {
            catCreditId: catCreditObj.Id,
            catCreditName: catCreditObj.Name, 
            amountApplied : amountApplied,
            remainingBalance: catCreditObj.CPC_Amount_Remaining__c - amountApplied
        };
        return stagedTransaction;
    }
}