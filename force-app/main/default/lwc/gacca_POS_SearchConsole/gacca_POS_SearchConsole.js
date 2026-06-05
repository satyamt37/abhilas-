/* eslint-disable no-console */
import { api, LightningElement, track } from 'lwc'
import searchLoyaltyAccounts from '@salesforce/apex/GACCA_POS_SearchController.searchLoyaltyAccounts';
import gc_CPC_POS_SerachForCatCreditAccount from "@salesforce/label/c.gc_CPC_POS_SerachForCatCreditAccount";

/** The delay used when debouncing event handlers before invoking Apex. */
const DELAY = 500;

export default class Gacca_POS_SearchConsole extends LightningElement {
    error;
  
    @api object = '';
    @api fields = '';
    @api searches = [];
    @api constraints = [];
    @api selection = null;
    @api searchPlaceholder = gc_CPC_POS_SerachForCatCreditAccount;
    /* START: Added for 31938 */
    @api paramvalue;
    /* END: Added for 31938 */

    @api inputClasses = 'slds-m-bottom_small inputsearchstyle1 search-bar';
    /* START: Added for 32288 */
    @track showCross = 'clearResult slds-hide';
    /* END: Added for 32288 */
    @track query = '';
    @track isRowClicked = false;
    isBackSpacing = false;

    @track showIconX = false;
    @track searchResults = [];
    selectedValue = '';

    getUrlParamValue(url, key) {
        return new URL(url).searchParams.get(key);
    }

    get inputValue() {
        return this.isBackSpacing ? this.selectedValue : this.query;
    }
    
    @api
    reload(isCatCard) {
        // console.log('[SB] isCatCard?: ', isCatCard);
        if (this.selection != null && this.query != '') {
            if (isCatCard) {
                // For cat card, always display Account Name (last 4 digit)
                this.selectedValue = this.selection.AccountName;
                this.isBackSpacing = false;
                this.isRowClicked = true;
            } else if (this.selection.AccountNumber.toLowerCase().indexOf(this.query.toLowerCase()) != -1) {
                this.selectedValue = this.selection.MaskedAccountNumber;
                this.isBackSpacing = false;
                this.isRowClicked = true;
            } else if (this.selection.Name.toLowerCase().indexOf(this.query.toLowerCase()) != -1) {
                this.selectedValue = this.selection.Name;
                this.isBackSpacing = false;
                this.isRowClicked = true;
            }

            this.setCrossIcon(true);
            this.paramvalue = true;
            // [SB] Clear query property so that the component refreshes
            // console.log('[SB] clearing the query');
            this.query = '';
        }
        // console.log('[SB] reloaded');
    }

    @api
    reset() {
        // console.log('[SB] reset');
        this.isBackSpacing = false;
        this.isRowClicked = false;
        this.selection = null;
        this.selectedValue = '';
        // [SB] Clear query property so that the component refreshes
        this.query = '';
        this.setCrossIcon(false);
        this.searchResults = [];
        // this.paramvalue = false;
    }

    handleSearchResults(objects) {
        if (objects && objects.length) {
            this.error = false;
            this.searchResults = objects;
            this.dispatchEvent(new CustomEvent('typeahead', { detail: objects }));
        } else {
            this.searchResults = [];
            this.dispatchEvent(new CustomEvent('typeahead', { detail: 'NotResultsFound' }));
        }
    }

    renderedCallback() {
        // console.log('[SB] renderedCallback::selectedValue = ', this.selectedValue);
        // console.log('[SB] renderedCallback::selection =', JSON.stringify(this.selection));
        if (this.isBackSpacing) {
            // [SB] If we are back spacing (deleting), we still need to keep focus on the Search bar
            const searchBar = this.template.querySelector(".search-bar");
            setTimeout(() => searchBar.focus());
        }
    }

    handleKeyChange(event) {
        this.isRowClicked = false;
        this.selection = null;
        if (this.selectedValue != '') {
            this.isBackSpacing = this.selectedValue.length > event.target.value.length;
            this.selectedValue = event.target.value;
        }

        // Debouncing this method: Do not update the reactive property as long as this function is
        // being called within a delay of DELAY. This is to avoid a very large number of Apex method calls.
        window.clearTimeout(this.delayTimeout);

        const query = event.target.value;

        if (!query || query === '') {
            // [SB]: Dispatching CustomEvent for 'typeahead' to clear previous display
            this.dispatchEvent(new CustomEvent('typeahead', { detail: [] }));
            this.searchResults = [];
            /* START: Added for 32288 */
            this.setCrossIcon(false);
            /* END: Added for 32288 */
            return;
        }

        // eslint-disable-next-line @lwc/lwc/no-async-operation
        this.delayTimeout = setTimeout(() => {
            this.query = query;
            /* START: Added for 32288 */
            this.setCrossIcon(true);
            /* END: Added for 32288 */

            // Call searchLoyaltyAccounts with GC_Record_Type__c filter
            console.log('[SEARCH] Calling searchLoyaltyAccounts with searchKey:', query);
            searchLoyaltyAccounts({ searchKey: query })
                .then(result => {
                    console.log('[SEARCH] SUCCESS - Result:', JSON.stringify(result, null, 2));
                    console.log('[SEARCH] Number of accounts found:', result ? result.length : 0);
                    this.handleSearchResults(result);
                })
                .catch(error => {
                    console.error('[SEARCH] ERROR:', error);
                    console.error('[SEARCH] Error message:', error.body ? error.body.message : error.message);
                    this.error = error;
                    this.searchResults = [];
                    this.dispatchEvent(new CustomEvent('whytherum', { detail: error }));
                });
        }, DELAY);
        
        return true;
    }

    /* START: Added for 31938 */
    /* This is to handle clear result and clear Account deatils */
    handleClearResult(){
        if(this.selectedValue != ''){
            this.isRowClicked = false;
            let accountDetails = {};
            accountDetails.corpAcc = '';
            accountDetails.subAcc = '';
            accountDetails.address = '';
            accountDetails.creditlimit = '';
            accountDetails.creditavail = '';
            accountDetails.corpAccNum = '';
            this.selectedValue = '';
            this.showCross = 'clearResult slds-hide';

            const newEvt = new CustomEvent('cleardetail', {detail: accountDetails});
            this.dispatchEvent(newEvt);
        }else if(this.selectedValue == ''){
            this.reset();
            this.showCross = 'clearResult slds-hide';
            // this.isBackSpacing = false;
            // this.isRowClicked = false;
            // this.selection = null;
            // this.selectedValue = '';
            // this.query = '';
            // this.showCross = 'clearResult slds-hide';

            const newEvt = new CustomEvent('cleardetail', {detail: false});
            this.dispatchEvent(newEvt);
        }
        // this.paramvalue = false;
    }
    /* END: Added for 31938 */

    /* START: Added for 32288 */
    /* This is to handle show/hide X icon in searchbox */
    setCrossIcon(isCrossIcon){
        if(isCrossIcon == false){
            this.isBackSpacing = false;
            this.isRowClicked = false;
            this.selection = null;
            this.selectedValue = '';
            this.query = '';
            this.showCross = 'clearResult slds-hide';
        } else{
            this.showCross = 'clearResult slds-show';
        }
    }
    /* END: Added for 32288 */
    /* START: Added for 43293 */
    /**
     * This is in use to display accuont number on the screen inside search console
     * @param {*} accountNumber, recived from TSYS call in parent compoent gc_CPC_POS_TransactionsTab
     */
    @api
    updateSelectedValueFromSDS(accountNumber){
        this.selectedValue = '(' + accountNumber + ')';
        this.paramvalue = true;
        this.showCross = 'clearResult slds-show';
        this.isBackSpacing = false;
        this.isRowClicked = true;
    }
    /* END: Added for 43293 */

    handleFocus(){
        const focusEvent = new CustomEvent('focusinput');
        this.dispatchEvent(focusEvent);
    }
}