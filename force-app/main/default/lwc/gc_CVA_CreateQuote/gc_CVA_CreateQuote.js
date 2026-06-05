import { LightningElement, wire, track } from "lwc";
import { NavigationMixin, CurrentPageReference } from "lightning/navigation";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import getUserInfo from "@salesforce/apex/GC_CVA_Utilities.getUserInfo";
import getCvaQuote from "@salesforce/apex/GC_CVA_QuoteUtility.getCvaQuote";
import saveCvaQuote from "@salesforce/apex/GC_CVA_QuoteUtility.saveCvaQuote";
import acceptCvaOffer from "@salesforce/apex/GC_CVA_QuoteUtility.acceptCvaOffer";
import cloneCvaQuote from "@salesforce/apex/GC_CVA_QuoteUtility.cloneCvaQuote";
import getQuoteStepperItems from "@salesforce/apex/GC_CVA_CreateQuoteController.getQuoteStepperItems";
import calculateTax from "@salesforce/apex/GC_CVA_Vertex_API_Callout.vertexCallout";
import { loadStyle } from "lightning/platformResourceLoader";
import GC_CVA_CSS from "@salesforce/resourceUrl/GC_CVA_CSS";

import GC_CVA_Invalid_Quote from "@salesforce/label/c.GC_CVA_Invalid_Quote";

let VALID_STEPS = ["details", "offers", "summary", "contract_documents"];

export default class Gc_CVA_CreateQuote extends NavigationMixin(
  LightningElement
) {
  currentPageReference;
  urlStateParameters;
  id;
  @track firstStep;// = "details";
  @track quoteLoaded = null;
  @track isLoading = false;
  @track currentStep;// = "details";
  @track maxStep;
  @track maxIndex;
  @track quote = {};
  @track returnTo;
  @track section;
  @track fromClone = false;
  @track activeSections = [];
  @track VALID_STEPS;// = VALID_STEPS;
  @track dealerName;
  @track dealerId;
  @track participantOverride;
  @track isInternal;
  @track isDealer;
  isExpired = false;
  showUpdate = false;
  keepCurrentPageLoaded = false;
  connectedCallback() {
    loadStyle(this, GC_CVA_CSS + "/gcCvaCreateQuote.css");
    getQuoteStepperItems({})
    .then((result)=>{
      if(result){
        const quoteSteps = [];
        if(result.steps && Array.isArray(result.steps) && result.steps.length){
          result.steps.forEach((step)=>{
            quoteSteps.push(step.step);
          });
          this.VALID_STEPS = quoteSteps;
          this.maxIndex = quoteSteps.length - 1;
          if(!this.quoteLoaded || this.currentStep == quoteSteps[1]){
            this.currentStep = quoteSteps[0];
          }
          this.firstStep = quoteSteps[0];
          if(this.maxStep==null){
            this.maxStep = this.firstStep;
          }
        }

      }
    })
    .catch((error)=>{
      this.VALID_STEPS = VALID_STEPS;
      this.firstStep = VALID_STEPS[0];
      if(!this.quoteLoaded || this.currentStep == VALID_STEPS[1]){
        this.currentStep = VALID_STEPS[0];
      }
    })
    .finally(()=>{
      this.getUserInfo();
    })
  }

  disconnectedCallback() {
    this.quote = {};
    this.quoteLoaded = null;
  }

  getUserInfo(){
    getUserInfo().then((result) => {
			this.accountName = result.dealerName;
			this.isDealer = result.isDealer;
      this.isInternal = ! this.isDealer;
      if(!this.quoteLoaded && this.isDealer){
        this.dealerId = result.dealerId;
        this.dealerName = result.dealerName + ", " + result.dealerCode;
      }
		})
    .catch((error)=>{

    })
    .finally(()=>{
      this.setParametersBasedOnUrl();
    });
  }

  @wire(CurrentPageReference)
  getStateParameters(currentPageReference) {
    if (currentPageReference) {
      this.currentPageReference = currentPageReference;
      this.urlStateParameters = JSON.parse(
        JSON.stringify(currentPageReference.state)
      );
      // this.setParametersBasedOnUrl();
      /*if (this.maxStep == null) {
        this.maxStep = "details";
      }*/
    }
  }

  get newPageReference() {
    return Object.assign({}, this.currentPageReference, {
      state: this.urlStateParameters
    });
  }

  setParametersBasedOnUrl() {
    let id = this.urlStateParameters.id;
    let clone = this.urlStateParameters.clone;
    let step = this.urlStateParameters.step;
    let returnTo = this.urlStateParameters.returnTo;
    this.section = this.urlStateParameters.section;
    if (id && this.quoteLoaded != id) {
      this.isLoading = true;
      getCvaQuote({ oppId: id })
        .then((result) => {
          if (result && result.id && result.id === id) {
            this.id = id;
            this.quote = JSON.parse(JSON.stringify(result));
            //console.log(JSON.stringify(result));

            this.dealerId = this.quote.quoteDetail.dealerId;
            this.dealerName = this.quote.quoteDetail.dealerName;
            this.participantOverride = this.quote.quoteDetail.participantOverride;
            let expDate = new Date(this.quote.quoteDetail.expirationDate);
            this.isExpired = expDate <= Date.now() ? true : false;
            this.maxStep = this.getMaxStep();
            if (step && this.VALID_STEPS.includes(step)) {
              if (!this.maxStep || step != "contract_documents") {
                this.currentStep = step;
              } else {
                this.currentStep = this.maxStep;
              }
            }
            if (returnTo) {
              this.returnTo = returnTo;
            }
            if (this.isExpired) {
              this.currentStep = "contract_documents";
            }
          } else {
            this.throwError(GC_CVA_Invalid_Quote);
          }
        })
        .catch((error) => {
          this.throwError(error);
        })
        .finally(() => {
          this.quoteLoaded = id;
          this.isLoading = false;
        });
    } else if (clone) {
      this.isLoading = true;
      cloneCvaQuote({ oppId: clone })
        .then((result) => {
          if (result) {
            this.fromClone = true;
            this.quote = JSON.parse(JSON.stringify(result));
            this.dealerId = this.quote.quoteDetail.dealerId;
            this.dealerName = this.quote.quoteDetail.dealerName;
            this.participantOverride = this.quote.quoteDetail.participantOverride;
            this.maxStep = this.getMaxStep();
            if (step && this.VALID_STEPS.includes(step)) {
              if (!this.maxStep || step != "contract_documents") {
                this.currentStep = step;
              } else {
                this.currentStep = this.maxStep;
              }
            }
          } else {
            this.throwError(GC_CVA_Invalid_Quote);
          }
        })
        .catch((error) => {
          this.throwError(error);
        })
        .finally(() => {
          this.quoteLoaded = null;
          this.isLoading = false;
        });
    } else if (!id) {
      this.quoteLoaded = null;
    } else if (step) {
      this.maxStep = this.getMaxStep();
      if (step && this.VALID_STEPS.includes(step)) {
        if (!this.maxStep || step != "contract_documents") {
          this.currentStep = step;
        } else {
          this.currentStep = this.maxStep;
        }
      }
    }
  }

  refreshProducts(event){
    if(event && event.detail && event.detail.id && event.detail.id === this.quote.id && event.detail.products){
      this.quote.products = event.detail.products;
    }
  }

  acceptOffer(event){
    if(event && event.detail && event.detail.id && event.detail.id === this.quote.id && event.detail.offerId){
      let proceed = false;
      this.quote.products.forEach((product)=>{
        product.cvaOffers.forEach((offer)=>{
          if(offer.id == event.detail.offerId){
            proceed = true;
          }
        })
      });
      if(proceed){
        this.isLoading = true;
        this.keepCurrentPageLoaded = true;
        acceptCvaOffer({offerId : event.detail.offerId})
        .then((result)=>{
          if (result && result.id) {
            this.quote = JSON.parse(JSON.stringify(result));
            this.id = result.id;
          }
        })
        .catch((error) => {
          this.throwError(error);
        })
        .finally(() => {
          this.isLoading = false;
          this.keepCurrentPageLoaded = false;
        });
      } else {
        this.throwError(GC_CVA_Invalid_Quote);
      }
    }
  }

  saveStep(event) {
    let details = event.detail.quoteDetail;
    let offers = event.detail.products;
    let nextStep = event.detail.nextStep;
    let section = event.detail.section;
    let returnTo = event.detail.returnTo;
    let dontSave = event.detail.dontSave;
    let saveQuote = false;
    this.keepCurrentPageLoaded = false;
    if(! nextStep){
      this.keepCurrentPageLoaded = true;
    }
    if (details) {
      this.quote.quoteDetail = JSON.parse(JSON.stringify(details));
      this.dealerName = details.dealerName;
      this.dealerId = details.dealerId;
      this.participantOverride = details.participantOverride;
      if(! dontSave){
        saveQuote = true;
      }
    }
    if (offers) {
      this.quote.products = JSON.parse(JSON.stringify(offers));
      saveQuote = this.quote.id ? true : false;
      if (!saveQuote) {
        this.maxStep = nextStep;
      }
    }
    if (saveQuote) {
      // save our data
      debugger;
      this.isLoading = true;
      saveCvaQuote({ cvaQuoteMap: this.quote }).then((result) => {
        if (result && result.id) {
          this.quote = JSON.parse(JSON.stringify(result));
          this.id = result.id;
          calculateTax({ OppId: this.quote.id, offerId: null }).then((result) => {
            getCvaQuote({ oppId: this.id })
              .then((result) => {
                if (result && result.id) {
                  this.quote = JSON.parse(JSON.stringify(result));
                  this.id = result.id;
                  this.maxStep = this.getMaxStep();
                  if (this.returnTo) {
                    nextStep = this.returnTo;
                  }
                  this.handleNextStep(nextStep, section, returnTo);
                } else {
                  this.throwError(GC_CVA_Invalid_Quote);
                }
              })
              .catch((error) => {
                this.throwError(error);
              })
              .finally(() => {
                this.isLoading = false;
              });
          });
        }
      });
    } else {
      this.handleNextStep(nextStep, section, returnTo);
    }
  }

  handleNextStep(nextStep, section, returnTo) {
    if (nextStep) {
      if (this.VALID_STEPS.includes(nextStep)) {
        // this.currentStep = nextStep;
        let evt = {
          detail: {
            step: nextStep
          }
        };
        if (section) {
          evt.detail.section = section;
        }
        if (returnTo) {
          evt.detail.returnTo = returnTo;
        }
        this.handleNavigation(evt, true);
      } else if (/^GC_CVA_[a-zA-Z0-9_]+__c$/.test(nextStep)) {
        this[NavigationMixin.Navigate]({
          type: "comm__namedPage",
          attributes: {
            name: nextStep
          }
        });
      }
    }
  }

  handleNavigation(event, fromNext) {
    let navigate = fromNext;
    if (event.detail.step) {
      if (this.id) {
        navigate = true;
      } else {
        if (this.currentStep === "details") {
          if (event.detail.step === "offers"){
              navigate = true;
          } else if((
              event.detail.step === "summary" ||
              event.detail.step === "contract_documents") &&
            !fromNext
          ) {
            this.template
              .querySelector("c-gc-_-c-v-a-_-quote-details")
              .validateStep();
          }
        } else if (this.currentStep === "contract_documents") {
          navigate = true;
        } else if (this.currentStep === "summary") {
          navigate = true;
        } else if (
          this.currentStep === "offers" &&
          event.detail.step === "details"
        ) {
          navigate = true;
        }
      }
      if (navigate) {
        this.currentStep = event.detail.step;
        this.section = null;
        this.returnTo = null;
        if (event.detail.step === "details" && event.detail.section) {
          this.section = event.detail.section;
        }
        if (event.detail.returnTo) {
          this.returnTo = event.detail.returnTo;
        }
        this.urlStateParameters = JSON.parse(JSON.stringify(event.detail));
        if (this.id) {
          this.urlStateParameters.id = this.id;
        }
        this[NavigationMixin.Navigate](this.newPageReference, false);
      }
    }
  }

  throwError(message) {
    let msg;
    if(typeof message == "string"){
      msg = message;
    } else if(typeof message == "object" && message && message.body && message.body.message){
      msg = message.body.message;
    }
    if(msg){
      const event = new ShowToastEvent({
        title: msg,
        variant: "error"
      });
      this.dispatchEvent(event);
    }
  }

  getMaxStep() {
    let maxStep = this.firstStep;
    if (this.quote && this.quote.id) {
      maxStep = this.VALID_STEPS[1];
      let hasOffers = false;
      let hasAcceptedAllOffers = false;
      if (this.quote.products && this.quote.products.length) {
        hasAcceptedAllOffers = true;
        this.quote.products.forEach((product) => {
          if (!product.cvaOffers || !product.cvaOffers.length) {
            hasAcceptedAllOffers = false;
          } else {
            let hasAcceptedOffer = false;
            product.cvaOffers.forEach((offer) => {
              if (!hasAcceptedOffer) {
                hasAcceptedOffer = offer.accepted;
              }
              if (offer.selected || offer.accepted) {
                hasOffers = true;
              }
            });
            if (!hasAcceptedOffer) {
              hasAcceptedAllOffers = false;
            }
          }
        });
      }
      if (hasOffers) {
        maxStep = "summary";
      }
      if (hasAcceptedAllOffers) {
        maxStep = "contract_documents";
      }
    }
    return maxStep;
  }

  get nextStep(){
    let nextStep = "";
    const index = this.VALID_STEPS.indexOf(this.currentStep);
    if(index < this.maxIndex){
      nextStep = this.VALID_STEPS[index+1];
    }
    return nextStep;
  }

  get previousStep(){
    let previousStep = "";
    const index = this.VALID_STEPS.indexOf(this.currentStep);
    if(index > 0){
      previousStep = this.VALID_STEPS[index-1];
    }
    return previousStep;
  }

  get shouldShow(){
    return !this.isLoading || this.keepCurrentPageLoaded;
  }

  get currentStepDetails() {
    return this.currentStep === "details" && this.shouldShow;
  }

  get currentStepOffers() {
    return this.currentStep === "offers" && this.shouldShow;
  }

  get currentStepSummary() {
    return this.currentStep === "summary" && this.shouldShow;
  }

  get currentStepContractDocuments() {
    return this.currentStep === "contract_documents" && this.shouldShow;
  }
}