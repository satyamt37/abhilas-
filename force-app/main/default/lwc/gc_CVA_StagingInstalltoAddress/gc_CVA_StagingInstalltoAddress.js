import { LightningElement, api, wire, track } from "lwc";
import getCVAEBSStaging from "@salesforce/apex/gc_CVA_StagingWizardController.getCVAEBSStaging";
import getCVAEBSAddress from "@salesforce/apex/gc_CVA_StagingWizardController.getAddresses";
import updateEnteredAddress from "@salesforce/apex/gc_CVA_StagingWizardController.updateEnteredAddress";
import verifyAddresses from "@salesforce/apex/gc_CVA_StagingWizardController.verifyAddresses";
import ID from "@salesforce/schema/CVA_EBS_Staging__c.Id";
import { NavigationMixin } from "lightning/navigation";
import saveStaging from "@salesforce/apex/gc_CVA_StagingWizardController.saveEBSInstallAtAddress";
import createPartyRequest from "@salesforce/apex/GC_CVA_EBS_CreateParty_Callout.createPartyRequest";
import { getRecord, notifyRecordUpdateAvailable } from "lightning/uiRecordApi";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

import GC_CVA_Address_Line_1 from "@salesforce/label/c.GC_CVA_Address_Line_1";
import GC_CVA_Address_Line_2 from "@salesforce/label/c.GC_CVA_Address_Line_2";
import GC_CVA_City from "@salesforce/label/c.GC_CVA_City";
import GC_CVA_State from "@salesforce/label/c.GC_CVA_State";
import GC_CVA_Zip_Postal_Code from "@salesforce/label/c.GC_CVA_Zip_Postal_Code";
import GC_CVA_Source from "@salesforce/label/c.GC_CVA_Source";
import GC_CVA_Choose_Address from "@salesforce/label/c.GC_CVA_Choose_Address";
import GC_CVA_Entered_Address from "@salesforce/label/c.GC_CVA_Entered_Address";
import GC_CVA_EBS_Address from "@salesforce/label/c.GC_CVA_EBS_Address";
import GC_CVA_Install_Address from "@salesforce/label/c.GC_CVA_Install_Address";
import gc_CVA_Enter_County_Address from "@salesforce/label/c.gc_CVA_Enter_County_Address";
import gc_CVA_StagingCountyError from "@salesforce/label/c.gc_CVA_StagingCountyError";
import GC_CVA_Processing_Error from "@salesforce/label/c.GC_CVA_Processing_Error";
import gc_CVA_County from "@salesforce/label/c.gc_CVA_County";

export default class Gc_CVA_StagingInstalltoAddress extends NavigationMixin(
  LightningElement
) {
  _shipAddress = [];
  _ebsAddress = "";
  enteredCounty = "";

  enteredAddress = {};
  enteredAddressUpdated = false;

  countyChanged = false;
  showSpinner = true;
  showPrevious = true;
  showNext = true;
  countyExists = false;
  editing = false;
  editBtnVariant = "neutral";
  applyToAll = false;
  oppId;

  label = {
    GC_CVA_Address_Line_1,
    GC_CVA_Address_Line_2,
    GC_CVA_City,
    GC_CVA_State,
    GC_CVA_Zip_Postal_Code,
    //
    GC_CVA_Source,
    GC_CVA_Choose_Address,
    GC_CVA_Entered_Address,
    GC_CVA_EBS_Address,
    GC_CVA_Install_Address,
    gc_CVA_Enter_County_Address,
    gc_CVA_StagingCountyError,
    gc_CVA_County
  };

  @track options;

  @api recordId;
  @track addList;
  @track stagingList;
  @track radiooption;
  selectedRadio;
  hideEBSAddressSection = true;
  selectedAlready = true;
  accountId;
  error;

  connectedCallback() {
    getCVAEBSStaging({
      recordId: this.recordId
    })
      .then((data) => {
        this.stagingList = data;
        this.enteredCounty = data[0].Install_At_County__c
          ? data[0].Install_At_County__c
          : "";
        this.accountId =
          data[0].Account_Name__c != null ? data[0].Account_Name__c : "";
        this.oppId = data[0].Opportunity_Name__c;
        this.getEBSAddress();
        this.verifyAddress(data[0].Opportunity_Name__c, "INSTALL_AT");
      })
      .catch((error) => {
        //console.log(error);
      });
  }

  verifyAddress(oppId, siteUse) {
    verifyAddresses({ oppId: oppId, siteUse: siteUse }).then((data) => {
      if (data) {
        this.applyToAll = true;
      } else {
        this.applyToAll = false;
      }
    });
  }

  disableNext = true;

  getEBSAddress() {
    this.showSpinner = true;
    getCVAEBSAddress({
      stageId: this.recordId,
      siteUse: "INSTALL_AT",
      accId: this.accountId
    })
      .then((result) => {
        if (result.length > 0) {
          result.forEach((wrapperClassObject) => {
            if (wrapperClassObject.type == "Entered") {
              this.enteredAddress = wrapperClassObject;
            }
            // if (wrapperClassObject.selected == true) {
            //   if (wrapperClassObject.quoteSource == "MCF") {
            //     this.template
            //       .querySelector(".county-input")
            //       .classList.remove("slds-hide");
            //   } else {
            //     this.countyExists = true;
            //     this.template
            //       .querySelector(".county-input")
            //       .classList.add("slds-hide");
            //   }
            // }
            this._ebsAddress = wrapperClassObject.id;
          });

          this.addList = result;
          this.hideEBSAddressSection = false;
          this.selectedAlready = false;
        } else {
          this.selectedAlready = true;
        }
      })
      .catch((error) => {
        this.error = error.message;
      })
      .finally(() => {
        this.showSpinner = false;
      });
  }
  handleRadio(event) {
    let parseData = JSON.parse(JSON.stringify(this.stagingList));
    this._shipAddress = parseData;
  }

  handleChange(event) {
    let county = event.target.title;
    if (county) {
      this.countyExists = true;
    } else {
      this.countyExists = false;
    }
    this._ebsAddress = event.target.dataset.id;
	this.addList.forEach((addr)=>{
		addr.selected = addr.id==event.target.dataset.id;
	});
	this.enteredAddressUpdated = event.target.dataset.type!='EBS';
  }

  handleAddressUpdate(event) {
    this.enteredAddressUpdated = true;
    this.enteredAddress[event.target.name] = event.target.value;
    if (event.target.name == "county") {
      this.enteredCounty = event.target.value;
      this.countyChanged = true;
    }
  }

  handleApplyToAll(event) {
    this.applyToAll = event.target.checked;
  }

  handleNextButton() {
    if (!this.countyExists && this.enteredCounty === "") {
      this.dispatchEvent(
        new ShowToastEvent({
          title: "Error",
          message: this.label.gc_CVA_StagingCountyError,
          variant: "error"
        })
      );
    } else if (
      this._ebsAddress == this.enteredAddress.id &&
      (this.enteredAddress.addressLine1 == "" ||
        this.enteredAddress.addressLine1 == null ||
        this.enteredAddress.city == "" ||
        this.enteredAddress.city == null ||
        this.enteredAddress.county == "" ||
        this.enteredAddress.county == null ||
        this.enteredAddress.state == "" ||
        this.enteredAddress.state == null ||
        this.enteredAddress.zipPostalCode == "" ||
        this.enteredAddress.zipPostalCode == null)
    ) {
      let missingField = "missing address field";
      if (
        this.enteredAddress.addressLine1 == "" ||
        this.enteredAddress.addressLine1 == null
      ) {
        missingField = this.label.GC_CVA_Address_Line_1.toLowerCase();
      } else if (
        this.enteredAddress.city == "" ||
        this.enteredAddress.city == null
      ) {
        missingField = this.label.GC_CVA_City.toLowerCase();
      } else if (
        this.enteredAddress.state == "" ||
        this.enteredAddress.state == null
      ) {
        missingField = this.label.GC_CVA_State.toLowerCase();
      } else if (
        this.enteredAddress.zipPostalCode == "" ||
        this.enteredAddress.zipPostalCode == null
      ) {
        missingField = this.label.GC_CVA_Zip_Postal_Code.toLowerCase();
      }
      this.dispatchEvent(
        new ShowToastEvent({
          title: "Error",
          message: "Please enter the " + missingField + " before proceeding.",
          variant: "error"
        })
      );
    } else {
    this.handleSave(true);
    }
  }

  handleSaveExit() {
    if (!this.countyExists && this.enteredCounty == "") {
      this.dispatchEvent(
        new ShowToastEvent({
          title: "Error",
          message: this.label.gc_CVA_StagingCountyError,
          variant: "error"
        })
      );
    }
    //console.log(this.enteredCounty);
    if (!this.countyExists && this.enteredCounty != "") {
      this.showSpinner = true;
      this.handleSave(false);
    }

    if (this.countyExists) {
      this.showSpinner = true;
      this.handleSave(false);
    }
  }

  navigateToRecordPage() {
    let sfdcBaseURL = window.location.origin;
    window.open(sfdcBaseURL + "/" + this.recordId, "_self");
  }

  // handleSave(isNext) {
  //   this.showSpinner = true;
  //    saveStaging({
  //     stageId: this.recordId,
  //     addressId: this._ebsAddress,
  //     county: this.enteredCounty
  //   })
  //     .then((result) => {
  //     createPartyRequest({
  //         stagingId: this.recordId
  //       })
  //         .then((result) => {
  //           this.showSpinner = false;
  //           if (result && result.isSuccess) {
  //             if (isNext) {
  //               this.showSpinner = true;
  //               let data = { nextScreen: "cvaDetailsScreen" };
  //               const nextScreenEvent = new CustomEvent("nextscreen", {
  //                 detail: data
  //               });
  //               this.dispatchEvent(nextScreenEvent);
  //             } else {
  //               this.navigateToRecordPage();
  //             }
  //           } else {
  //             if (result) {
  //               this.error = result.message;
  //             } else {
  //               this.error = GC_CVA_Processing_Error;
  //             }
  //             this.showCalloutError();
  //           }
  //         })
  //         .catch((error) => {
  //           this.error = error.body.message;
  //           this.showCalloutError();
  //         });
  //       // Show success messsage
  //     })
  //     .catch((error) => {
  //       this.error = error.message;
  //     });
  //    let data = { nextScreen: "cvaDetailsScreen" };
  //   const nextScreenEvent = new CustomEvent("nextscreen", { detail: data });
  //   this.dispatchEvent(nextScreenEvent);
  // }

  async handleSave(isNext) {
    try {
      this.showSpinner = true;
      if (this.enteredAddressUpdated) {
        await updateEnteredAddress({
          newAddress: JSON.stringify(this.enteredAddress),
          siteType: "INSTALL_AT"
        });
      }
      //console.log("318 " + this.applyToAll);
      await saveStaging({
        stageId: this.recordId,
        addressId: this.activeAddressId,
        county: this.enteredCounty,
        applyToAll: this.applyToAll,
        oppId: this.oppId
      });
      let result = await createPartyRequest({ stagingId: this.recordId });
      this.showSpinner = false;
      if (result && result.isSuccess) {
        if (isNext) {
          this.showSpinner = true;
          let data = { nextScreen: "cvaDetailsScreen" };
          const nextScreenEvent = new CustomEvent("nextscreen", {
            detail: data
          });
          this.dispatchEvent(nextScreenEvent);
        } else {
          this.navigateToRecordPage();
        }
      } else {
        if (result) {
          this.error = result.message;
        } else {
          this.error = GC_CVA_Processing_Error;
        }
        this.showCalloutError();
      }
    } catch (error) {
      this.dispatchEvent(
        new ShowToastEvent({
          title: "Error",
          message: error.message,
          variant: "error"
        })
      );
    }
  }

  handlePrevButton() {
    let data = { prevScreen: "billToAddress" };
    const nextScreenEvent = new CustomEvent("prevscreen", { detail: data });
    this.dispatchEvent(nextScreenEvent);
  }

  showCalloutError() {
    this.showSpinner = false;
    this.dispatchEvent(
      new ShowToastEvent({
        title: "Error",
        message: this.error,
        variant: "error"
      })
    );
  }

  handleEditToggle() {
    this.editing = !this.editing;
    this.editBtnVariant = this.editing ? "warning" : "neutral";
  }

  get recordFormClass() {
    if (this.showSpinner) {
      return "slds-hidden";
    } else {
      return "";
    }
  }

  get activeAddressId(){
	let activeId;
	this.addList.forEach((addr)=>{
		if(addr.selected){
			activeId = addr.id;
		}
	});
	return activeId;
  }
}