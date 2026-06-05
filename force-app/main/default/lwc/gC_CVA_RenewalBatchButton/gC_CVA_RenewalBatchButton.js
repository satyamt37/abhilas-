import { LightningElement, api } from 'lwc';
import executeBatch from '@salesforce/apex/GC_CVA_RenewalBatchButtonCtrl.executeBatch';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecordNotifyChange } from 'lightning/uiRecordApi';

export default class GcCvaRenewalBatchButton extends LightningElement {
    @api recordId;

    @api invoke() {  // Standard action method
        console.log('Executing batch for record:', this.recordId);

        if (!this.recordId) {
            this.showToast('Error', 'Record ID is missing.', 'error');
            return;
        }

        executeBatch({ opportunityId: this.recordId })
            .then(() => {
                this.showToast('Success', 'Batch process started successfully.', 'success');

                // Refresh Record Page
                getRecordNotifyChange([{ recordId: this.recordId }]);
            })
            .catch(error => {
                console.error('Batch Execution Error:', error);
                this.showToast('Error', error.body?.message || 'Unknown error', 'error');
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}