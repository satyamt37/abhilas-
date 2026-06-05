import { LightningElement, api, wire, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';

// Import transaction field configuration
import { getTransactionTemplate, INVOICE_TYPE_OPTIONS, FINANCING_OFFER_OPTIONS } from './transactionFieldConfig';

// Import GACCA Apex Controllers
import getMemberBalance from '@salesforce/apex/GACCA_POS_SearchController.getMemberBalance';
import getMemberBalanceStandard from '@salesforce/apex/GACCA_POS_SearchController.getMemberBalanceStandard';
import getCustomerContacts from '@salesforce/apex/GACCA_POS_SearchController.getCustomerContacts';
import createOrder from '@salesforce/apex/GACCA_POS_OrderController.createOrder'; // Production method
import createBatchOrders from '@salesforce/apex/GACCA_POS_OrderController.createBatchOrders'; // Batch processing method

// Import custom labels (using correct lowercase gc_ prefix)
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
import CUSTOMER_CONTACT_NONE from "@salesforce/label/c.gc_CPC_POS_None";
import GC_CPC_Process_Sale from "@salesforce/label/c.gc_CPC_Process_Sale";
import GC_CPC_POS_PrepaidCreditsApplied from "@salesforce/label/c.gc_CPC_POS_PrepaidCreditsApplied";
import GC_CPC_POS_InvoiceBalanceRemaining from "@salesforce/label/c.gc_CPC_POS_InvoiceBalanceRemaining";
import GC_CPC_POS_No_Active_CC_Available from "@salesforce/label/c.gc_CPC_POS_No_Active_CC_Available";
import GP_Other from "@salesforce/label/c.Gc_pos_other";
import Account_Details_Label from "@salesforce/label/c.CPC_POS_AccountDetails";
import Account_Required_Label from "@salesforce/label/c.CPC_POS_AccountRequired";
import View_Cat_Credits_Label from "@salesforce/label/c.gc_CPC_POS_AvailablePrepaidCredits";
import Cat_Credits_Order_Details_Label from "@salesforce/label/c.GC_CPC_Order_Details";
import Cat_Credits_Amount_to_Apply_Label from "@salesforce/label/c.gc_CPC_POS_PrepaidCreditsApplied";
import Cat_Credits_Amount_to_Apply_Req_Label from "@salesforce/label/c.gc_CPC_POS_InvoiceAmountReq";
import Amount_to_Apply_Cant_Exceed_Balance_Label from "@salesforce/label/c.gc_CPC_POS_CreditAmountError";
import Amount_to_Apply_Cant_Exceed_Invoice_Amount_Label from "@salesforce/label/c.gc_CPC_POS_CreditAmountError";
import Apply_Cat_Credits_Label from "@salesforce/label/c.gc_CPC_POS_Redeem";
import GC_CPC_Verify_Identity from "@salesforce/label/c.GC_CPC_Verify_Identity";
import GC_CPC_Verify_Identity_Error from "@salesforce/label/c.GC_CPC_Verify_Identity_Error";
import GC_CPC_POS_AvailablePrepaidCredits from "@salesforce/label/c.gc_CPC_POS_AvailablePrepaidCredits";
import GC_CPC_POS_PPC_Number from "@salesforce/label/c.gc_CPC_POS_PPC_Number";
import GC_CPC_POS_Expiration_Date from "@salesforce/label/c.gc_CPC_POS_ExpirationDate";
import GC_CPC_POS_Program_Name from "@salesforce/label/c.gc_CPC_POS_ProgramName";
import GC_CPC_POS_Available_Balance from "@salesforce/label/c.gc_CPC_POS_AvailableBalance";
import GC_CPC_POS_OrderProcessed from "@salesforce/label/c.gc_CPC_POS_OrderProcessed";
import GC_CPC_POS_DealerLocationError from "@salesforce/label/c.gc_CPC_POS_DealerLocationError";
import GC_CPC_POS_UnexpectedErrorRefreshPage from "@salesforce/label/c.gc_CPC_POS_UnexpectedErrorRefreshPage";
import GC_CPC_POS_InsufficientCreditBalance from "@salesforce/label/c.gc_CPC_POS_InsufficientCreditBalance";
import GC_CPC_POS_RefreshToViewLatestBalance from "@salesforce/label/c.gc_CPC_POS_RefreshToViewLatestBalance";

// Import static resources
import SLDS_ICONS from '@salesforce/resourceUrl/SLDS_Icons';

// Import User schema
import USER_ID from '@salesforce/user/Id';
import USER_CONTACT_ID from '@salesforce/schema/User.ContactId';
import USER_PORTAL_LOCALE from '@salesforce/schema/User.PortalRole';
import USER_CURRENCY_ISO_CODE from '@salesforce/schema/User.DefaultCurrencyIsoCode';

// Constants
const VIEWABLE = 'result';
const SEARCH_CONSTRAINTS = [
    {
        'field_name': 'RecordType.DeveloperName',
        'constraint_type': 'INCLUDES',
        'value_set': ['Cat_Credit_Account_Type']
    }
];
const AMOUNT_REMAINING_VALIDATION = 'AMOUNT_REMAINING_VALIDATION';
const EMPTY_DEALER_LOCATION = 'EMPTY_DEALER_LOCATION';

// Data table columns for loyalty balance display
const columns = [
    { label: 'Membership Number', fieldName: 'membershipNumber', type: 'text' },
    { label: 'Program Name', fieldName: 'programName', type: 'text' },
    { label: 'Available Points', fieldName: 'availablePoints', type: 'number' }
];

export default class Gacca_POS_ProcessSale extends LightningElement {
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
    userContactId;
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
    mainTitle = 'Loyalty Cloud Balance:';
    rowSelectionFor = "AvailablePrepaidCredits";
    memberBalance = null;
    catCreditBalanceValue = 0; // Actual balance from Loyalty Cloud query
    availablePrepaidCredits = [];
    selectedRowDetails = [];

    // Summary fields under DataTableGeneric
    accountCurrencyIsoCode = '';
    prepaidCreditsApplied = '0';
    invoiceAmountRemaining = '0';
    currencyFormatter;

   /* START: Added for 31021 */

    @api showheader = false;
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

    // Transaction Management - Multiple Transactions Support
    @track transactions = []; // Array of transaction objects
    @track activeTransactionSections = []; // Accordion sections to keep open
    addTransactionDisabled = false; // Control Add Transaction button
    
    // Show delete button only when there are multiple transactions
    get showDeleteButton() {
        return this.transactions.length > 1;
    }

    // Picklist options
    get invoiceTypeOptions() {
        return INVOICE_TYPE_OPTIONS;
    }
    
    get financingOfferOptions() {
        return FINANCING_OFFER_OPTIONS;
    }

    // Calculated summary fields
    get transactionCount() {
        return this.transactions.length;
    }

    get totalInvoiceAmount() {
        const total = this.transactions.reduce((sum, txn) => {
            return sum + (this.currencyToDecimalFormat(txn.invoiceTotal || '0') || 0);
        }, 0);
        return this.decimalToCurrencyFormat(total);
    }

    get totalCatCreditsApplied() {
        const total = this.transactions.reduce((sum, txn) => {
            return sum + (this.currencyToDecimalFormat(txn.catCreditsAmount || '0') || 0);
        }, 0);
        return this.decimalToCurrencyFormat(total);
    }

    get totalCommercialCreditApplied() {
        const total = this.transactions.reduce((sum, txn) => {
            return sum + (this.currencyToDecimalFormat(txn.catCommercialAccountAmount || '0') || 0);
        }, 0);
        return this.decimalToCurrencyFormat(total);
    }

    get catCreditBalance() {
        // Use real balance from Loyalty Cloud query
        return this.catCreditBalanceValue || 0;
    }

    get showSearchResultsTable() {
        // Show search results only when there are results AND no account selected
        return this.showSearchResult && !this.selection;
    }

    get commercialCreditLimit() {
        // Placeholder - to be implemented with actual field
        return '100000';
    }

    get commercialCreditAvailable() {
        // Placeholder - to be implemented with actual field
        return '90000';
    }

    get formattedCreditLimit() {
        return this.formatCurrency(this.commercialCreditLimit);
    }

    get formattedCreditAvailable() {
        return this.formatCurrency(this.commercialCreditAvailable);
    }

    get formattedCatCreditBalance() {
        return this.formatCurrency(this.catCreditBalance);
    }

    formatCurrency(value) {
        if (!value && value !== 0) return '0';
        const num = typeof value === 'string' ? parseFloat(value) : value;
        return num.toLocaleString('en-US', { minimumFractionDigits: 0, maximumFractionDigits: 0 });
    }

    get maskedAccountNumber() {
        // Mask RR_Loyalty_Account_Number__c showing only last 5 digits
        // Format: ****** ***** 23456
        if (!this.selection?.RR_Loyalty_Account_Number__c) {
            return '';
        }
        const accountNum = this.selection.RR_Loyalty_Account_Number__c.toString();
        if (accountNum.length <= 5) {
            return accountNum;
        }
        const last5 = accountNum.slice(-5);
        const maskedPart = '****** *****';
        return maskedPart + ' ' + last5;
    }

    get maskedCommercialAccountNumber() {
        // Mask AccountNumber showing only last 4 digits
        // Format: **** **** **** 1234
        if (!this.selection?.AccountNumber) {
            return '';
        }
        const accountNum = this.selection.AccountNumber.toString();
        if (accountNum.length <= 4) {
            return accountNum;
        }
        const last4 = accountNum.slice(-4);
        const maskedPart = '**** **** ****';
        return maskedPart + ' ' + last4;
    }

    get displayCurrencyCode() {
        // Return currency code with fallback for display
        return this.accountCurrencyIsoCode || this.userCurrencyIsoCode || 'USD';
    }

    get disableProcessSaleButton() {
        return this.redeemButtonDisabled;
    }

    // Invoice type picklist - hard-coded values (not using old data model)
    // These will be stored in TransactionJournal.Invoice_Type__c once field is created
    get invoiceTypes() {
        return {
            data: {
                values: [
                    { label: 'Parts Only', value: 'PARTS ONLY' },
                    { label: 'Service Only', value: 'SERVICE ONLY' },
                    { label: 'Parts and Service', value: 'PARTS AND SERVICE' }
                ]
            }
        };
    }

    // Data table pagination properties (referenced in HTML)
    pageSizeVisibleInDataTable = false;
    peginationVisibleInDataTable = false;

    @wire(getRecord, {
        recordId: USER_ID,
        fields: [USER_PORTAL_LOCALE, USER_CONTACT_ID, USER_CURRENCY_ISO_CODE]
    })
    wiredRecord({ error, data }) {
         if (data) {
            const localeFromApex = getFieldValue(data, USER_PORTAL_LOCALE);
            if (localeFromApex != null) {
                this.userPortalLocale = localeFromApex.replace('_', '-');
                this.userContactId = getFieldValue(data, USER_CONTACT_ID);
                this.userCurrencyIsoCode = getFieldValue(data, USER_CURRENCY_ISO_CODE);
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

    connectedCallback() {
        console.log(' GACCA (NEW) LOYALTY CLOUD COMPONENT LOADED - Enable_Loyalty_Cloud__c is TRUE');
        console.log('%c NEW GACCA Component Active', 'background: green; color: white; font-size: 16px; padding: 5px;');
        
        document.addEventListener('click', this._handlerSearchClick = this.closeSearchResult.bind(this));

        this.object = 'Account';
        this.fields = 'Name, AccountNumber, CurrencyIsoCode, SOURCE__c';
        this.searches = ['Name', 'AccountNumber'];
        this.constraints = SEARCH_CONSTRAINTS;

        // Initialize with one empty transaction
        this.transactions = [getTransactionTemplate(1)];
        this.activeTransactionSections = [this.transactions[0].id];
    }

    renderedCallback() {
        if (this.selection != null) {
            this.template.querySelector('c-gacca-_-p-o-s-_-search-console')?.reload(false);
            this.template.querySelector('c-gc-_-c-p-c-_-search-data-table')?.reload(
                [Object.fromEntries([[VIEWABLE, this.selection],])]
            );

            this.showCreditTableAccordion = true;
        } else{
            this.showCreditTableAccordion = false;
        }

        // Using resetData() to set DataTableGeneric's tracked field 'trackSpin' to false
        if (this.trackSpinner) {
            this.trackSpinner = false;
            this.reloadDataTableGeneric([]);
        }
    }

    disconnectedCallback(){
        document.removeEventListener('click', this._handlerSearchClick);
    }

    reloadDataTableGeneric(data) {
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
        
        // Reset transactions to single empty transaction
        this.transactions = [getTransactionTemplate(1)];
        this.activeTransactionSections = [this.transactions[0].id];
        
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
        if (invoiceTypeCmp) invoiceTypeCmp.selectedIndex = 0;
        this.availableCustomerContacts = [];
        let customerContactCmp = this.template.querySelector(".selectBoxCustomerContact");
        if (customerContactCmp) customerContactCmp.selectedIndex = 0;
    }

    resetPage() {
        // Reset fields
        this.resetFields();
        // Reset sub-components
        this.template.querySelector('c-gacca-_-p-o-s-_-search-console')?.reset();
        this.template.querySelector('c-gc-_-c-p-c-_-search-data-table')?.reload(null);
        this.availablePrepaidCredits = [];
        this.reloadDataTableGeneric(this.availablePrepaidCredits);
        this.template.querySelector('c-gc-_-c-a-_-data-table-generic')?.applySortData(undefined, undefined);
        // Clear search results and reset positioning
        this.objects = null;
        this.selection = null;
        this.resultTablePosition = 'slds-is-absolute';
        this.checkIfRequiredFieldsPopulated();
        this.checkIfAccountIsPopulated();
    }

    resetAccountSelection(){
        this.template.querySelector('c-gacca-_-p-o-s-_-search-console')?.reset();
        this.template.querySelector('c-gc-_-c-p-c-_-search-data-table')?.reload(null);
        this.template.querySelector('c-gc-_-c-a-_-data-table-generic')?.applySortData(undefined, undefined);
        // Clear search results and reset positioning
        this.objects = null;
        this.selection = null;
        this.resultTablePosition = 'slds-is-absolute';
        this.checkIfAccountIsPopulated();
    }

    handleObjects(event) {
        this.resultTablePosition = 'slds-is-absolute';
        this.selection = null;  // Clear current selected row
        let searchResults = event.detail;
        if (searchResults === 'NotResultsFound') {
            this.objects = [Object.fromEntries([[VIEWABLE, 'No results found'],])];
        } else {
            const locale = this.userPortalLocale || 'en-US';
            const code = this.userCurrencyIsoCode || 'USD';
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
        this.selection = event.detail;
        this.checkIfAccountIsPopulated();
        
        // Get Loyalty Balance for the selected Account (GACCA - New Loyalty Cloud)
        this.accountCurrencyIsoCode = this.selection.CurrencyIsoCode || this.userCurrencyIsoCode || 'USD';
        const accountID = this.selection.Id;
        
        // Get Cat Credit Balance using standard query
        getMemberBalanceStandard({ accountID: accountID })
            .then(balance => {
                this.catCreditBalanceValue = balance || 0;
                console.log('Cat Credit Balance:', this.catCreditBalanceValue);
            })
            .catch(error => {
                console.error('Error getting Cat Credit Balance:', error);
                this.catCreditBalanceValue = 0;
            });
        
        // Get member balance details for display (keeping for compatibility)
        getMemberBalance({
            accountID : accountID
        }).then((result) => {
            console.log('getMemberBalance result:', result);
            
            if (result) {
                this.memberBalance = result;
                console.log('memberBalance set:', this.memberBalance);
                // Create a single row for the data table
                this.availablePrepaidCredits = [{
                    Id: result.memberId,
                    Name: result.membershipNumber,
                    membershipNumber: result.membershipNumber,
                    programName: result.programName,
                    availablePoints: result.availablePoints,
                    CPC_Amount_Remaining__c: result.availablePoints,
                    AmountApplied: 0
                }];
                this.reloadDataTableGeneric(this.availablePrepaidCredits);
            } else {
                console.error('getMemberBalance returned null - no member found or balance is 0');
                this.memberBalance = null;
                this.availablePrepaidCredits = [];
                this.reloadDataTableGeneric([]);
            }
        }).catch((error) => {
            console.error("Error in getMemberBalance: ", error);
            this.memberBalance = null;
        });
        
        // Get Customer Contacts for the selected Account
        getCustomerContacts({
            accountID : accountID
        }).then((result) => {
            this.availableCustomerContacts = result;
        }).catch((error) => {
            console.error("Error in getCustomerContacts: ", error);
        });
    }

    handleSubmit(event) {
        console.log('===== HANDLE SUBMIT - START =====');
        console.log('Transaction count:', this.transactions.length);
        console.log('this.selection:', this.selection);
        console.log('this.memberBalance:', this.memberBalance);
        
        this.showSpinner = true;
        
        // Check if multiple transactions exist - use batch processing
        if (this.transactions.length > 1) {
            console.log('Multiple transactions detected - using batch processing');
            this.submitBatchOrders();
        } else {
            console.log('Single transaction - using standard processing');
            this.submitSingleOrder();
        }
    }

    /**
     * Submit multiple transactions using batch API
     * Calls createBatchOrders which uses GC_LMP_AutoSweepBatch.processRedemptionJournals()
     */
    submitBatchOrders() {
        console.log('===== BATCH SUBMIT - Using createBatchOrders =====');
        
        // DEBUG: Check source data
        console.log('DEBUG - this.customerNumber:', this.customerNumber);
        console.log('DEBUG - this.selection:', this.selection);
        console.log('DEBUG - this.selection.Id:', this.selection?.Id);
        console.log('DEBUG - this.memberBalance:', this.memberBalance);
        console.log('DEBUG - this.transactions:', this.transactions);
        console.log('DEBUG - this.userContactId:', this.userContactId);
        
        // Build OrderWrapper list from transactions array
        const orders = this.transactions.map((txn, index) => {
            console.log(`\n=== Building Order ${index + 1} ===`);
            console.log('Transaction:', txn);
            console.log('  invoiceNumber:', txn.invoiceNumber);
            console.log('  invoiceType:', txn.invoiceType);
            console.log('  invoiceTotal:', txn.invoiceTotal);
            console.log('  catCreditsAmount:', txn.catCreditsAmount);
            
            const order = {
                dealerCustomerNumber: this.customerNumber,
                dealerInvoiceNumber: txn.invoiceNumber,
                dealerInvoiceType: txn.invoiceType,
                dealerWorkOrderNumber: txn.purchaseOrderNumber || '',
                dealerInvoiceAmount: this.currencyToDecimalFormat(txn.invoiceTotal),
                accountId: this.selection.Id,
                contactId: this.userContactId || null,
                customerContactName: this.inputCustomerContact == GP_Other 
                    ? this.customerContactOther 
                    : this.inputCustomerContact,
                memberId: this.memberBalance.memberId,
                currencyId: this.memberBalance.currencyId,
                pointsToDebit: this.currencyToDecimalFormat(txn.catCreditsAmount || '0')
            };
            
            console.log('Built order object:', order);
            return order;
        });
        
        console.log('\n=== Final Orders Array ===');
        console.log('Orders to submit:', JSON.stringify(orders, null, 2));
        
        createBatchOrders({ orders: orders })
            .then(result => {
                console.log('===== BATCH CREATE ORDER - SUCCESS =====');
                const response = JSON.parse(result);
                console.log('Response:', response);
                
                const evt = new ShowToastEvent({
                    message: `Successfully processed ${response.totalProcessed} transaction(s)!`,
                    variant: 'success',
                    mode: 'sticky'
                });
                this.dispatchEvent(evt);
                this.showSpinner = false;
                this.resetPage();
            })
            .catch(error => {
                console.log('===== BATCH CREATE ORDER - ERROR =====');
                console.error('Error:', error);
                
                let errorMessage = error.body?.message || error.message || 'Unknown error';
                const evt = new ShowToastEvent({
                    message: 'Error processing batch orders: ' + errorMessage,
                    variant: 'error',
                    mode: 'sticky'
                });
                this.dispatchEvent(evt);
                this.showSpinner = false;
            });
    }

    /**
     * Submit single transaction (original method - kept for backward compatibility)
     */
    submitSingleOrder() {
        console.log('===== SINGLE SUBMIT - Using createOrder =====');
        
        const firstTransaction = this.transactions[0];
        console.log('firstTransaction:', firstTransaction);
        
        // GACCA - Call new Loyalty Cloud controller
        console.log('Calling createOrder with params:');
        const params = {
            dealerCustomerNumber : this.customerNumber,
            dealerInvoiceNumber : firstTransaction.invoiceNumber,
            dealerInvoiceType : firstTransaction.invoiceType,
            dealerWorkOrderNumber : firstTransaction.purchaseOrderNumber || '',
            dealerInvoiceAmount : this.currencyToDecimalFormat(firstTransaction.invoiceTotal),
            accountID : this.selection.Id,
            contactID : this.userContactId || null,
            customerContactName : this.inputCustomerContact == GP_Other ? this.customerContactOther : this.inputCustomerContact,
            memberId: this.memberBalance.memberId,
            currencyId: this.memberBalance.currencyId,
            pointsToDebit: this.currencyToDecimalFormat(firstTransaction.catCreditsAmount || '0')
        };
        console.log('Params:', JSON.stringify(params, null, 2));
        
        createOrder(params).then((result) => {
            console.log('===== CREATE ORDER - SUCCESS =====');
            console.log('Result:', result);
            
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
            this.resetPage();
        }).catch((error) => {
            console.log('===== CREATE ORDER - ERROR =====');
            console.error('Error object:', error);
            console.error('Error body:', error.body);
            console.error('Error message:', error.message);
            
            let errorMessage = error.body?.message || error.message || 'Unknown error';
            let toastMessage = GC_CPC_POS_UnexpectedErrorRefreshPage;
            if (errorMessage.indexOf(AMOUNT_REMAINING_VALIDATION) != -1) {
                let splittedMessages = errorMessage.split('$', 3);
                if (splittedMessages.length > 1) {
                    let ppcNumberFromApex = splittedMessages[1];
                    toastMessage = GC_CPC_POS_InsufficientCreditBalance + ' ' + ppcNumberFromApex + '. ' + GC_CPC_POS_RefreshToViewLatestBalance;
                }
            }
            const evt = new ShowToastEvent({
                message: toastMessage,
                variant: 'error',
                mode: 'sticky'
            });
            this.dispatchEvent(evt);
            this.showSpinner = false;
        });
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
        this.invoiceType = event.target.value;
        this.ShowLabelForInputItype = this.invoiceType == '' ? false : true;
        this.checkIfRequiredFieldsPopulated();
    }

    handleCustomerContact(event) {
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
        this.showSearchResult = true;
        return false;
    }
    
    closeSearchResult() {
        this.template.querySelector('c-gc-_-c-p-c-_-search-data-table')?.handleSearchSection(false);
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
        if(this.accountSearchInteractedWith && !this.selection?.Id){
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
            // Calculate total Cat Credits from all transactions
            let creditsApplied = this.transactions.reduce((sum, txn) => {
                return sum + (this.currencyToDecimalFormat(txn.catCreditsAmount || '0') || 0);
            }, 0);

            // Calculate total invoice amount from all transactions
            let totalInvoiceAmt = this.transactions.reduce((sum, txn) => {
                return sum + (this.currencyToDecimalFormat(txn.invoiceTotal || '0') || 0);
            }, 0);

            // Calculate remaining amount after applying credits
            let amountRemaining = totalInvoiceAmt - creditsApplied;

            // COMMENTED OUT FOR TESTING - Account Search functionality
            // Uncomment when account search is implemented
            /*
            // GACCA - Check against Loyalty Cloud balance from getMemberBalance() API
            let availableBalance = this.memberBalance?.availablePoints || 0;
            if(creditsApplied > availableBalance){
                this.showCreditsExceededError = true;
            } else{
                this.showCreditsExceededError = false;
            }
            */
            
            // TEMPORARY: No credit validation for testing
            this.showCreditsExceededError = false;

            if(amountRemaining < 0){
                this.showNegativeInvoiceBalanceRemainingError = true;
            } else{
                this.showNegativeInvoiceBalanceRemainingError = false;
            }
        }
    }

    toggleSubmitButton(){
        if(// COMMENTED OUT FOR TESTING - Account Search
            // this.selection?.Id !== '' &&
            // this.selection?.Id !== undefined &&
            // this.selection?.Id !== null &&
            this.customerNumber !== '' &&
            this.areAllTransactionsValid() &&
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

    // Event handler for data table row selection (referenced in HTML but not currently used)
    handleRowSelect(event) {
        // Placeholder - can be implemented if row selection functionality is needed
    }

    // ==================== TRANSACTION MANAGEMENT METHODS ====================

    /**
     * Add a new transaction to the array
     */
    handleAddTransaction() {
        const nextNumber = this.transactions.length + 1;
        const newTransaction = getTransactionTemplate(nextNumber);
        this.transactions = [...this.transactions, newTransaction];
        // Open the newly added transaction accordion
        this.activeTransactionSections = [...this.activeTransactionSections, newTransaction.id];
    }

    /**
     * Delete a transaction from the array
     */
    handleDeleteTransaction(event) {
        const indexToDelete = parseInt(event.currentTarget.dataset.index);
        
        // Prevent deletion if only one transaction remains
        if (this.transactions.length <= 1) {
            return;
        }
        
        // Remove transaction from array
        const updatedTransactions = this.transactions.filter((txn, idx) => idx !== indexToDelete);
        
        // Renumber remaining transactions
        this.transactions = updatedTransactions.map((txn, idx) => ({
            ...txn,
            id: `transaction-${idx + 1}`,
            number: idx + 1,
            label: `Transaction ${idx + 1}`
        }));
        
        // Update active sections (remove deleted section)
        const deletedTransactionId = `transaction-${indexToDelete + 1}`;
        this.activeTransactionSections = this.activeTransactionSections
            .filter(sectionId => sectionId !== deletedTransactionId)
            .map((sectionId, idx) => `transaction-${idx + 1}`);
        
        // Revalidate and update submit button
        this.toggleSubmitButton();
    }

    /**
     * Handle field changes in transaction forms
     * Uses data-index and data-field to identify which transaction and field
     */
    handleTransactionFieldChange(event) {
        const index = parseInt(event.target.dataset.index);
        const fieldName = event.target.dataset.field;
        let value = event.detail?.value || event.target.value;

        // Format currency fields
        if (fieldName === 'invoiceTotal' || fieldName === 'catCreditsAmount' || fieldName === 'catCommercialAccountAmount') {
            value = this.formatCurrencyInput(value);
        }

        // Update the transaction
        const updatedTransactions = [...this.transactions];
        updatedTransactions[index] = {
            ...updatedTransactions[index],
            [fieldName]: value
        };

        this.transactions = updatedTransactions;
        this.validateTransaction(index);
        
        // Recalculate summary when invoice total or cat credits amount changes
        if (fieldName === 'invoiceTotal' || fieldName === 'catCreditsAmount') {
            this.calculateSummaryFields();
        }
        
        this.toggleSubmitButton();
    }

    /**
     * Handle field focus events
     */
    handleTransactionFieldFocus(event) {
        const index = parseInt(event.target.dataset.index);
        const fieldName = event.target.dataset.field;

        const updatedTransactions = [...this.transactions];
        updatedTransactions[index] = {
            ...updatedTransactions[index],
            [`${fieldName}Interacted`]: true
        };
        this.transactions = updatedTransactions;

        // Check account requirement when entering transaction fields
        if (this.accountSearchInteractedWith) {
            this.checkIfAccountIsPopulated();
        }
    }

    /**
     * Handle field blur events
     */
    handleTransactionFieldBlur(event) {
        const index = parseInt(event.target.dataset.index);
        this.validateTransaction(index);
    }

    /**
     * Validate a specific transaction
     */
    validateTransaction(index) {
        const transaction = this.transactions[index];
        const updatedTransactions = [...this.transactions];

        // Invoice Number validation
        if (transaction.invoiceNumberInteracted && !transaction.invoiceNumber) {
            updatedTransactions[index].showInvoiceNumberError = true;
            updatedTransactions[index].invoiceNumberClasses = 'slds-input input-field-error';
        } else {
            updatedTransactions[index].showInvoiceNumberError = false;
            updatedTransactions[index].invoiceNumberClasses = 'slds-input';
        }

        // Invoice Type validation
        if (transaction.invoiceTypeInteracted && !transaction.invoiceType) {
            updatedTransactions[index].showInvoiceTypeError = true;
            updatedTransactions[index].invoiceTypeClasses = 'input-field-error';
        } else {
            updatedTransactions[index].showInvoiceTypeError = false;
            updatedTransactions[index].invoiceTypeClasses = '';
        }

        // Invoice Total validation
        if (transaction.invoiceTotalInteracted && (!transaction.invoiceTotal || transaction.invoiceTotal === '0')) {
            updatedTransactions[index].showInvoiceTotalError = true;
            updatedTransactions[index].invoiceTotalClasses = 'slds-input input-field-error';
        } else {
            updatedTransactions[index].showInvoiceTotalError = false;
            updatedTransactions[index].invoiceTotalClasses = 'slds-input';
        }

        this.transactions = updatedTransactions;
    }

    /**
     * Format currency input with locale-specific formatting
     */
    formatCurrencyInput(inputValue) {
        if (!inputValue) return '';

        // If currency formatter not initialized yet, return raw value
        if (!this.currencyFormatter || !this.userCurrencyDecimalSeparator) {
            return inputValue;
        }

        if (this.userCurrencyDecimalSeparator == ',') {
            inputValue = inputValue.replace(/[^0-9 \,]/g, '')?.trim();
        } else if (this.userCurrencyDecimalSeparator == '.') {
            inputValue = inputValue.replace(/[^0-9 \.]/g, '')?.trim();
        } else {
            return inputValue;
        }

        if (inputValue === '') return '';

        let inputParts = inputValue.split(this.userCurrencyDecimalSeparator, 2);
        if (this.currencyFormatter != undefined) {
            const formattedValue = this.currencyFormatter.format(inputParts[0]).replace(this.userCurrencyIsoCode, '')?.trim();
            const formattedParts = formattedValue.split(this.userCurrencyDecimalSeparator, 2);
            let constructedValue = formattedParts[0];
            if (inputParts.length > 1) {
                constructedValue += this.userCurrencyDecimalSeparator;
                constructedValue += inputParts[1].substring(0, 2);
            }
            return constructedValue;
        }
        return inputValue;
    }

    /**
     * Handle Process Sale button click
     */
    handleProcessSale() {
        console.log('===== PROCESS SALE BUTTON CLICKED =====');
        // Use existing handleSubmit logic
        this.handleSubmit();
    }

    /**
     * Check if all required fields are populated across all transactions
     */
    areAllTransactionsValid() {
        return this.transactions.every(txn => {
            return txn.invoiceNumber && 
                   txn.invoiceType && 
                   txn.invoiceTotal && 
                   txn.invoiceTotal !== '0';
        });
    }
}