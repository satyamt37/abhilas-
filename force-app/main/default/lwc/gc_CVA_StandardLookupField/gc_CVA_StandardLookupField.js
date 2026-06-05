// customLookupField.js
import fetchAccount from "@salesforce/apex/gc_CVA_StagingWizardController.fetchAccounts";
import { api, LightningElement, track, wire } from "lwc";
import { loadStyle } from "lightning/platformResourceLoader";
import GC_CVA_CSS from "@salesforce/resourceUrl/GC_CVA_CSS";

export default class customLookUp extends LightningElement {
  @api objName;
  @api iconName;
  @api filter = "";
  @api searchPlaceholder = "Search";
  @api record;
  @track selectedName;
  @track records;
  @track isValueSelected;
  @track blurTimeout;

  searchTerm;
  //css
  @track boxClass =
    "slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-has-focus";
  @track inputClass = "";

  connectedCallback() {
    loadStyle(this, GC_CVA_CSS + "/gcCvaStandardLookupField.css");
    if (this.record) {
      this.isValueSelected = true;
      this.selectedName = this.record;
    }
  }

  handleClick() {
    this.searchTerm = "";
    this.inputClass = "slds-has-focus";
    this.boxClass =
      "slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-has-focus slds-is-open";
  }

  onBlur() {
    //console.log("37");
    this.blurTimeout = setTimeout(() => {
      this.boxClass =
        "slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-has-focus";
    }, 300);
  }

  onSelect(event) {
    let selectedId = event.currentTarget.dataset.id;
    //console.log(event.currentTarget.dataset);
    let details = {
      record: event.currentTarget.dataset
    };
    let selectedName = event.currentTarget.dataset.name;
    const valueSelectedEvent = new CustomEvent("lookupselected", {
      detail: details
    });
    this.dispatchEvent(valueSelectedEvent);
    this.isValueSelected = true;
    this.selectedName = selectedName;
    if (this.blurTimeout) {
      clearTimeout(this.blurTimeout);
    }
    this.boxClass =
      "slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-has-focus";
  }

  handleRemovePill() {
    this.isValueSelected = false;
	this.searchTerm = "";
    const valueSelectedEvent = new CustomEvent("dealerremoved", {
      detail: this.isValueSelected
    });
    this.dispatchEvent(valueSelectedEvent);
  }

  onChange(event) {
    this.searchTerm = event.target.value;
    fetchAccount({ accName: this.searchTerm })
      .then((result) => {
        this.error = undefined;
        this.records = result;
        //console.log(JSON.stringify(this.records));
      })
      .catch((error) => {
        this.error = error;
        //console.log(error);
        this.records = undefined;
      });
  }
}