import { LightningElement, api, wire } from "lwc";
import { CurrentPageRefence } from "lightning/navigation";
import doOksCallout from "@salesforce/apex/GC_CVA_OKS_Callout.doOksCallout";
import checkMissingRequiredFields from "@salesforce/apex/GC_CVA_OKS_Callout.checkMissingRequiredFields";
import checkIfDealIsAlreadyStaged from "@salesforce/apex/GC_CVA_OKS_Callout.checkIfDealIsAlreadyStaged";
import verifyDealer from "@salesforce/apex/GC_CVA_OKS_Callout.verifyDealer";
import validatePaymentDate from "@salesforce/apex/GC_CVA_OKS_Callout.validatePaymentDate";// Change added source
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import gc_CVA_DealAlreadyStaged from "@salesforce/label/c.gc_CVA_DealAlreadyStaged";
import gc_CVA_RequiedFieldMissingOKS from "@salesforce/label/c.gc_CVA_RequiedFieldMissingOKS";
import GC_CVA_Dealer_Changed_Body from "@salesforce/label/c.GC_CVA_Dealer_Changed_Body";
import GC_CVA_Dealer_Changed_Title from "@salesforce/label/c.GC_CVA_Dealer_Changed_Title";
import { CloseActionScreenEvent } from "lightning/actions";

export default class Gc_CVA_OksStagingCallout extends LightningElement {
  @api recordId;
  retrievedRecordId = false;
  message = "Staging to OKS...";
  showSpinner = false;
  gc_CVA_DealAlreadyStaged = gc_CVA_DealAlreadyStaged;
  gc_CVA_RequiedFieldMissingOKS = gc_CVA_RequiedFieldMissingOKS;
  Dealer_Changed_Body = GC_CVA_Dealer_Changed_Body;
  Dealer_Changed_Title = GC_CVA_Dealer_Changed_Title;

  renderedCallback() {
    if (!this.retrievedRecordId && this.recordId) {
      this.retrievedRecordId = true;
      //console.log("Found recordId: " + this.recordId);

      this.showSpinner = true;
      checkMissingRequiredFields({ stagingId: this.recordId })
        .then((result) => {
          if (result == false) {
            verifyDealer({ stagingId: this.recordId })
              .then((result) => {
                if(result) {
                  //check validatePaymentDate
                  validatePaymentDate({ stagingId: this.recordId })
                    .then(() => {
                      checkIfDealIsAlreadyStaged({ stageId: this.recordId })
                        .then((data) => { 
                          if (data == false) {
                            this.makeOKSCallout();
                          } else {
                            const showToastEvent = new ShowToastEvent({
                              title: "Deal already staged",
                              message: "The deal has already been staged.",
                              variant: "error" //  other  variants: error, warning, info
                            });
                            this.dispatchEvent(showToastEvent);
                            this.dispatchEvent(new CloseActionScreenEvent());
                          }
                        })
                        .catch((error) => console.log(error));
                    })
                    .catch((error) => {
                      //console.log(error);
                      const showToastEvent = new ShowToastEvent({
                        title: " ",
                        message: error.body.message,
                        variant: "error" 
                      });
                      this.dispatchEvent(showToastEvent);
                      this.dispatchEvent(new CloseActionScreenEvent()); //dispatch evt
                    });
                } else {
                  const showToastEvent = new ShowToastEvent({
                    title: this.Dealer_Changed_Title,
                    message: this.Dealer_Changed_Body,
                    variant: "error"
                  });
                  this.dispatchEvent(showToastEvent);
                  this.dispatchEvent(new CloseActionScreenEvent());
                }
              })
              .catch((error) => {
                const showToastEvent = new ShowToastEvent({
                  title: " ",
                  message: error.body.message,
                  variant: "error" 
                });
                this.dispatchEvent(showToastEvent);
                this.dispatchEvent(new CloseActionScreenEvent()); //dispatch evt
              });
          } else {
            const showToastEvent = new ShowToastEvent({
              title: "Required fields missing",
              message: "Please complete all required fields in wizard before staging.",
              variant: "error" // other variants: error, warning, info
            });
            this.dispatchEvent(showToastEvent);
            this.dispatchEvent(new CloseActionScreenEvent());
          }
        })
        .catch((error) => {
          //console.log(error);
          this.showSpinner = false;
        });
    }
  }

  navigateToRecordPage() {
    let sfdcBaseURL = window.location.origin;
    window.open(sfdcBaseURL + "/" + this.recordId, "_self");
  }

  makeOKSCallout() {
    doOksCallout({ stagingId: this.recordId })
      .then(() => {
        this.navigateToRecordPage();
      })
      .catch((error) => {
        //console.log(error);
        this.showSpinner = false;
        this.message = "Error: " + error.body.message;
      });
  }
}