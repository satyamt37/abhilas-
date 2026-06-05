/* eslint-disable no-console */
import { api, LightningElement, track, wire } from 'lwc'
import search from '@salesforce/apex/GC_CPC_SearchController.search';
import gc_CPC_POS_SerachForCatCreditAccount from "@salesforce/label/c.gc_CPC_POS_SerachForCatCreditAccount";

/** The delay used when debouncing event handlers before invoking Apex. */
const DELAY = 500;

export default class Gc_CPC_SearchConsole extends LightningElement {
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
    base = '';
    fieldArray = [];
    serializedConstraintArray = '[]'; // empty JSON array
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
        // this.paramvalue = false;
    }

    @wire(search, {
        base: '$base',
        query: '$query',
        fieldArray: '$fieldArray',
        serializedConstraintArray: '$serializedConstraintArray'
    })
    wiredResult(objects) {
        // console.log('base', this.base);
        // console.log('query', this.query);
        // console.log('fieldArray', this.fieldArray);
        // console.log('serializedConstraintArray', this.serializedConstraintArray);
        // console.log('[SB] RAN WIRE  objects  => ', objects);
        if (objects.data) {
            this.error = false;
            //console.log('data==<'+JSON.stringify(objects.data));
            if (objects.data.length) {
                this.dispatchEvent(new CustomEvent('typeahead', { detail: objects.data }));
            } else {
                this.dispatchEvent(new CustomEvent('typeahead', { detail: 'NotResultsFound' }));
            }
        } else if (objects.error) {
            this.error = objects.error;
            this.dispatchEvent(new CustomEvent('whytherum', { detail: objects.error }));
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
        // console.log('[SB] query..>' + query);
        // console.log('[SB] fields..>' + this.fields);
        // console.log('[SB] object..>' + this.object);

        if (!query || query === '') {
            // [SB]: Dispatching CustomEvent for 'typeahead' to clear previous display
            this.dispatchEvent(new CustomEvent('typeahead', { detail: [] }));
            /* START: Added for 32288 */
            this.setCrossIcon(false);
            /* END: Added for 32288 */
        }

        if (!this.base) {
            this.base = `SELECT ${this.fields} FROM ${this.object} `;
            // console.log('base url..>'+this.base);
        }

        if (!this.fieldArray.length) {
            if (this.searches.length) {
                this.fieldArray = this.searches;
            } else {
                this.fieldArray = this.fields.split(',');
            }
        }

        if (this.constraints.length) {
            this.serializedConstraintArray = JSON.stringify(this.constraints);
        }
    
        if (!query || !this.fieldArray.length || !this.base) {
            return false;
        }

        // eslint-disable-next-line @lwc/lwc/no-async-operation
        this.delayTimeout = setTimeout(() => {
            if (this.query == query) {
                // [SB] Force clear query property so that the component refreshes
                // console.log('[SB] Force clearing the query');
                this.query = '';
            }
            this.query = query;
            /* START: Added for 32288 */
            this.setCrossIcon(true);
            /* END: Added for 32288 */

            //this.query = 'Sean';
            // console.log('[SB] Base: ' + this.base);
            // console.log('[SB] Query: ' + this.query);
            // console.log('[SB] Fields: ' + this.fieldArray);
            // console.log('[SB] Constraints: ' + this.serializedConstraintArray);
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