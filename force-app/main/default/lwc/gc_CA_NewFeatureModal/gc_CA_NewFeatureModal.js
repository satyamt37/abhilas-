import { LightningElement, api} from 'lwc';
import NewFeatureAvailableLabel from "@salesforce/label/c.GC_CA_NewFeatureAvailable";
import ViewFullAccountNumbersInfoModalBodyLabel from "@salesforce/label/c.GC_CA_ViewFullAccountNumbersInfoModalBody";
import LearnMoreLabel from "@salesforce/label/c.GC_CA_LearnMore";
import ViewFullAccountNumbersModalTitleLabel from "@salesforce/label/c.GC_CA_ViewFullAccountNumbersModalTitle";
import ViewFullAccountNumbersModalBodyLabel from "@salesforce/label/c.GC_CA_ViewFullAccountNumbersModalBody";
import CloseLabel from "@salesforce/label/c.GC_CA_Close";
import getStoredModalInteractions from "@salesforce/apex/GC_CA_ModalInteractionsController.getStoredModalInteractions";
import captureModalInteraction from "@salesforce/apex/GC_CA_ModalInteractionsController.captureModalInteraction";
import getCatCardAccounts from "@salesforce/apex/GC_CA_AccountSummaryCatCardController.getCatCardAccounts";
import {NavigationMixin} from "lightning/navigation";

export default class Gc_CA_NewFeatureModal extends NavigationMixin(LightningElement) {
    @api modalApiName;
    @api useActionButtonTextPadding = false;

    showModal = false; //determines whether to render the modal
    labels = {
        NewFeatureAvailableLabel,
        ViewFullAccountNumbersInfoModalBodyLabel,
        LearnMoreLabel,
        ViewFullAccountNumbersModalTitleLabel,
        ViewFullAccountNumbersModalBodyLabel,
        CloseLabel
    }

    modalTitle;
    modalBody;
    actionButtonText;
    actionButtonTextClasses = '';
    cardAccounts = [];

    connectedCallback(){
        if(this.modalApiName === 'viewFullAccountNumbersInfo'){
            this.getCatCardAccounts(); //we need to check to see the Contact has any cards for this modal since if they don't we don't care about the modal interactions
        } else{
            this.getStoredModalInteractions();
        }

        if(this.useActionButtonTextPadding){
            this.actionButtonTextClasses = 'slds-p-left_x-small slds-p-right_x-small';
        }
    }

    getStoredModalInteractions(){
        getStoredModalInteractions({}).then((result) => {
            if(result !== null && result !== undefined){
                const modalInteractions = result.New_Feature_Modal_Interactions__c;

                if(modalInteractions === undefined || modalInteractions === ''){
                    this.showModal = true;
                } else{
                    if(this.modalApiName === 'viewFullAccountNumbersInfo'){
                        if(!modalInteractions?.includes('View Full Account Numbers Info Modal')){
                            this.showModal = true;
                        }
                    } else if(this.modalApiName === 'viewFullAccountNumbers'){
                        if(!modalInteractions?.includes('View Full Account Numbers Info Modal: Clicked Close') && !modalInteractions?.includes('View Full Account Numbers Modal: Clicked Close')){
                            this.showModal = true;
                        }
                    }
                }

                if(this.showModal === true){
                    this.setTextLabels();
                }

                //Sends this event so the parent component knows whether the modal is visible
                this.sendModalRenderedEvent();
            }
        }).catch((error) => {
            // console.log('getStoredModalInteractions error', error);
        });
    }

    sendModalRenderedEvent(){
        const modalRenderedEvent = new CustomEvent('modalrendered', {
            detail: this.showModal,
            // bubbles: true,
            // composed: true
        });
        this.dispatchEvent(modalRenderedEvent);
    }

    setTextLabels(){
        if(this.modalApiName === 'viewFullAccountNumbersInfo'){
            this.modalTitle = this.labels.NewFeatureAvailableLabel;
            this.modalBody = this.labels.ViewFullAccountNumbersInfoModalBodyLabel;
            this.actionButtonText = this.labels.LearnMoreLabel;
        } else if(this.modalApiName === 'viewFullAccountNumbers'){
            this.modalTitle = this.labels.ViewFullAccountNumbersModalTitleLabel;
            this.modalBody = this.labels.ViewFullAccountNumbersModalBodyLabel;
            this.actionButtonText = this.labels.CloseLabel;
        }
    }

    closeModal(){
        this.showModal = false;
        this.captureModalInteraction('close');

        //Sends this event so the parent component knows whether the modal is visible
        this.sendModalRenderedEvent();
    }

    interact(){
        if(this.modalApiName === 'viewFullAccountNumbersInfo'){
            this.captureModalInteraction('learnMore');
        } else if(this.modalApiName === 'viewFullAccountNumbers'){
            this.closeModal();
        }

        //need a second conditional for this modalAPIName to ensure that the interaction is captured before navigation happens below
        if(this.modalApiName === 'viewFullAccountNumbersInfo'){
            let firstAccount = this.cardAccounts[0];
            if(firstAccount){
                // console.log('firstAccount', firstAccount);
                const type = "comm__namedPage";
                const attributes = {
                    pageName: 'gc-ca-ccasummary'
                };
                const state = {
                    show: 'GC_CA_CCASummary',
                    id: firstAccount.Id,
                    accNo: firstAccount?.AccountNumber.slice(-4)
                };
                this.navigateToPage(type, attributes, state);
            }
        }
    }

    captureModalInteraction(interaction){
        captureModalInteraction({
            modalAPIName: this.modalApiName,
            modalInteraction: interaction
        }).then((result) => {
            // console.log('result', result);
        }).catch((error) => {
            // console.log('captureModalInteraction error', error);
        });
    }

    getCatCardAccounts(){
        getCatCardAccounts({}).then((result) => {
            if(result != undefined && result != null){
                //console.log("in method calling " + JSON.stringify(result));
                this.cardAccounts = result?.accountData;
                if(this.cardAccounts?.length > 0){
                    this.getStoredModalInteractions();
                } else{
                    //Sends this event so the parent component knows whether the modal is visible
                    //It stops here and doesn't get the modal interactions so we need to go ahead and let the parent know it's not rendered
                    this.sendModalRenderedEvent();
                }
            }
        }).catch((error) => {
            //console.log("In getCatCardAccounts ");
            //console.log(error);

            //Sends this event so the parent component knows whether the modal is visible
            //It stops here and doesn't get the modal interactions so we need to go ahead and let the parent know it's not rendered
            this.sendModalRenderedEvent();
        });
    }
    
    navigateToPage(type, attributes, state){
        this[NavigationMixin.Navigate]({
            type: type,
            attributes: attributes,
            state: state
        });
    }
}