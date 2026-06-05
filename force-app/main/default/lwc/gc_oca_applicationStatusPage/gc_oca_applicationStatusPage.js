import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import GC_CA_CreditApplications from '@salesforce/label/c.GC_CA_CreditApplications';

import deleteOCAApplication from '@salesforce/apex/GC_OCALandingController.deleteApplication';
export default class Gc_oca_applicationStatusPage extends NavigationMixin(LightningElement) {
    labels = {
        GC_CA_CreditApplications
    };
    @api oca;
    @api owners;
    @api user;

    connectedCallback() {
        // console.log('Application Status Page',  JSON.parse(JSON.stringify(this.oca)));
        // console.log('Application Status Page', JSON.parse(JSON.stringify(this.owners)));
        // console.log('Application Status Page', JSON.parse(JSON.stringify(this.user)));
    }

    startNewApplication() {
        if(this.oca.Status__c == 'Primary Application') {
            this.deleteApplication();
        } else {
            this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: '/gc-oca-tab?displayTilePage=true'
                    }
                });
        }
    }

    async deleteApplication() {
        const ocaId = this.oca?.Id;
        if (!ocaId) {
            this.showToast('Online Credit App Id not found.', 'error', 'sticky');
            return;
        }
        try {
            const detailedResponse = await deleteOCAApplication({ ocaId });
            if (detailedResponse?.isSuccess) {
                this.showToast(detailedResponse.message, 'success', 'sticky');
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: '/gc-oca-tab?displayTilePage=true'
                    }
                });
            } else {
                this.showToast(detailedResponse?.message || 'Delete failed.', 'error', 'sticky');
            }
        } catch (error) {
            // Handle unexpected Apex/runtime errors
            this.showToast(this.reduceError(error), 'error', 'sticky');
        }
           
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}