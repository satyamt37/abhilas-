import { LightningElement, api, track } from "lwc";
// import { Flow } from "lightning/flowSupport";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { NavigationMixin } from "lightning/navigation";
import AssignRequestToQueue from "@salesforce/apex/gc_InsuranceController.AssignRequestToQueue";
import saveEquipments from "@salesforce/apex/GC_INS_EquipmentController.saveEquipments";
import saveRequest from "@salesforce/apex/gc_InsuranceController.saveRequest";
import saveAdditionalCoverageRequest from "@salesforce/apex/gc_InsuranceController.saveAdditionalCoverageRequest";
import saveApplicationNotice from "@salesforce/apex/gc_InsuranceController.saveApplicationNotice";
import invokeBridger from "@salesforce/apex/GC_INS_BridgerCallout.invokeBridger";
import GC_CVA_SaveExit from "@salesforce/label/c.GC_CVA_SaveExit";
import GC_INS_BACK from "@salesforce/label/c.GC_INS_BACK";
import GC_CVA_Submit from "@salesforce/label/c.GC_CVA_Submit";
import GC_Ins_ErrorHandling from "@salesforce/label/c.GC_Ins_ErrorHandling";
import GC_Equipment_Coverage_Requested from "@salesforce/label/c.GC_Equipment_Coverage_Requested";

export default class Gc_ins_EquipmentCoverage extends NavigationMixin(LightningElement) {
  @track showOptionalCoverage = false; //US 50145
  showSections = false;
  @api questionsData;
  additionalCoverageData;
  _request = {};
  requestDetail = {};
  hasRequestDetails = false;
  isLoading = false;
  isScrolled = false;
  noErrors = false;
  hasError = false;
  @track isBackClicked = false;
  // disableSubmit = true;
  disableSaveExit = false;
  disableBack = false;
  requestData;
  policyData;
  reqId;
  requestId;
  savedEquipmentData = {};

  policyDetailsError = true;
  equipmentError = true;
  additionalCoverageError = true;
  appNoticeError = true;
  isSubmit = false;

  label = {
    GC_Ins_ErrorHandling,
    GC_CVA_SaveExit,
    GC_INS_BACK,
    GC_CVA_Submit,
    GC_Equipment_Coverage_Requested
  };


  @api
  get request() {
    return this._request;
  }
  set request(value) {
    this._request = JSON.parse(JSON.stringify(value));
    if (
      this._request &&
      typeof this._request == "object" &&
      this._request.hasOwnProperty("requestDetail")
    ) {
      this.showSections = true;
      this.questionsData = this._request.equipment;
      this.additionalCoverageData = this._request.additionalCoverage;
      this.requestData = this._request.requestDetail;
      this.policyData = this._request.policyDetails;
      this.showOptionalCoverage = this._request.showOptionalCoverage;
      this.requestDetail = this._request.requestDetail;
      this.hasRequestDetails = true;
    }
  }

  renderedCallback() {
    if (!this.isscrolled) {
      this.isscrolled = true;
      window.scroll(0, 0);
    }
  }

  @api
  handleInputChange(event) {
    const value = event.target.value;
    const selectedEvent = new CustomEvent("coveragechange", {
      detail: value,
      bubbles: true,
      composed: true
    });
    this.dispatchEvent(selectedEvent);
  }

  enableSubmitButton(event) {
    if (event.detail == "equipment") {
      this.equipmentError = false;
    } else if (event.detail == "policydetails") {
      this.policyDetailsError = false;
    } else if (event.detail == "additionalcoverage") {
      this.additionalCoverageError = false;
    } else if (event.detail == "applicationnotice") {
      this.appNoticeError = false;
    }
  }

  disableSubmitButton(event) {
    if (event != null && event.detail == "equipment") {
      this.equipmentError = true;
    } else if (event != null && event.detail == "additionalcoverage") {
      this.additionalCoverageError = true;
    }
    // this.disableSubmit = true;
  }

  handleOnChange(event) {


    if (this.request.customerRequest) {
      this.saveApplicationNoticeData();
    }

    if (event.detail == "equipment") {
      this.equipmentError = false;
    } else if (event.detail == "policydetails") {
      this.policyDetailsError = false;
    } else if (event.detail == "additionalcoverage") {
      this.additionalCoverageError = false;
    } else if (event.detail == "applicationnotice") {
      this.appNoticeError = false;
    }

    if (
      !this.equipmentError &&
      !this.policyDetailsError &&
      !this.additionalCoverageError &&
      ((this.request.customerRequest && !this.appNoticeError) ||
        (!this.request.customerRequest && this.appNoticeError))
    ) {
       this.hasError = false;
    }
  }

  handleVerifyErros(event) {
    this.noErrors = event.detail;
  }

  saveEquipmentData(event) {
    //this.disableSubmitButton();
    this.request.equipment = event.detail.equipment;
    this.request.policyTerm = event.detail.policyTerm;
    this.request.policyNumber = event.detail.policyNumber;
    this.request.hasCurrentPolicy = event.detail.hasCurrentPolicy;
    this.request.isSubmitRequest = this.isSubmit;
    let jsonBody = JSON.stringify(this.request); // Create CustomEvent here.
    const parsedData = JSON.parse(jsonBody);

    // Parse the inner JSON string within the 'equipment' field
    parsedData.equipment = JSON.parse(this.request.equipment);
    // parsedData.requestDetail = JSON.parse(this.request.requestDetail);
    if (event.detail.equipmentToDelete) {
      parsedData.equipmentToDelete = event.detail.equipmentToDelete;
    }
    // Stringify the entire object
    const jsonString = JSON.stringify(parsedData);
    this.reqId = event.detail.id;
    //this.request.requestDetail.lossHistoryDetails = null;

    this.request = {
      ...this.request,
      requestDetail: {
          ...this.request.requestDetail,
          lossHistoryDetails: null
      }
    };
    
    let tempReq = {
      customerRequest: this.request.customerRequest,
      isSubmitRequest: this.request.isSubmitRequest,
      id: this.request.id,
      requestDetail: this.request.requestDetail
    };

    console.log('LOG:' + JSON.stringify(tempReq));
     
    saveRequest({ requestData: tempReq })
      .then(() => {
     saveEquipments({ request: jsonString, isSubmit: this.isSubmit })
          .then((data) => {
          this.navigateToHomePage();
          })
         .catch((error) => {
         console.log(error);
         });
      })
      .catch((error) => {
        console.log(error);
       this.showMessage("Error", error.message, "error");
     });
  }

   navigateToHomePage() {
    this[NavigationMixin.Navigate]({
      type: "comm__namedPage",
      attributes: {
        name: "GC_Insurance__c"
      },
         state: {
          id: "dashboard"
         }
    });
  }

  @api handlePrevScreen() {
    debugger;
    //console.log('handlePrevScreen called');
    this.isBackClicked = true;
    this.disableSubmitButton(null);
    this.handleSaveAndExit();
    this.dispatchEvent(
      new CustomEvent("prev", { detail: { step: "information" } })
    );
    this.isBackClicked = false;
    //console.log('handlePrevScreen end');
    debugger;
  }

  saveAdditionalCoverage() {
    let additionalCoverage = {};
    let addtnlCvrg = this.template
      .querySelector("c-gc-_-ins-_-additional-coverage")
      .getCoverageValues();
    additionalCoverage.id = this.request.id;
    additionalCoverage.borrowedEquipmentCoverage =
      addtnlCvrg.borrowedEquipCoverage;
    additionalCoverage.machRentAnnually = addtnlCvrg.annualRentals;
    additionalCoverage.rentedEquipTypes = addtnlCvrg.equipmentTypes;
    additionalCoverage.otherRentedEquip = addtnlCvrg.otherEquipDescription;
    additionalCoverage.rentedAvgVal = addtnlCvrg.averageValue;
    additionalCoverage.rentedHighVal = addtnlCvrg.highestValue;
    additionalCoverage.rentedDesiredVal = addtnlCvrg.desiredLimit;
    additionalCoverage.rentedDeductible1 = addtnlCvrg.deductible1;
    additionalCoverage.rentedPerOccurence = addtnlCvrg.perOccurenceLimit;
    additionalCoverage.rentedPerEmployee = addtnlCvrg.perEmployeeLimit;
    additionalCoverage.rentedDeductiblelimit = addtnlCvrg.deductibleLimit;
    additionalCoverage.annualRentCost = addtnlCvrg.totalCost;
    additionalCoverage.miscToolsCoverage = addtnlCvrg.miscToolsCoverage;
    additionalCoverage.toolsLimitDeduct = addtnlCvrg.limitAndDeductible;
    additionalCoverage.requestedDeduct = addtnlCvrg.maxLimit;
    additionalCoverage.requestedPolicyDate = addtnlCvrg.requestedPolicyDate;
    this.request.additionalCoverage = additionalCoverage;

    console.log('Additional Coverage Log:' + JSON.stringify(this.request.additionalCoverage));
    saveAdditionalCoverageRequest({
      requestData: JSON.stringify(this.request.additionalCoverage)
    })
      .then((data) => {console.log('Apex response:', data);
      })
      .catch((error) => {
        //console.log(error);
      });
  }

  saveApplicationNoticeData() {
    let appNoticeData = {};
    let appNotice = this.template
      .querySelector("c-gc-_-i-n-s-_-application-notice")
      .saveData();
    //console.log("274");
    //console.log(appNotice);
    appNoticeData.sign = appNotice.sign;
    appNoticeData.signedDate = appNotice.signedDate;
    appNoticeData.acknowledge = appNotice.acknowledge;
    appNoticeData.id = this.request.id;
    this.request.applicationNotice = appNoticeData;
    saveApplicationNotice({
      appNotice: JSON.stringify(this.request.applicationNotice)
    })
      .then((data) => {})
      .catch((error) => {
        //console.log(error);
      });
  }

  // US 31676
  handleSave() {
    const childComponent = this.template.querySelector(
      "c-gc-_-i-n-s-_-add-equipments"
    );
    childComponent.validateEquipmentCards();
    if (
      this.equipmentError ||
      this.policyDetailsError ||
      this.additionalCoverageError ||
      !((this.request.customerRequest && !this.appNoticeError) ||
        (!this.request.customerRequest && this.appNoticeError))
    ) {
      // Required fields check US40614
      this.hasError = true;
      this.template.querySelector("c-gc-_-i-n-s-_-add-equipments").checkRequiedFields();
      this.template.querySelector("c-gc-_-ins-_-additional-coverage").checkRequiedFields();      
    } else {
      this.disableAllButtons();
      this.isLoading = true;
      this.isSubmit = true;

      this.saveAdditionalCoverage();
      childComponent.saveEquipmentData();
      if (this.request.customerRequest) {
        this.saveApplicationNoticeData();
      }

      invokeBridger({ requestId: this.request.id })
        .then(() => {
          //console.log('Callout Completed');
          //console.log(GC_INS_BridgerCalloutSent);
          AssignRequestToQueue({ requestId: this.request.id })
            .then((data) => {
              //console.log("Assign Request To Queue success");
              })
            .catch((error) => {
              //console.log("Assign Request To Queue error");
          });
        })
        .catch((error) => {
          //console.log("Bridger callout error: ");
          //console.log(error);
        });
    }
  }

  handleSaveAndExit() {
    this.disableAllButtons();
    this.dispatchEvent(new CustomEvent("save"));
    const childComponent = this.template.querySelector(
      "c-gc-_-i-n-s-_-add-equipments"
    );
    const additionalCoverage = this.template.querySelector(
      "c-gc-_-ins-_-additional-coverage"
    );
    const applicationNotice = this.template.querySelector(
      "c-gc-_-i-n-s-_-application-notice"
    );
    
    childComponent.handleSaveAndExit();
    this.saveAdditionalCoverage();
    if (this.request.customerRequest) {
      this.saveApplicationNoticeData();
    }
  }

  showMessage(titleText, messageText, variant) {
    const evt = new ShowToastEvent({
      title: titleText,
      message: messageText,
      variant: variant
    });
    this.dispatchEvent(evt);
  }

  disableAllButtons() {
    this.disableSubmitButton(null);
    this.disableSaveExit = true;
    this.disableBack = true;
  }
  
 handleClearError() {
        this.hasError = false;
        //this.errorMessage = '';
    }

}