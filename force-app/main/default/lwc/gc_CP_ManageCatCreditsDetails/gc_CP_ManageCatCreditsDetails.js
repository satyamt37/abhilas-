/**
 * @author  CAT FI Perficient
 * @date    25 JUNE 2024
 * @area    Customer Portal View
 * @group
 *
 * @description This Component is used for Cat Credits details View
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date             Developer                           Description
 * -----------------------------------------------------------------------------
 * 25 JUNE 2024     CAT FI Perficient(Sakshi Sayre)     Initial Creation
 */
import { LightningElement, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

import USER_ID from '@salesforce/user/Id';
import USER_LOCALE_SID_KEY from '@salesforce/schema/User.LocaleSidKey';
import USER_PORTAL_COUNTRY from '@salesforce/schema/User.Portal_Country__c'

import catCreditsDetailPageTitle from '@salesforce/label/c.GC_CP_CatCreditsDetailPageTitle';

import getAccountData from "@salesforce/apex/GC_CP_CatCreditsSummaryController.getConsolidatedDetails";
//import isInternationalCountry from "@salesforce/apex/GC_CP_CatCreditsSummaryController.isInternationalCountry";

export default class Gc_CP_ManageCatCreditsDetails extends NavigationMixin(LightningElement) {
    @track userPortalCountry = '';
    isLoaded = false;
    @track pageTitle = catCreditsDetailPageTitle;
    @track catCreditsBalance;
    @track currencyIsoCode;
    accountDetails = null;
    @track accName = "";
    @track accountId;
    @track accountCurrency;
    accNumber;
    parameters;
    @track loadNAPage;
    @track country;
    @track subHeader;

    @wire(getRecord, { recordId: USER_ID, fields: [USER_PORTAL_COUNTRY] })
    wiredRecord({ error, data }) {
        if (data) {
            const countryFromApex = getFieldValue(data, USER_PORTAL_COUNTRY);
            if (countryFromApex != null) {
                this.userPortalCountry = countryFromApex;
                //this.checkInternationCountryRecord();
            }
        }
    }
    /*
    checkInternationCountryRecord(){
        isInternationalCountry ({
            userPortalCountry : this.userPortalCountry           
        })
        .then((result) => {
            if (result != null && result != undefined) {
                //this.loadNAPage = result.Is_North_America_Enabled__c;
                this.parameters = this.getQueryParameters();
                if (this.parameters) {
                    if (this.parameters.accNo) {
                        this.accNumber = this.parameters.accNo;
                    }
                    if (this.parameters.id) {
                        this.accountId = this.parameters.id;
                        this.getCatCreditAccountData();
                    } 
                }    
            }
        })
        .catch((error) => { 
    
        });
    }*/

    connectedCallback() {
        this.parameters = this.getQueryParameters();
        if (this.parameters) {
            if (this.parameters.accNo) {
                this.accNumber = this.parameters.accNo;
            }
            if (this.parameters.id) {
                this.accountId = this.parameters.id;
                this.getCatCreditAccountData();
            }
        }
    }

    getQueryParameters() {
        let params = {};
        let search = encodeURI(location.search.substring(1));

        if (search) {
            params = JSON.parse('{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}', (key, value) => {
                return key === "" ? value : decodeURIComponent(value)
            });
        }
        return params;
    }

    getCatCreditAccountData() {
        getAccountData({
            accountId: this.accountId
            //contactID : '' // Empty since accountId is passed
        })
        .then((result) => {
            if (result != null && result != undefined) {
                this.accountDetails = result;
                this.accName = result.accountName;
                this.subHeader = (this.accNumber != null || this.accNumber != undefined) ? this.accName + ' - ' + this.accNumber : this.accName;
                this.currencyIsoCode = result.currencyIsoCode;
                this.catCreditsBalance = result.totalSum;
                this.loadNAPage = result.isNAUser;
                this.country = result.country;
                //this.template.querySelector('c-gc-_-c-p-_-cat-credits-balance').reload(result.catCreditsBalance, result.CurrencyIsoCode);
                this.isLoaded = true;
            }
        })
        .catch((error) => {
            this.isLoaded = false;
        });
    }
}