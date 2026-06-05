import { LightningElement,track, api } from 'lwc';
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import complete_label from "@salesforce/label/c.GC_CompletedLabel";
export default class Gc_PaymentCompletionProgressBar extends LightningElement {

    @api contractData;
    @api countrySetting;
    @track originalFinancedAmount;
    @track amountPaidIn;
    @track contractCurrencyISO;
    @track paymentCompletionPercent;

    progressbarLables = { 
        complete_label 
      
      }

    connectedCallback() {
        loadStyle(this, gC_Ca_Css + "/userprofile.css");

        if(this.contractData){

            this.contractCurrencyISO = this.contractData.CurrencyIsoCode;
            if (this.contractData.Contract_Status__c.toUpperCase() =='TERMINATED' 
                    && this.contractData.Early_Termination_Description__c.toUpperCase().includes('STORNO') 
                    && this.countrySetting.GP_ContractView12__c == true){
                this.originalFinancedAmount = 0;
                this.amountPaidIn = 0;
                this.paymentCompletionPercent = 0;
            }else{
                this.originalFinancedAmount = (this.contractData.Gross_Equipment_Cost__c).toFixed(3);
                var netInvestment = this.contractData.Net_Investment__c;
                var balanceRemaning = this.contractData.Balance_Remaining__c;

                if(!this.countrySetting.GC_Enable_Contract_Balance_Remaining__c){
                    this.amountPaidIn = (this.originalFinancedAmount - netInvestment).toFixed(3);
                    
                }else if(this.countrySetting.GC_Enable_Contract_Balance_Remaining__c){
                    this.amountPaidIn = (this.originalFinancedAmount - balanceRemaning).toFixed(3);
                }
                this.paymentCompletionPercent = Math.round(((this.amountPaidIn / this.originalFinancedAmount) * 100).toFixed(2));
            }
        }
        
    }


}