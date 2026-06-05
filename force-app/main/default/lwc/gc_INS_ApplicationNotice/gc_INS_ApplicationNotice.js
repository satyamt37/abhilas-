import { LightningElement, api } from "lwc";
import gc_INS_ApplicationNotices from "@salesforce/label/c.gc_INS_ApplicationNotices";
import gc_INS_AppNoticeDisclaimer from "@salesforce/label/c.gc_INS_AppNoticeDisclaimer";
import GC_INS_AcknowledgeNote from "@salesforce/label/c.GC_INS_AcknowledgeNote";
import GC_INS_AcknowledgeNoteV2 from "@salesforce/label/c.GC_INS_AcknowledgeNoteNewVersion";
import isInsFeatureActive from '@salesforce/apex/GC_INS_Utility.isFeatureActive';

export default class gc_INS_ApplicationNotice extends LightningElement {
  label = {
    ApplicationNotices: gc_INS_ApplicationNotices,
    AppNoticeDisclaimer: gc_INS_AppNoticeDisclaimer,
    AcknowledgeNote: GC_INS_AcknowledgeNote,
    AcknowledgeNoteV2: GC_INS_AcknowledgeNoteV2
  };
  @api agreementData;
  agreementBody;
  sign;
  signedDate;
  acknowledge = false;
  isDirectCEPhase2Active = false;

  connectedCallback() {
    this.checkActiveFeatures();
    this.agreementBody = this.agreementData.agreementBody;
    this.signedDate =
      this.agreementData.signatureDate != null
        ? this.agreementData.signatureDate
        : null;
    this.sign = this.agreementData.agreementSignature
      ? this.agreementData.agreementSignature
      : null;
    this.acknowledge = this.agreementData.agreementAcceptance;
  }

  renderedCallback() {
    this.updateStatus("all");
    this.validateValues();
  }

  checkActiveFeatures(){
    isInsFeatureActive({
      featureName : 'Direct_CE_Phase2_Active'
    })
    .then (result =>{
      if(result){
        // console.log('activating flag');
        this.isDirectCEPhase2Active = true;
      }
    })
    .catch (error =>{
      // console.log('error getting flag value');
      this.isDirectCEPhase2Active = false;
    });
  }

  handleInputChange(event) {
    const value = event.target.value;
    const fieldName = event.target.name;
    this[fieldName] = value;
    if (event.target.classList.contains("addressOptionInfo")) {
      event.target.classList.remove("addressOptionInfo");
      event.target.classList.remove("required-data");
    } else {
      if (value == null || value == "" || value == "undefined") {
        event.target.classList.add("addressInfo");
        event.target.classList.add("required-data");
      } else {
        event.target.classList.remove("addressInfo");
        event.target.classList.remove("required-data");
      }
    }
    //console.log("value " + value);
    if (fieldName == "acknowledge") {
      this.acknowledge = event.target.checked;
    } else if (fieldName == "signature") {
      this.sign = value;
    } else if (fieldName == "signedDate") {
      this.signedDate = value;
    }

    this.validateValues();
  }

  validateValues() {
    if (this.isDirectCEPhase2Active) {
      this.enableSubmit();
      // console.log('submit enabled due to P2 flag');
    } else if (this.acknowledge && this.sign != "" && this.signedDate != null) {
      this.enableSubmit();
    } else {
      this.disableSubmit();
    }
  }

  enableSubmit() {
    this.dispatchEvent(
      new CustomEvent("enablesubmit", { detail: "applicationnotice" })
    );
  }

  disableSubmit() {
    this.dispatchEvent(
      new CustomEvent("disablesubmit", { detail: "applicationnotice" })
    );
  }

  @api saveData() {
    let data = {
      acknowledge: this.acknowledge,
      signedDate: this.signedDate,
      sign: this.sign
    };
    return data;
  }

  updateStatus(event) {
    if (event == "all") {
      this.template.querySelectorAll("lightning-input").forEach((child) => {
        let inputVal = child.value;

        if (inputVal == null || inputVal == "" || inputVal == "undefined") {
          child.classList.add("addressInfo");
          child.classList.add("required-data");
          if (child.name == "acknowledge") {
            child.classList.remove("addressInfo");
            child.classList.remove("required-data");
          }
        } else {
          child.classList.remove("addressInfo");
          child.classList.remove("required-data");
        }
      });
      this.template.querySelectorAll("lightning-combobox").forEach((child) => {
        let inputVal = child.value;
        if (inputVal == null || inputVal == "" || inputVal == "undefined") {
          child.classList.add("addressOptionInfo");
          child.classList.add("required-data");
        } else {
          child.classList.remove("addressOptionInfo");
          child.classList.remove("required-data");
        }
      });
    }
  }
  @api
  checkRequiedFields() {
       this.template.querySelectorAll("lightning-input").forEach((child) => {
            child.reportValidity();
       });
       this.template.querySelectorAll("lightning-combobox").forEach((child) => {
          child.reportValidity();
      });
      this.template.querySelectorAll("lightning-checkbox-group").forEach((child) => {
        child.reportValidity();
    });
    this.template.querySelectorAll("lightning-radio-group").forEach((child) => {
      child.reportValidity();
  });
}
}