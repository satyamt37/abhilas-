import { LightningElement, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import validateQuote from '@salesforce/apex/GC_GenerateQuoteDocumentsController.validateQuote';
import { CloseActionScreenEvent } from 'lightning/actions';
import {CurrentPageReference} from 'lightning/navigation';
import GC_INS_GenerateQuoteDocs from "@salesforce/label/c.GC_INS_Generate_Docs_via_DocuSign_Success";
import GC_INS_LastModified_Quote_Error from "@salesforce/label/c.GC_INS_LastModified_Quote_Error";



export default class Gc_INS_SendQuoteDocuSign extends LightningElement {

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
            this.validateData();
        }, 2000);
    }

    validateData() {
        this.showSpinner = true;
        this.successMessage = GC_INS_GenerateQuoteDocs;
        this.errorMessage = GC_INS_LastModified_Quote_Error;
        validateQuote({ recordId: this.recordId })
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
    
    showToast(title, message, type) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: type
        }); 
        this.dispatchEvent(event); 
    }
    closeQuickAction() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
}