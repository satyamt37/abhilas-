/* eslint-disable no-console */
import { api, LightningElement, track } from 'lwc';
import NO_RESULTS_FOUND_LABEL from "@salesforce/label/c.gc_CPC_POS_no_results_found";

const ACCOUNT_NUMBER_MASK = '*';

// [SB] This will need a translation
// const NO_RESULTS_FOUND_LABEL = 'No results found';

export default class Gc_CPC_SearchDataTable extends LightningElement {
    @api viewable;

    @track data = [];
    @track columns = [];
    @track isDataFound = false;

    clonedData;
    isResultFound = false;
    
    @api
    reload(data) {
        // console.log('[SB] reload: ', this.data);
        if (data == null || Object.keys(data)?.length == 0) {
            this.isDataFound = false;
            this.columns = [];
        } else {
            this.isDataFound = true;
        }
        this.data = data;
    }
    
    @api 
    get objects() {
        return this.data;
    }
    set objects(data) {
        // console.log('data==>'+JSON.stringify(data));
        if (data == null || Object.keys(data)?.length == 0) { 
            this.isDataFound = false;
            this.data = data;
            return;
        }

        //console.log('[SB] data: ' + JSON.stringify(data));
        // console.log('length-->'+Object.keys(data).length);
        this.isDataFound = true;
        const [ record ] = data;
        const result_str = JSON.stringify(record.result);
        // console.log('record.result: ' + result_str);
        this.isResultFound = (result_str === JSON.stringify(NO_RESULTS_FOUND_LABEL)) ? false : true;
        // console.log('[SB] this.isResultFound?: ' + this.isResultFound);
        const displayVariant = this.isResultFound ? record.result.displayVariant : null;
        // console.log('this.viewable --> ' + JSON.stringify(this.viewable));
        const viewable = this.viewable.split(',').map(x => x?.trim());
        // console.log('viewable..'+viewable);
        const filteredFields =  Object.keys(record).filter(x => viewable.includes(x));
        // console.log('filtered fields..'+filteredFields);
        const columns = this.isResultFound ? filteredFields.map(
            x => ({
                label: this.labeler(x),
                wrapText: true,
                cellAttributes: { alignment: 'left' },
                type: 'customSearchResultType',
                typeAttributes: {
                    handleClick: this.handleRowSelection,
                    searchResult: { fieldName: x },
                    displayVariant: displayVariant
                }
            })
        ) : filteredFields.map(
            x => ({
                label: this.labeler(x),
                fieldName: x,
                wrapText: true
            })
        );
        // console.log('columns..'+columns);

        let clonedData = JSON.parse(JSON.stringify(data));
        clonedData.forEach(function (item) {
            if (item.result != undefined && item.result != NO_RESULTS_FOUND_LABEL) {
                // 1. Mask Account number
                if (item.result.AccountNumber != undefined && item.result.AccountNumber != '') {
                    let accountNumber = item.result.AccountNumber;
                    let maskedAccountNumber = ACCOUNT_NUMBER_MASK.repeat(accountNumber?.length - 4) + accountNumber.slice(-4);
                    item.result.MaskedAccountNumber = maskedAccountNumber.replace(/.{1,4}(?=(.{4})+$)/g, '$& ');
                }
                // 2. Format Account balance
                let accountBalance = '0';
                if (item.result.CPC_Prepaid_Credit_Account_Balance__c != undefined && item.result.CPC_Prepaid_Credit_Account_Balance__c != '') {
                    accountBalance = item.result.CPC_Prepaid_Credit_Account_Balance__c;
                }
                const currencyIsoCode = item.result.UserCurrencyIsoCode;
                const userPortalLocale = item.result.UserPortalLocale;
                // console.log('[SB] userPortalLocale: ', JSON.stringify(userPortalLocale));
                // console.log('[SB] userCurrencyIsoCode: ', JSON.stringify(currencyIsoCode));
                item.result.FormattedAccountBalance = new Intl.NumberFormat(
                    userPortalLocale,
                    {
                        style: 'currency',
                        currency: currencyIsoCode,
                        currencyDisplay: "code",
                    }
                ).format(accountBalance).replace(currencyIsoCode, '')?.trim();
            }
        });
        // console.log(clonedData);

        this.columns = columns;
        this.data = clonedData;
    }

    labeler(raw) {
        const s = raw.replace('__c', '').replace(/_/gi, ' ');
        return s;
    }

    handleRowSelection(event) {
        // [SB] Dispatch another CustomEvent for 'gc_CPC_ProcessSale' component.
        // This new CustomEvent needs to have 'bubbles' property set to 'true'.
        const newEvent = new event.constructor('rowclick', {
            composed: true,
            bubbles: true,
            cancelable: true,
            detail: event.detail,
        });
        this.dispatchEvent(newEvent);
        // console.log('[SB] handleRowSelection dispatched event: ', newEvent);
    }

    // renderedCallback() {
    //     // console.log('[SB] renderedCallback: ', JSON.stringify(this.data));
    // }

    get dataTableStyle() {
        return this.data?.length > 3 ? 'height:19rem' : '';
    }

    /* START: Added for 31020 */
    /* This is to handle show/hide search result section */
    @api
    handleSearchSection(isFlag){
        this.isResultFound = isFlag;
        // console.log('[#] isFlag: ' + isFlag);
    }
    /* END: Added for 31020 */
}