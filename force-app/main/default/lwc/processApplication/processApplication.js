import { LightningElement, api, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import processDocument from '@salesforce/apex/AppIntake_OCR_LWC_Controller.processDocument';
import getApplicationStatus from '@salesforce/apex/AppIntake_OCR_LWC_Controller.getApplicationStatus';

const POLL_INTERVAL_MS = 3000;
const MAX_POLL_ATTEMPTS = 40; // ~2 minutes

export default class ProcessApplication extends NavigationMixin(LightningElement) {
    @api recordId;
    isProcessing = false;
    _pollTimer;
    _pollCount = 0;

    disconnectedCallback() {
        this._clearPoll();
    }

    get buttonLabel() {
        return this.isProcessing ? 'Processing...' : 'Process Application';
    }

    async handleProcess() {
        this.isProcessing = true;
        try {
            const applicationId = await processDocument({ caseId: this.recordId });
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Processing Started',
                    message: 'Document AI is extracting fields. You will be notified when complete.',
                    variant: 'success'
                })
            );
            // Navigate to the new Intake_Application__c record
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: applicationId,
                    objectApiName: 'Intake_Application__c',
                    actionName: 'view'
                }
            });
            // Start polling for status change
            this._startPolling(applicationId);
        } catch (error) {
            const message = error?.body?.message || error?.message || 'Unknown error';
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Processing Failed',
                    message,
                    variant: 'error'
                })
            );
        } finally {
            this.isProcessing = false;
        }
    }

    _startPolling(applicationId) {
        this._clearPoll();
        this._pollCount = 0;
        this._pollTimer = setInterval(async () => {
            this._pollCount++;
            try {
                const status = await getApplicationStatus({ applicationId });
                if (status !== 'OCR Processing') {
                    this._clearPoll();
                    const isError = status === 'OCR Error' || status === 'Rejected';
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: isError ? 'Processing Complete — Issues Found' : 'Processing Complete',
                            message: `Application status: ${status}. Refresh the page to see the latest data.`,
                            variant: isError ? 'warning' : 'success',
                            mode: 'sticky'
                        })
                    );
                }
            } catch (e) {
                // Ignore polling errors (e.g., navigated away)
            }
            if (this._pollCount >= MAX_POLL_ATTEMPTS) {
                this._clearPoll();
            }
        }, POLL_INTERVAL_MS);
    }

    _clearPoll() {
        if (this._pollTimer) {
            clearInterval(this._pollTimer);
            this._pollTimer = null;
        }
    }
}