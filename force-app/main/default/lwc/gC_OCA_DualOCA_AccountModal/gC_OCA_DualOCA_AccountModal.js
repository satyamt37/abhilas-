import { LightningElement, api } from 'lwc';
import headerContent from '@salesforce/label/c.GC_OCA_OnlineCreditApplicationAccModalHeader';
import subheaderContentOne from '@salesforce/label/c.GC_OCA_OnlineCreditApplicationAccModalSubHeaderOne';
import subheaderContentTwo from '@salesforce/label/c.GC_OCA_OnlineCreditApplicationAccModalSubHeaderTwo';
import cancelContent from '@salesforce/label/c.GC_NewCreditApplication_Cancel';
import continueContent from '@salesforce/label/c.Continue';

export default class GC_OCA_DualOCA_AccountModal extends LightningElement {
    selectedAccValue = '';
    @api options = null;
    labels = {
        headerContent,
        subheaderContentOne,
        subheaderContentTwo,
        cancelContent,
        continueContent
    };

    cancelAccModal() {
        this.selectedAccValue = '';
        const accModalCancel = new CustomEvent('dualocaaccmodal', {
            detail: { 
                modalCloseValue: false,
                buttonClicked: 'Cancel',
                selectedAccValue: this.selectedAccValue
            }, 
        });
        this.dispatchEvent(accModalCancel);
    }

    continueAccModal() {
        const accModalContinue = new CustomEvent('dualocaaccmodal', {
            detail: { 
                modalCloseValue: false,
                buttonClicked: 'Continue',
                selectedAccValue: this.selectedAccValue
            }, 
        });
        console.log('selectedAccValue: ' + this.selectedAccValue);
        this.dispatchEvent(accModalContinue);
        console.log('selectedAccValue: ' + this.selectedAccValue);
    }

    handleRadioChange(event) {
        this.selectedAccValue = event.detail.value;
    }
}