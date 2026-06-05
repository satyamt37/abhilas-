import { api, track, LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import tooltip from "@salesforce/label/c.GC_ContractBalanceNetInvestmentTooltip";
import contractBal from "@salesforce/label/c.GP_Contract_Balance";
import custNum from "@salesforce/label/c.GP_Customer_Number";
import commencementDate from "@salesforce/label/c.GP_Commencement_Date";
import gpTermntnDate from "@salesforce/label/c.GP_Termination_Date";
import gpInterestRate from "@salesforce/label/c.GP_Interest_Rate";
import termInMonths from "@salesforce/label/c.GP_Term_in_Months";
import FORM_FACTOR from '@salesforce/client/formFactor';
import contractDetails from "@salesforce/label/c.GC_ContractDetails";
import TIME_ZONE  from '@salesforce/i18n/timeZone';

import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

export default class gc_ContractView8 extends NavigationMixin(LightningElement) {
    
    @api currentContract;
    @api countrySettings;
    @api isDealerUser;
    @api bookClassification;
    @api contract;
    @track activeSection = 'A';
    @track commencementDateLabel = commencementDate;
    @track tooltipLabel = tooltip;
    @track termInMonthsLabel = termInMonths;
    @track custNumLabel = custNum;
    @track contractBalLabel = contractBal;
    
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

    connectedCallback() {
        try{
            console.log('Started Loading View 8');
            loadStyle(this, gC_Ca_Css + "/contractsummary.css");
            this.isDesktopView = FORM_FACTOR == 'Large' ? true : false;
            this.contryStngs = this.countrySettings;
            this.contractRec = this.currentContract;
            this.isDealerUser = this.isDealerUser;
            console.log('this.contractRec',this.contractRec);
            console.log('this.contryStngs',this.contryStngs);
            if (this.contractRec.Book_Classification__c == 'Loan' && this.contryStngs.GC_Enable_Payment_Completion_ProgressBar__c) {
                this.showProgressBar = true;
            } else {
                this.showProgressBar = false;
            }
        }catch(error){
            console.error('Exception:',error);
        }
    }

    get isContractAndSettingLoaded(){
        return this.contryStngs && this.contractRec;
    }

    errorCallback(error, stack) {
        console.log('gc_ContractView8 has error:::',error);
        console.log('gc_ContractView8 has error stack::',stack);
    }

    get isOperatingLease(){
        return !(this.currentContract.Book_Classification__c == 'Loan' || this.currentContract.Book_Classification__c == 'Direct Finance Lease');
    }
}