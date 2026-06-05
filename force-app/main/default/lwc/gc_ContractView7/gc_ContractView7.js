import { api, track, LightningElement } from 'lwc';
import tooltip from "@salesforce/label/c.GC_ContractBalanceNetInvestmentTooltip";
import tooltipV2 from "@salesforce/label/c.GC_ContractBalanceV2Tooltip";
import contractBal from "@salesforce/label/c.GP_Contract_Balance";
import customerNumber from "@salesforce/label/c.GP_Customer_Number";
import commencementDate from "@salesforce/label/c.GP_Commencement_Date";
import termInMonths from "@salesforce/label/c.GP_Term_in_Months";
import contractDetails from "@salesforce/label/c.GC_ContractDetails";
import pastDue from "@salesforce/label/c.GC_Past_Due";
import requestModification from "@salesforce/label/c.GC_RequestPaymentModification";
import terminationDate from "@salesforce/label/c.GP_Termination_Date";
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
const BOOK_CLASSIFICATIONS = ['loan', 'direct finance lease'];
export default class Gc_ContractView7 extends LightningElement {
    @api currentContract;
    @api countrySettings;
    @api isDealerUser;
    @api bookClassification;
    @track contractId;
    @track contractName;
    @track contractAcctName;

    @track toolTipLabel;
    @track contractBalanceLabel = contractBal;
    @track customerNumberLabel = customerNumber;
    @track commencementDateLabel = commencementDate;
    @track termsInMonthsLabel = termInMonths;
    @track contractDetailsLabel = contractDetails;
    @track terminationDateLabel = terminationDate;

    @track isAutoPayEnrolled = false;
    @track isPastDue = false;
    @track pastDue = pastDue;
    @track requestModificationLabel = requestModification;
    @track reqModification = false;
    @track accountId;

    connectedCallback(){
        loadStyle(this, gC_Ca_Css + "/contractsummary.css");
        console.log('COUNTRY:SETTING:',JSON.parse(JSON.stringify(this.countrySettings)));
        this.contractId = this.currentContract.Id;
        this.contractName = this.currentContract.Name;
        this.contractAcctName = this.currentContract.Account__r.Name;
        this.accountId = this.currentContract.Account__r.Id; 
        if(this.countrySettings && this.countrySettings.Country_Code__c){
            if(this.countrySettings.Country_Code__c == 'UK' || this.countrySettings.Country_Code__c == 'IE' || this.countrySettings.Country_Code__c == 'NL'){
                this.toolTipLabel = tooltipV2;
            }else{
                this.toolTipLabel = tooltip;
            }
        }else{
            this.toolTipLabel = tooltip;
        }
    }

    get remainingContractBalanceSection(){
        //return (this.countrySettings && this.countrySettings.Country_Code__c) ? this.countrySettings.Country_Code__c == 'UK' : false;
        return true;
    }

    get isContractAndSettingLoaded(){
        return this.countrySettings && this.currentContract;
    }

    get isOperatingLease(){
        //return !(this.currentContract.Book_Classification__c == 'Loan';
        return !(BOOK_CLASSIFICATIONS.includes(this.currentContract.Book_Classification__c ? this.currentContract.Book_Classification__c.toLowerCase():null));
    }
    }