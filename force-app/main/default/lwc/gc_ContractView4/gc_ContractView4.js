import { LightningElement,api,track } from 'lwc';
import custNum from "@salesforce/label/c.GP_Customer_Number";
import commencementDate from "@salesforce/label/c.GP_Commencement_Date";
import gpTermntnDate from "@salesforce/label/c.GP_Termination_Date";
import termInMonths from "@salesforce/label/c.GP_Term_in_Months";
import FORM_FACTOR from '@salesforce/client/formFactor';
import contractDetails from "@salesforce/label/c.GC_ContractDetails";
import TIME_ZONE  from '@salesforce/i18n/timeZone';
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

export default class Gc_ContractView4 extends LightningElement {
    @api currentContract;
    @api countrySettings;
    @api isDealerUser;
    @api contract;
    @track custNumLabel = custNum;
    @track commencementDateLabel = commencementDate;
    @track termInMonthsLabel = termInMonths;
    @track gpTerminationDateLabel = gpTermntnDate;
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

    connectedCallback(){
        try{
            loadStyle(this, gC_Ca_Css + "/contractsummary.css");
            console.log('this.countrySettings::',this.countrySettings);
            console.log('this.currentContract::',this.currentContract);
            this.contryStngs = this.countrySettings;
            this.isDesktopView = FORM_FACTOR == 'Large' ? true : false;
            this.contractId = this.currentContract.Id;
            this.contractName = this.currentContract.Name;
            this.contractAcctName = this.currentContract.Account__r.Name;
            this.isGCPaymentIconVisible = (this.currentContract.GC_Payment_Icon__c == 'Auto-Pay Enrolled') ? true : false;
            this.contractRec = this.currentContract;
            this.isDealerUser = this.isDealerUser;
        }catch(error){
            console.log('Gc_ContractView4::connectedCallback::Exception:',error);
        }
    }
}