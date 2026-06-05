import { api, LightningElement, track } from 'lwc';
import directLendingInfo from "@salesforce/label/c.GC_DirectLendingBankInfo";
import leaseLendingInfo from "@salesforce/label/c.GC_LeaseBankInfo";
import paymentMethodBasedCPFBankInfo from "@salesforce/label/c.GC_CPF_PaymentMethodBased_BankInfo";
import CPFBasedBankInfo from "@salesforce/label/c.GC_CPF_BankInfo";
import mcfBankInfo from "@salesforce/label/c.GC_McfPaymentInfo";
import autoPayEnrolledLabel from "@salesforce/label/c.GC_Auto_Pay_Enrolled";
import pastDueLabel from "@salesforce/label/c.GC_Past_Due";
import wireTransferInstructions from "@salesforce/label/c.GC_Wire_Transfer_Instructions";
import directPay from "@salesforce/label/c.GC_Direct_Pay";
import directPayMessage from "@salesforce/label/c.GC_Direct_Pay_Message";
import getPaymentInstructions from '@salesforce/apex/GC_ContractPaymentInfoController.getPaymentInstructions';
import AccountSummaryIcons from '@salesforce/resourceUrl/AccountSummaryIcons';
import India_UPI from '@salesforce/resourceUrl/India_UPI';
const TOOLTIP_REGEX = /<span class="tooltip">[\s\S]*?<\/span>/gi;
const NO_IBAN_MESSAGE_REGEX = /<p class="no-iban-message">[\s\S]*?<\/p><br>/gi;
const IBAN_PARAGRAPH_REGEX = /(<p>IBAN:.*?<\/p>)(<br>)?/is;
export default class Gc_ContractPaymentInfo extends LightningElement {
    @track bankInfo;
    @api currentRecordProductName;
    @api paymtMthdName;
    @api isCPFChecked;
    @api isCMFChecked;   
    @api productName;
    @track currentContract;
    @track currentCountrySetting;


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
    //@api productName1 = 'CFSC.ISC.FXD';
    //@api productName2 = 'CFSC.NOTE.FXD';
    @track paymentMthd = 'CA105 TD BANK USD LOCKBOX';//'US001 JPMC USD WIRE';
    @api recordId;
    @api pageName;
    @track paymentStatusIndicator = false;
    @track directPayIndicator = false;
    iban = '';
    pastDueLogoReference = AccountSummaryIcons + '/duedate.png';
    autoPayEnrolledReference = AccountSummaryIcons + '/Autopay.png';
   
    connectedCallback(){
        // if(this.isCMFChecked){
        //     this.bankInfo=mcfBankInfo;
        // }else if(this.isCPFChecked && (this.paymtMthdName == this.paymentMthd)){
        //     this.bankInfo = paymentMethodBasedCPFBankInfo;
        // }else if(this.isCPFChecked ){
        //     this.bankInfo = CPFBasedBankInfo;
        // }else if(this.productName != null && this.productName.toLowerCase().includes(this.currentRecordProductName.toLowerCase())){
        //     this.bankInfo = directLendingInfo;
        // }else{
        //     this.bankInfo = leaseLendingInfo;
        // } 

         this.paymentInstructions();
    }

    label = {
        autoPayEnrolledLabel: autoPayEnrolledLabel,
        pastDueLabel: pastDueLabel,
        wireTransferInstructions,
        directPay,
        directPayMessage
    }

    paymentInstructions(){
        getPaymentInstructions({contractId: this.recordId, pageRef: this.pageName })
        .then(resultArray => {
            let [result] = resultArray;
            this.bankInfo = result.wireInstructions;
            this.paymentStatusIndicator = result.paymentStatusIndicator;
            this.directPayIndicator = result.directPayIndicator;
            this.iban = result.bankAccountNumber;
            this.updateHtml();
        })
    }
    updateHtml() {
        if (this.bankInfo) {
            this.bankInfo = this.bankInfo.replace('{{iban}}', this.iban);
            // Replace India UPI image placeholder with static resource URL
            this.bankInfo = this.bankInfo.replace('{{INDIA_UPI_IMAGE}}', India_UPI);
            const isIbanAvailable = this.iban && this.iban.trim().length > 0;
            
           if (!isIbanAvailable) {
            this.bankInfo = this.bankInfo.replace(TOOLTIP_REGEX, '');
        } else {
            this.bankInfo = this.bankInfo.replace(NO_IBAN_MESSAGE_REGEX, '');
        }
        this.bankInfo = this.bankInfo.replace(IBAN_PARAGRAPH_REGEX, (match, pTag, brTag) => {
            return isIbanAvailable ? `${pTag}<br>` : pTag;
        });
        }}
    get isAutoPay(){
        return !this.isAutoPayEnrolled && !this.isPastDue && this.directPayIndicator;
    }


    get isAutoPayEnrolled(){
        if(this.countrySetting.GP_ContractView7__c){
            var contractDueDays;
            if(this.contract.Days__c != null && this.contract.Days__c != 'undefined'){ 
                contractDueDays = this.contract.Days__c ? this.contract.Days__c : 0;
            }
            var countryDueDays;
            if(this.countrySetting?.GC_Past_Due_Days__c != null && this.countrySetting.GC_Past_Due_Days__c != 'undefined'){
                countryDueDays = this.countrySetting.GC_Past_Due_Days__c ? this.countrySetting.GC_Past_Due_Days__c : 0;
            }            
            return this.contract.Direct_Debit__c && contractDueDays < countryDueDays;
        }else{
            return this.contract.GC_Payment_Icon__c == 'Auto-Pay Enrolled' && this.contract.Direct_Debit__c;
        }
    }

    get isPastDue(){
        let finalDecision = false;
        if(this.countrySetting.GP_ContractView7__c){
            let contractDueDays = this.contract.Days__c ? this.contract.Days__c : 0;
            let countryDueDays = this.countrySetting?.GC_Past_Due_Days__c ? this.countrySetting.GC_Past_Due_Days__c : 0;
            finalDecision = this.contract.GC_Payment_Icon__c == 'Past Due' && this.contract.Direct_Debit__c && !this.contract.Mod_Flag__c && contractDueDays > countryDueDays;
        }else{
            finalDecision = this.contract.GC_Payment_Icon__c == 'Past Due';
        }
        return finalDecision;
    }
    
}