/**
 * @author  CAT FI Perficient
 * @date    26 JUNE 2024
 * @area    Customer Portal View
 * @group
 *
 * @description This Component is used for Cat Credits Balance and Find Dealer Box
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date             Developer                           Description
 * -----------------------------------------------------------------------------
 * 26 JUNE 2024     CAT FI Perficient(Sakshi Sayre)     Initial Creation
 */
import { LightningElement, track, wire, api } from 'lwc';
import { NavigationMixin  } from 'lightning/navigation';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";

import USER_ID from '@salesforce/user/Id';
import USER_LOCALE_SID_KEY from '@salesforce/schema/User.LocaleSidKey';
// Custom Labels Imports
import catCreditsBalanceLabel from '@salesforce/label/c.GC_CP_CatCreditsBalanceLabel';
import activeCatCreditsInfoLabel from '@salesforce/label/c.GC_CP_CatCreditsInfoIconText';
import gotCatCreditsLabel from '@salesforce/label/c.GC_CP_GotCatCredits';
import catCreditsUnderLabel from '@salesforce/label/c.GC_CP_CatCreditsBoxUnderLabel';
import findDealerBtnLabel from '@salesforce/label/c.GC_CP_FindDealerLabel';
import buyPartsBtnLabel from '@salesforce/label/c.GC_RR_Login_Register_Btn';
import governingRule from '@salesforce/label/c.GC_CP_GoverningRule';
import catCreditsGoverningRule from '@salesforce/label/c.GC_CP_CatCreditsGoverningRule';
import findDealerLink1 from '@salesforce/label/c.GC_CP_FindDealerLink1';
import findDealerLink2 from '@salesforce/label/c.GC_CP_FindDealerLink2';
import buyPartsLink1 from '@salesforce/label/c.GC_CP_BuyPartsLink1';
import buyPartsLink2 from '@salesforce/label/c.GC_CP_BuyPartsLink2';

export default class Gc_CP_CatCreditsBalance extends NavigationMixin(LightningElement) {
    @track isSpinner = true;
    @track formattedBalance;
    @track userLocaleSidKey = '';
    @api catCreditsBalance;
    @api currencyIsoCode;
    @track localsidkey = '';
    @api isNAPage;

    @track label = {
        catCreditsBalanceLabel,
        activeCatCreditsInfoLabel,
        gotCatCreditsLabel,
        catCreditsUnderLabel,
        findDealerBtnLabel,
        buyPartsBtnLabel,
        governingRule,
        catCreditsGoverningRule
    };

    @wire(getRecord, {recordId: USER_ID, fields: [USER_LOCALE_SID_KEY]})
    wiredRecord({ error, data }) {
         if (data) {
            const localeFromApex = getFieldValue(data, USER_LOCALE_SID_KEY);
            if (localeFromApex != null) {
                this.localsidkey = localeFromApex;
                this.userLocaleSidKey = localeFromApex.replace('_', '-');
            }
            this.hideSpinner();
            this.formatBalance(this.catCreditsBalance, this.currencyIsoCode);
        }
    }

    connectedCallback() {    }

    formatBalance(catCreditsBalance, currencyIsoCode){
        if(catCreditsBalance && currencyIsoCode){
            this.catCreditsBalance = catCreditsBalance;
            this.currencyIsoCode = currencyIsoCode;
        }
        const formattedAmount = Number(this.catCreditsBalance).toLocaleString(
            this.userLocaleSidKey,
            { style: 'currency', currency: this.currencyIsoCode, currencyDisplay: 'code' }
        );
        this.formattedBalance = formattedAmount.replace(this.currencyIsoCode, '').trim();
    }

    get getBalance(){
        return this.formattedBalance;
    }

    showSpinner() {
        this.isSpinner = true;
    }

    hideSpinner() {
        this.isSpinner = false;
    }

    @api
    reload(catCreditsBalanceValue, currencyIsoCode) {
        this.showSpinner();
        this.catCreditsBalanceValue = catCreditsBalanceValue;
        this.currencyIsoCode = currencyIsoCode;
        this.formatBalance(catCreditsBalanceValue, currencyIsoCode);
        this.hideSpinner();
    }

    fd_button_link(){
        let localsidkey = this.localsidkey;
		this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: findDealerLink1 + localsidkey + findDealerLink2
            }
        });
	}

    bp_button_link(){
        let localsidekey = this.userLocaleSidKey;
        localsidekey = localsidekey.slice(0,2);
            
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: buyPartsLink1 + localsidekey + buyPartsLink2
            }
        });
    }
}