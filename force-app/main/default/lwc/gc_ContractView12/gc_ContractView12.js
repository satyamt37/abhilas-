import { api, track, LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import tooltip from "@salesforce/label/c.GC_ContractBalanceNetInvestmentTooltip";
import contractBal from "@salesforce/label/c.GP_Contract_Balance";
import custNum from "@salesforce/label/c.GP_Customer_Number";
import commencementDate from "@salesforce/label/c.GP_Commencement_Date";
import gpTermntnDate from "@salesforce/label/c.GP_Termination_Date";
import gpInterestRate from "@salesforce/label/c.GP_Interest_Rate";
import termInMonths from "@salesforce/label/c.GP_Term_in_Months";
import terminationDateToolTip from "@salesforce/label/c.GC_View12_TerminationDate_Tooltip";
import FORM_FACTOR from '@salesforce/client/formFactor';
import contractDetails from "@salesforce/label/c.GC_ContractDetails";
import TIME_ZONE  from '@salesforce/i18n/timeZone';

import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

export default class Gc_ContractView12 extends NavigationMixin(LightningElement) {
    
    @api currentContract;
    @api countrySettings;
    @api isDealerUser;
    @api bookClassification;
    @api contract;
    @api isOperatingLease;

    @track activeSection = 'A';
    @track commencementDateLabel = commencementDate;
    @track tooltipLabel = tooltip;
    @track termInMonthsLabel = termInMonths;
    @track custNumLabel = custNum;
    @track contractBalLabel = contractBal;
    @track TerminationTooltipLabel = terminationDateToolTip;
    
    @track gpTerminationDateLabel = gpTermntnDate;
    @track gpInterestRateLabel = gpInterestRate;
    @track contractId;
    @track contractName;
    @track contractAcctName;
    @track contryStngs;
    @track contractRec;
    @track isGCPaymentIconVisible;
    @track isDealerUser;
    @track showProgressBar;
    @track isDesktopView = false;
    @track contractDetailsLabel = contractDetails;
    @track timezone = TIME_ZONE;
    @track view12TerminationDate;

    connectedCallback() {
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
        if (this.currentContract.Actual_Expired_Termination_Date__c != undefined && this.currentContract.Actual_Expired_Termination_Date__c < this.currentContract.Termination_Date__c){
            this.view12TerminationDate = this.currentContract.Actual_Expired_Termination_Date__c;
        }else if (this.currentContract.Advance_or_Arrears__c == 'Advance'){
            this.view12TerminationDate = this.currentContract.Termination_Date__c;
        }else {
            this.view12TerminationDate = new Date(this.currentContract.Termination_Date__c);
            this.view12TerminationDate.setDate(this.view12TerminationDate.getDate() + 1);
        }
    }

    get isContractAndSettingLoaded(){
        return this.contryStngs && this.contractRec;
    }

    get isOperatingLease(){
        return !(this.currentContract.Book_Classification__c == 'Loan');
    }
}