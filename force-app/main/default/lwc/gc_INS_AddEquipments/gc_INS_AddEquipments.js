import { LightningElement, api, wire } from "lwc";
import gC_Ins_Css from "@salesforce/resourceUrl/GC_INS_CSS";
import { loadStyle } from "lightning/platformResourceLoader";
import GC_INS_ListEquipment from "@salesforce/label/c.GC_INS_ListEquipment";
import GC_INS_CIC from "@salesforce/label/c.GC_INS_CIC";
import GC_INS_Policy_Number from "@salesforce/label/c.GC_INS_Policy_Number";
import GC_INS_Requested_Policy_Term from "@salesforce/label/c.GC_INS_Requested_Policy_Term";
import GC_INS_AllListEquipment from "@salesforce/label/c.GC_INS_AllListEquipment";
import GC_INS_Equipment from "@salesforce/label/c.GC_INS_Equipment";
import GC_INS_RequiredDetails from "@salesforce/label/c.GC_INS_RequiredDetails";
import GC_INS_YES from "@salesforce/label/c.GC_Ins_Yes";
import GC_INS_NO from "@salesforce/label/c.GC_Ins_No";
import GC_INS_AddEquipment from "@salesforce/label/c.GC_INS_AddEquipment";

export default class Gc_INS_AddEquipments extends LightningElement {
  @api showOptionalCoverage;
  equipNo = 1;
  isRequired = false;
  equipments = [];
  equipmentData = new Map();
  singleEquipment = true;
  hasCurrentPolicy = false;
  policyNumber = "";
  policyTerm = "";
  enableAddEquipment = false;
  @api request = {};
  @api requestData;
  @api policyData;
  @api equipmentDetails;
  equipmentsToDelete = []; // List to delete existing equipments

  label = {
    GC_INS_ListEquipment: GC_INS_ListEquipment,
    GC_INS_CIC: GC_INS_CIC,
    GC_INS_Policy_Number: GC_INS_Policy_Number,
    GC_INS_Requested_Policy_Term: GC_INS_Requested_Policy_Term,
    GC_INS_AllListEquipment: GC_INS_AllListEquipment,
    GC_INS_Equipment: GC_INS_Equipment,
    GC_INS_RequiredDetails: GC_INS_RequiredDetails,
    GC_INS_AddEquipment: GC_INS_AddEquipment
  };

  hasCurrentPolicyOptions = [
    {
      label: GC_INS_YES,
      value: "true"
    },
    {
      label: GC_INS_NO,
      value: "false"
    }
  ];

  connectedCallback() {
    loadStyle(this, gC_Ins_Css + "/CustomerForm.css");
    this.equipments = this.equipmentDetails;
    this.policyTerm = this.policyData.policyTerm ?? "";
    this.policyNumber = this.policyData.policyNumber ?? "";
    if (this.requestData.partialDataSaved) {
      this.hasCurrentPolicy =
        this.policyData.hasInsurance == "No" ? "false" : "true";
      this.isRequired = this.hasCurrentPolicy == "true" ? true : false;
    }
  }

  renderedCallback() {
    this.updateStatus();
    //this.validateEquipmentCards();
    this.policyTerm ="12 Months";
    if (typeof this.policyTerm != "undefined" && this.policyTerm != "") {
      this.enableSubmitButton("policydetails");
    }
  }

  updateStatus() {
    this.template.querySelectorAll("lightning-input").forEach((child) => {
      let inputVal = child.value;

      if (inputVal == null || inputVal == "" || inputVal == "undefined") {
        child.classList.add("addressInfo");
        // child.classList.add("required-data");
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

  handleSingleEquipment(event) {
    this.equipmentData.set(event.detail.cardId, event.detail.data); //map
  }

  enableSubmitButton(param) {
    this.dispatchEvent(new CustomEvent("enablesubmit", { detail: param }));
  }

  disableSubmitButton() {
    this.dispatchEvent(
      new CustomEvent("disablesubmit", { detail: "equipment" })
    );
  }

  handleAddCard(event) {
    this.validateEquipmentCards();
    if(this.enableAddEquipment) {
      this.singleEquipment = false;
      this.disableSubmitButton();
      const newCard = {
        equipData: { cardId: (this.equipNo + 1).toString() }
      };
      this.equipments = [...this.equipments, newCard];
      this.equipNo += 1;
      this.equipmentData.set(event.detail.cardId, event.detail.data); //map
    }
    this.changeEquipNo();
  }

  @api
  validateEquipmentCards() {
    const childComponents = this.template.querySelectorAll("c-gc-_-i-n-s-_-add-equipment-card");
    childComponents.forEach((childComponent) => {
      this.enableAddEquipment = true;
      let cardStatus = childComponent.isCardValidated();
      if(this.enableAddEquipment) {
        this.enableAddEquipment = cardStatus;
      }
    });
    if(this.enableAddEquipment) {
      this.enableSubmitButton("equipment");
    } else {
      this.disableSubmitButton();
    }
  }

  changeEquipNo() {
    const childComponents = this.template.querySelectorAll(
      "c-gc-_-i-n-s-_-add-equipment-card"
    );
    let equipLength = childComponents.length;
    let indexNo = 1;
    // Iterate over the selected child components
    childComponents.forEach((childComponent) => {
      childComponent.equipNo = indexNo;
      indexNo++;
    });
  }

  handleDelete(event) {
    let sRecordId = event.detail.sRecordId;
    const cardId = event.detail.cardId;
    const childComponents = this.template.querySelectorAll(
      "c-gc-_-i-n-s-_-add-equipment-card"
    );
    let equipLength = childComponents.length;
     this.enableSubmitButton("equipment");

    childComponents.forEach((childComponent) => {
      const dataId = childComponent.dataset.id; // Accessing data attribute example

      if (equipLength === 1) {
        childComponent.resetCardValues();
        this.disableSubmitButton();
      } else if (dataId == cardId) {
        childComponent.remove();
        if (
          sRecordId != null ||
          typeof sRecordId !== "undefined" ||
          sRecordId != ""
        ) {
          this.equipmentsToDelete.push(sRecordId);
        }
        this.equipmentData.delete(cardId); //map
        let indexNo = 1;

        this.equipNo--;
        this.changeEquipNo();
      }
    });
    this.validateEquipmentCards();
  }

  adjustCardIndexes() {
    this.equipments.forEach((card, index) => {
      card.index = index + 1;
    });
  }

  @api saveEquipmentData() {
    let equipmentsDetails = [];
    const childComponents = this.template.querySelectorAll(
      "c-gc-_-i-n-s-_-add-equipment-card"
    );
    childComponents.forEach((childComponent) => {
      let data = childComponent.getEquipmentDetails();
      equipmentsDetails.push(data);
    });
    this.dispatchEvent(
      new CustomEvent("saveequipments", {
        detail: {
          policyNumber: this.policyNumber,
          policyTerm: this.policyTerm,
          hasCurrentPolicy:
            this.hasCurrentPolicy == "false"
              ? "No"
              : this.hasCurrentPolicy == "true"
              ? "Yes"
              : null,
          equipment: JSON.stringify(equipmentsDetails),
          equipmentToDelete: this.equipmentsToDelete
        }
      })
    );
  }

  handleInputChange(event) {
    let inputValue = event.target.value;
    let inputName = event.target.name;
    /*if (inputName == "policyTerm") {
      this.policyTerm = event.target.value;
      event.target.classList.remove("addressOptionInfo");
    } else*/
    if (inputName == "policyNumber") {
      this.policyNumber = event.target.value;
    } else if (inputName == "insurancePolicy") {
      this.hasCurrentPolicy = event.target.value;
      if (this.hasCurrentPolicy == "true") {
        this.isRequired = true;
      } else {
        this.isRequired = false;
      }
    }
    if (
      typeof this.policyTerm != "undefined" &&
      this.hasCurrentPolicy != null
    ) {
      this.enableSubmitButton("policydetails");
    }

    if (this.policyTerm == "") {
      this.disableSubmitButton();
    }

    if (inputValue == null || inputValue == "" || inputValue == "undefined") {
      event.target.classList.add("addressInfo");
      event.target.classList.add("required-data");
    } else {
      event.target.classList.remove("addressInfo");
      event.target.classList.remove("required-data");
    }
  }

  handleVerifyErros(event) {
    this.dispatchEvent(
      new CustomEvent("verifyerrors", { detail: event.detail })
    );
  }

  @api handleSaveAndExit() {
    this.saveEquipmentData();
  }

  savePartialData(event) {
    this.handleSingleEquipment(event);
    this.saveEquipmentData();
  }

  @api
  checkRequiedFields() {
    this.template.querySelectorAll("lightning-input").forEach((child) => {
        child.reportValidity();
    });
    this.template.querySelectorAll("lightning-radio-group").forEach((child) => {
      child.reportValidity();
    });
    this.template.querySelectorAll("lightning-checkbox-group").forEach((child) => {
      child.reportValidity();
    });
  }
}