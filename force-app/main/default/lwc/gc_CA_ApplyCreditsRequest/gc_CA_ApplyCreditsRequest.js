import { LightningElement, track, wire } from 'lwc';
import getTransactionData from "@salesforce/apex/GC_CA_TransactionsController.getTransactionsData";
import createCase from "@salesforce/apex/GC_CA_ApplyCreditsRequestController.createCase";
import getApplyCreditsOpenCases from "@salesforce/apex/GC_CA_ApplyCreditsRequestController.fetchApplyCreditsOpenCases";//63192
import usrId from "@salesforce/user/Id";
//36638 used to get User record and portal locale for country configurable.
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import USER_PORTAL_LOCALE from '@salesforce/schema/User.Portal_Locale__c';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import applyCreditsRequestModal from "c/gc_CA_ApplyCreditsRequestModal";
import { NavigationMixin } from "lightning/navigation";

import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

import dueDate from "@salesforce/label/c.GC_CA_Due_Date";
import postDate from "@salesforce/label/c.GC_CA_Post_Date";
import openAmount from "@salesforce/label/c.GC_CA_Open_Amount";

import pageTitle from '@salesforce/label/c.GC_CA_ApplyCreditsRequest';
import selectOne from '@salesforce/label/c.GC_CA_SelectOne';
import totalCreditsToApply from '@salesforce/label/c.GC_CA_TotalCreditsToApply';
import applyCreditsWarning from '@salesforce/label/c.GC_CA_ApplyCreditsWarning';
import applyCreditsStepOne from '@salesforce/label/c.GC_CA_ApplyCreditsStepOne';
import applyCreditsStepTwo from '@salesforce/label/c.GC_CA_ApplyCreditsStepTwo';
import applyCreditsStepThree from '@salesforce/label/c.GC_CA_ApplyCreditsStepThree';
import GC_CA_ApplyCreditsRequestInvoiceNumber from '@salesforce/label/c.GC_CA_ApplyCreditsRequestInvoiceNumber';
import GC_CA_ApplyCreditsRequestInvoiceBalanceRemaining from '@salesforce/label/c.GC_CA_ApplyCreditsRequestInvoiceBalanceRemaining';
import GC_CA_ApplyCreditsRequestConfirmTitle from '@salesforce/label/c.GC_CA_ApplyCreditsRequestConfirmTitle';
import GC_CA_ApplyCreditsRequestConfirmBody from '@salesforce/label/c.GC_CA_ApplyCreditsRequestConfirmBody';
import totalCredit from '@salesforce/label/c.GC_CA_TotalCredit';
import amountToApply from '@salesforce/label/c.GC_CA_AmountToApply';
import gcType from '@salesforce/label/c.GC_CA_Type';
import invoiceNumber from '@salesforce/label/c.GC_CA_InvoiceColumnName';


import applyButton from '@salesforce/label/c.GC_CA_ApplyCredits';
import cancelButton from '@salesforce/label/c.GC_CA_CancelBtn';
import finishButton from '@salesforce/label/c.GC_CA_FinishBtn';
import lbl_RequestAlreadySubmitted from '@salesforce/label/c.GC_CA_ApplyCreditsRequestAlreadySubmitted';//63192
import lbl_Payment from '@salesforce/label/c.GC_CA_ApplyCreditsRequestPayment';
import lbl_Credit from '@salesforce/label/c.GC_CA_ApplyCreditsRequestCredit';

// const NO_OPEN_CRDITS_OR_PAYMENTS_ERROR_MESSAGE = 'There are no open credits or payments exist.';
// const NO_OPEN_ITEMS_ERROR_MESSAGE = 'There are no open items.';

const columns = [
    {
        label: GC_CA_ApplyCreditsRequestInvoiceNumber,
        fieldName: 'invoiceNumber',
        type: 'text',
        wrapText: true,
    },
    {
        label: dueDate,
        fieldName: 'dueDate',
        type: 'date',
        typeAttributes: {
            timeZone: "GMT"  // Auto populate???
        },
    },
    {
        label: openAmount,
        fieldName: 'openAmount',
        type: 'currency',
        typeAttributes: {
            currencyCode: {
                // Used in Open Items table. For Each Open Item, In buildOpenItemData it is being set to currency code (currencyv) received in getTransactionsByRange API response.
                fieldName: 'CurrencyIsoCode'
            },
            currencyDisplayAs: "code",
            style: "currency",
        }
    },
    {
        label: GC_CA_ApplyCreditsRequestInvoiceBalanceRemaining,
        fieldName: 'invoiceAmountRemaining',
        type: 'currency',
        typeAttributes: {
            currencyCode: {
                // Used in Open Items table. For Each Open Item, In buildOpenItemData it is being set to currency code (currencyv) received in getTransactionsByRange API response.
                fieldName: 'CurrencyIsoCode'
            },
            currencyDisplayAs: "code",
            style: "currency",
        }
    }
];

const monthMap = new Map();
monthMap.set("01", "Jan");
monthMap.set("02", "Feb");
monthMap.set("03", "Mar");
monthMap.set("04", "Apr");
monthMap.set("05", "May");
monthMap.set("06", "Jun");
monthMap.set("07", "Jul");
monthMap.set("08", "Aug");
monthMap.set("09", "Sep");
monthMap.set("10", "Oct");
monthMap.set("11", "Nov");
monthMap.set("12", "Dec");

const EVENT_TYPE_CHECKED = 'Checked';
const EVENT_TYPE_UNCHECKED = 'Unchecked';

export default class Gc_CA_ApplyCreditsRequest extends NavigationMixin(LightningElement) {
    accountId = "";
    userId = usrId;
    @track accountDetails;
    @track isInvoice;
    @track transResponseAllData=[];
    @track openItemsInitialData = [];
    @track pendingCreditsData = [];
    @track openInvoicesAndPaymentsOrCreditsExist = false;
    @track isSpinner;
    accountName = "";
    accountNumber = "";

    labels = {
        pageTitle,
        selectOne,
        applyButton,
        cancelButton,
        finishButton,
        totalCreditsToApply,
        applyCreditsWarning,
        applyCreditsStepOne,
        applyCreditsStepTwo,
        applyCreditsStepThree,
        totalCredit,
        amountToApply,
        gcType,
        invoiceNumber
    };

    @track columnList = [];
    skipGutters = true;
    loadSpinners = true;
    hideCheckboxColumn = true;
    isPageSizeVisible = false;
    useCustomDataTypes = true;

    @track availableCreditsAndPayments = [];
    @track availableCreditsAndPaymentsInitialData = [];
    @track totalCreditsApplied = 0;
    totalAmountWitouCurrencyFormat = 0;
    availableCreditsAndPaymentsDataAfterPendingItems = [];
    openItemsDataAfterPendingItems = [];

    @track openItems = [];

    selectedValue = selectOne;
    selectedRows = new Set();
    @track transactions = [];
    @track divClass = 'disabled';
    //36989 - Stores the currentPageNumber
    currentPageNumber = 1;

    currencyFormatter;
    //currencyIsoCode Used in Total Credits to Apply, Pending Credits Table. 
    //Initally defaults to USD but in validateOpenItemsAndPaymentsExist it gets updates to currency code (currencyv) received for each open item in getTransactionsByRange API response.
    currencyIsoCode = "USD";
    userPortalLocale = 'en-us';  // Initially default to US

    //36638 get user poral locale based on logged in user.
    @wire(getRecord, {
        recordId: usrId,
        fields: [USER_PORTAL_LOCALE]
      })
      wiredRecord({ error, data }) {
          if (data) {
              const localeFromApex = getFieldValue(data, USER_PORTAL_LOCALE);
              if (localeFromApex != null) {
                  this.userPortalLocale = localeFromApex.replace('_', '-');
                  //console.log(gc_CA_ApplyCreditsRequest::wiredRecord userPortalLocale: ', this.userPortalLocale);
              }
          }
      }

    connectedCallback() {
        loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
        const parameters = this.getQueryParameters();
        // console.log('[SB] [connectedCallback] params: ' + JSON.stringify(parameters));
        if (parameters) {
            if (parameters.id) {
                this.accountId = parameters.id;
            }
            if (parameters.accNo) {
                this.accountNumber = parameters.accNo;
            }
        }
        this.currencyFormatter = new Intl.NumberFormat(
            this.userPortalLocale,
            {
                style: 'currency',
                currency: this.currencyIsoCode,
                currencyDisplay: "code",
            }
        );
        this.totalCreditsApplied = this.decimalToCurrencyFormat(0.0);
        this.totalAmountWitouCurrencyFormat  = 0;
        this.availableCreditsAndPaymentsDataAfterPendingItems = [];
        this.openItemsDataAfterPendingItems = [];

        let tableColumns = [
            {
                label: postDate,
                fieldName: 'postDate',
                type: 'customCheckboxType',
                typeAttributes: {
                    handleCheck: this.handleCustomCheck,
                    labelValue: { fieldName: 'postDate' },
                    rowNumber: { fieldName: 'rowNumber' },
                    //36989 - Passing isChecked and isDisabled values of openItem as typeAttributes for checkbox custom data type for selection and disabling.
                    isChecked: { fieldName: 'isChecked'},
                    isDisabled: { fieldName: 'isDisabled'}
                }
            }
        ];
        tableColumns.push(...columns);
        this.columnList = tableColumns;
        
        this.getTransData();
    }

    get checkIsInvoiceAndInOpenStatusAndPaymentsOrCreditsExist(){
        return this.isInvoice && this.openInvoicesAndPaymentsOrCreditsExist;
    }

    get applyCreditsDisabled() {
        return this.selectedRows.size == 0;
    }

    get submitRequestDisabled() {
        return this.transactions.length == 0;
    }

    getQueryParameters() {
        const search = location.search.substring(1);
        if (search) {
            return JSON.parse(
                '{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}',
                (key, value) => { return key === "" ? value : decodeURIComponent(value); }
            );
        }
        return {};
    }

    decimalToCurrencyFormat(num) {
        if (this.currencyFormatter != undefined) {
            return this.currencyFormatter.format(num).replace(this.currencyIsoCode, '').trim();
        }
        return num;
    }

    reloadDataTableGeneric(data) {
        // console.log('[SB] Reloading DataTableGeneric with: ' + JSON.stringify(data));
        const dataTableGeneric = this.template.querySelector('c-gc-_-c-a-_-data-table-generic');
        dataTableGeneric.resetData();
        //36989 pass the currentPageNumber.
        dataTableGeneric.page = this.currentPageNumber;
        dataTableGeneric.initDataLoad(data, true);
    }

    handlePickListSelection(event) {
        this.selectedRows.clear();
        this.selectedValue = event.target.value;
        // console.log('[SB] [handlePickListSelection] selectedValue: ' + this.selectedValue);
        this.toggleDisableContents();
        this.resetAllDataToInitialLoad();
    }

    toggleDisableContents() {
        this.divClass = '';
    }

    resetAllDataToInitialLoad() {
        //Apply Credits Clicked, Item added to Pending Credit Stage. Now Drop Down Changed by user.
        //Only use show filtered openItems which does not have pending items.
        if(this.pendingCreditsData.length > 0) {
            this.totalCreditsApplied = this.decimalToCurrencyFormat(0.0);
            this.totalAmountWitouCurrencyFormat = 0;
            this.availableCreditsAndPayments = [];
            this.availableCreditsAndPayments = this.cloneArray(this.availableCreditsAndPaymentsDataAfterPendingItems);
            this.openItems = [];
            this.openItems = this.cloneArray(this.openItemsDataAfterPendingItems);
            this.enableAllUncheckedItemsAsisEnoughBalanceOnSelectedPaymentAccount();
        } else {
            //Clear the modified data because of user selections on open items
            this.openItems = [];
            this.availableCreditsAndPayments = [];

            //Load initial data of open items, payments back. we need to clone other wise memory reference it change values in both objects openitems, initialdata
            this.openItems = this.cloneArray(this.openItemsInitialData);
            this.availableCreditsAndPayments = this.cloneArray(this.availableCreditsAndPaymentsInitialData);
        }
        this.totalCreditsApplied = this.decimalToCurrencyFormat(0.0);
        this.totalAmountWitouCurrencyFormat = 0;
        this.reloadDataTableGeneric(this.openItems);
    }

    cloneArray(existingArray) {
        let clonedArray = existingArray.map(item => ({ ...item }));
        return clonedArray;
    }

    generateUniqueId() {
        const timestamp = new Date().getTime();
        const random = Math.floor(Math.random() * 10000);
        return `${timestamp}-${random}`;
    }

    handleCustomCheck(event) {
        // [SB] Dispatch another CustomEvent for 'Gc_CA_ApplyCreditsRequest' component.
        // This new CustomEvent needs to have 'bubbles' property set to 'true'.
        const newEvent = new event.constructor('cellcheck', {
            composed: true,
            bubbles: true,
            cancelable: true,
            detail: event.detail,
        });
        this.dispatchEvent(newEvent);
    }

    handleRowSelection(event) {
        // console.log('[SB] [handleRowSelection] event: ', event);
        let selectedItemRowNumber = event.detail.rowNumber;
        let eventType = event.detail.isChecked ? EVENT_TYPE_CHECKED : EVENT_TYPE_UNCHECKED;
        if (event.detail.isChecked) {
            this.selectedRows.add(event.detail.rowNumber);
        } else {
            this.selectedRows.delete(event.detail.rowNumber);
        }
        // console.log('[SB] [handleCustomCheck] selectedRows: ', this.selectedRows);
        
        this.getTotalAmountAndInvoiceAmountRemainingOnEachOpenItem(selectedItemRowNumber, eventType);
        this.refreshAvailableBalanceOnPayments();
    }

    getSelectedPaymentOrCreditOption() {
        let selectedPaymentOrCreditItem;
        this.availableCreditsAndPayments.forEach(paymentItem => {
            if(paymentItem.rowNumber == this.selectedValue) {// selectedValue = payment/credit item selected.
                selectedPaymentOrCreditItem = paymentItem;
            }
        });
        return selectedPaymentOrCreditItem;
    }

    getTotalAmountAndInvoiceAmountRemainingOnEachOpenItem(selectedItemRowNumber, eventType) {
        // Calculate Total Amount and each open item invoiceAmountRemaining, payment/credit item invoiceAmountRemaining
        let selectedPaymentOrCreditItem = this.getSelectedPaymentOrCreditOption();

        this.openItems = this.openItems.map(openItem => {
            let item = {...openItem};
            //Process only Selected Open Item, Selected Payment Or Credit Item
            if(item.rowNumber == selectedItemRowNumber) {
                if(eventType == EVENT_TYPE_CHECKED) {
                    this.processSelectedOpenItem(item, selectedPaymentOrCreditItem);
                } else {
                    this.processUnselectedOpenItem(item, selectedPaymentOrCreditItem);
                }
            }
            return item;
        });

        //Disable Remaining unselected Items - Payment/credit remaining balance is zero then disable remaing unselected OpenItems and stop user from selecting open items
        if(selectedPaymentOrCreditItem.invoiceAmountRemaining == 0) {
            this.disableAllUncheckedItemsAsNotEnoughBalanceOnSelectedPaymentAccount();
        } else {
            this.enableAllUncheckedItemsAsisEnoughBalanceOnSelectedPaymentAccount();
        }
        // console.log('selectedPaymentOrCreditItem:'+JSON.stringify(selectedPaymentOrCreditItem));
        // console.log('availableCreditsAndPayments:'+JSON.stringify(this.availableCreditsAndPayments));
        // console.log('openItems:'+JSON.stringify(this.openItems));

        this.totalCreditsApplied = this.decimalToCurrencyFormat(this.totalAmountWitouCurrencyFormat);
        this.reloadDataTableGeneric(this.openItems);
    }

    refreshAvailableBalanceOnPayments() {
        let selectedPaymentOrCreditItem = this.getSelectedPaymentOrCreditOption();
        let result = this.buildPaymentName(selectedPaymentOrCreditItem, selectedPaymentOrCreditItem.invoiceAmountRemaining);
        selectedPaymentOrCreditItem.Name = result.paymentName;
    }

    enableAllUncheckedItemsAsisEnoughBalanceOnSelectedPaymentAccount() {
        this.openItems = this.openItems.map(openItem => {
            let item = {...openItem};
            if(! item.isChecked){//disable true for all unselected items.
                item.isDisabled = false;
            }
            return item;
        });
    }

    disableAllUncheckedItemsAsNotEnoughBalanceOnSelectedPaymentAccount() {
        this.openItems = this.openItems.map(openItem => {
            let item = {...openItem};
            if(item.isChecked){//disable false for already selected items. remaining unselected openitems only
                item.isDisabled = false;
            } else {//disable true for remaining unselected items.
                item.isDisabled = true;
            }
            return item;
        });
    }

    processSelectedOpenItem(item, selectedPaymentOrCreditItem) {
        item.isChecked = true;

        if(selectedPaymentOrCreditItem.invoiceAmountRemaining >= item.invoiceAmountRemaining) {//payment or credit item remaining balance is EQUALS to or MORE than open item invoiceAmountRemaining
            //Full payment - Full Amount of item remaining amount can be applied. Since there is enough available balance in payment account.
            item.amountApplied = item.invoiceAmountRemaining;//Ex: 2 (invoice amount)
            //Updated payment account remaining balance.
            //Ex: 5 (payment account balance) - 2 (invoice amount) = 3 (updated payment account balance)
            selectedPaymentOrCreditItem.invoiceAmountRemaining = selectedPaymentOrCreditItem.invoiceAmountRemaining - item.invoiceAmountRemaining; 
            //Mark item.invoiceAmountRemaining as 0. Because it is paid in full
            item.invoiceAmountRemaining = 0;
            
        } 
        //payment or credit item remaining balance is less than open item invoiceAmountRemaining
        else {
            //Partial payment Only - Partial payment of item remaining amount can be applied. becaz there is No enough available balance in payment account.
            item.amountApplied = selectedPaymentOrCreditItem.invoiceAmountRemaining;

            //Update invoiceAmountRemaining on item
            // Ex: 5 (invoice amount) - 2 (payment account balance) = 3 (updated invoice amount)
            item.invoiceAmountRemaining = item.invoiceAmountRemaining - selectedPaymentOrCreditItem.invoiceAmountRemaining;

            //Mark the selectedPaymentOrCreditItem.invoiceAmountRemaining as 0. As balance is over.
            selectedPaymentOrCreditItem.invoiceAmountRemaining = 0;
        }
        item.selectedCreditOrPaymentRowNumber = selectedPaymentOrCreditItem.rowNumber;
        item.selectedCreditOrPaymentType = selectedPaymentOrCreditItem.type;
        this.totalAmountWitouCurrencyFormat = this.totalAmountWitouCurrencyFormat + parseFloat(item.amountApplied);
    }

    processUnselectedOpenItem(item, selectedPaymentOrCreditItem) {
        item.isChecked = false;
        //Add the previously applied (deducted) amount back to open item remaining amount.
        item.invoiceAmountRemaining = item.invoiceAmountRemaining + item.amountApplied;
        //Add the previously deducted amount from selected payment back to available balance on the selected payment account.
        selectedPaymentOrCreditItem.invoiceAmountRemaining = selectedPaymentOrCreditItem.invoiceAmountRemaining + item.amountApplied;

        this.totalAmountWitouCurrencyFormat = this.totalAmountWitouCurrencyFormat - parseFloat(item.amountApplied);

        //Reset amountApplied back to 0, selectedCreditOrPaymentRowNumber to '' and selectedCreditOrPaymentType to ''
        this.resetAppliedPaymentDetailsOnUnselectedOpenItem(item);
    }

    resetAppliedPaymentDetailsOnUnselectedOpenItem(item) {
        //Reset amountApplied back to 0, selectedCreditOrPaymentRowNumber to '' and selectedCreditOrPaymentType to ''
        item.amountApplied = 0;
        item.selectedCreditOrPaymentRowNumber = '';
        item.selectedCreditOrPaymentType = '';
    }

    applyCredits() {
        try{
            let pendingCredits = [];
            let openItemsFiltered = [];
            this.openItems.forEach(openItem => {
                let item = {...openItem};
                //Open Item selected and some amount appplied towords its open amount. Add this to pending Credits
                //63192
                if(item.isChecked == true && item.invoiceAmountRemaining < item.openAmount && item.amountApplied > 0 && item.selectedCreditOrPaymentRowNumber != '' && item.selectedCreditOrPaymentType != '') {
                    pendingCredits.push(this.buildPendingCreditItem(item));
                    item.isChecked = false;
                }

                if(item.invoiceAmountRemaining != 0){ // Partially Paid So keep it in Open Items.
                    openItemsFiltered.push(item);
                }
            });

            this.pendingCreditsData.push(...pendingCredits);
            this.transactions.push(...pendingCredits);
            this.openItems = [];
            this.openItems = this.cloneArray(openItemsFiltered);
            this.openItemsDataAfterPendingItems = this.cloneArray(openItemsFiltered);
            // console.log('[SB] [applyCredits] after pending: ', this.pendingCreditsData);
            // console.log('[SB] [applyCredits] after pending remaining open items: ', this.openItems);

            //Reload Table and Total Amount Applied
            this.totalCreditsApplied = this.decimalToCurrencyFormat(0.0);
            this.totalAmountWitouCurrencyFormat = 0;
            this.selectedRows.clear();//To Disable Apply Credits Button
            //Once Click on Apply Credit, Loop through available payments/credits remaining balance and remove them. 
            this.removeAvailablePaymentsCreditsBasedOnRemainingBalance();
            this.reloadDataTableGeneric(this.openItems);
        } catch(e) {
            this.showErrorToast(e.message);
        }
    }
    
    removeAvailablePaymentsCreditsBasedOnRemainingBalance() {
        let filteredAvailableCreditsAndPayments = this.availableCreditsAndPayments.filter(paymentItem => {
            if(paymentItem.invoiceAmountRemaining == 0) {
                return false;
            } else {
                return true;
            }
        });
        this.availableCreditsAndPayments = [];
        this.availableCreditsAndPayments = this.cloneArray(filteredAvailableCreditsAndPayments);
        this.availableCreditsAndPaymentsDataAfterPendingItems = this.cloneArray(filteredAvailableCreditsAndPayments);
        
        // availableCreditsAndPayments contains the selected payment
        if (this.availableCreditsAndPayments.filter(item => item.rowNumber == this.selectedValue).length > 0) {
            //leave it as selectedValue.
            //Now enable all unselected open items for user selection. Since the remaining balance is more than 0
            this.enableAllUncheckedItemsAsisEnoughBalanceOnSelectedPaymentAccount();
        } else { // Selected Payment Value is not found in Filtered Payments. Because its remaining balance is 0. 
            if(this.availableCreditsAndPayments.length > 0) {
                //So select next payment as Selected Value. Now mark the next one from array as the NEW selected payment
                this.selectedValue = this.availableCreditsAndPayments[0].rowNumber;

                //Now enable all unselected open items for user selection. Since the NEW selected payment remaining balance is more than 0
                this.enableAllUncheckedItemsAsisEnoughBalanceOnSelectedPaymentAccount();

            } else { //This is the last payment Item and its remaining balance is Zero. So disbale all items.
                this.selectedValue = '';
                //Now enable all unselected open items for user selection. Since the NEW selected payment remaining balance is more than 0
                this.disableAllUncheckedItemsAsNotEnoughBalanceOnSelectedPaymentAccount();
            }
            
        }
        
    }

    buildPendingCreditItem(item) {
        let pendingCreditItem = {
            Class: 'slds-box repeatBox',
            Type: item.selectedCreditOrPaymentType,
            //currencyIsoCode Used in Total Credits to Apply, Pending Credits Table. 
            //Initally defaults to USD but in validateOpenItemsAndPaymentsExist it gets updates to currency code (currencyv) received for each open item in getTransactionsByRange API response.
            //63192
            TotalAmount: this.currencyIsoCode + ' ' + this.decimalToCurrencyFormat(this.availableCreditsAndPaymentsInitialData.filter(originalPaymentItem => originalPaymentItem.rowNumber == item.selectedCreditOrPaymentRowNumber)[0].amount),
            InvoiceNumber: item.invoiceNumber,
            //currencyIsoCode Used in Total Credits to Apply, Pending Credits Table. 
            //Initally defaults to USD but in validateOpenItemsAndPaymentsExist it gets updates to currency code (currencyv) received for each open item in getTransactionsByRange API response.
            AmountApplied: this.currencyIsoCode + ' ' + this.decimalToCurrencyFormat(item.amountApplied),
            PostDate: item.postDate ? this.convertDateToShortForm(item.postDate) : '',
            Amount: item.amountApplied,
            PaymentOrCreditRowNumber: item.selectedCreditOrPaymentRowNumber,
            PaymentOrCreditName: this.availableCreditsAndPaymentsInitialData.filter(originalPaymentItem => originalPaymentItem.rowNumber == item.selectedCreditOrPaymentRowNumber)[0].PaymentNameForCaseDescription//61392
        }
        return pendingCreditItem;
    }

    cancelRequest() {
        // console.log('[SB] cancelRequest');
        this.navigateToTransactions();
    }

    confirmedAndRedirectToTransactions() {
        // console.log('[SB] Confirm And Redirect');
        //set sessionStorage
        sessionStorage.setItem('applycredits','success');
        this.navigateToTransactions();
    }

    navigateToTransactions() {
        try {
            this[NavigationMixin.Navigate]({
                type: "comm__namedPage",
                attributes: {
                    pageName: "gc-ca-transactions"
                },
                state: {
                    show: "GC_CA_Transactions",
                    id: this.accountId,
                    accNo: this.accountNumber
                }
            });
        } catch(e) {
            // console.log('[SB] Navigation error: ' + e.message);
        }
    }

    //63192 Check any existing Apply Credits Request Cases Found
    async checkApplyCreditsOpenCasesAndCreateCase(){
        try {
            this.isSpinner = false;
            let result = await getApplyCreditsOpenCases({
                accountId : this.accountId
            });
            // console.log('Apply Credits Request Open Cases: ', JSON.stringify(result));
            //Apply Credits Request Open Case is in Processing
            if (result != undefined && result != null) {
                if(result.length > 0){
                    this.isSpinner = true;
                    this.showErrorToast(lbl_RequestAlreadySubmitted);
                    this.navigateToTransactions();
                } else {
                    //No open cases found
                    this.createCaseRecord();
                }
            } else {
                this.showErrorToast(result);
            }
        } catch(e) {
            //console.log(e);
            this.isSpinner = true;
            this.showErrorToast(e.message);
        }
    }

    submitRequest() {
        // console.log('[SB] submitRequest');
        this.openConfirmModal();
    }

    openConfirmModal() {
        let configs = {
            screen : 'Confirm',
            content : GC_CA_ApplyCreditsRequestConfirmBody,
            label : GC_CA_ApplyCreditsRequestConfirmTitle
        };
        applyCreditsRequestModal.open({
            // maps to `@api configs`
            configs: configs,
            size: 'small'
        }).then((modalResult) => {
            // console.log(modalResult);
            if(modalResult == 'Confirmed'){
                //63192
                this.checkApplyCreditsOpenCasesAndCreateCase();                
            }
        });
    }

    createCaseRecord(){
        try {
            this.isSpinner = false;
            let totalAmountDue = this.pendingCreditsData.reduce((n, pendingCreditItem) => {return n + pendingCreditItem.Amount}, 0);
            // console.log('total:'+totalAmountDue);
            let pendingItems = {
                total : totalAmountDue,
                accountId : this.accountId,
                userId: this.userId,
                items : this.pendingCreditsData
            };
            // console.log('casedata:'+JSON.stringify(pendingItems));
            createCase({
                caseData : JSON.stringify(pendingItems)
            })
            .then((result) => {
                // console.log('create case ', result);
                if (result != undefined && result != null && result.toLowerCase().includes('success')) {
                    //return to transactions page along with param status = confirmed.
                    this.confirmedAndRedirectToTransactions();
                } else {
                    this.showErrorToast(result);
                }
                this.isSpinner = true;
            })
            .catch((error) => {
                // console.log("Error in create case");
                // console.log(error);
                this.isSpinner = true;
            });
        } catch(e) {
            // console.log(e);
            this.isSpinner = true;
            this.showErrorToast(e.message);
        }
    }

    getStartDate(){
        var startDate= new Date();
        startDate.setDate(startDate.getDate() - 60);
        var dd = String(startDate.getDate()).padStart(2, '0');
        var mm = String(startDate.getMonth() + 1).padStart(2, '0');
        var yyyy = startDate.getFullYear();
        //2020-12-02
        startDate = yyyy+"-"+mm+"-" + dd ;
        return startDate;
    }

    getEndDate() {
        var today = new Date();
        var dd = String(today.getDate()).padStart(2, '0');
        var mm = String(today.getMonth() + 1).padStart(2, '0');
        var yyyy = today.getFullYear();
        //2020-12-02
        today = yyyy+"-"+mm+"-" + dd ;
        return today;
    }

    getTransData() {
        try{
            this.openInvoicesAndPaymentsOrCreditsExist = false;
            this.isSpinner = false;
            
            var startDate= this.getStartDate();
            var today = this.getEndDate();
            var mapDetails = {
                startDate: startDate,
                endDate: today
            };
            var paramStr = JSON.stringify(mapDetails);
            // console.log("paramStr" + paramStr + " Account Id:" + this.accountId);
            
            getTransactionData({
                accId: this.accountId,
                filterDates:paramStr
            })
            .then((result) => {
                // console.log('availabel credits result-->'+JSON.stringify(result));
                if (result != undefined && result != null) {
                    var transactionRespData=result.transactionRespData;
                    this.accountDetails = result.accList[0];
                    this.accountName = this.accountDetails.Name;
                    //check for invoice or statement
                    this.isInvoice = this.accountDetails.SIC_Code__c == "IBU" || this.accountDetails.SIC_Code__c == "IBC" ? true : false;

                    if (!transactionRespData.isSuccess) {
                        let message = 'Error';
                        if(result.message) {
                            message = result.message;
                        } else {
                            if(result.transactionRespData.error && result.transactionRespData.error.DWHResponse && 
                                (result.transactionRespData.error.DWHResponse.errorCode || result.transactionRespData.error.DWHResponse.errorMessage)){
                                message = result.transactionRespData.error.DWHResponse.errorMessage ? result.transactionRespData.error.DWHResponse.errorMessage : result.transactionRespData.error.DWHResponse.errorCode;
                            }
                        }
                        this.showErrorToast(message);
                    } else {
                        // console.log("this.isInvoice>>" + this.isInvoice);
                        var transRecords= transactionRespData.resp.TransactionsByRangeList.results;
                        this.transResponseAllData = transRecords;//contains all original data from webservice. Used wherever you required all data
                        // console.log('this.transResponseAllData>>> ' + JSON.stringify(this.transResponseAllData));
                        //for Invoice
                        if(this.isInvoice){
                            this.processTrnsactionsResponse(transRecords);
                        }
                    }
                }
                this.isSpinner = true;
            })
            .catch((error) => {
                // console.log("Error in getTransactionsData");
                // console.log(error);
                this.isSpinner = true;
            });
        } catch (e) {
            // console.log(e);
            this.isSpinner = true;
        }
    }

    processTrnsactionsResponse(transRecords) {
        // console.log("In Invoice");
        this.openInvoicesAndPaymentsOrCreditsExist = this.validateOpenItemsAndPaymentsExist(transRecords);
        // For testing purpose
        //this.openInvoicesAndPaymentsOrCreditsExist = true;
        
        if(this.openInvoicesAndPaymentsOrCreditsExist) {
            let listOfavailableCreditsAndPayments = [];
            let openItemsData = [];
            
            for(var i=0; transRecords.length > i; i++){

                var key = "MaskAccountNumber";
                transRecords[i][key] = transRecords[i].accountNumber.replace(/\d(?=\d{4})/g, "");

                //Converting Amount as positive incase if we got -ve amount for payments/credits. All the remainingInvoiceAmount are calculated assuming amount will be a positive number. So changing it.
                transRecords[i].amount = Math.abs(transRecords[i].amount);
                
                //Build Dealer Credits/Payments Drop Down
                // For testing purpose comment if condition
                if(this.isPaymentOrCredit(transRecords[i])) { //debitCreditIndicator == 'C' && invoiceStatus == 'O' Or Open
                    let availableCreditsAndPaymentsObject = this.buildDealerCreditOrPaymentOption(transRecords[i]);
                    
                    //sort based on postDate and should show early post dates first.
                    listOfavailableCreditsAndPayments.push(availableCreditsAndPaymentsObject);
                }
                //Dealer Credit or Payment Drop Down Ends.

                //Build Open Item Data
                // For testing purpose comment if condition
                if(this.isOpenItem(transRecords[i])) { //debitCreditIndicator == 'D' && invoiceStatus == 'O' Or Open
                    let eachOpenItem = this.buildOpenItemData(transRecords[i]);
                    openItemsData.push(eachOpenItem);
                }
                //Build Open Item Data Ends.
            }

            // sorting openItemsData based on openItem postDate, sort direction (DESC= -1)
            this.sortData(openItemsData, 'postDate', 'DESC');

            // sorting payments/credits based on postDate to show earliest posted payments/credits first in the dropdown.
            this.sortData(listOfavailableCreditsAndPayments, 'Post_Date', 'ASC');
                
            this.openItemsInitialData = this.cloneArray(openItemsData);
            //Clone again to build another copy of array with different memory referece. 
            //So that if we make any change to openItems it will not impact openItemsInitialData
            this.openItems = this.cloneArray(openItemsData);

            this.availableCreditsAndPayments = this.cloneArray(listOfavailableCreditsAndPayments);
            //Clone again to build another copy of array with different memory referece. 
            //So that if we make any change to availableCreditsAndPayments it will not impact availableCreditsAndPaymentsInitialData
            this.availableCreditsAndPaymentsInitialData = this.cloneArray(listOfavailableCreditsAndPayments);
            
            // console.log('openItemsData>>> ' + JSON.stringify(openItemsData));
        } else {
            if(!openInvoiceExist) {
                // console.log(NO_OPEN_ITEMS_ERROR_MESSAGE);
            }
            if(!paymentOrCreditExist) {
                // console.log(NO_OPEN_CRDITS_OR_PAYMENTS_ERROR_MESSAGE);
            }
        }
    }

    isOpenItem(item) {
        return item.debitCreditIndicator == 'D' && (item.invoiceStatus == 'O' || item.invoiceStatus == 'Open');
    }

    isPaymentOrCredit(item) {
        return item.debitCreditIndicator == 'C' && (item.invoiceStatus == 'O' || item.invoiceStatus == 'Open');
    }

    sortData(data, sortColumn, sortDirection) {
        data.sort((x, y) => {
            x = x[sortColumn] ? x[sortColumn] : ''; // handling null values
            y = y[sortColumn] ? y[sortColumn] : '';

            // sorting values based on direction DESC(-1), ASC(1)
            let value = sortDirection == 'DESC' ? -1 : 1;
            return value * ((x > y) - (y > x));
        });
    }

    validateOpenItemsAndPaymentsExist(transRecords) {
        let openInvoiceExist = false;
        let paymentOrCreditExist = false;
        let currencyCodeFromResp;

        for(var i=0; transRecords.length > i; i++){
            currencyCodeFromResp = transRecords[i].currencyv;
            if(this.isPaymentOrCredit(transRecords[i])) { //debitCreditIndicator == 'D' && invoiceStatus == 'O' Or Open
                openInvoiceExist = true;
            }

            if(this.isPaymentOrCredit(transRecords[i])) { //debitCreditIndicator == 'C' && invoiceStatus == 'O' Or Open
                paymentOrCreditExist = true;
            }
            //36989 Added Id field for datatable key-filed Id
            transRecords[i].rowNumber = transRecords[i].Id = this.generateUniqueId();
            // For testing purpose
            //transRecords[i].postDate = i==0 ? "2024-03-05" : i==1 ? "2024-03-10" : i==2 ? "2024-03-15" : i==3 ? "2024-03-20" : i==4 ? "2024-03-25" : "";
        }
        this.currencyIsoCode = currencyCodeFromResp;
       // console.log(`Apply Credit Page - Open Invoices Exist: ${openInvoiceExist} AND Payment/Credit Available: ${paymentOrCreditExist}`);
        return openInvoiceExist && paymentOrCreditExist;
    }
    //36989 - Captures the current page number on datatable
    updateCurrentPageNumber(event) {
        this.currentPageNumber = event.detail.page;
    }

    buildDealerCreditOrPaymentOption(transRecord) {
        let result = this.buildPaymentName(transRecord, transRecord.amount);
        let availableCreditsAndPaymentsObject = {
            ...transRecord,
            key: transRecord.rowNumber,
            Name: result.paymentName,
            PaymentNameForCaseDescription: result.paymentNameForCaseDescription,//63192
            rowNumber: transRecord.rowNumber,
            openAmount: transRecord.amount,
            invoiceAmountRemaining: transRecord.amount,
            Post_Date: transRecord.postDate,
            type: result.availableFundsType
        };
        return availableCreditsAndPaymentsObject; 
    }

    buildPaymentName(transRecord, availableAmount) {
        let result = {};
        let payments = transRecord.payments && transRecord.payments.toLowerCase();
        // Type: 'CREDIT' or 'PAYMENT'
        //63192
        let availableFundsType = ( payments && (payments.includes('check') || payments.includes('payment')) ) ? lbl_Payment : lbl_Credit;

        let paymentPostDate = transRecord.postDate ? ' (' + this.convertDateToShortForm(transRecord.postDate) + ') ' : ''; // space(Aug 21, 2023)space 

        //Name: 'CREDIT (Dec 15, 2023) CRM12345 - USD 250.00'
        let paymentNameWithAccountName = availableFundsType + paymentPostDate + transRecord.accountName + ' ' +transRecord.MaskAccountNumber + " - " + transRecord.currencyv + " " + availableAmount.toFixed(2);

        //Name: 'PAYMENT (Dec 15, 2023) - USD 250.00'
        let paymentNameWithOutAccountName = availableFundsType + paymentPostDate + "- " + transRecord.currencyv + " " + availableAmount.toFixed(2);

        let paymentName = availableFundsType == lbl_Credit ? paymentNameWithAccountName : paymentNameWithOutAccountName;//63192
        
        result.paymentName = paymentName;
        result.paymentNameForCaseDescription = availableFundsType == lbl_Credit ? paymentNameWithAccountName.replace(lbl_Credit, 'CREDIT') : paymentNameWithOutAccountName.replace(lbl_Payment, 'PAYMENT');//63192
        result.availableFundsType = availableFundsType;
        
        return result;
    }

    buildOpenItemData(transRecord) {
        let eachOpenItem = {
            postDate : transRecord.postDate,
            rowNumber : transRecord.rowNumber,
            dueDate : transRecord.dueDate,
            invoiceNumber : transRecord.invoiceRefNumber,//36638
            openAmount: transRecord.amount,
            invoiceAmountRemaining : parseFloat(transRecord.amount),
            CurrencyIsoCode : transRecord.currencyv,
            isChecked : false,
            isDisabled : false,
            selectedCreditOrPaymentRowNumber : '',
            amountApplied : 0,
            selectedCreditOrPaymentType : '',

            Account: transRecord.accountName+" - "+transRecord.MaskAccountNumber,
            invoiceStatus:transRecord.invoiceStatus,
            OriginalAmount:transRecord.amount,
            amount:transRecord.amount,
            currencyCode:transRecord.currencyv,                                
            creditTransTypeDesc:transRecord.creditTransTypeDesc,
            transactionDate:transRecord.transactionDate,
            catCode:transRecord.catCode,
            accountName: transRecord.accountName,
            dealerCode:transRecord.dealerCode,
            payments:transRecord.payments
        };
        return eachOpenItem;
    }

    convertDateToShortForm(dateString) {
        let match = dateString.match(/(\d{4})-(\d{2})-(\d{2})/);
        let year = match[1];
        let month = monthMap.get(match[2]);
        let day = match[3];
        let sohrtFormDate = month + " " + day + ", " + year;//Aug 04, 2023
        // console.log(sohrtFormDate); 

        return sohrtFormDate;
    }

    //to show error message
    showErrorToast(message) {
        //console.log("Error Message");
        //console.log(message);
        const evt = new ShowToastEvent({
            message: message,
            variant: "error",
            mode: "pester"
        });
        this.dispatchEvent(evt);
    }
}