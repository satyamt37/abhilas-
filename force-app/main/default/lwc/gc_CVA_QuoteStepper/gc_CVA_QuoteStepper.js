import { LightningElement, api, track } from "lwc";
import { loadStyle } from "lightning/platformResourceLoader";
import GC_CVA_CSS from "@salesforce/resourceUrl/GC_CVA_CSS";
import getQuoteStepperItems from "@salesforce/apex/GC_CVA_CreateQuoteController.getQuoteStepperItems";

/* custom labels */
import GC_CVA_Quote_Details2 from "@salesforce/label/c.GC_CVA_Quote_Details2";
import GC_CVA_Asset_Details from "@salesforce/label/c.GC_CVA_Asset_Details";
import GC_CVA_Quote_Letter from "@salesforce/label/c.GC_CVA_Quote_Letter";
import GC_CVA_Quote_Summary from "@salesforce/label/c.GC_CVA_Quote_Summary";
import GC_CVA_Contract_Documents from "@salesforce/label/c.GC_CVA_Contract_Documents";
import GC_CVA_Contact_Details_1 from "@salesforce/label/c.GC_CVA_Contact_Details_1";
import GC_CVA_Address_Details_Button from "@salesforce/label/c.GC_CVA_Address_Details_Button";

const STEPS = [
  {
    number: "1",
    label: GC_CVA_Asset_Details,
    step: "offers"
  },
  {
    number: "2",
    label: GC_CVA_Quote_Details2,
    step: "details"
  },
  {
    number: "3",
    label: GC_CVA_Quote_Summary,
    step: "summary"
  },
  {
    number: "4",
    label: GC_CVA_Contract_Documents,
    step: "contract_documents"
  }
];

const SECTIONS = [
  {
    label: GC_CVA_Contact_Details_1,
    step: "details",
    section: "contact"
  },
  {
    label: GC_CVA_Address_Details_Button,
    step: "details",
    section: "address"
  }
];

export default class Gc_CVA_QuoteStepper extends LightningElement {
  @api id;
  @track steps;// = STEPS;
  @track sections;// = SECTIONS;
  objQuerySelector;

  labels = {
    GC_CVA_Quote_Details2,
    GC_CVA_Asset_Details,
    GC_CVA_Quote_Letter,
    GC_CVA_Quote_Summary,
    GC_CVA_Contract_Documents,
    GC_CVA_Contact_Details_1,
    GC_CVA_Address_Details_Button
  };

  _currentStep;
  _maxStep;
  _isExpired;
  @api get currentStep() {
    return this._currentStep;
  }
  set currentStep(val) {
    this._currentStep = val;
    this.renderButtons();
  }

  @api get maxStep() {
    return this._maxStep;
  }
  set maxStep(value) {
    this._maxStep = value;
    this.renderButtons();
  }

  @api
  get isExpired() {
    return this._isExpired;
  }
  set isExpired(value) {
    this._isExpired = value;
    this.renderButtons();
  }

  get isDisabled(){
    return this._isExpired || !this.id;
  }

  debugString = "debug: ";
  isButtonForCurrentStep;
  progressBar = "0%";
  @track stepsLoaded = false;

  connectedCallback() {
    loadStyle(this, GC_CVA_CSS + "/gcCvaQuoteStepper.css");
    getQuoteStepperItems({})
    .then((result)=>{
      if(result){
        const quoteSteps = [];
        const quoteSections = [];
        if(result.steps && Array.isArray(result.steps) && result.steps.length){
          result.steps.forEach((step)=>{
            quoteSteps.push({
              number: step.order + "",
              label: step.label,
              step: step.step
            });
          });
          this.steps = quoteSteps;
        } else {
          this.steps = STEPS;
        }
        if(result.sections && Array.isArray(result.sections) && result.sections.length){
          result.sections.forEach((section)=>{
            quoteSections.push({
              label: section.label,
              step: section.step,
              section: section.section
            });
          });
          this.sections = quoteSections;
        } else {
          this.sections = SECTIONS;
        }
      }
    })
    .catch((error) => {
      this.steps = STEPS;
      this.sections = SECTIONS;
    })
    .finally(()=>{
      this.stepsLoaded = true;
      this.renderButtons();
    })
  }

  handleNavigationClick(event) {
    let step = event.target.dataset.step;
    let section = event.target.dataset.section;
    let urlParams = {
      step: step
    };
    if (section) {
      urlParams.section = section;
      urlParams.returnTo = this.currentStep;
    }
    const navigationEvent = new CustomEvent("navigate", {
      detail: urlParams
    });
    this.dispatchEvent(navigationEvent);
    this.renderButtons();
  }

  get getDebugString() {
    this.debugString += " | " + "currentStep = " + this.currentStep;

    return this.debugString;
  }

  renderedCallback() {
    if (!this.hasRendered && this.stepsLoaded) {
      this.hasRendered = true;
      this.renderButtons();
    }
  }

  renderButtons = () => {
    if(this.stepsLoaded){
      let steps = [];
      let hasCurrent = false;
      let hasMax = false;
      let i = 0;
      this.steps.forEach((step) => {
        if (step.step === this.currentStep) {
          if(this.steps[0].step==step.step){
            step.complete = true;
          }
          step.current = true;
          hasCurrent = true;
        } else {
          step.current = false;
        }
        if (!hasCurrent) {
          step.complete = true;
          step.max = false;
        } else if (this.steps[i].complete || this.maxStep != this.steps[0].step) {
          //added so that completed steps stay highlighted in yellow when moving back to previous steps
          step.complete = true;
          step.max = false;
        } else {
          step.complete = false;
        }
        if (hasMax) {
          step.disabled = true;
        } else {
          step.disabled = false;
        }
        if (step.step === this.maxStep) {
          step.max = true;
          hasMax = true;
          this.setProgressBar(step.number);
        }
        if (this.isExpired && step.step != "contract_documents") {
          step.disabled = true;
        }
        step.className = this.getClassName(step);
        steps.push(step);
        i++;
      });
      this.steps = steps;
    }
  };

  getClassName(step) {
    let classes = ["slds-progress__item"];
    if (step.current) {
      classes.push("slds-is-active");
    }
    if (step.complete && !step.disabled) {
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

  setProgressBar(step) {
    this.progressBar = "width:" + (parseInt(step) - 1) * 33 + "%";
  }
}