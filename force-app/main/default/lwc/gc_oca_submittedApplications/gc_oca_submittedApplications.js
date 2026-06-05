import { LightningElement, track, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import getSubmittedApplications from '@salesforce/apex/GC_OCA_SubmittedApplicationController.getSubmittedOCA';
import generateOCALetter from '@salesforce/apex/GC_OCALandingController.generateOCALetter';
import getCardInfo from '@salesforce/apex/GC_OCALandingController.getCardInfo';

import GC_INS_Reference from "@salesforce/label/c.GC_INS_Reference";
import GC_INS_DateSubmitted from "@salesforce/label/c.GC_INS_DateSubmitted"; 
import GC_INS_Status from "@salesforce/label/c.GC_INS_Status"; 
import GC_OCA_Application_Type from "@salesforce/label/c.GC_OCA_Application_Type"; 
import GC_OCA_Shared from "@salesforce/label/c.GC_OCA_Shared"; 
import GC_OCA_Share_with_Dealer from "@salesforce/label/c.GC_OCA_Share_with_Dealer"; 
import GC_OCA_Submitted_Applications from "@salesforce/label/c.GC_OCA_Submitted_Applications"; 
import GC_OCA_View_Card_Info_Button from "@salesforce/label/c.GC_OCA_View_Card_Info_Button"; 

import assets from '@salesforce/resourceUrl/GC_OCA_Images';

export default class Gc_oca_submittedApplications extends LightningElement {
    label = {
        GC_INS_Reference,
        GC_INS_DateSubmitted,
        GC_INS_Status,
        GC_OCA_Application_Type,
        GC_OCA_Shared,
        GC_OCA_Share_with_Dealer,
        GC_OCA_Submitted_Applications,
        GC_OCA_View_Card_Info_Button
    }
    
    pdfIconUrl = `${assets}/images/pdf.png`;
    @track applications = [];
    isLoading = true;
    displaydealertncmodel = false;
    ocaRec;

    cardNameParam;
	cardExpDateParam;
	postalCodeParam;
	applicantNameParam;
    localName = 'en_AU';

    connectedCallback() {
        this.loadData();
    }

    async loadData() {
        this.isLoading = true;
        try {
            const result = await getSubmittedApplications();
            // console.log('Get Submitted Application result' , result);
            this.applications = Array.isArray(result) ? result : [];
        } catch (error) {
            // console.log('Submitted Application result Error', error);
        } finally {
            if(this.applications.length > 0) {
                this.isLoading = false;
            }
        }   
    }


    loadCardInfo(event) {
        const itemId = event.currentTarget.dataset.id;
        // this.setCurrentRecord(itemId);
        getCardInfo( { ocaId: itemId})
            .then(result => {
                this.applicantNameParam = result.applicantNameValue;
                this.cardNameParam = result.cardNameValue;
                this.postalCodeParam = result.postalCodeValue;
                this.cardExpDateParam = result.cardExpDateValue;
                // this.localName = result.ocaLocale;
                // console.log('Check Result', result);
                const child = this.template.querySelector('c-card-modal');
                child.openModal();
            })
            .catch(error => {
                // console.error('Error fetching card info:', error);
            })
    }

    shareWithDealer(event) {
        const itemId = event.currentTarget.dataset.id;
        this.setCurrentRecord(itemId);
        this.displaydealertncmodel = true;
    }

    async printApp(event) {
        try {
            const itemId = event.currentTarget.dataset.id;
            this.setCurrentRecord(itemId);
            //console.log('Check current oca', this.ocaRec.portalLang);
            if (!this.ocaRec.portalLang) {
                this.showToast('Error Message', 'User language (Portal_Language__c) is missing.', 'error');
                return;
            }
            if (!this.ocaRec.oca) {
                this.showToast('Error Message', 'Online Credit App data is missing.', 'error');
                return;
            }
            //console.log('check oca - OCA ',  JSON.parse(JSON.stringify(this.ocaRec.oca)));
            const documentResult = await generateOCALetter({
                oca: this.ocaRec.oca,
                locale: this.ocaRec.portalLang
            });
            console.log('check document result', JSON.stringify(documentResult));
            console.log('docPublicUrl value:', documentResult?.docPublicUrl, 'type:', typeof documentResult?.docPublicUrl);
            if (documentResult?.docPublicUrl) {
                window.open(documentResult.docPublicUrl, 'myUniqueWindow');
            } else {
                this.showToast(
                    'Error Message',
                    'Failed to Generate PDF, please try after sometime',
                    'error',
                    'pester'
                );
            }
        } catch (error) {
            const message =
                error?.body?.message ||
                error?.message ||
                'Unknown error occurred while generating PDF.';
            this.showToast('Error Message', message, 'error', 'pester');
            // console.error('printApp error:', error);
        }
    }

    showToast(title, message, variant, mode = 'dismissable') {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant,
                mode
            })
        );
    }

    setCurrentRecord(itemId) {
        const selectedItem = this.applications.find((item) => {
            return item.id === itemId;
        });
        // console.log('Selected Item', selectedItem.id);
        this.ocaRec = selectedItem;
    }
}