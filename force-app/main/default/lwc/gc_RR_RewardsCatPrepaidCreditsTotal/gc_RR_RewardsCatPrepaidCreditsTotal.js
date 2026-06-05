//System Imports
import {LightningElement, api, track, wire} from 'lwc';
import { NavigationMixin  } from 'lightning/navigation';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
//User Information Imports
import USER_ID from '@salesforce/user/Id';
import USER_LOCALE_SID_KEY from '@salesforce/schema/User.LocaleSidKey';
//Custom Label Imports
import GC_RR_CatCreditsTitle from '@salesforce/label/c.GC_RR_CatCreditsTitle';
import GC_RR_Login_Register_Btn from '@salesforce/label/c.GC_RR_Login_Register_Btn';

export default class Gc_RR_RewardsCatPrepaidCreditsTotal extends NavigationMixin(LightningElement) {

    @track isSpinner = true;
    @track formattedBalance;
    @track userLocaleSidKey = '';
    @api catCreditsBalance;
    @api currencyIsoCode;
    @api pccBannerDisabled;

    label = {
        GC_RR_CatCreditsTitle,
        GC_RR_Login_Register_Btn
    };

    @wire(getRecord, {recordId: USER_ID, fields: [USER_LOCALE_SID_KEY]})
    wiredRecord({ error, data }) {
         if (data) {
            const localeFromApex = getFieldValue(data, USER_LOCALE_SID_KEY);
            if (localeFromApex != null) {
                this.userLocaleSidKey = localeFromApex.replace('_', '-');
            }
            this.hideSpinner();
            this.formatBalance(this.catCreditsBalance, this.currencyIsoCode);
        }
    }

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

    rr_button_link() {
        try{
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: 'https://parts.cat.com/en/catcorp'
                }
            });
        }catch(e){
        }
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
}