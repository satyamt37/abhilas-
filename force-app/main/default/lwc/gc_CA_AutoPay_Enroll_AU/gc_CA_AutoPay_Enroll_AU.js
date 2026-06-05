import { LightningElement, api, track } from 'lwc';
import MaskingAcctNumber from "@salesforce/apex/GC_AutoPaySideBarMenuController.MaskingAcctNumber";
import EncryptAcctNumber from "@salesforce/apex/GC_AutoPaySideBarMenuController.EncryptAcctNumber";
import handleCaseCreation from "@salesforce/apex/GC_CA_DirectDebitEnrollmentCaseCreation.handleCaseCreation";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import GC_AutoPay_Enroll_SubHeader from "@salesforce/label/c.GC_AutoPay_Enroll_SubHeader";
import GC_AutoPay_ManageDirectDebit from "@salesforce/label/c.GC_AutoPay_ManageDirectDebit";
import GC_AutoPay_SelectPaymentOption from "@salesforce/label/c.GC_AutoPay_SelectPaymentOption";
import GC_AutoPay_MinimumPayment from "@salesforce/label/c.GC_AutoPay_MinimumPayment";
import GC_AutoPay_MinimumPayment_Helptext from "@salesforce/label/c.GC_AutoPay_MinimumPayment_Helptext";
import GC_AutoPay_MinimumPayment_Subtext from "@salesforce/label/c.GC_AutoPay_MinimumPayment_Subtext";
import GC_AutoPay_Minimise_Interest from "@salesforce/label/c.GC_AutoPay_Minimise_Interest";
import GC_AutoPay_Minimise_Interest_Helptext from "@salesforce/label/c.GC_AutoPay_Minimise_Interest_Helptext";
import GC_AutoPay_Minimise_Interest_Subtext from "@salesforce/label/c.GC_AutoPay_Minimise_Interest_Subtext";
import GC_AutoPay_AccountDebited from "@salesforce/label/c.GC_AutoPay_AccountDebited";
import GC_AutoPay_AccountDebitName from "@salesforce/label/c.GC_AutoPay_AccountDebitName";
import GC_AutoPay_AcctName_Req from "@salesforce/label/c.GC_AutoPay_AcctName_Req";
import GC_AutoPay_BankName from "@salesforce/label/c.GC_AutoPay_BankName";
import GC_AutoPay_BankName_Req from "@salesforce/label/c.GC_AutoPay_BankName_Req";
import GC_AutoPay_AccoutNumber from "@salesforce/label/c.GC_AutoPay_AccoutNumber";
import GC_AutoPay_AccoutNumber_Req from "@salesforce/label/c.GC_AutoPay_AccoutNumber_Req";
import GC_AutoPay_AccountNumber_Confirm from "@salesforce/label/c.GC_AutoPay_AccountNumber_Confirm";
import GC_AutoPay_AccountNumber_Confirm_Req from "@salesforce/label/c.GC_AutoPay_AccountNumber_Confirm_Req";
import GC_AutoPay_CBA_Cancel from "@salesforce/label/c.GC_AutoPay_CBA_Cancel";
import GC_Autopay_EnrollRequestMessage from "@salesforce/label/c.GC_Autopay_EnrollRequestMessage";
import GC_AutoPay_EnrollSuccessMsg1 from "@salesforce/label/c.GC_AutoPay_EnrollSuccessMsg1";
import GC_AutoPay_EnrollSuccessMsg2 from "@salesforce/label/c.GC_AutoPay_EnrollSuccessMsg2";
import GC_AutoPay_CatCard_Close from "@salesforce/label/c.GC_AutoPay_CatCard_Close";
import GC_AutoPay_CBA_Submit from "@salesforce/label/c.GC_AutoPay_CBA_Submit";
import GC_AutoPay_BSB_Required from "@salesforce/label/c.GC_AutoPay_BSB_Required";
import GC_AutoPay_BSB_ValidMsg from "@salesforce/label/c.GC_AutoPay_BSB_ValidMsg";
import GC_AutoPay_BSB from "@salesforce/label/c.GC_AutoPay_BSB";
import GC_AutoPay_AU_AgreementMsg1 from "@salesforce/label/c.GC_AutoPay_AU_AgreementMsg1";
import GC_AutoPay_AU_AgreementMsg2 from "@salesforce/label/c.GC_AutoPay_AU_AgreementMsg2";
import GC_AutoPay_AU_AgreementMsg3 from "@salesforce/label/c.GC_AutoPay_AU_AgreementMsg3";
import GC_AutoPay_AU_AgreementURL from "@salesforce/label/c.GC_AutoPay_AU_AgreementURL";
import YesSecondaryMessage from "@salesforce/label/c.GC_AutoPay_Duplicate_SecondaryMessage";
import AccountNumberMisMatching from "@salesforce/label/c.GC_AutoPay_AccountNumberMisMatching";



export default class Gc_CA_AutoPay_Enroll_AU extends LightningElement {
    LogInUserCountryChecking = true;
    isLoaded = true;
    // selectedValue = '';
    @track selectedValue = 'Minimum Payment';
    successModal = false;
    @api enrollSelectedData = [];
    accountData = [];
    accountName;
    @api acdata=[];
    @api cbadata = [];
    @track AcctNameRequired = false;
    @track bankNameRequired = false;
    bsbRequired = false;
    bsbValidMsg = false;
    AcctNumberRequired = false;
    ConfirmAcctNumberRequired = false;
    accMismatched = false;
    AccountNotMatched = false;
    disableBtn = true;
    @api modalPopUpData = [];
    @api managetitle;

    AcctName = '';
    bankName = '';
    bsbNumber = '';
    AcctNumber = '';
    AcctNumbermask = '';
    ConfirmAcctNumber = '';
    ConfirmAcctNumbermask = '';
    ConfirmAcctNumbermask1 = '';

    customLabels= {
        GC_AutoPay_Enroll_SubHeader,
        GC_AutoPay_ManageDirectDebit,
        GC_AutoPay_SelectPaymentOption,
        GC_AutoPay_MinimumPayment,
        GC_AutoPay_MinimumPayment_Helptext,
        GC_AutoPay_MinimumPayment_Subtext,
        GC_AutoPay_Minimise_Interest,
        GC_AutoPay_Minimise_Interest_Helptext,
        GC_AutoPay_Minimise_Interest_Subtext,
        GC_AutoPay_AccountDebited,
        GC_AutoPay_AccountDebitName,
        GC_AutoPay_AcctName_Req,
        GC_AutoPay_BankName,
        GC_AutoPay_BankName_Req,
        GC_AutoPay_AccoutNumber,
        GC_AutoPay_AccoutNumber_Req,
        GC_AutoPay_AccountNumber_Confirm,
        GC_AutoPay_AccountNumber_Confirm_Req,
        GC_AutoPay_CBA_Cancel,
        GC_Autopay_EnrollRequestMessage,
        GC_AutoPay_EnrollSuccessMsg1,
        GC_AutoPay_EnrollSuccessMsg2,
        GC_AutoPay_CatCard_Close,
        GC_AutoPay_CBA_Submit,
        GC_AutoPay_BSB_Required,
        GC_AutoPay_BSB_ValidMsg,
        GC_AutoPay_BSB,
        GC_AutoPay_AU_AgreementMsg1,
        GC_AutoPay_AU_AgreementMsg2,
        GC_AutoPay_AU_AgreementMsg3,
        GC_AutoPay_AU_AgreementURL,
        YesSecondaryMessage,
        AccountNumberMisMatching
    }
    connectedCallback() {
        // console.log('connectedCallback >>');
        loadStyle(this, gC_Ca_Css + '/userprofile.css');
    }

    @track tooltipVisible = false;
    @track tooltipVisible1 = false;

    showTooltip() {
        this.tooltipVisible = true;
    }

    hideTooltip() {
        this.tooltipVisible = false;
    }

    showTooltip1() {
        this.tooltipVisible1 = true;
    }

    hideTooltip1() {
        this.tooltipVisible1 = false;
    }

    get isMinimumPaymentSelected() {
        return this.selectedValue === 'Minimum Payment';
    }

    get isMinimiseInterestSelected() {
        return this.selectedValue === 'Amount due to minimise interest charges';
    }

    AcctNamechange(event) {

        this.AcctName = event.target.value;
        if (this.AcctName == null || this.AcctName == '') {
            this.AcctNameRequired = true;
            this.disableBtn = true;
        }
        else {
            this.AcctNameRequired = false;
           // this.disableBtn = false;
        }
        this.checkAllValidity();
    }
    bankNamechange(event) {
        this.bankName = event.target.value;
        if (this.bankName == null || this.bankName == '') {
            this.bankNameRequired = true;
            this.disableBtn = true;
        }
        else {
            this.bankNameRequired = false;
           // this.disableBtn = false;
        }
        this.checkAllValidity();
    }
    bsbHandleChange(event) {
        let value = event.target.value;
        value = value.replace(/\D/g, '');
        this.bsbNumber = value;
        event.target.value = this.bsbNumber;

        if (this.bsbNumber.length < 6 && this.bsbNumber.length >= 1) {
            this.bsbValidMsg = true;
            this.disableBtn = true;
            this.bsbRequired = false;
        }
        else if (this.bsbNumber == null || this.bsbNumber == '') {
            this.bsbRequired = true;
            this.disableBtn = true;
            this.bsbValidMsg = false;
        }
        else {
            if(this.bsbNumber.length == 6  && (this.bsbNumber != null || this.bsbNumber != '')){
                // this.disableBtn = false;
                this.checkAllValidity();
            }
            this.bsbValidMsg = false;
            this.bsbRequired = false;
        }
        
    }
    AcctNumberchange(event) {
        let value = event.target.value;
        value = value.replace(/\D/g, '');
        this.AcctNumber = value;
        event.target.value = this.AcctNumber;

        //this.AcctNumber = event.target.value;
        if (this.AcctNumber == null || this.AcctNumber == '') {
            this.AcctNumberRequired = true;
            this.disableBtn = true;
            this.accMismatched = false;
        }
        else if(this.ConfirmAcctNumber != this.AcctNumber && (this.ConfirmAcctNumber != null && this.ConfirmAcctNumber != '')){
            this.AcctNumbermask = this.AcctNumber;
            this.accMismatched = true;
            this.AcctNumberRequired = false;
            this.disableBtn = true;
        }
        else {
            this.AcctNumberRequired = false;
            this.accMismatched = false;
            if(this.ConfirmAcctNumber == this.AcctNumber){
                this.AcctNumbermask = this.AcctNumber;
                this.checkAllValidity();
            }else{
                this.AcctNumbermask = this.AcctNumber;
                this.disableBtn = true;
            }
        }
    }
    AcctNumberBlur(event) {
        
        MaskingAcctNumber({ AcctNumber: this.AcctNumber })
            .then((result) => {
                this.AcctNumbermask = result;
                //  console.log('masked number 162 '+this.AcctNumbermask);
            })
        EncryptAcctNumber({ AcctNumber: this.AcctNumber })
            .then((result) => {
                this.AcctNumberencrypted = result;
            })    
    }

    AccoutNumberRemove() {
        this.AcctNumber = '';
        this.AcctNumbermask = '';
        this.disableBtn = true;
        this.accMismatched = false;
        this.AcctNumberRequired = true;   
    }
    
    ConfirmAcctNumberchange(event) {
        let value = event.target.value;
        value = value.replace(/\D/g, '');
        this.ConfirmAcctNumber = value;
        event.target.value = this.ConfirmAcctNumber;

       // this.ConfirmAcctNumber = event.target.value;
        if (this.ConfirmAcctNumber == null || this.ConfirmAcctNumber == '') {
            this.ConfirmAcctNumberRequired = true;
            this.disableBtn = true;
            this.accMismatched = false;
        }
        else if(this.ConfirmAcctNumber != this.AcctNumber){
            this.ConfirmAcctNumbermask = this.ConfirmAcctNumber;
            this.accMismatched = true;
            this.ConfirmAcctNumberRequired = false;
            this.disableBtn = true;
        }
        else {
            
            if(this.ConfirmAcctNumber == this.AcctNumber){
                this.ConfirmAcctNumbermask = this.ConfirmAcctNumber;
                this.checkAllValidity();
                //this.disableBtn = false;
            }else{
                this.ConfirmAcctNumbermask = this.ConfirmAcctNumber;
                this.disableBtn = true;
            }    
            this.ConfirmAcctNumberRequired = false;
            this.accMismatched = false;
        }
    }
    ConfirmAcctNumberBlur(event) {
        
        MaskingAcctNumber({ AcctNumber: this.ConfirmAcctNumber })
            .then((result) => {
                this.ConfirmAcctNumbermask = result;
            })
        EncryptAcctNumber({ AcctNumber: this.ConfirmAcctNumber })
            .then((result) => {
                this.ConfirmAcctNumberencrypted = result;
            })
    }

    ConfirmAccoutNumberRemove() {
        this.ConfirmAcctNumber = '';
        this.ConfirmAcctNumbermask = '';
        this.disableBtn = true;
        this.ConfirmAcctNumberRequired = true;
        this.accMismatched = false;
    }


    handleChange(event) {
        this.selectedValue = event.target.value;
        // console.log(event.target.value);
        // console.log(this.selectedValue);
    }

    handleCancel() {
        this.LogInUserCountryChecking = false;
        this.AcctNameRequired = false;
        this.bankNameRequired = false;
        this.bsbRequired = false;
        this.bsbValidMsg = false;
        this.AcctNumberRequired = false;
        this.ConfirmAcctNumberRequired = false;
        this.AccountNotMatched = false;
        this.accMismatched = false;

        this.selectedValue = '';
        this.AcctName = '';
        this.bankName = '';
        this.bsbNumber = '';
        this.AcctNumber = '';
        this.AcctNumbermask = '';
        this.ConfirmAcctNumber = '';
        this.ConfirmAcctNumbermask = '';
        this.canceldispatchevt();
    }

    handleSubmit(event) {
            this.accountName = this.enrollSelectedData[0].accfinalName;
            this.AcctNameRequired = this.AcctName == '' ? true : false;
            this.bankNameRequired = this.bankName == '' ? true : false;
            this.bsbRequired = this.bsbNumber == '' ? true : false;
            // this.AcctNumberRequired = this.AcctNumbermask == '' ? true : false;
            // this.ConfirmAcctNumberRequired = this.ConfirmAcctNumbermask == '' ? true : false;
            if (this.AcctNameRequired || this.bankNameRequired || this.bsbRequired || this.ConfirmAcctNumberRequired || this.AcctNumberRequired || this.accMismatched) {
                // console.log('this.AcctNameRequired' + this.AcctNameRequired);
            } else {
                this.LogInUserCountryChecking = false;    
                this.isLoaded = false;
                // this.accountData = this.enrollSelectedData;

                const enrolAccountDetails = event.detail.enrollSelectedData;
                // console.log('enrolAccountDetails >> ' + enrolAccountDetails);
                this.modalPopUpData = this.enrollSelectedData.filter(x => x.Name == enrolAccountDetails);
                // console.log('this.modalPopUpData >>' + JSON.stringify(this.modalPopUpData));
                let strres = [];
                this.modalPopUpData.forEach((mpd) => {
                    let acd = { ...mpd };
                    strres.push(acd);
                })
                this.modalPopUpData = strres;
                
                // console.log('modalPopUpData1 >' + this.modalPopUpData);

                const caseDetails = {
                    accountId : JSON.stringify(this.modalPopUpData),
                    accountName: this.accountName,
                    subject: this.managetitle ? 'Manage Direct Debit' : 'Enrol Direct Debit',
                    paymentOption: this.selectedValue,
                    accountNumber: this.AcctNumber,
                    bsbNumber: this.bsbNumber,
                    bankName: this.bankName
                }
                const typeOfCase = this.managetitle ? 'Manage' : 'Enrol';
                handleCaseCreation({caseType: typeOfCase, caseDetails: JSON.stringify(caseDetails)}).then(data=> {
                    // data == 'Success' ? this.successModal = true : data == 'Duplicate case found' ? this.showErrorToast(this.customLabels.YesSecondaryMessage) : null;
                    //  console.log('data>>' + data);
                    if(data){
                        this.successModal = true
                    }else {
                        this.showErrorToast(this.customLabels.YesSecondaryMessage);
                        this.canceldispatchevt();
                    }
                    
                    this.isLoaded = true;
                }).catch(error => {
                    // console.log(error);
                })
        }
    }

    showErrorToast(message) {
        const evt = new ShowToastEvent({
          title: 'Review in Progress',
          message: message,
          variant: "error",
          mode: "sticky"
        });
        this.dispatchEvent(evt);
      }

    closeModal() {
        this.successModal = false;
        this.canceldispatchevt();
    }
    canceldispatchevt() {
        this.dispatchEvent(new CustomEvent("cancelevent", { detail: true }));

    }
    cancelevent(event) {
        this.canceleventValue = event.detail;
        this.canceldispatchevt();
    }

    checkAllValidity() {
        const inputs = this.template.querySelectorAll('input');
        let allValid = true;

        inputs.forEach(input => {
            if (!input.checkValidity()) {
                allValid = false;
            }
        });
        if(this.ConfirmAcctNumber == this.AcctNumber){
            this.disableBtn = !allValid;
        }
        
    }
}