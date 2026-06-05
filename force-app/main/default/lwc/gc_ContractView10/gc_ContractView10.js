import { api, track, LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import tooltip from "@salesforce/label/c.GC_ContractBalanceNetInvestmentTooltip";
import contractBal from "@salesforce/label/c.GP_Contract_Balance";
import custNum from "@salesforce/label/c.GP_Customer_Number";
import commencementDate from "@salesforce/label/c.GP_Commencement_Date";
import gpTermntnDate from "@salesforce/label/c.GP_Termination_Date";
import gpInterestRate from "@salesforce/label/c.GP_Interest_Rate";
import termInMonths from "@salesforce/label/c.GP_Term_in_Months";
import nextPaymentAmount from "@salesforce/label/c.Next_Payment_Amount";

import FORM_FACTOR from '@salesforce/client/formFactor';
import contractDetails from "@salesforce/label/c.GC_ContractDetails";
import TIME_ZONE  from '@salesforce/i18n/timeZone';

import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

export default class gc_ContractView10 extends NavigationMixin(LightningElement) {
    
    @api currentContract;
    @api countrySettings;
    @api isDealerUser;
    @api bookClassification;
    @api contract;
    @api isOperatingLease;

    activeSection = 'A';
    commencementDateLabel = commencementDate;
    tooltipLabel = tooltip;
    termInMonthsLabel = termInMonths;
    custNumLabel = custNum;
    contractBalLabel = contractBal;
    
    gpTerminationDateLabel = gpTermntnDate;
    gpInterestRateLabel = gpInterestRate;
    contractId;
    contractName;
    contractAcctName;
    contryStngs;
    contractRec;
    isGCPaymentIconVisible;
    isDealerUser;
    showProgressBar;
    isDesktopView = false;
    contractDetailsLabel = contractDetails;
    timezone = TIME_ZONE;
    nextPaymentAmountLabel = nextPaymentAmount;

    connectedCallback() {
        console.log('gc_ContractView10');
        loadStyle(this, gC_Ca_Css + "/contractsummary.css");
        this.isDesktopView = FORM_FACTOR == 'Large' ? true : false;
        this.contryStngs = this.countrySettings;
        this.contractRec = this.currentContract;
        this.isDealerUser = this.isDealerUser;
        if (this.contractRec.Book_Classification__c == 'Loan' && this.contryStngs.GC_Enable_Payment_Completion_ProgressBar__c) {
            this.showProgressBar = true;
        } else {
            this.showProgressBar = false;
        }
    }

    get isContractAndSettingLoaded(){
        return this.contryStngs && this.contractRec;
    }

    get isOperatingLease(){
        return !(this.currentContract.Book_Classification__c == 'Loan');
    }
}