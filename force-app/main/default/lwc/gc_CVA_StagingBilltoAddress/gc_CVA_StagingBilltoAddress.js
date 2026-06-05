import { LightningElement, api, wire, track } from "lwc";
import getCVAEBSStaging from "@salesforce/apex/gc_CVA_StagingWizardController.getCVAEBSStaging";
import getCVAEBSAddress from "@salesforce/apex/gc_CVA_StagingWizardController.getAddresses";
import verifyAddresses from "@salesforce/apex/gc_CVA_StagingWizardController.verifyAddresses";
import updateEnteredAddress from "@salesforce/apex/gc_CVA_StagingWizardController.updateEnteredAddress";
import { NavigationMixin } from "lightning/navigation";
import saveStaging from "@salesforce/apex/gc_CVA_StagingWizardController.saveEBSBillAddress";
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
import GC_CVA_Billing_AddressDetails from "@salesforce/label/c.GC_CVA_Billing_AddressDetails";
import gc_CVA_Enter_County_Address from "@salesforce/label/c.gc_CVA_Enter_County_Address";
import gc_CVA_StagingCountyError from "@salesforce/label/c.gc_CVA_StagingCountyError";
import gc_CVA_County from "@salesforce/label/c.gc_CVA_County";

export default class Gc_CVA_StagingBilltoAddress extends NavigationMixin(
  LightningElement
) {
  _shipAddress = [];
  _ebsAddress = "";

  enteredAddress = {};
  enteredAddressUpdated = false;

  showSpinner = true;
  showPrevious = true;
  showNext = true;

  @track options;

  @api recordId;
  @track addList;
  @track stagingList;
  @track radiooption;
  selectedAlready = true;
  selectedRadio;
  hideEBSAddressSection = true;
  accountId;
  ebsBillToAddressId;
  enteredCounty = "";
  addressChanged = false;
  countyExists = false;
  editing = false;
  editBtnVariant = "neutral";
  applyToAll = false;
  // appliedToAll = false;;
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
    GC_CVA_Billing_AddressDetails,
    gc_CVA_Enter_County_Address,
    gc_CVA_StagingCountyError,
    gc_CVA_County
  };

  connectedCallback() {
    getCVAEBSStaging({
      recordId: this.recordId
    })
      .then((data) => {
        this.stagingList = data;
        this.enteredCounty = data[0].Bill_To_County__c
          ? data[0].Bill_To_County__c
          : "";
        this.accountId =
          data[0].Account_Name__c != null ? data[0].Account_Name__c : "";
        this.ebsBillToAddressId =
          data[0].CVA_EBS_Bill_To_Address__c != null
            ? data[0].CVA_EBS_Bill_To_Address__c
            : "";
        this.oppId = data[0].Opportunity_Name__c;
        this.verifyAddress(data[0].Opportunity_Name__c, "BILL_TO");
        this.getEBSAddress();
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

  getEBSAddress() {
    this.showSpinner = true;
    getCVAEBSAddress({
      stageId: this.recordId,
      siteUse: "BILL_TO",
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
            //     this.countyExists = true;
            //     this.template
            //       .querySelector(".county-input")
            //       .classList.add("slds-hide");
            //   }
            //   console.log('this._ebsAddres '+this._ebsAddress)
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

  // handleRadio(event) {
  //   let parseData = JSON.parse(JSON.stringify(this.stagingList));
  //   this._shipAddress = parseData;
  // }

  handleApplyToAll(event) {
    this.applyToAll = event.target.checked;
  }

  handleChange(event) {
    this._ebsAddress = event.target.dataset.id;
    let county = event.target.title;
    if (county) {
      // this.template.querySelector(".county-input").classList.add("slds-hide");
      this.countyExists = true;
    } else {
      this.countyExists = false;
      // this.template
      //   .querySelector(".county-input")
      //   .classList.remove("slds-hide");
    }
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
      let data = { nextScreen: "installAtAddress" };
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
    // if (this._ebsAddress != "" && this.enteredCounty != "") {
    //   this.showSpinner = true;
    //   this.handleSave(true);
    //   this.navigateToRecordPage();
    // }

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

  navigateToRecordPage() {
    let sfdcBaseURL = window.location.origin;
    window.open(sfdcBaseURL + "/" + this.recordId, "_self");
  }

  // handleSave(isNext) {
  //   saveStaging({
  //     stageId: this.recordId,
  //     addressId: this._ebsAddress,
  //     county: this.enteredCounty
  //   })
  //     .then((result) => {
  //       // Show success messsage
  //       const updatedData = {
  //         enteredCounty: this.enteredCounty,
  //         addressId: this._ebsAddress
  //       };
  //       const updatedDataEvent = new CustomEvent("updatedata", {
  //         detail: updatedData,
  //         bubbles: true
  //       });
  //       this.dispatchEvent(updatedDataEvent);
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
          siteType: "BILL_TO"
        });
      }
      //console.log("this._ebsAddres " + this._ebsAddress);
      await saveStaging({
        stageId: this.recordId,
        addressId: this.activeAddressId,
        county: this.enteredCounty,
        applyToAll: this.applyToAll,
        oppId: this.oppId
      });

      const updatedData = {
        enteredCounty: this.enteredCounty,
        addressId: this._ebsAddress
      };
      const updatedDataEvent = new CustomEvent("updatedata", {
        detail: updatedData,
        bubbles: true
      });
      this.dispatchEvent(updatedDataEvent);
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
    let data = { prevScreen: "shipToAddress" };
    const nextScreenEvent = new CustomEvent("prevscreen", { detail: data });
    this.dispatchEvent(nextScreenEvent);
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