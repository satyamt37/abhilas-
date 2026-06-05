/**
 * @author  CAT FI Perficient
 * @date    18 JUNE 2024
 * @area    Customer Portal View
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date             Developer                           Description
 * -----------------------------------------------------------------------------
 * 18 JUNE 2024     CAT FI Perficient(Sakshi Sayre)     Initial Creation
 */
import { LightningElement, track, wire } from 'lwc';
import { NavigationMixin  } from 'lightning/navigation';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { getRecord, getFieldValue } from "lightning/uiRecordApi";

import catCreditsBalanceLabel from '@salesforce/label/c.GC_CP_CatCreditsBalanceLabel';
import creditsUnderBalanceLabel from '@salesforce/label/c.GC_CP_CatCreditsUnderLabel';
import viewCertificatesLabel from '@salesforce/label/c.GC_CP_View_Certificates';
import catCreditsBoxLabel from '@salesforce/label/c.GC_CP_CatCreditsBoxLabel';
import catCreditsBoxUnderLabel from '@salesforce/label/c.GC_CP_CatCreditsBoxUnderLabel';
import findDealerLabel from '@salesforce/label/c.GC_CP_FindDealerLabel';
import buyPartsBtnLabel from '@salesforce/label/c.GC_RR_Login_Register_Btn';
import CatCreditsGoverningRuleLabel from '@salesforce/label/c.GC_CP_CatCreditsGoverningRuleLabel';
import findDealerLink1 from '@salesforce/label/c.GC_CP_FindDealerLink1';
import findDealerLink2 from '@salesforce/label/c.GC_CP_FindDealerLink2';
import buyPartsLink1 from '@salesforce/label/c.GC_CP_BuyPartsLink1';
import buyPartsLink2 from '@salesforce/label/c.GC_CP_BuyPartsLink2';


import redeem_cvr from "@salesforce/resourceUrl/GC_RR_Redeem_CVR";

import USER_ID from '@salesforce/user/Id';
import USER_CONTACT_ID from '@salesforce/schema/User.ContactId';
import USER_LOCALE_SID_KEY from '@salesforce/schema/User.LocaleSidKey';
import USER_PORTAL_COUNTRY from '@salesforce/schema/User.Portal_Country__c';

import getCatCreditData from "@salesforce/apex/GC_CP_CatCreditsSummaryController.getCatCreditAccountData";
import getIntCountryData from "@salesforce/apex/GC_CP_CatCreditsSummaryController.isInternationalCountry";
import getVirtualAccountData from "@salesforce/apex/GC_CP_CatCreditsSummaryController.getVirtualAccountData";

const OUTER_BOX_CLASS = "slds-box slds-p-around_medium slds-text-align_center"

export default class Gc_CP_CatCreditsSummaryDashboard extends NavigationMixin(LightningElement) {
    userLocaleSidKey = '';
    localsidkey = '';
    CurrencyIsoCode = null;
    catCreditsAmount = null;
    isSpinner = true;
    prepaidAccount = null;
    isNAPage = false;

    images = {
        redeem_cvr
    };

    labels = {
        catCreditsBalanceLabel,
        creditsUnderBalanceLabel,
        viewCertificatesLabel,
        catCreditsBoxLabel,
        catCreditsBoxUnderLabel,
        findDealerLabel,
        buyPartsBtnLabel,
        CatCreditsGoverningRuleLabel
    };

    @track summaryData = [
        {
            label: catCreditsBalanceLabel,
            subHeader: creditsUnderBalanceLabel,
            amount: 0,
            underLabel: this.CurrencyIsoCode,
            link: viewCertificatesLabel,
            handleClick: this.handleDetails,
            showPopover: false,
            outerBoxClass: ".outer-box-cat-credits " + OUTER_BOX_CLASS,
            amountTextClass: "amount-text"
        }
    ];

    // Fields for Cat Credits Details page
    viewCertificatesUrl = 'gc-cp-catcreditsdetails';
    showViewCertificates = 'GC_CP_CatCreditsDetails';

    @wire(getRecord, {recordId: USER_ID, fields: [USER_LOCALE_SID_KEY, USER_CONTACT_ID, USER_PORTAL_COUNTRY]})
    wiredRecord({ error, data }) {
         if (data) {
            const localeFromApex = getFieldValue(data, USER_LOCALE_SID_KEY);
            const portalLocalFromApex = getFieldValue(data, USER_PORTAL_COUNTRY);
            if (localeFromApex != null) {
                this.localsidkey = localeFromApex;
                this.userLocaleSidKey = localeFromApex.replace('_', '-');
            }
            this.userPortalCountry = (portalLocalFromApex) ? portalLocalFromApex : '';
            this.userContactId = getFieldValue(data, USER_CONTACT_ID);
            this.checkInternationalCountry();
        }
    }

    connectedCallback() {}

    checkInternationalCountry(){
        getIntCountryData({ userPortalCountry: this.userPortalCountry})
        .then((result) => {
            this.isNAPage = result.Is_North_America_Enabled__c;
            this.getPrepaidCreditData();
        })
        .catch((error) => {
        })
    }

    getPrepaidCreditData(){
        if(this.isNAPage){
            getVirtualAccountData({
                accountID: '', // Empty, but it will be queried from Contact to get data
                contactID: this.userContactId
            })
            .then((result) => {
                this.prepaidAccount = result;
                if(result != null){ 
                    this.CurrencyIsoCode = result.currencyIsoCode;
                    this.catCreditsAmount = result.totalSum;
        
                    this.getCatCreditsBalance();            
                }
            })
            .catch((error) => {
                this.isSpinner = true;
            })
        } else {
        getCatCreditData({
            accountID: '', // Empty, but it will be queried from Contact to get data
            contactID: this.userContactId
        })
        .then((result) => {
            this.prepaidAccount = result;
            if(result != null){
                this.CurrencyIsoCode = result.currencyIsoCode;
                this.catCreditsAmount = result.totalSum;
    
                this.getCatCreditsBalance();            
            }
        })
        .catch((error) => {
            this.isSpinner = true;
        })
    }
    }

    getCatCreditsBalance(){
        let tempData = this.summaryData;
        tempData[0].underLabel = this.CurrencyIsoCode;
        
        let sumOfCatCredits = 0;
        if (this.catCreditsAmount != undefined && this.catCreditsAmount != null) {
            sumOfCatCredits = this.catCreditsAmount;
        }
        const formattedAmount = Number(sumOfCatCredits).toLocaleString(
            this.userLocaleSidKey,
            { style: 'currency', currency: this.CurrencyIsoCode, currencyDisplay: 'code' }
        );
        tempData[0].amount = formattedAmount.replace(this.CurrencyIsoCode, '').trim();
        this.summaryData = tempData;

        this.isSpinner = false;
    }

    handleDetails() {
        this.gotoCatCredits();
    }

    gotoCatCredits() {
        if (this.prepaidAccount != null) {
            const accountId = this.prepaidAccount.consolidatedAccId;
            const accountNo = this.prepaidAccount.accountNumber; // For CCC account we might have accountNumber or not
            if(accountNo != null || accountNo != undefined){
                const accountNumberLastFourDigit = accountNo.replace(/\d(?=\d{4})/g, "");
                this[NavigationMixin.Navigate]({
                    type: "comm__namedPage",
                    attributes: {
                        pageName: this.viewCertificatesUrl
                    },
                    state: {
                        show: this.showViewCertificates,
                        id: accountId,
                        accNo: accountNumberLastFourDigit
                    }
                });
            }
            else{
                this[NavigationMixin.Navigate]({
                    type: "comm__namedPage",
                    attributes: {
                        pageName: this.viewCertificatesUrl
                    },
                    state: {
                        show: this.showViewCertificates,
                        id: accountId
                    }
                });
            }
        }
    }

    fd_button_link() {
        let localsidkey = this.localsidkey;
		this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: findDealerLink1 + localsidkey + findDealerLink2
            }
        });
	}

    bp_button_link(){
        let localsidekey = this.localsidkey;
        localsidekey = localsidekey.slice(0,2);            
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: buyPartsLink1 + localsidekey + buyPartsLink2
            }
        });
    }
}