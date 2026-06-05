import { LightningElement, wire, api, track } from 'lwc';
import { getObjectInfo } from "lightning/uiObjectInfoApi";
import { CurrentPageReference } from 'lightning/navigation';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { CloseActionScreenEvent } from "lightning/actions";
import checkAccount from "@salesforce/apex/GC_CVA_ProductBuilderController.checkAccount";

import CVA_DEALER_OFFER from "@salesforce/schema/gc_CVA_Dealer_Default_Offer__c";
//import labels
import cancel from "@salesforce/label/c.GC_CVA_Cancel";
import save from "@salesforce/label/c.GC_CVA_Save";
import newOffer from "@salesforce/label/c.GC_CVA_New_Dealer_Offer";
import dealerDefault from "@salesforce/label/c.GC_CVA_Dealer_Default_Offer";
import productBuild from "@salesforce/label/c.GC_CVA_Product_Build";

export default class Gc_CVA_ProductBuilder extends LightningElement {
    wireRecordId;
    recordTypeId;
    showSpinner = false;
    isNewProduct = false;
    labels = {
        cancel,
        save,
        newOffer,
        dealerDefault,
        productBuild
    };
    headerLabel = newOffer;
    rtiRetrieved = false;

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.wireRecordId = currentPageReference.state.recordId;
        }
    }

    @wire(getObjectInfo, { objectApiName: CVA_DEALER_OFFER })
    objectInfo;

    get productBuildRecordTypeId() {
        const rtis = this.objectInfo.data.recordTypeInfos;
        return Object.keys(rtis).find((rti) => rtis[rti].name === "CVA Product Build");
    }

    renderedCallback() {
        if(!this.rtiRetrieved) {
            this.initForm();
        }
    }
    
    initForm() {
        this.showSpinner = true;
        checkAccount({dppId: this.wireRecordId}).then((result) => {
            this.recordTypeId = result;
            if(this.recordTypeId == this.productBuildRecordTypeId) {
                this.headerLabel = this.labels.newOffer + ' ' + productBuild;
                this.isNewProduct = true;
            } else {
                this.headerLabel = this.labels.newOffer + ' ' + dealerDefault;
            }
            this.rtiRetrieved = true;
            this.showSpinner = false;
        }).catch((error) => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: "Error",
                    message: "There was an issue retrieving the record type information, please try again.",
                    variant: "error"
                })
            );
            this.dispatchEvent(new CloseActionScreenEvent());
        });
    }

    handleSuccess(event) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: "Success!",
                message: "Record created successfully",
                variant: "success"
            })
        );
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    handleError(event) {
        this.showSpinner = false;
    }

    handleSave(event) {
        this.showSpinner = true;
    }

    handleCancel(event) {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
}