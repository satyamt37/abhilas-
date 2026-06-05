import { api, LightningElement, track, wire } from 'lwc';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";

import getSideBarMenu from "@salesforce/apex/GC_CPC_POS_SideBarMenuController.getSideBarMenu";
import getSubAccounts from '@salesforce/apex/GC_CPC_SearchController.getSubAccounts';
import isLoyaltyCloudEnabled from '@salesforce/apex/GACCA_POS_LoyaltyCloudToggleService.isLoyaltyCloudEnabled';

// Labels
import CPC_POS_NewTransaction from "@salesforce/label/c.CPC_POS_NewTransaction";
import CPC_POS_ExistingTransactions from "@salesforce/label/c.CPC_POS_ExistingTransactions";
import CPC_POS_SearchForCatCard from "@salesforce/label/c.gc_CPC_POS_SearchForCatCard";

import USER_ID from '@salesforce/user/Id';
import USER_PORTAL_LOCALE from '@salesforce/schema/User.Portal_Locale__c';
import USER_PORTAL_COUNTRY from '@salesforce/schema/User.Portal_Country__c';
import USER_CURRENCY_ISO_CODE from '@salesforce/schema/User.DefaultCurrencyIsoCode';
/* START: Added under 28630 */
import POS_SameDaySale from "@salesforce/label/c.CPC_POS_SameDaySale";
import POS_SixteenDigitTitle from "@salesforce/label/c.CPC_POS_SixteenDigitTitle";
import POS_IndividualAccountNumberPlaceholder from "@salesforce/label/c.CPC_POS_IndividualAccountNumberPlaceholder";
import POS_SixteenDigitErrorMsg from "@salesforce/label/c.CPC_POS_SixteenDigitErrorMsg";
import POS_RequierdFieldMsg from "@salesforce/label/c.CPC_POS_RequierdFieldMsg";
import POS_ValidValueMsg from "@salesforce/label/c.CPC_POS_ValidValueMsg";
import POS_Search from "@salesforce/label/c.CPC_POS_Search";
import POS_SameDaySaleHelpText from "@salesforce/label/c.CPC_POS_SameDaySaleHelpText";
import GC_CA_Cat_Card_Reports from "@salesforce/label/c.GC_CA_Cat_Card_Reports";
/* END: Added under 28630 */

/* START: Added for 28912 */
import CONTACT_ID from "@salesforce/schema/User.ContactId";
/* END: Added for 28912 */

/* START: Added for 31798 */
import CPC_POS_AccountDetails from "@salesforce/label/c.CPC_POS_AccountDetails";
import CPC_POS_OrderSummary from "@salesforce/label/c.CPC_POS_OrderSummary";
import search from '@salesforce/apex/GC_CPC_SearchController.search';
import getPOSActions from '@salesforce/apex/GC_CPC_SearchController.getPOSActions';
/* END: Added for 31798 */

/* START: Added for 43293 */
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
import getCredit from '@salesforce/apex/GC_CPC_SearchController.getCredit';
import getCountryAPIConfig from '@salesforce/apex/GC_CPC_SearchController.getCountryAPIConfig';
import ACC_NOT_FOUND from "@salesforce/label/c.GC_POS_Account_Not_Found";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
/* END: Added for 43293 */

/* START: Added for 31814 */
import BlockCodeDealerDisputeLabel from "@salesforce/label/c.GC_CA_BlockCodeDealerDispute";
import BlockCodeCustomerRequestLabel from "@salesforce/label/c.GC_CA_BlockCodeCustomerRequest";
import BlockCodeContactCATLabel from "@salesforce/label/c.GC_CA_BlockCodeContactCAT";
import BlockCodeAccountClosedLabel from "@salesforce/label/c.GC_CA_BlockCodeAccountClosed";
/* END: Added for 31814 */

/* START: Added for 81050 */
import StatusCodeDealerDisputeLabel from "@salesforce/label/c.GC_CA_StatusCodeDealerDispute";
import StatusCodeCustomerRequestLabel from "@salesforce/label/c.GC_CA_StatusCodeCustomerRequest";
import StatusCodeContactCATLabel from "@salesforce/label/c.GC_CA_StatusCodeContactCAT";
/* END: Added for 81050 */
import NO_RESULTS_FOUND_LABEL from "@salesforce/label/c.gc_CPC_POS_no_results_found";

//Remove
const VIEWABLE = 'result';

const SEARCH_FIELDS = [
    'Name',
    'AccountNumber',
];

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
            type: 'String',
            value: 'Commercial Account Type'
        }
    },
     {
        fieldPath: 'Closed_TSYS__c',
        operator: '=',
        value: {
            type: 'boolean',
            value: false
        }
    },
    {
        fieldPath: 'Parent_Closed_TSYS__c',
        operator: '=',
        value: {
            type: 'boolean',
            value: false
        }
    },
    {
        fieldPath: 'Account_Classification_TSYS__c',
        operator: 'IN',
        value: {
            type: 'List<String>',
            value: '[Individual, Corporate, Sub Account]'
        }
    },
    {
        fieldPath: 'Product_Type_TSYS__c',
        operator: 'IN',
        value: {
            type: 'List<String>',
            value: '[Statement Bill, Invoice Bill]'
        }
    },

];

const RETURN_FIELDS = [
    'Name',
    'AccountNumber',
    'Account_Classification_TSYS__c',
    'BillingAddress',
    'Credit_Limit_CAFI_TSYS__c',
    'Aggregate_Available_Credit_TSYS__c',
    'Product_Type_TSYS__c',
    'Closed_TSYS__c',
    'SOURCE__c', 'CurrencyIsoCode',
    'Parent.Name, Parent.AccountNumber, Parent.Account_Classification_TSYS__c, Parent.BillingAddress, Parent.Credit_Limit_CAFI_TSYS__c, Parent.Aggregate_Available_Credit_TSYS__c, Parent.Product_Type_TSYS__c, Parent.SOURCE__c, Parent.CurrencyIsoCode',  // Get Parent Account as well
    '(SELECT Id, Name, AccountNumber, Account_Classification_TSYS__c, BillingAddress, Credit_Limit_CAFI_TSYS__c, Aggregate_Available_Credit_TSYS__c, Product_Type_TSYS__c, SOURCE__c, CurrencyIsoCode FROM ChildAccounts where Closed_TSYS__c = false and Parent_Closed_TSYS__c = false)',                          // Get Child Accounts as well
];


export default class Gc_CPC_POS_TransactionsTab extends LightningElement {

    labels = {
        CPC_POS_NewTransaction,
        CPC_POS_ExistingTransactions,
        CPC_POS_SearchForCatCard,
        CPC_POS_AccountDetails,
        CPC_POS_OrderSummary,
        /* START: Added under 28630 */
        POS_SameDaySale,
        POS_SixteenDigitTitle,
        POS_IndividualAccountNumberPlaceholder,
        POS_SixteenDigitErrorMsg,
        POS_RequierdFieldMsg,
        POS_ValidValueMsg,
        POS_Search,
        POS_SameDaySaleHelpText,
        GC_CA_Cat_Card_Reports,
        /* END: Added under 28630 */
        /* START: Added for 43293 */
        ACC_NOT_FOUND,
        /* END: Added for 43293 */
        /* START: Added for 31814 */
        BlockCodeDealerDisputeLabel,
        BlockCodeCustomerRequestLabel,
        BlockCodeContactCATLabel,
        BlockCodeAccountClosedLabel,
        /* END: Added for 31814 */
        /* Start: 81050 */
        StatusCodeDealerDisputeLabel,
        StatusCodeCustomerRequestLabel,
        StatusCodeContactCATLabel
        /*End: 81050 */
    };

    @api activeLink = 'Active';
    @api loadSpinners = false;
    @track isCatCredit = false;
    @track isCatCard = false;
    @track isReport = false;
    @track isLoyaltyCloudEnabled = false;
    @track isTwotabsVisible = false;
    @track isDeleditBtndisabled = true;
    defaultMenuValue = '';
    isSpinner = true;
    isActiveTabVisible=true;
    showSignUpPopUp = true;
    /*  START: Added under 28630 */
    showSameDaySalePopUp = false;
    validationMsg = '';
    showValidation = false;
    @track selectedValue = '';
    /*  END: Added under 28630 */

    // US 28535: Account Lookup UI - Cat Card
    @api object;
    @api fields;
    @api searches;
    @api constraints;
    @api viewable = VIEWABLE;

    @track objects;
    @track selection = null;  // Selected result from data table
    resultTablePosition = 'slds-is-absolute'

    userCurrencyIsoCode = '';
    userPortalCountry = '';
    userPortalLocale = '';
    sourceDatabase = '';
    currencyFormatter;
    //line 143
    @track flag = true;
    /* *32625 */
    //Properties that controls the visibility of MCF POS functionalities based on POS Actions assigned to that Dealer Location
    showSameDaySaleHyperLink;
    showAuth;
    showSale;
    showTransactionDetails = false; //Changed under 47292
    showFinancingOffer;
    /* *32625 */
	
	/* START: Added for 31020 */
    @track showSearchResult = 'searchResultTable slds-is-relative slds-show';
    _handlerSearchClick;
	/* END: Added for 31020 */

    /* START:  Added for 28912 */
    contactId = '';
    /* END: Added for 28912 */

    /* START: Added for 31021 */
    showheaderDisplay=false;
    showheadertransactionreportDisplay= false;
    /* END: Added for 31021 */
	
    /* START: Added for 47292 */
    trxShow = 'slds-visible';
    trxHide = 'slds-hidden';
    trxDetails = this.trxHide;
    /* END: Added for 47292 */
    defaultDealer;

    @track urlparam = false;
    /* START: Added for 43293 */
    isSpinnerSDS = false;
    message = '';
    variant = 'error';
    mode = 'dismissable';
    encryptedData;
    /* END: Added for 43293 */

    /* START: Added for 31814 */
    blockCodeIcon;
    blockCodeIconTitle;
    blockCodeIconClass;
    blockCodeMessage;
    blockCodeMessageClass;
    /* END: Added for 31814 */

    accntEditFlag = false;

    @wire(getRecord, {
        recordId: USER_ID,
        fields: [USER_PORTAL_COUNTRY, USER_PORTAL_LOCALE, USER_CURRENCY_ISO_CODE, CONTACT_ID]
    })
    wiredRecord({ error, data }) {
         if (data) {

            this.userPortalCountry = getFieldValue(data, USER_PORTAL_COUNTRY);
            this.getCountryAPIConfigs();
            this.contactId = getFieldValue(data, CONTACT_ID);
            this.userCurrencyIsoCode = getFieldValue(data, USER_CURRENCY_ISO_CODE);
            // console.log('[SB] wiredRecord userPortalCountry: ', this.userPortalCountry);
            // console.log('[SB] wiredRecord userCurrencyIsoCode: ', this.userCurrencyIsoCode);
            const localeFromApex = getFieldValue(data, USER_PORTAL_LOCALE);
            if (localeFromApex != null) {
                this.userPortalLocale = localeFromApex.replace('_', '-');
                // console.log('[SB] wiredRecord userPortalLocale: ', this.userPortalLocale);
                this.currencyFormatter = new Intl.NumberFormat(
                    this.userPortalLocale,
                    {
                        style: 'currency',
                        currency: this.userCurrencyIsoCode,
                        currencyDisplay: "code",
                    }
                );
            }
        }
    }

    getCountryAPIConfigs() {
        getCountryAPIConfig({countryName: this.userPortalCountry}).then((data) => {
            this.sourceDatabase = data.Database_Source__c;
        }).catch((error) => {
        })
    }

    // Wire to check if Loyalty Cloud is enabled for the user's country
    @wire(isLoyaltyCloudEnabled)
    wiredLoyaltyToggle({ error, data }) {
        if (data !== undefined) {
            this.isLoyaltyCloudEnabled = data;
            console.log('Loyalty Cloud toggle:', data);
        } else if (error) {
            console.error('Error checking Loyalty Cloud toggle:', error);
            this.isLoyaltyCloudEnabled = false; // Default to legacy on error
        }
    }

    decimalToCurrencyFormat(num) {
        if (this.currencyFormatter != undefined) {
            return this.currencyFormatter.format(num).replace(this.userCurrencyIsoCode, '')?.trim();
        }
        return num;
    }

    async connectedCallback() {
        document.addEventListener('click', this._handlerSearchClick = this.closeSearchResult.bind(this)); // Added for 31020, to handle click to control show/hide search result
        this.showheaderDisplay=true;
        this.showheadertransactionreportDisplay=true;
        const param = 'show';
        const paramValue = this.getUrlParamValue(window.location.href, param);
       // console.log('***paramValue**'+paramValue);
        if (paramValue == null) {
            await this.getSideMenu();
           if (this.defaultMenuValue == 'CPC_POS_CCA') {
                this.isCatCard = true;
            }
            if (this.defaultMenuValue == 'CPC_POS_CatCredits') {
                this.isCatCredit = true;
            }
            if (this.defaultMenuValue == 'GC_CPC_POS_Reports') {
                this.isReport = true;
            }
        }  else if (paramValue == 'CPC_POS_CCA') {
            this.isCatCard = true;
        } else if (paramValue == 'CPC_POS_CatCredits') {
            this.isCatCredit = true;
        }
        else if(paramValue == 'GC_CPC_POS_Reports'){
            this.isReport = true;
        }
        if(this.isCatCard == true || this.isCatCredit == true){
            this.isTwotabsVisible = true;
        }
        if (this.isCatCard) {
            this.urlparam = true;
            // console.log('[SB] source: ', this.sourceDatabase);
            //Added Condition sourceDatase exist to make sure we are adding source__c field in search constraints only when sourceDatabase is available
            //From Debug Logs Identified this issue - 
            /* constraintBindMap: {constraintBindKey1=Commercial Account Type, constraintBindKey2=(Individual, Corporate, Sub Account), 
                constraintBindKey3=(Statement Bill, Invoice Bill), constraintBindKey4=, constraintBindKey5=TSYS_MX, key=%Tomas %}

                SELECT Name FROM Account  WHERE AccountNumber != null AND RecordType.Name = :constraintBindKey1 AND 
                Account_Classification_TSYS__c IN :constraintBindKey2 AND Product_Type_TSYS__c IN :constraintBindKey3 AND 
                SOURCE__c = :constraintBindKey4 AND 
                SOURCE__c = :constraintBindKey5 AND (Name LIKE :key OR AccountNumber LIKE :key) LIMIT 10 */
            if(this.sourceDatabase){
                SEARCH_CONSTRAINTS.push(
                    {
                        fieldPath: 'SOURCE__c',
                        operator: '=',
                        value: {
                            type: 'String',
                            value: this.sourceDatabase
                        }
                    }
                );
            }
            this.object = 'Account';
            this.fields = RETURN_FIELDS.join();
            this.searches = SEARCH_FIELDS;
            this.constraints = SEARCH_CONSTRAINTS;
            // console.log('[SB] fields: ', this.fields);
            // console.log('[SB] searches: ', this.searches);
            // console.log('[SB] constraints: ', this.constraints);
        }
        /* START: Added for 47292 */
        if(this.selection == null){
            this.trxDetails = this.trxHide;
        }
        /* END: Added for 47292 */
    }

    /* START: Added for 31020 */
    disconnectedCallback(){
        document.removeEventListener('click', this._handlerSearchClick); // Added for 31020, to handle click to control show/hide search result
    }
    /* END: Added for 31020 */

    /* *32625 */
    // Reset the visibility of various POS actions
    resetPOSActionsVisibility() {
        // Hide the same day sale hyperlink
        this.showSameDaySaleHyperLink = false;
        // Hide the auth button
        this.showAuth = false;
        // Hide the sale button
        this.showSale = false;
        // Hide the transaction details section
        //this.showTransactionDetails = false;
        // Always show the transaction details section - Kevin's Change
        // this.showTransactionDetails = true; // Changed under 47292
        // Hide the Add financing offer link
        this.showFinancingOffer = false;
    }
    fetchPOSActions() {
        // Call the getPOSActions function with the selected dealer location
        getPOSActions({
            selectedDealerLocation: this.defaultDealer
        }).then(response => {
                // Process the POS actions if the fetch is successful
                this.processPOSActions(response);
            }
        ).catch(error => {
                //console.log('Error in fetching POS Actions: ', error);
            }
        );
    }
    processPOSActions(posActions) {
        // Check if there are any POS actions to process
        if(posActions){
            // Convert the POS actions to lowercase for case-insensitive comparison
            let posActionsLowerCase = posActions.map((item) => {
                return item.toLowerCase();
            });
            // Check if the POS actions include 'sale'
            if(posActionsLowerCase.includes('sale')){
                // Kevin's change this.showTransactionDetails = true; // Show the transaction details section
                this.showSale = true; // Show the sale button
                /* START: Added for 47292 */
                if(this.selection != null){
                    this.trxDetails  = this.trxShow;
                }
                /* END: Added for 47292 */
            }
            // Check if the POS actions include 'auth'
            if(posActionsLowerCase.includes('auth')){
                // Kevin's change this.showTransactionDetails = true; // Show the transaction details section
                this.showAuth = true; // Show the authorization button
                /* START: Added for 47292 */
                if(this.selection != null){
                    this.trxDetails  = this.trxShow;
                }
                /* END: Added for 47292 */
            }
            // Check if the POS actions include 'financing offer' and either 'sale' or 'auth'
            if(posActionsLowerCase.includes('financing offer') && (posActionsLowerCase.includes('sale') || posActionsLowerCase.includes('auth'))){
                // Kevin's change this.showTransactionDetails = true; // Show the transaction details section
                this.showFinancingOffer = true; // Show the financing offer link
                /* START: Added for 47292 */
                if(this.selection != null){
                    this.trxDetails  = this.trxShow;
                }
                /* END: Added for 47292 */
            }
            // Check if the POS actions include 'same day sale'
            if(posActionsLowerCase.includes('same day sale')){
                this.showSameDaySaleHyperLink = true; // Show the same day sale hyperlink
            }
            if(!posActionsLowerCase.includes('sale') && !posActionsLowerCase.includes('auth')){
                /* START: Added for 47292 */
                this.trxDetails  = this.trxHide;
                /* END: Added for 47292 */
            }
        }
    }
    /* *32625 */
    async getSideMenu() {
        await getSideBarMenu()
            .then((result) => {
                if (result.length && this.defaultMenuValue == '') {
                    this.defaultMenuValue = result[0].menuApiName;
                }
            })
            .catch((error) => {
                //console.log("[SB] Error in getSideBarMenu");
                //console.log(error);
            });
    }

    renderedCallback() {
        // console.log('[SB] renderedCallback: ', JSON.stringify(this.selection));
        if (this.selection != null) {
            this.template.querySelector('c-gc-_-c-p-c-_-search-console')?.reload(true);
            this.template.querySelector('c-gc-_-c-p-c-_-search-data-table')?.reload(null);  // clear
        }
    }

    getUrlParamValue(url, key) {
        return new URL(url).searchParams.get(key);
    }

    async handleObjects(event) {
        this.showTransactionDetails = false; //US 83063
        this.resultTablePosition = 'slds-is-absolute';
        this.selection = null;  // Clear current selected row
        let searchResults = event.detail;
        // console.log('[SB] handleObjects searchResults: ' + JSON.stringify(searchResults));
        /* START: Added for 31020 */
        if(searchResults == ''){
            this.template.querySelector('c-gc-_-c-p-c-_-search-console')?.reload(true);
            this.template.querySelector('c-gc-_-c-p-c-_-search-data-table')?.reload(null);
        }
        /* END: Added for 31020 */
        else if (searchResults === 'NotResultsFound') {
            this.objects = [Object.fromEntries([[VIEWABLE, NO_RESULTS_FOUND_LABEL],])];
        } else if (Array.isArray(searchResults) && searchResults.length) {
            const locale = this.userPortalLocale;
            const code = this.userCurrencyIsoCode;
            searchResults = JSON.parse(JSON.stringify(searchResults));
            searchResults = await this.populateMissingFields(searchResults);
            searchResults.forEach(function (item) {
                item.UserPortalLocale = locale;
                item.UserCurrencyIsoCode = code;
                item.displayVariant = 'WithSubAccount';
                item.isSameDaySale = false;
            });
            // console.log(' this.searchResults '+JSON.stringify( searchResults));
            this.objects = searchResults.map(x => Object.fromEntries([[VIEWABLE, x],]));
            // console.log('[SB] handleObjects objects: ' + JSON.stringify(this.objects));
        }
    }

    async populateMissingFields(searchResults) {
        const crpAccounts = searchResults.filter(x => x.Account_Classification_TSYS__c === 'Corporate');
        const subAccounts = searchResults.filter(x => x.Account_Classification_TSYS__c === 'Sub Account');
        const indAccounts = searchResults.filter(x => x.Account_Classification_TSYS__c === 'Individual');
        //console.log('data<>'+JSON.stringify(searchResults));
        // console.log('[SB] crpAccounts = ', crpAccounts);
        // console.log('[SB] subAccounts = ', subAccounts);
        // console.log('[SB] indAccounts = ', indAccounts);

        let updatedResults = [];
        let subAccountIds = new Set();
        let subAccountTracker = new Set();
        let indAccountTracker = new Set();

        // 1. Work with Sub Accounts since they should have both Parent and Child Accounts
        for (const account of subAccounts) {
            if (account.Parent != undefined) {
                const childAccounts = account.ChildAccounts || [];
                for (const child of childAccounts) {
                    if (child.Account_Classification_TSYS__c === 'Individual') {
                        let result = child;
                        if (child.AccountNumber != undefined) {
                            result.AccountName = child.Name + ' (' + child.AccountNumber.slice(-4) + ')';
                        } else {
                            result.AccountName = child.Name;
                        }
                        if (account.AccountNumber != undefined) {
                            result.SubAccountName = account.Name + ' (' + account.AccountNumber.slice(-4) + ')';
                            result.SubAccountNumber = account.AccountNumber;
                        } else {
                            result.SubAccountName = account.Name;
                        }
                        if (account.Parent.AccountNumber != undefined) {
                            result.CorpAccountName = account.Parent.Name + ' (' + account.Parent.AccountNumber.slice(-4) + ')';
                            result.CorpAccountNumber = account.Parent.AccountNumber;
                        } else {
                            result.CorpAccountName = account.Parent.Name;
                        }
                        if (account.BillingAddress != undefined) {
                            result.AccountAddress = this.constructBillingAddress(account.BillingAddress);
                        } else if (account.Parent.BillingAddress != undefined) {
                            result.AccountAddress = this.constructBillingAddress(account.Parent.BillingAddress);
                        }
                        result.CreditLimit = account.Parent.Credit_Limit_CAFI_TSYS__c;
                        result.CreditAvail = account.Parent.Aggregate_Available_Credit_TSYS__c;
                        updatedResults.push(result);
                        indAccountTracker.add(result.Id);
                    }
                }
                subAccountTracker.add(account.Id);
            }
        }

        // 2. Work with Corporate Accounts since they may just have Individual Accounts as Child Accounts
        for (const account of crpAccounts) {
            const childAccounts = account.ChildAccounts || [];
            for (const child of childAccounts) {
                if (child.Account_Classification_TSYS__c === 'Individual') {
                    // No SubAccount
                    let result = child;
                    if (child.AccountNumber != undefined) {
                        result.AccountName = child.Name + ' (' + child.AccountNumber.slice(-4) + ')';
                    } else {
                        result.AccountName = child.Name;
                    }
                    if (account.AccountNumber != undefined) {
                        result.CorpAccountName = account.Name + ' (' + account.AccountNumber.slice(-4) + ')';
                        result.CorpAccountNumber = account.AccountNumber;
                    } else {
                        result.CorpAccountName = account.Name;
                    }
                    if (account.BillingAddress != undefined) {
                        result.AccountAddress = this.constructBillingAddress(account.BillingAddress);
                    }
                    result.CreditLimit = account.Credit_Limit_CAFI_TSYS__c;
                    result.CreditAvail = account.Aggregate_Available_Credit_TSYS__c;
                    updatedResults.push(result);
                    indAccountTracker.add(result.Id);
                } else if (child.Account_Classification_TSYS__c === 'Sub Account' && !subAccountTracker.has(child.Id)) {
                    // Sub Account has not been processed yet. We need Child Accounts for this Sub Account as well
                    subAccountIds.add(child.Id);
                }
            }
        }
        // 3. Now, work with Individual Accounts
        for (const account of indAccounts) {
            if (indAccountTracker.has(account.Id)) {
                // This account was added previously during processing either Sub or Corporate Accounts above. So, skip!!!
                continue;
            }
            if (account.Parent != undefined) {
                if (account.Parent.Account_Classification_TSYS__c === 'Corporate') {
                    let result = account;
                    if (account.AccountNumber != undefined) {
                        result.AccountName = account.Name + ' (' + account.AccountNumber.slice(-4) + ')';
                    } else {
                        result.AccountName = account.Name;
                    }
                    if (account.Parent.AccountNumber != undefined) {
                        result.CorpAccountName = account.Parent.Name + ' (' + account.Parent.AccountNumber.slice(-4) + ')';
                        result.CorpAccountNumber = account.Parent.AccountNumber;
                    } else {
                        result.CorpAccountName = account.Parent.Name;
                    }
                    if (account.Parent.BillingAddress != undefined) {
                        result.AccountAddress = this.constructBillingAddress(account.Parent.BillingAddress);
                    }
                    result.CreditLimit = account.Parent.Credit_Limit_CAFI_TSYS__c;
                    result.CreditAvail = account.Parent.Aggregate_Available_Credit_TSYS__c;
                    updatedResults.push(result);
                    indAccountTracker.add(result.Id);
                } else if (account.Parent.Account_Classification_TSYS__c === 'Sub Account' && !subAccountTracker.has(account.Parent.Id)) {
                    // Sub Account has not been processed yet. We need Parent account for this Sub Account as well
                    subAccountIds.add(account.Parent.Id);
                }
            }
        }

        // 4. Finally, retrieve remaining Sub Accounts from backend
        const subAccountIdList = [...subAccountIds];
        await getSubAccounts({subAccountIdList: subAccountIdList, sourceDatabase: this.sourceDatabase})
            .then((result) => {
                // console.log('[SB] getSubAccounts result:', result);
                result.forEach(function (account) {
                    if (account.Parent != undefined) {
                        const childAccounts = account.ChildAccounts || [];
                        for (const child of childAccounts) {
                            if (child.Account_Classification_TSYS__c === 'Individual') {
                                if (indAccountTracker.has(child.Id)) {
                                    // This Individual account was added previously during processing either Sub or Corporate Accounts above. So, skip!!!
                                    continue;
                                }
                                let result = child;
                                if (child.AccountNumber != undefined) {
                                    result.AccountName = child.Name + ' (' + child.AccountNumber.slice(-4) + ')';
                                } else {
                                    result.AccountName = child.Name;
                                }
                                if (account.AccountNumber != undefined) {
                                    result.SubAccountName = account.Name + ' (' + account.AccountNumber.slice(-4) + ')';
                                    result.SubAccountNumber = account.AccountNumber;
                                } else {
                                    result.SubAccountName = account.Name;
                                }
                                if (account.Parent.AccountNumber != undefined) {
                                    result.CorpAccountName = account.Parent.Name + ' (' + account.Parent.AccountNumber.slice(-4) + ')';
                                    result.CorpAccountNumber = account.Parent.AccountNumber;
                                } else {
                                    result.CorpAccountName = account.Parent.Name;
                                }
                                if (account.BillingAddress != undefined) {
                                    result.AccountAddress = this.constructBillingAddress(account.BillingAddress);
                                } else if (account.Parent.BillingAddress != undefined) {
                                    result.AccountAddress = this.constructBillingAddress(account.Parent.BillingAddress);
                                }
                                result.CreditLimit = account.Parent.Credit_Limit_CAFI_TSYS__c;
                                result.CreditAvail = account.Parent.Aggregate_Available_Credit_TSYS__c;
                                updatedResults.push(result);
                                indAccountTracker.add(result.Id);
                            }
                        }
                        subAccountTracker.add(account.Id);
                    }
                });
            })
            .catch((error) => {
                //console.log("[SB] Error in getSubAccounts");
                //console.log(error);
            });
        return updatedResults;
    }

    constructBillingAddress(address) {
        const billingAddress = address.street + ', ' + address.city + ', ' + address.state + ' ' + address.postalCode;
        return billingAddress;
    }

    handleRowClick(event) {  
        this.accntEditFlag = true; //US 83063
        this.showTransactionDetails = true; //US 83063
        this.resultTablePosition = 'slds-is-relative';
        // [SB] This event is dispatched by 'gc_CPC_SearchDataTable' child component
        const selected = event.detail;
        let accountDetails = {};
        accountDetails.corpAcc = selected.CorpAccountName;
        accountDetails.subAcc = selected.SubAccountName;
        accountDetails.address = selected.AccountAddress;
        /* START: Added for 49538 */
        accountDetails.corpAccNum = selected.CorpAccountNumber;
        accountDetails.corpAccCurrCode = selected.CurrencyIsoCode;// old mapping - UserCurrencyIsoCode //Updated for 49538
        /* END: Added for 49538*/
        if (selected.CreditLimit != undefined) {
        /* START: Modified for 51044 */
            accountDetails.creditlimit = selected.CreditLimit;//selected.CurrencyIsoCode + ' ' + this.decimalToCurrencyFormat(selected.CreditLimit);
            /* END: Modified for 51044 */
        }
        if (selected.CreditAvail != undefined) {
        /* START: Modified for 51044 */
            accountDetails.creditavail = selected.UserCurrencyIsoCode + ' ' + this.decimalToCurrencyFormat(selected.CreditAvail);
            /* END: Modified for 51044 */
        }
        this.selection = selected;
        /* START: Added for 47292 */
        this.fetchPOSActions();
    /* END: Added for 47292 */
        this.isDeleditBtndisabled = false;
        this.template.querySelector('c-gc-_-c-p-c-_-p-o-s-_-account-info')?.reload(accountDetails);
    }

    get divClassActive() {
        return this.activeLink == 'Active' ? 'ContractHeader activeLink' : 'ContractHeader';
    }

    get divClassInActive() {
        return this.activeLink == 'InActive' ? 'ContractHeader activeLink' : 'ContractHeader';
    }

    loadActiveData() {
        this.activeLink = 'Active';
        this.isActiveTabVisible = true;
        if(this.selection == null){
            this.trxDetails = this.trxHide;
        }else{
            this.trxDetails = this.trxShow;
        }
    }

    loadInactiveData() {
        //Kevin 74382
       // this.showTransactionDetails=false;
        this.selection = null;
        this.activeLink = 'InActive';
        this.isActiveTabVisible = false;
        this.objects = [];
        this.blockCodeMessage = null;
    }

    handleActiveTab(event){
        if (event.keyCode == 13) {
            this.activeLink = 'Active';
            this.isActiveTabVisible = true;
        }
    }

    handleInactiveTab(event){
        if (event.keyCode == 13) {
            this.activeLink = 'InActive';
            this.isActiveTabVisible = false;
            this.objects = [];
            this.blockCodeMessage = null;
        }
    }
    /* START: Added for 28630 */
    /* This is to handle Same Dae Sale buton */
    handleSameDaySale(){
        this.handleCloseModal();
        this.showTransactionDetails = false;
    }
    /* This is to handle open/close pop-up modal */
    handleCloseModal(){
        if(this.showSameDaySalePopUp == false){
            this.showSameDaySalePopUp = true;
            this.selectedValue = '';
        }else if(this.showSameDaySalePopUp == true){
            this.showSameDaySalePopUp = false;
        }
    }
    /* This is to handle field change event and validation */
    handleKeyChange(event) {
        this.showValidation = false;
        const value = event.target.value;
        const isNumber = !isNaN(+value);
        if(value.length > 16 || value.length < 16){
            this.showValidation = true;
            this.validationMsg = this.labels.POS_SixteenDigitErrorMsg;
        }
        if(value.length == 0){
            this.showValidation = true;
            this.validationMsg = this.labels.POS_RequierdFieldMsg;
        }
        if(isNumber == false){
            this.showValidation = true;
            this.validationMsg = this.labels.POS_ValidValueMsg;
        }
        else if(isNumber == true){
            this.selectedValue = event.target.value;
        }
    }
    /* END: Added for 28630 */

    /* START: Added for 31020 */
    /* This is to handle click to control show/hide search result */
    handleSearchClickEvent(event) {
        event.stopPropagation();
        this.Flag = true;
        this.template.querySelector('c-gc-_-c-p-c-_-search-data-table')?.handleSearchSection(true);
        this.showSearchResult = 'searchResultTable slds-is-relative slds-show';
        this.showTransactionDetails = true;
        return false;
    }
    /* This is to handle click to control show/hide search result */
    closeSearchResult() {
        this.template.querySelector('c-gc-_-c-p-c-_-search-data-table')?.handleSearchSection(false);
        this.showSearchResult = 'searchResultTable slds-is-relative slds-hide';
    }
    /* END: Added for 31020 */

    /* START: Added for 31938 */
    /* This is to handle reset account deatils on child component */
    handleClearResult(event){
        //console.log('eventDeatil' + json.stringify(event.detail));
        this.showTransactionDetails = false; //US 83063
        this.accntEditFlag = false; //US 83063
        this.blockCodeMessage = null;
        // const authInputComp =  this.template.querySelector('c-gc-_-c-p-c-_-p-o-s-_-auth-input');
        // if(authInputComp !== null && authInputComp !== undefined){
        //     authInputComp.resetFields();
        //     authInputComp.handleStopEdit();
        //     authInputComp.setEditSection(false);
        //     authInputComp.setDisableBtn(true);
        // }
        const selected = event.detail;
        if(selected == false){
            /* START: Added for 32288 */ 
            this.template.querySelector('c-gc-_-c-p-c-_-search-console')?.reload(true); 
            this.template.querySelector('c-gc-_-c-p-c-_-search-data-table')?.reload(null); 
            this.template.querySelector('c-gc-_-c-p-c-_-search-data-table')?.handleSearchSection(false);
            this.showSearchResult = 'searchResultTable slds-is-relative slds-hide'; 
            /* END: Added for 32288 */ 
            /* START: Added for 47292 */
            this.trxDetails = this.trxHide;
            /* START: Added for 47292 */
        }else{
            let accountDetails = {};
            accountDetails.corpAcc = selected.corpAcc;
            accountDetails.subAcc = selected.subAcc;
            accountDetails.address = selected.address;
            accountDetails.creditlimit = selected.creditlimit;
            accountDetails.creditavail = selected.creditavail;
            accountDetails.corpAccNum = selected.corpAccNum;
            accountDetails.isSameDaySale = false; 
            this.isDeleditBtndisabled = true;
            this.template.querySelector('c-gc-_-c-p-c-_-p-o-s-_-account-info')?.reload(accountDetails);
            /* START: Added for 47292 */
            this.trxDetails = this.trxHide;
            /* START: Added for 47292 */
        }
    }
    /* END: Added for 31938 */
    
    /* START: Added for 34847 */
    handleResetData(event){
        const selected = event.detail;
        this.isDeleditBtndisabled = true;
        let accountDetails = {};
            accountDetails.corpAcc = selected.corpAcc;
            accountDetails.subAcc = selected.subAcc;
            accountDetails.address = selected.address;
            accountDetails.creditlimit = selected.creditlimit;
            accountDetails.creditavail = selected.creditavail;
            accountDetails.corpAccNum = selected.corpAccNum;
            accountDetails.isSameDaySale = false;
        this.template.querySelector('c-gc-_-c-p-c-_-p-o-s-_-account-info')?.reload(accountDetails);
        this.template.querySelector('c-gc-_-c-p-c-_-search-console')?.reset(); 
        this.template.querySelector('c-gc-_-c-p-c-_-search-data-table')?.reload(null); 
        this.template.querySelector('c-gc-_-c-p-c-_-search-data-table')?.handleSearchSection(false); 
        this.showSearchResult = 'searchResultTable slds-is-relative slds-hide'; 
        /* START: Addd under 47292*/
        // this.template.querySelector('c-gc-_-c-p-c-_-p-o-s-_-auth-input')?.resetFields();
        // this.template.querySelector('c-gc-_-c-p-c-_-p-o-s-_-auth-input')?.handleStopEdit();
        // this.template.querySelector('c-gc-_-c-p-c-_-p-o-s-_-auth-input')?.setEditSection(false);
        // this.template.querySelector('c-gc-_-c-p-c-_-p-o-s-_-auth-input')?.setDisableBtn(true);
        /* END: Addd under 47292*/
        /* START: Added for 47292 */
            this.trxDetails = this.trxHide;
        /* END: Added for 47292 */
    }
    /* END: Added for 34847 */
    addDealerName(event){
        this.defaultDealer = event.detail;
        /* *32625 */
        //Fetch POS Actions only When Dealer Location is selected in the MCF POS UI
        if(this.defaultDealer) {
            // Reset the visibility of POS actions When Dealer Location is changed in MCF POS UI
            this.resetPOSActionsVisibility();
            //Fetch POS Actions for the Dealer Location Selected in the MCF POS UI
            this.fetchPOSActions();
        }
        /* *32625 */
    }

    /* START: Added for 43293 */
    /**
     * Method to handle the search button click from Sama Day Sale modal, getting value from TSYS call
     */
    handleSearch(){
        this.isSpinnerSDS = true;
        const accountNum = {cardNumber : this.selectedValue, country : this.userPortalCountry};
        const rawData = btoa(JSON.stringify(accountNum));

        getsignedEncryption({
            token : rawData
          })
          .then((result) => {
            this.encryptedData = result;
            
            getCredit({
                token: this.encryptedData
            }).then((result) => {
                // console.log('get credit result', result);
                if(result.statusCode == 200){
                    let accountDetails = {};
                    accountDetails.corpAcc = '';
                    accountDetails.subAcc = '';
                    accountDetails.address = '';
                    accountDetails.creditlimit = result.creditLimit;
                    accountDetails.creditavail = result.creditAvailable;
                    accountDetails.corpAccNum = '';
                    accountDetails.accCurrCode = result.creditAvailableCurrCode;
                    accountDetails.individualAccNum = this.selectedValue;
                    accountDetails.isSameDaySale = true;
                    
                    let accountNum = result.accNum;
                    this.accntEditFlag = true;
                    this.isDeleditBtndisabled = false;
                    this.template.querySelector('c-gc-_-c-p-c-_-search-console')?.updateSelectedValueFromSDS(accountNum);
                    this.template.querySelector('c-gc-_-c-p-c-_-p-o-s-_-account-info')?.getDataFromSDS(accountDetails);
                    // Will uncommnent this code once Dimpy done with her story
                    this.selection = accountDetails;
                    // this.template.querySelector('c-gc-_-c-p-c-_-p-o-s-_-auth-input')?.getIndividualAccDetail(accountDetails);
                    // this.template.querySelector('c-gc-_-c-p-c-_-p-o-s-_-auth-input')?.reload(accountDetails); //DR 
                    
                    this.isSpinnerSDS = false;
                    this.handleCloseModal();
                    this.trxDetails  = this.trxShow; //DR
                    this.showTransactionDetails = true;
                }else{
                    this.isSpinnerSDS = false;
                    this.showErrorToast();
                }
            }).catch((error) => {
                // console.log('get credit error', error);
                this.isSpinnerSDS = false;
                this.showErrorToast();
            });
          })
          .catch((error) => {
              this.isSpinnerSDS = false;
              this.showErrorToast();
          });
    }

    /**
     * Method to show error toast message, calling commann toast method and passing the error message
     */
    showErrorToast(){
        this.message = this.labels.ACC_NOT_FOUND;
        this.variant = 'error';
        this.mode = 'dismissable';
        this.showToast(this.message,this.variant,this.mode)
    }
    
    /**
     * Method to show toast message from recived paramerter (message, variant and mode)
     */
    showToast(message,variant,mode) {
        const event = new ShowToastEvent({
            //title: 'Toast message',
            message: message,
            variant: variant,
            mode: mode
        });
        this.dispatchEvent(event);
    }
    /* END: Added for 43293 */

    /* START: Added for 31814 */
    handlePOSTransactionsEnablement(event) {
        this.showTransactionDetails = event.detail.enablePOSTransactions;
        this.setBlockCodeIconAndText(event.detail.blockCodeMessageLabel);
    }
    
    setBlockCodeIconAndText(blockCodeLabel){
        //console.log('Change blockcode lable value ->> ',blockCodeLabel)
        if(blockCodeLabel){
            if(this.showTransactionDetails){
                this.blockCodeIcon = 'utility:info_alt';
                this.blockCodeIconTitle = 'Info';
                this.blockCodeIconClass = 'blockCodeInfoIcon';
                this.blockCodeMessageClass = 'blockCodeInfoMessage';
            } else{
                this.blockCodeIcon = 'utility:warning';
                this.blockCodeIconTitle = 'Error';
                this.blockCodeIconClass = 'blockCodeErrorIcon';
                this.blockCodeMessageClass = 'blockCodeErrorMessage';
            }

            if(blockCodeLabel === 'GC_CA_BlockCodeDealerDispute'){
                this.blockCodeMessage = this.labels.BlockCodeDealerDisputeLabel;
            }

            if(blockCodeLabel === 'GC_CA_BlockCodeCustomerRequest'){
                this.blockCodeMessage = this.labels.BlockCodeCustomerRequestLabel;
            }

            if(blockCodeLabel === 'GC_CA_BlockCodeContactCAT'){
                this.blockCodeMessage = this.labels.BlockCodeContactCATLabel;
            }

            if(blockCodeLabel === 'GC_CA_BlockCodeAccountClosed'){
                this.blockCodeMessage = this.labels.BlockCodeAccountClosedLabel;
            }
            //US-81050 Starts  
            if(blockCodeLabel === 'GC_CA_StatusCodeDealerDispute'){
                this.blockCodeMessage = this.labels.StatusCodeDealerDisputeLabel;
            }

            if(blockCodeLabel === 'GC_CA_StatusCodeCustomerRequest'){
                this.blockCodeMessage = this.labels.StatusCodeCustomerRequestLabel;
            }

            if(blockCodeLabel === 'GC_CA_StatusCodeContactCAT'){
                this.blockCodeMessage = this.labels.StatusCodeContactCATLabel;
            }
            //US-81050 Ends

        } else{
            this.blockCodeMessage = undefined;
        }
    }
    /* END: Added for 31814 */
}