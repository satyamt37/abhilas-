import { LightningElement, api, wire, track } from "lwc";
import getCVAEBSStaging from "@salesforce/apex/gc_CVA_StagingWizardController.getCVAEBSStaging";
import getCVAEBSAddress from "@salesforce/apex/gc_CVA_StagingWizardController.getAddresses";
import updateEnteredAddress from "@salesforce/apex/gc_CVA_StagingWizardController.updateEnteredAddress";
import verifyAddresses from "@salesforce/apex/gc_CVA_StagingWizardController.verifyAddresses";
import ID from "@salesforce/schema/CVA_EBS_Staging__c.Id";
import { NavigationMixin } from "lightning/navigation";
import saveStaging from "@salesforce/apex/gc_CVA_StagingWizardController.saveEBSShipAddress";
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
import GC_CVA_Ship_Address from "@salesforce/label/c.GC_CVA_Ship_Address";
import gc_CVA_Enter_County_Address from "@salesforce/label/c.gc_CVA_Enter_County_Address";
import gc_CVA_StagingCountyError from "@salesforce/label/c.gc_CVA_StagingCountyError";
import gc_CVA_County from "@salesforce/label/c.gc_CVA_County";

export default class Gc_CVA_StagingShiptoAddress extends NavigationMixin(
  LightningElement
) {
  enteredAddress = {};
  enteredAddressUpdated = false;
  _ebsAddress = "";
  countyChanged = false;
  showSpinner = true;
  showPrevious = true;
  showNext = true;
  @api prevButtonClicked;
  countyExists = false;
  @api showHeliosError = false;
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
    GC_CVA_Ship_Address,
    gc_CVA_Enter_County_Address,
    gc_CVA_StagingCountyError,
    gc_CVA_County
  };

  @track options;

  @api recordId;
  @track addList;
  @track stagingList;
  @track radiooption;
  @track accountType;
  selectedRadio;
  hideEBSAddressSection = true;
  selectedAlready = true;
  accountId;
  enteredCounty = "";
  editing = false;
  editBtnVariant = "neutral";

  connectedCallback() {
    getCVAEBSStaging({
      recordId: this.recordId
    })
      .then((data) => {
        this.stagingList = data;
        this.accountId =
          data[0].Account_Name__c != null ? data[0].Account_Name__c : "";
        this.enteredCounty = data[0].Ship_To_County__c
          ? data[0].Ship_To_County__c
          : "";
        this.oppId = data[0].Opportunity_Name__c;
        this.getEBSAddress();
        this.verifyAddress(data[0].Opportunity_Name__c, "SHIP_TO");
      })
      .catch((error) => {});
    this.showHeliosCalloutError();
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

  showHeliosCalloutError() {
    //console.log("89 " + this.showHeliosError);
    if (this.showHeliosError) {
      this.dispatchEvent(
        new ShowToastEvent({
          title: "Callout Failed",
          message:
            "Unable to retrieve machine hours and location from Helios. Provide values manually.",
          variant: "error"
        })
      );
    }
  }
  getEBSAddress() {
    this.showSpinner = true;
    getCVAEBSAddress({
      stageId: this.recordId,
      siteUse: "SHIP_TO",
      accId: this.accountId
    })
      .then((result) => {
        if (result.length > 0) {
          this.addList = result;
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
            //     this.template
            //       .querySelector(".county-input")
            //       .classList.add("slds-hide");
            //     this.countyExists = true;
            //   }
            // }
            this._ebsAddress = wrapperClassObject.id;
          });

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

  handleAddressUpdate(event) {
    this.enteredAddressUpdated = true;
    this.enteredAddress[event.target.name] = event.target.value;
    if (event.target.name == "county") {
      this.enteredCounty = event.target.value;
      this.countyChanged = true;
    }
  }

  handleChange(event) {
    let county = event.target.title;
    if (county) {
      // this.template.querySelector(".county-input").classList.add("slds-hide");
      this.countyExists = true;
    } else {
      this.countyExists = false;
      this.template
        .querySelector(".county-input")
        .classList.remove("slds-hide");
    }
    this._ebsAddress = event.target.dataset.id;
	this.addList.forEach((addr)=>{
		addr.selected = addr.id==event.target.dataset.id;
	});
	this.enteredAddressUpdated = event.target.dataset.type!='EBS';
    this.disableNext = false;
    this.showError = false;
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
      this.showSpinner = true;
      this.handleSave(true);
      let data = { nextScreen: "billToAddress" };
      const nextScreenEvent = new CustomEvent("nextscreen", { detail: data });
      this.dispatchEvent(nextScreenEvent);
    }
  }

  handleSaveExit() {
    //console.log(this.enteredCounty);
    if (!this.countyExists && this.enteredCounty == "") {
      this.dispatchEvent(
        new ShowToastEvent({
          title: "Error",
          message: this.label.gc_CVA_StagingCountyError,
          variant: "error"
        })
      );
    }
    if (this.countyExists) {
      this.showSpinner = true;
      this.handleSave(true);
      this.navigateToRecordPage();
    }

    if (!this.countyExists && this.enteredCounty != "") {
      this.showSpinner = true;
      this.handleSave(true);
      this.navigateToRecordPage();
    }
  }

  handleApplyToAll(event) {
    this.applyToAll = event.target.checked;
    //console.log(this.applyToAll);
  }

  navigateToRecordPage() {
    let sfdcBaseURL = window.location.origin;
    window.open(sfdcBaseURL + "/" + this.recordId, "_self");
  }

  // handleSave(isNext) {
  //   if(this.enteredAddressUpdated) {
  //     console.log('Entered address was changed');
  //     console.log(this.enteredAddress);
  //     updateEnteredAddress({
  //       newAddress: JSON.stringify(this.enteredAddress),
  //       siteType: 'SHIP_TO'
  //     }).then((result) => {
  //       console.log('Address updated');
  //     }).catch((error) => {
  //       this.error = error.message;
  //       this.dispatchEvent(
  //         new ShowToastEvent({
  //           title: "Error",
  //           message: this.error,
  //           variant: "error"
  //         })
  //       );
  //     });
  //   }
  //   saveStaging({
  //     stageId: this.recordId,
  //     addressId: this._ebsAddress,
  //     county: this.enteredCounty
  //   })
  //     .then((result) => {
  //       console.log('County updated');
  //     })
  //     .catch((error) => {
  //       this.error = error.message;
  //     });
  // }

  async handleSave(isNext) {
    try {
      if (this.enteredAddressUpdated) {
        await updateEnteredAddress({
          newAddress: JSON.stringify(this.enteredAddress),
          siteType: "SHIP_TO"
        });
      }
      //console.log(this.applyToAll);
      await saveStaging({
        stageId: this.recordId,
        addressId: this.activeAddressId,
        county: this.enteredCounty,
        applyToAll: this.applyToAll,
        oppId: this.oppId
      });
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
    if (
      this.countyChanged ||
      this.enteredCounty != "" ||
      this._ebsAddress != ""
    ) {
      this.showSpinner = true;
      this.handleSave(true);
      let data = { prevScreen: "quoteDetails" };
      const prevScreenEvent = new CustomEvent("prevscreen", { detail: data });
      this.dispatchEvent(prevScreenEvent);
    }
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