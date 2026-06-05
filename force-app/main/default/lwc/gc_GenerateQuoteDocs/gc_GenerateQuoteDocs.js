import { LightningElement, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import generateDocs from '@salesforce/apex/GC_GenerateQuoteDocumentsController.generateDocs';
import { CloseActionScreenEvent } from 'lightning/actions';
import {CurrentPageReference} from 'lightning/navigation';
import GC_INS_GenerateQuoteDocs from "@salesforce/label/c.GC_INS_Generate_Quote_Docs_Success";

export default class Gc_GenerateQuoteDocs extends LightningElement {
    @api recordId;
    showSpinner = false;
    @wire(CurrentPageReference)

    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.state.recordId;
        }
    }

    connectedCallback() {
        setTimeout(() => {
            this.generateQuoteDocs();
        }, 2000);
    }

    generateQuoteDocs() {
        this.showSpinner = true;
        this.successMessage = GC_INS_GenerateQuoteDocs;
        const isFromButton = true;
        generateDocs({ recordId: this.recordId, isFromButton: isFromButton })
            .then(() => {
                this.showToast('Success', this.successMessage, 'success');
                this.showSpinner = false;
            })
            .catch(error => {
                this.showToast('Error', error.body.message, 'error');
                this.showSpinner = false;
            })
            .finally(() => {
                this.closeQuickAction();
            });
    }

    closeQuickAction() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    showToast(title, message, type) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: type
        }); 
        this.dispatchEvent(event); 
    }

}