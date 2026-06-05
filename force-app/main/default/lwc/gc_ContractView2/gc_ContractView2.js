import { api, track, LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import contractBal from "@salesforce/label/c.GP_Contract_Balance";
import customerNumber from "@salesforce/label/c.GP_Customer_Number";//used
import commencementDate from "@salesforce/label/c.GP_Commencement_Date";//used
import termInMonths from "@salesforce/label/c.GP_Term_in_Months";//used
import terminationDate from "@salesforce/label/c.GP_Termination_Date";//used
import contractDetails from "@salesforce/label/c.GC_ContractDetails";//used
import interestRate from "@salesforce/label/c.GP_Interest_Rate";
import originalFinancedAmount from "@salesforce/label/c.Original_Financed_Amount";

import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

export default class Gc_ContractView2 extends NavigationMixin(LightningElement) {
    @api pastDueLogoReference;
    @api autoPayEnrolledReference;
    @api currentContract;
    @api countrySettings;
    @api isDealerUser;
    @api bookClassification;

    @track contractId;
    @track contractName;
    @track contractAcctName;

    @track contractBalanceLabel = contractBal;
    @track isGCPaymentIconVisible;
    
    @track customerNumberLabel = customerNumber;//used
    @track commencementDateLabel = commencementDate;//used
    @track termsInMonthsLabel = termInMonths;//used
    @track terminationDateLabel = terminationDate;//used
    @track contractDetailsLabel = contractDetails;//used
    @track interestRateLabel = interestRate;
    @track originalFinancedAmountLabel = originalFinancedAmount;

    @track isAutoPayEnrolled = false;
    @track isPastDue = false;

    connectedCallback(){
        loadStyle(this, gC_Ca_Css + "/contractsummary.css");
        this.contractId = this.currentContract.Id;
        this.contractName = this.currentContract.Name;
        this.contractAcctName = this.currentContract.Account__r.Name;
    }

    get isOperatingLease(){
        return !(this.currentContract.Book_Classification__c == 'Loan');
    }
    
    get isIndonesia(){
        return(this.countrySettings.Country_Code__c == 'ID');
    }

    

}