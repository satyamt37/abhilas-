import { LightningElement,api,track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import nextPaymntDateLabel from "@salesforce/label/c.Next_Payment_Date";
import nextPaymentAmountLabel from "@salesforce/label/c.Next_Payment_Amount";
import autoPayEnrolledLabel from "@salesforce/label/c.GC_Auto_Pay_Enrolled";
import pastDueLabel from "@salesforce/label/c.GC_Past_Due";
import requestPaymentModificationLabel from '@salesforce/label/c.GC_RequestPaymentModification';
import nextPayAmountLabel from '@salesforce/label/c.GC_Total_Pay_Amount';
import totalPastDueLabel from '@salesforce/label/c.GC_Total_Past_Due';
import totalLateChargesDueLabel from '@salesforce/label/c.Total_Late_Charges_Due';

import AccountSummaryIcons from '@salesforce/resourceUrl/AccountSummaryIcons';
//const xNRLACountriesArray = ['BAHAMAS','BELIZE','COSTA RICA','DOMINICAN','DOMINICAN REPUBLIC','GUATEMALA','HONDURAS','JAMAICA','MEXICO','NICARAGUA','PANAMA','PUERTO RICO','TRINIDAD & TOBAGO'];

export default class Gc_PaymentInfo extends NavigationMixin(LightningElement) {

    pastDueLogoReference = AccountSummaryIcons + '/duedate.png';
    autoPayEnrolledReference = AccountSummaryIcons + '/Autopay.png';

    @track currentContract;
    @track currentCountrySetting;

    @api permanentPastDue = false;
    hasView10Enabled = false;
    hasView11Enabled = false;
    hasView2Enabled = false;
    // Default views stores the view names that uses the default view logic, if some behaviour diffrent from the default is needed, it should be removed from this list
    // And create a new property to handle the new logic for that view
    defaultViews = ['GP_ContractView1__c', 'GP_ContractView2__c', 'GP_ContractView3__c','GP_ContractView4__c','GP_ContractView5__c','GP_ContractView6__c','GP_ContractView7__c','GP_ContractView8__c','GP_ContractView9__c', 'GP_ContractView12__c'];

    @api get contract(){
        return this.currentContract;
    }

    set contract(val){
        this.currentContract = val;
    }

    @api get countrySetting(){
        return this.currentCountrySetting;
    }

    set countrySetting(val){
        this.currentCountrySetting = val;
    }

    label = {
        nextPaymntDateLabel: nextPaymntDateLabel,
        nextPaymentAmountLabel: nextPaymentAmountLabel,
        autoPayEnrolledLabel: autoPayEnrolledLabel,
        pastDueLabel: pastDueLabel,
        requestPaymentModificationLabel: requestPaymentModificationLabel,
        nextPayAmountLabel : nextPayAmountLabel,
        totalPastDueLabel : totalPastDueLabel,
        totalLateChargesDueLabel : totalLateChargesDueLabel
    }

    get isRequestModificationURL(){
        return this.currentCountrySetting.GC_EnableModificationReqContractSummary__c;
    }

    get isPastDueByDefault(){
        //US 26125 - RequestModification URL to be displayed without considering past due status
        return this.countrySetting.Enable_Past_Due_By_Default__c;
         //US 26125 ends
    }

    handleGotoPaymentModification = () =>{
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                name: 'GC_ModificationRequest__c'
            },
            state: {
                accountId: this.currentContract.Account__c,
                contractId: this.currentContract.Id
            }
        });
    }
    
    get isAutoPayEnrolled(){
        if(this.hasView7Enabled){
            let contractDueDays = this.contract.Days__c ? this.contract.Days__c : 0;
            let countryDueDays = this.countrySetting.GC_Past_Due_Days__c ? this.countrySetting.GC_Past_Due_Days__c : 0;
            return this.contract.Direct_Debit__c && contractDueDays < countryDueDays;
        }else{
            return this.contract.GC_Payment_Icon__c == 'Auto-Pay Enrolled' && this.contract.Direct_Debit__c;
        }
    }

    get isPastDue(){
        let finalDecision = false;
        if(this.hasView7Enabled){
            let contractDueDays = this.contract.Days__c ? this.contract.Days__c : 0;
            let countryDueDays = this.countrySetting.GC_Past_Due_Days__c ? this.countrySetting.GC_Past_Due_Days__c : 0;
            finalDecision = this.contract.GC_Payment_Icon__c == 'Past Due' && this.contract.Direct_Debit__c && !this.contract.Mod_Flag__c && contractDueDays > countryDueDays;
        }else{
            finalDecision = this.contract.GC_Payment_Icon__c == 'Past Due';
        }
        return finalDecision;
    }

    get showTotalPastDue(){
        return this.isPastDue && this.countrySetting.Country_Code__c == 'ID';
    }

    @track hasView7Enabled = false;

    connectedCallback(){
        this.hasView7Enabled = this.countrySetting.GP_ContractView7__c;
        this.hasView10Enabled = this.countrySetting.GP_ContractView10__c;
        this.hasView11Enabled = this.countrySetting.GP_ContractView11__c;
        this.hasView2Enabled = this.countrySetting.GP_ContractView2__c;
    }

    get isTotalPaymentAmountDue(){
        //return this.isPastDue && xNRLACountriesArray.includes(this.countrySetting.Name);
        return this.countrySetting.GC_Enable_TotalOEBSContractDue__c && this.GP_ContractView11__c != true && this.isPastDue;
    }
    
    get isTotalPaymentAmountDueView11(){
        return this.hasView11Enabled;
    }

    get isView11OrIndonesia(){
        return this.hasView11Enabled || this.countrySetting.Country_Code__c == 'ID';
    }

    get isView10Enabled(){
        console.log('isView10Enabled',this.hasView10Enabled);
        return this.hasView10Enabled;
    }
    
    // Method verifies if the current view is a default view
    get isDefaultView(){
        console.log('isDefaultView',this.defaultViews.some(view => this.countrySetting[view] === true));
        return this.defaultViews.some(view => this.countrySetting[view] === true)  && this.countrySetting.Country_Code__c != 'ID';
    }

    get isContractCurrentPaymentDueEqualsCero(){
        return this.contract.Current_Payment_Due__c == 0 || this.contract.Current_Payment_Due__c == null;
    }

    get totalLateChargesDue(){
        if(this.countrySetting.Country_Code__c == 'ID'){
            return(this.totalLateChargesDue);
        }
    }
}