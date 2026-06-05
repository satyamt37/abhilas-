import { LightningElement, track, api } from "lwc";
import getDocusignRecipients from "@salesforce/apex/GC_CVA_QuoteUtility.getDocusignRecipients";
import saveDocusignRecipients from "@salesforce/apex/GC_CVA_QuoteUtility.saveDocusignRecipients";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { loadStyle } from "lightning/platformResourceLoader";
import GC_CVA_CSS from "@salesforce/resourceUrl/GC_CVA_CSS";

// custom labels
import GC_CVA_Valid_Email_Alert from "@salesforce/label/c.GC_CVA_Valid_Email_Alert";
import GC_CVA_Name from "@salesforce/label/c.GC_CVA_Name";
import GC_CVA_Email from "@salesforce/label/c.GC_CVA_Email";
import GC_CVA_Signor from "@salesforce/label/c.GC_CVA_Signor";
import GC_CVA_CCd_Recipients from "@salesforce/label/c.GC_CVA_CCd_Recipients";
import GC_CVA_Contract_Document_Recipients from "@salesforce/label/c.GC_CVA_Contract_Document_Recipients";
import GC_CVA_Maximum_of_4 from "@salesforce/label/c.GC_CVA_Maximum_of_4";

export default class Gc_CVA_ContractDocumentRecipients extends LightningElement {
  labels = {
    GC_CVA_Valid_Email_Alert,
    GC_CVA_Name,
    GC_CVA_Email,
    GC_CVA_Signor,
    GC_CVA_CCd_Recipients,
    GC_CVA_Contract_Document_Recipients,
    GC_CVA_Maximum_of_4
  };

  activeSections = ["recipients"];

  @track signor = {};
  @track recipients = [];
  @track hasSignor = false;
  signorIndex = 0;
  @track fieldsRequired = false;
  @track isLoaded = false;
  @track recipientKeys = {};
  @track name;
  @track email;
  _quote;
  _isExpired;

  @api
  get quote() {
    return this._quote;
  }
  set quote(value) {
    this._quote = JSON.parse(JSON.stringify(value));
    //console.log("_quote=> " + JSON.stringify(value));
    this.initRecipients();
  }

  @api
  get isExpired() {
    return this._isExpired;
  }
  set isExpired(value) {
    this._isExpired = value;
  }

  get recipientCount() {
    return this.recipients.length;
  }

  get deactivateForm() {
    if (this.isExpired) {
      return this.isExpired;
    }
    return this.recipients.length === 4; // max of 4
  }

  connectedCallback() {
    loadStyle(this, GC_CVA_CSS + "/gcCvaFormFieldStyles.css");
  }

  initRecipients() {
    if (this._quote && this._quote.id) {
      this.signor = {
        name: "",
        email: ""
      };
      this.hasSignor = false;
      while(this.signorIndex < this.quote.quoteDetail.contactDetails.length) {
        if(this.quote.quoteDetail.contactDetails[this.signorIndex].signor) {
          this.hasSignor = true;
          break;
        }
        this.signorIndex = this.signorIndex + 1;
      }
      if(!this.hasSignor){
        this.quote.quoteDetail.contactDetails[0].signor = true;
        this.signorIndex = 0;
      }
      this.recipients = [];
      this.recipientKeys = {};
      if (this._quote.quoteDetail && this._quote.quoteDetail.contactDetails) {
        let name = this._quote.quoteDetail.contactDetails[this.signorIndex].firstName
          ? this._quote.quoteDetail.contactDetails[this.signorIndex].firstName + " "
          : "";
        name += this._quote.quoteDetail.contactDetails[this.signorIndex].lastName
          ? this._quote.quoteDetail.contactDetails[this.signorIndex].lastName
          : "";
        name = name.trim();
        let email = this._quote.quoteDetail.contactDetails[this.signorIndex].email
          ? this._quote.quoteDetail.contactDetails[this.signorIndex].email
          : "";
        email = email.trim();
        if (name != "" && email != "") {
          this.signor = {
            name: name,
            email: email
          };
          this.hasSignor = true;
        }
      }
      this.loadRecipientList();
    }
  }

  loadRecipientList() {
    this.isLoaded = true;
    getDocusignRecipients({ oppId: this._quote.id })
      .then((result) => {
        this.setRecipients(result);
      })
      .catch((error) => {
        // console.log(error);
        this.throwError(error.body.message);
      })
      .finally(() => {
        this.isLoaded = true;
      });
  }

  setRecipients(result) {
    this.recipients = [];
    this.recipientKeys = {};
    if (result && result.length) {
      const instance = this;
      const recipients = [];
      result.forEach((recipient) => {
        const key = instance.generateUniqueKey();
        recipients.push({
          key: key,
          name: recipient.name,
          email: recipient.email
        });
      });
      this.recipients = recipients;
    }
  }

  addRecipient(event) {
    let isValid = true;
    this.fieldsRequired = true;
    const instance = this;
    window.setTimeout(function () {
      instance.template
        .querySelectorAll(".docusign-recipient-form")
        .forEach((field) => {
          if (isValid) {
            isValid = field.reportValidity();
          }
        });
      if (isValid) {
        let recipient = {};
        instance.template
          .querySelectorAll(".docusign-recipient-form")
          .forEach((field) => {
            recipient[field.name] = field.value;
          });
        recipient.key = instance.generateUniqueKey();
        instance.recipients.push(recipient);
        instance.updateRecipientList();
        instance.clearForm();
      }
      instance.fieldsRequired = false;
    }, 100);
  }

  removeRecipient(event) {
    const key = event.target.value;
    //console.log(key);
    if (key) {
      let recipients = [];
      this.recipients.forEach((recipient) => {
        if (recipient.key !== key) {
          recipients.push(recipient);
        }
      });
      this.recipients = recipients;
      this.updateRecipientList();
    }
  }

  clearForm() {
    this.fieldsRequired = false;
    this.template
      .querySelectorAll(".docusign-recipient-form")
      .forEach((field) => {
        field.value = "";
      });
  }

  updateRecipientList() {
    this.isLoaded = true;
    saveDocusignRecipients({
      oppId: this._quote.id,
      recipientList: this.recipients
    })
      .then((result) => {
        this.setRecipients(result);
      })
      .catch((error) => {
        // console.log(error);
        this.throwError(error.body.message);
      })
      .finally(() => {
        this.isLoaded = true;
      });
  }

  updateValue(event) {
    this[event.target.name] = event.detail.value;
  }

  throwError(message) {
    const event = new ShowToastEvent({
      title: message,
      variant: "error"
    });
    this.dispatchEvent(event);
  }

  //generate unique keys for each recipient
  generateUniqueKey() {
    let key = null;
    while (key === null || this.recipientKeys.hasOwnProperty(key)) {
      key = "xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx".replace(
        /[xy]/g,
        function (c) {
          var r = (Math.random() * 16) | 0,
            v = c == "x" ? r : (r & 0x3) | 0x8;
          return v.toString(16);
        }
      );
    }
    this.recipientKeys[key] = true; // add the new key to our map
    return key;
  }
}