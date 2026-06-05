import { LightningElement, api, wire } from "lwc";
import { getPicklistValues } from "lightning/uiObjectInfoApi";
import { getObjectInfo } from "lightning/uiObjectInfoApi";
import { updateRecord } from "lightning/uiRecordApi";
import getCVAEBSStaging from "@salesforce/apex/gc_CVA_StagingWizardController.getCVAEBSStaging";
import getCountryDetails from "@salesforce/apex/gc_CVA_StagingWizardController.getCountryDetails";
import makeHeliosCallout from "@salesforce/apex/gc_CVA_StagingWizardController.makeHeliosCallout";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import CONTRACTTYPE from "@salesforce/schema/CVA_EBS_Staging__c.Contract_Type__c";
import SALESCHANNEL from "@salesforce/schema/CVA_EBS_Staging__c.Sales_Channel__c";
import QUOTESOURCE from "@salesforce/schema/CVA_EBS_Staging__c.Quote_Source__c";
import CVASOURCE from "@salesforce/schema/CVA_EBS_Staging__c.CVA_Source__c";
import OPPORTUNTIY_NAME from "@salesforce/schema/CVA_EBS_Staging__c.Opportunity_Name__c";
import updateCVAEBSStaging from "@salesforce/apex/GC_CVA_StagingGenerationCallout.updateCVAEBSStaging";
import ACCOUNT_NAME from "@salesforce/schema/CVA_EBS_Staging__c.Account_Name__c";
import DEALER_NAME from "@salesforce/schema/CVA_EBS_Staging__c.Dealer_Name__c";
import DEALER_SUPPLIER_NUMBER from "@salesforce/schema/CVA_EBS_Staging__c.Dealer_Supplier_Number__c";
import QUOTE_NAME from "@salesforce/schema/CVA_EBS_Staging__c.Quote_Name__c";
import DEALER_CODE from "@salesforce/schema/CVA_EBS_Staging__c.Dealer_Code__c";
import SERIAL_NUMBER from "@salesforce/schema/CVA_EBS_Staging__c.Serial_Number__c";
import ID from "@salesforce/schema/CVA_EBS_Staging__c.Id";
import gc_CVA_MissingSerialNumberError from "@salesforce/label/c.gc_CVA_MissingSerialNumberError";
import gc_CVA_MissingSaleChannelError from "@salesforce/label/c.gc_CVA_MissingSaleChannelError";
import EBS_STAGING_OBJECT from "@salesforce/schema/CVA_EBS_Staging__c";

import { NavigationMixin } from "lightning/navigation";

export default class Gc_CVA_StagingQuoteDetails extends NavigationMixin(
  LightningElement
) {
  @api recordId;

  labels = {
    gc_CVA_MissingSerialNumberError,
    gc_CVA_MissingSaleChannelError
  };

  objectApiName = "CVA_EBS_Staging__c";
  contractType = CONTRACTTYPE;
  salesChannel = SALESCHANNEL;
  oppName = OPPORTUNTIY_NAME;
  accName = ACCOUNT_NAME;
  quoteName = QUOTE_NAME;
  dealerCode = "";
  dealerSupplierNumber = "";
  serialNumber;
  dealerName;
  showSerialNumberError = false;
  showSpinner = false;
  serial;
  showSalesChannelError = false;
  // dealerNotSelectedError = false;
  defaultRecordTypeId;
  dealerAccName;
  recordLoaded = false;
  newDealer;
  serialRegex = '';
  dealerCounty = '';
  showHeliosError = false;


  @wire(getPicklistValues, {
    recordTypeId: "012000000000000AAA",
    fieldApiName: CVASOURCE
  })
  cvaSourcePicklistValues;

  @wire(getObjectInfo, { objectApiName: EBS_STAGING_OBJECT })
  Function({ error, data }) {
    if (data) {
      this.defaultRecordTypeId = data.defaultRecordTypeId;
    } else if (error) {
      //console.log(error.message);
    }
  }

  connectedCallback() {
    getCVAEBSStaging({ recordId: this.recordId }) //recordId: "$recordId"
      .then((data) => {
        this.serialNumber =
          data[0].Serial_Number__c != null ? data[0].Serial_Number__c : "";
        this.dealerName = data[0].Dealer_Name__c;
        this.dealerCode =
          data[0].Dealer_Name__r.Dealer_Code_del__c != null
            ? data[0].Dealer_Name__r.Dealer_Code_del__c
            : "";
		this.dealerSupplierNumber = 
			data[0].Dealer_Supplier_Number__c != null
			? data[0].Dealer_Supplier_Number__c
			: "";
        this.saleschannelValue =
          data[0].Sales_Channel__c != null
            ? data[0].Sales_Channel__c
            : "Program Business";

        this.dealerAccName = data[0].Dealer_Name__r.Name;
        this.recordLoaded = true;
        if (data[0].Quote_Source__c == null) {
          if (
            data[0].Opportunity_Name__r.Transaction_Status__c === undefined ||
            data[0].Opportunity_Name__r.Transaction_Status__c === ""
          ) {
            this.quoteSourceValue = "MCF";
            this.cvaSourceValue =
              data[0].CVA_Source__c == null
                ? "Direct Sale"
                : data[0].CVA_Source__c;
          } else {
            this.quoteSourceValue = "CS";
            this.cvaSourceValue =
              data[0].CVA_Source__c == null ? "OLFM" : data[0].CVA_Source__c;
          }
        } else {
          this.quoteSourceValue = data[0].Quote_Source__c;
          this.cvaSourceValue = data[0].CVA_Source__c;
          if (this.quoteSourceValue == "MCF") {
            this.cvaSourceValue =
              data[0].CVA_Source__c == null
                ? "Direct Sale"
                : data[0].CVA_Source__c;
          }
          if (this.quoteSourceValue == "CS") {
            this.cvaSourceValue =
              data[0].CVA_Source__c == null ? "OLFM" : data[0].CVA_Source__c;
          }
        }
        if (data[0].Contract_Type__c == null) {
          this.contractTypeValue =
            data[0].Quote_Name__r.Equipment_Status__c === "New"
              ? "Quote - New"
              : "Quote - Used";
        } else {
          this.contractTypeValue = data[0].Contract_Type__c;
        }
      })
      .catch((error) => {
        console.log(error);
      });

      getCountryDetails({ recordId: this.recordId }) //recordId: "$recordId"
      .then((data) => {
       
        this.dealerCounty = data[0].Name;
        this.serialRegex = data[0].gc_cva_Serial_No_Reg__c;
      })
      .catch((error) => {
        console.log(error);
      });
    //this.cvaSourceValue ='CS';
    //this.contractTypeValue='';
    //this.salesChannelValue='';
  }

  // @wire(getCVAEBSStaging, { recordId: "$recordId" })
  // getStagingRecord({ data, error }) {
  //   if (data) {
  //     console.log("" + JSON.stringify(data[0]));
  //     this.serialNumber =
  //       data[0].Serial_Number__c != null ? data[0].Serial_Number__c : "";
  //     console.log("63 " + this.serialNumber);
  //     if (data[0].Quote_Source__c == null) {
  //       if (
  //         data[0].Opportunity_Name__r.Transaction_Status__c === undefined ||
  //         data[0].Opportunity_Name__r.Transaction_Status__c === ""
  //       )
  //         this.cvaSourceValue = "MCF";
  //       else this.cvaSourceValue = "CS";
  //     } else {
  //       this.cvaSourceValue = data[0].Quote_Source__c;
  //     }
  //     if (data[0].Contract_Type__c == null) {
  //       this.contractTypeValue =
  //         data[0].Quote_Name__r.Equipment_Status__c === "New"
  //           ? "Quote - New"
  //           : "Quote - Used";
  //     } else {
  //       this.contractTypeValue = data[0].Contract_Type__c;
  //     }
  //   } else if (error) {
  //     console.log(error);
  //   }
  // }
  get quoteSourceOptions() {
    return [
      { label: "MCF", value: "MCF" },
      { label: "CS", value: "CS" },
      { label: "REBOOK", value: "REBOOK" }
    ];
  }

  handleSave(isNext) {
    if (
      !this.validateSerialNumber(
        this.template.querySelector("[data-id='serial-no']").value
      )
    ) {
      this.showSerialNumberError = true;
      this.template.querySelector('[data-id="serial-no"]').className =
        "slds-has-error";
    } else {
      this.showSerialNumberError = false;
      this.template.querySelector('[data-id="serial-no"]').className = "";
      this.saveData(isNext);
    }
  }

  validateSerialNumber(key) {
    //console.log('this.dealerCounty --> ' + this.dealerCounty);
    //console.log('this.serialRegex --> ' + this.serialRegex);
    if(this.dealerCounty == 'US'){
      if(this.serialRegex != ''){
        const regex = new RegExp(this.serialRegex);
         
        var result = regex.test(key);
        console.log('result --> ' +result);
        console.log('key.length --> ' +key.length);
        if (result) {
          return true;
        }
        return false; // default
      }
      return true;
    }
    return true;
    
  }

  saveData(isNext) {
    const fields = {};
    fields[ID.fieldApiName] = this.recordId;
    fields[OPPORTUNTIY_NAME.fieldApiName] = this.template.querySelector(
      "[data-id='opp-name']"
    ).value;
    fields[ACCOUNT_NAME.fieldApiName] = this.template.querySelector(
      "[data-id='acc-name']"
    ).value;

    fields[DEALER_NAME.fieldApiName] =
      this.dealerName != null ? this.dealerName : "";
    fields[DEALER_CODE.fieldApiName] =
      this.dealerCode != null ? this.dealerCode : "";
	fields[DEALER_SUPPLIER_NUMBER.fieldApiName] = 
	  this.dealerSupplierNumber != null ? this.dealerSupplierNumber : "";
    fields[QUOTE_NAME.fieldApiName] = this.template.querySelector(
      "[data-id='quote-name']"
    ).value;
    fields[SERIAL_NUMBER.fieldApiName] = this.template.querySelector(
      "[data-id='serial-no']"
    ).value;
    fields[QUOTESOURCE.fieldApiName] = this.template.querySelector(
      "[data-id='quote-source']"
    ).value;
    fields[CVASOURCE.fieldApiName] = this.template.querySelector(
      "[data-id='cva-source']"
    ).value;
    fields[CONTRACTTYPE.fieldApiName] = this.template.querySelector(
      "[data-id='contract-type']"
    ).value;
    fields[SALESCHANNEL.fieldApiName] = this.template.querySelector(
      "[data-id='sales-channel']"
    ).value;

    const recordInput = { fields };
    updateRecord(recordInput)
      .then(() => {
        if (!isNext) {
          this.navigateToRecordPage();
        } else {
          this.makeGenerationCallout();
        }
      })
      .catch((error) => {
        this.dispatchEvent(
          new ShowToastEvent({
            title: "Error creating record",
            message: error.body.message,
            variant: "error"
          })
        );
      });
  }

  navigateToRecordPage() {
    // this[NavigationMixin.Navigate]({
    //   type: "standard__recordPage",
    //   attributes: {
    //     recordId: this.recordId,
    //     objectApiName: "CVA_EBS_Staging__c",
    //     actionName: "view"
    //   }
    // });

    let sfdcBaseURL = window.location.origin;
    window.open(sfdcBaseURL + "/" + this.recordId, "_self");
  }

  makeGenerationCallout() {
    const serialNo = this.template.querySelector("[data-id='serial-no']").value.toUpperCase();
    updateCVAEBSStaging({ serialNumber: serialNo, recordId: this.recordId })
      .then((result) => {
        // this.showSpinner = false;
        this.showSpinner = false;
        this.makeHeliosCall(serialNo, this.recordId);
        //console.log(this.showHeliosError);
      })
      .catch((error) => {
        //console.log(error);
      });
  }

  navigateToNextScreen(serialNum, showHeliosError) {
    let eventData = {
      serialNumber: serialNum,
      showHeliosError: showHeliosError,
      nextScreen: "shipToAddress"
    };
    const nextScreenEvent = new CustomEvent("nextscreen", {
      detail: eventData
    });
    this.dispatchEvent(nextScreenEvent);
  }

  handleNextButton() {
    let salesChannel = this.template.querySelector("[data-id='sales-channel']");
    if (salesChannel.value == null) {
      this.showSalesChannelError = true;
    } else {
      this.showSalesChannelError = false;
    }
    if (
      !this.validateSerialNumber(
        this.template.querySelector("[data-id='serial-no']").value
      )
    ) {
      this.showSerialNumberError = true;
      this.template.querySelector('[data-id="serial-no"]').className =
        "slds-has-error";
    } else {
      this.showSerialNumberError = false;
    }
    /* if (this.dealerNotSelectedError) {
      this.dispatchEvent(
        new ShowToastEvent({
          title: "Dealer not selected",
          message: "Please select a dealer to continue.",
          variant: "error"
        })
      );
    }

    if (this.dealerCode == "9000") {
      // console.log(this.template.querySelector("[data-id='dealer-name']").value);
      this.dispatchEvent(
        new ShowToastEvent({
          title: "Invalid dealer for booking.",
          message: "Select a new dealer to continue.",
          variant: "error"
        })
      );
    } else { */
      if (
        !this.showSerialNumberError &&
        !this.showSalesChannelError /* &&
        !this.dealerNotSelectedError */
      ) {
        this.handleSave(true);
        this.template.querySelector('[data-id="recordForm"]').className =
          "slds-hidden";
        this.showSpinner = true;
      }
    //}
  }

  handleSaveExit() {
    /* if (this.dealerNotSelectedError) {
      this.dispatchEvent(
        new ShowToastEvent({
          title: "Dealer not selected",
          message: "Please select a dealer to continue.",
          variant: "error"
        })
      );
    }
    if (this.dealerCode == "9000") {
      this.dispatchEvent(
        new ShowToastEvent({
          title: "Invalid dealer for booking.",
          message: "Select a new dealer to continue.",
          variant: "error"
        })
      );
    } else { */
      this.handleSave(false);
    //}
  }
/* 
  getNewDealer(event) {
    this.newDealer = event.detail;
    this.dealerAccName = this.newDealer.record.name;
    this.dealerName = this.newDealer.record.id;
    this.dealerCode =
      this.newDealer.record.code != null ? this.newDealer.record.code : "";
	this.dealerSupplierNumber = 
	  this.newDealer.record.supplier != null ? this.newDealer.record.supplier : "";
    this.dealerNotSelectedError = false;
  }

  handleDealerRemoved(event) {
    this.dealerNotSelectedError = true;
  } */

  makeHeliosCall(serialNo, stagingId) {
    makeHeliosCallout({ serialNumber: serialNo, stagingId: this.recordId })
    .then((result) => {
      if(result) {
        this.navigateToNextScreen(serialNo, this.showHeliosError);
      } else {
        this.showHeliosError = true;
        this.navigateToNextScreen(serialNo, this.showHeliosError);
      }
    })
    .catch((error) => {
      //console.log(error);
    });
  }
}