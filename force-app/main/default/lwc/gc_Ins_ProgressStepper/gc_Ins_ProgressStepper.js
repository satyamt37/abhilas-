import { LightningElement, api, track, wire } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import getRequestDetails from "@salesforce/apex/gc_InsuranceController.getRequestDetails";
import getRequestHistory from '@salesforce/apex/gc_InsuranceController.getRequestHistory';

/* custom labels */
import GC_Customer_Information from "@salesforce/label/c.GC_INS_CustomerInformation";
import newCoverageRequest from "@salesforce/label/c.GC_Ins_NewCoverageRequest";
import GC_Equipment_Coverage_Requested from "@salesforce/label/c.GC_Equipment_Coverage_Requested";

const STEPS = [
  {
    number: "1",
    label: GC_Customer_Information,
    step: "information",
    completed: false
  },
  {
    number: "2",
    label: GC_Equipment_Coverage_Requested,
    step: "Coverage",
    completed: false,
    disabled: true
  }
];

export default class Gc_Ins_ProgressStepper extends NavigationMixin(LightningElement) {
  @api id;
  @api recordId;
  @track requestData = {};
  label = {
    newCoverageRequest
  }
  error;
  @track requestLoaded = false;
  @track steps = STEPS;
  @track isCustomerInformationVisible = true;
  @track currentStep = "information";
  @track hasRendered = false;
  @track isEquipmentCoverageVisible = false;
  progressBar = "0%";

  labels = {
    GC_Customer_Information,
    GC_Equipment_Coverage_Requested
  };

  connectedCallback() {
    // console.log('I am from resume request progess stepper');
    this.loadRequestData();
  }

  loadRequestData() {
    const timestamp = new Date().getMilliseconds(); // force a reload
    getRequestDetails({ requestId: this.recordId, timestamp: timestamp })
      .then((result) => {
        this.requestData = result;
      })
      .catch((error) => {
        this.error = error;
      })
      .finally(() => {
        this.requestLoaded = true;
      })

  }

  getUrlParamValue(url, key) {
    return new URL(url).searchParams.get(key);
  }
  handleNavigationClick(event) {
    // console.log('Back' + event.target.dataset.step);
    let step = event.target.dataset.step;
    if (step !== this.currentStep) {
      this.currentStep = step;
      if (step === "information") {
        let custDetails = this.template
          .querySelector("c-gc-_ins-_-equipment-coverage")
          .handlePrevScreen();

        //this.isCustomerInformationVisible = true;
        //this.isEquipmentCoverageVisible = false;

      } else if (step === "Coverage") {

        this.isCustomerInformationVisible = false;
        this.isEquipmentCoverageVisible = true;
        let custDetails = this.template
          .querySelector("c-gc-_-ins-_-customer-information")
          .handleSave(true);
      }
    }
    this.renderButtons();
  }

  renderedCallback() {
    if (!this.hasRendered) {
      this.hasRendered = true;
      this.renderButtons();
    }
  }

  handleClick(event) {
    let stepNumber = event.target.dataset.stepNumber;
    this.markStepCompleted(stepNumber);
  }

  markStepCompleted(stepNumber) {
    this.steps.forEach((step) => {
      if (step.number === stepNumber) {
        step.completed = true;
      }
    });
    this.renderButtons();
  }

  setProgressBar() {
    const completedSteps = this.steps.filter((step) => step.completed).length;
    let width = (completedSteps * (100 / this.steps.length)) == 50 ? 100 : (completedSteps * (100 / this.steps.length));
    // console.log('Progress bar: ' + width + '%');
    this.progressBar = `width: ${width}%`;
  }

  handleNext(event) {
    let updatedReq = event.detail.requestData;
    if (updatedReq) {
      this.requestData = JSON.parse(JSON.stringify(updatedReq));
    }
    if (event.detail.step === "Home") {
      this[NavigationMixin.Navigate]({
        type: "comm__namedPage",
        attributes: {
          name: "GC_Insurance__c"
        },
        state: {
          id: "home"
        }
      });
    } else if (event.detail.step === "Back") {
      let navPage = "Home";
      getRequestHistory({dt1: new Date().getMilliseconds()})
        .then(result => {
          if (result != null) {
            navPage = "GC_Insurance__c";
          }
          this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: {
              name: navPage
            }
          });
        }).catch((error) => {
          //console.log(error);
          const evt = new ShowToastEvent({
            title: "Error",
            message: error.message,
            variant: "error"
          });
          this.dispatchEvent(evt);
        });
    } else {
      this.isEquipmentCoverageVisible = true;
      this.isCustomerInformationVisible = false;
      this.steps[0].disabled = false;
      this.steps[1].disabled = false;
      this.steps[0].completed = true;
      this.currentStep = event.detail.step;
    }
    this.renderButtons();
  }

  handleSave(event) {
    //change as part of 40969
    this.steps[1].disabled = true;
    this.steps[0].completed = false;
    this.steps[1].completed = false;
  }

  handlePrev(event) {
    // console.log("prev");
    this.isEquipmentCoverageVisible = false;
    this.isCustomerInformationVisible = true;
    this.steps[0].disabled = false;
    this.steps[1].disabled = false;
    this.steps[0].completed = false;

    if (event.detail.step === "Home") {
      this[NavigationMixin.Navigate]({
        type: "comm__namedPage",
        attributes: {
          name: "Home"
        }
      });
    } else if (event.detail.step === "Back") {
      let navPage = "Home";
      getRequestHistory()
        .then(result => {
          if (result != null) {
            navPage = "GC_Insurance__c";
          }
          this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: {
              name: navPage
            }
          });
        }).catch((error) => {
          //console.log(error);
          const evt = new ShowToastEvent({
            title: "Error",
            message: error.message,
            variant: "error"
          });
          this.dispatchEvent(evt);
        });
    } else {
      this.currentStep = event.detail.step;
    }
    this.renderButtons();
  }

  handleCoverageChange(event) {
    const valueEntered = event.detail;
    if (valueEntered) {
      this.steps[1].disabled = false;
      this.steps[0].completed = true;
      this.steps[1].completed = true;
      this.renderButtons();
    }
  }

  renderButtons = () => {
    let steps = [];
    this.steps.forEach((step) => {
      step.className = this.getClassName(step);
      steps.push(step);
    });

    this.steps = steps;
    this.setProgressBar();
    this.currentStep =
      steps.find((step) => step.className.includes("slds-is-active"))?.step ||
      this.currentStep;
  };

  getClassName(step) {
    let classes = ["slds-progress__item"];
    if (step.step === this.currentStep) {
       //console.log("current step: " + this.currentStep);
      classes.push("slds-is-active");
    }
    if (step.completed && !step.disabled) {
      classes.push("slds-is-completed");
    }
    if (step.disabled) {
      classes.push("slds-is-disabled");
    }
    if (step.max) {
      classes.push("is-max");
    }
    return classes.join(" ");
  }



}