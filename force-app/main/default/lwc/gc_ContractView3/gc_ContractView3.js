import { api, track, LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import nickName from "@salesforce/label/c.GC_Custom_Contract_Title";
import contractLable from "@salesforce/label/c.GP_Contract";
import accountLabel from "@salesforce/label/c.GP_Account_Name";
//import netInvestmentTooltip from "@salesforce/label/c.GC_ContractBalanceNetInvestmentTooltip";
//import balanceRemainingTooltip from "@salesforce/label/c.GC_ContractBalanceBalanceRemainingTooltip";
import contractBal from "@salesforce/label/c.GP_Contract_Balance";
import nextPaymentDate from "@salesforce/label/c.Next_Payment_Date";
import nextPaymentAmount from "@salesforce/label/c.Next_Payment_Amount";
import autoPayEnrolled from "@salesforce/label/c.GC_Auto_Pay_Enrolled";
import customerNumber from "@salesforce/label/c.GP_Customer_Number";
import commencementDate from "@salesforce/label/c.GP_Commencement_Date";
import interestRate from "@salesforce/label/c.GP_Interest_Rate";
import termInMonths from "@salesforce/label/c.GP_Term_in_Months";
import originalFinancedAmount from "@salesforce/label/c.Original_Financed_Amount";
import terminationDate from "@salesforce/label/c.GP_Termination_Date";
import contractType from "@salesforce/label/c.GP_Contract_Type";
import contractDetails from "@salesforce/label/c.GC_ContractDetails";
import pastDue from "@salesforce/label/c.GC_Past_Due";
import requestModification from "@salesforce/label/c.GC_RequestPaymentModification";
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";


export default class Gc_ContractView3 extends NavigationMixin(LightningElement) {
    @api currentContract;
    @api countrySettings;
    @api isDealerUser;
    @api bookClassification;
    @track nickNameLable = nickName;
    @track contractNameLable = contractLable;
    @track contractAcctLabel = accountLabel; 
    @track contractId;
    @track contractName;
    @track contractAcctName;
    //@track netInvestmentToolTipLabel = netInvestmentTooltip;
    //@track balanceRemainingToolTipLabel = balanceRemainingTooltip;
    @track contractBalanceLabel = contractBal;
    @track isGCPaymentIconVisible;
    @track nextPaymentDateLabel = nextPaymentDate;
    @track nextPaymentAmountLabel = nextPaymentAmount;
    @track autoPayEnrolledLabel = autoPayEnrolled;
    @track customerNumberLabel = customerNumber;
    @track commencementDateLabel = commencementDate;
    @track interestRateLabel = interestRate;
    @track termsInMonthsLabel = termInMonths;
    @track originalFinancedAmountLabel = originalFinancedAmount;
    @track terminationDateLabel = terminationDate;
    @track contractTypeLabel = contractType;
    @track contractDetailsLabel = contractDetails;
    @track isAutoPayEnrolled = false;
    @track isPastDue = false;
    @track pastDue = pastDue;
    @track requestModificationLabel = requestModification;
    @track reqModification = false;
    @track accountId;

    connectedCallback(){
        
        loadStyle(this, gC_Ca_Css + "/contractsummary.css");
        
        console.log("isDealerUser: " + this.isDealerUser);
        console.log("LWC Contract: " + JSON.stringify(this.currentContract));
        this.contractId = this.currentContract.Id;
        this.contractName = this.currentContract.Name;
        this.contractAcctName = this.currentContract.Account__r.Name;
        this.accountId = this.currentContract.Account__r.Id;

    }

    /*showProgressBar(){
        if(this.contract.Book_Classification__c == this.bookClassification && this.countrySettings.GC_Enable_Payment_Completion_ProgressBar__c)
            return true;
        return false;
    }*/

    get isContractAndSettingLoaded(){
        return this.countrySettings && this.currentContract;
    }

    get isOperatingLease(){
        return !(this.currentContract.Book_Classification__c == 'Loan' || this.currentContract.Book_Classification__c == 'Direct Finance Lease');
    }
}