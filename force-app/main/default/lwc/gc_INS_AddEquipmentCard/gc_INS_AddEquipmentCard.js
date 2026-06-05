import { LightningElement, api, wire } from "lwc";
import getDeductibleList from "@salesforce/apex/GC_INS_EquipmentController.getDeductibleList";
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ins_Css from "@salesforce/resourceUrl/GC_INS_CSS";
import getStateList from "@salesforce/apex/GC_INS_AddressController.getStateList";
import getStateLocationList from "@salesforce/apex/GC_INS_AddressController.getStateLocationList";
import GC_INS_Equipment from "@salesforce/label/c.GC_INS_Equipment";
import GC_INS_IsLoggingMachine from "@salesforce/label/c.GC_INS_IsLoggingMachine";
import GC_INS_IsForestryMachine from "@salesforce/label/c.GC_INS_IsForestryMachine";
import GC_INS_CompleteField from "@salesforce/label/c.GC_INS_CompleteField";
import GC_INS_Year from "@salesforce/label/c.GC_INS_Year";
import GC_INS_Make from "@salesforce/label/c.GC_INS_Make";
import GC_INS_Model from "@salesforce/label/c.GC_INS_Model";
import GC_INS_Description from "@salesforce/label/c.GC_INS_Description";
import GC_INS_SerialNumber from "@salesforce/label/c.GC_INS_SerialNumber";
import GC_INS_StateLocation from "@salesforce/label/c.GC_INS_StateLocation";
import GC_INS_EquipStored from "@salesforce/label/c.GC_INS_EquipStored";
import GC_INS_InsuredValue from "@salesforce/label/c.GC_INS_InsuredValue";
import GC_INS_MarketValue from "@salesforce/label/c.GC_INS_MarketValue";
import GC_INS_Deductible from "@salesforce/label/c.GC_INS_Deductible";
import GC_INS_OutstandingLoan from "@salesforce/label/c.GC_INS_OutstandingLoan";
import GC_INS_LossPayeeInfo from "@salesforce/label/c.GC_INS_LossPayeeInfo";
import GC_INS_LossPayeeName from "@salesforce/label/c.GC_INS_LossPayeeName";
import GC_INS_Country from "@salesforce/label/c.GC_INS_Country";
import GC_INS_State from "@salesforce/label/c.GC_INS_State";
import GC_INS_Street_Address from "@salesforce/label/c.GC_INS_Street_Address";
import GC_INS_City from "@salesforce/label/c.GC_INS_City";
import GC_INS_Zip_Code from "@salesforce/label/c.GC_INS_Zip_Code";
import GC_INS_Protection_Maintenance from "@salesforce/label/c.GC_INS_Protection_Maintenance";
import GC_INS_YES from "@salesforce/label/c.GC_Ins_Yes";
import GC_INS_NO from "@salesforce/label/c.GC_Ins_No";
import GC_INS_operating_anti_theft from "@salesforce/label/c.GC_INS_operating_anti_theft";
import GC_INS_EquipmentTheft from "@salesforce/label/c.GC_INS_EquipmentTheft";
import GC_INS_FireSuppression from "@salesforce/label/c.GC_INS_FireSuppression";
import GC_INS_RiskOfFire from "@salesforce/label/c.GC_INS_RiskOfFire";
import GC_INS_MaintenanceOfEquipment from "@salesforce/label/c.GC_INS_MaintenanceOfEquipment";
import GC_INS_WhoMaintains from "@salesforce/label/c.GC_INS_WhoMaintains";
import GC_INS_OperatorTraining from "@salesforce/label/c.GC_INS_OperatorTraining";
import GC_INS_ConstructionOperations from "@salesforce/label/c.GC_INS_ConstructionOperations";
import GC_INS_MaintenanceMethod from "@salesforce/label/c.GC_INS_MaintenanceMethod";
import GC_INS_Examples from "@salesforce/label/c.GC_INS_Examples";
import GC_INS_YearsExperience from "@salesforce/label/c.GC_INS_YearsExperience";
import GC_INS_YES_Extinguishers from "@salesforce/label/c.GC_Ins_Yes_Extinguishers";
import GC_INS_YES_Fire_Suppression from "@salesforce/label/c.GC_Ins_Yes_Fire_Suppression";
import GC_INS_Other from "@salesforce/label/c.GC_INS_Other";
import GC_INS_Faux_Checkbox_Group_Error from "@salesforce/label/c.GC_INS_Faux_Checkbox_Group_Error";
import gc_INS_Me from "@salesforce/label/c.gc_INS_Me";
import gc_INS_MyEmployees from "@salesforce/label/c.gc_INS_MyEmployees";
import gc_INS_Lessthan1 from "@salesforce/label/c.gc_INS_Lessthan1";
import gc_INS_RepairShop from "@salesforce/label/c.gc_INS_RepairShop";
import gc_INS_1_2Years from "@salesforce/label/c.gc_INS_1_2Years";
import gc_INS_3_5_Years from "@salesforce/label/c.gc_INS_3_5_Years";
import gc_INS_6OrMoreYears from "@salesforce/label/c.gc_INS_6OrMoreYears";

export default class Gc_INS_AddEquipmentCard extends LightningElement {
  label = {
    GC_INS_Equipment: GC_INS_Equipment,
    GC_INS_IsLoggingMachine: GC_INS_IsLoggingMachine,
    GC_INS_CompleteField: GC_INS_CompleteField,
    GC_INS_Year: GC_INS_Year,
    GC_INS_Make: GC_INS_Make,
    GC_INS_Model: GC_INS_Model,
    GC_INS_Description: GC_INS_Description,
    GC_INS_SerialNumber: GC_INS_SerialNumber,
    GC_INS_StateLocation: GC_INS_StateLocation,
    GC_INS_EquipStored: GC_INS_EquipStored,
    GC_INS_InsuredValue: GC_INS_InsuredValue,
    GC_INS_MarketValue: GC_INS_MarketValue,
    GC_INS_Deductible: GC_INS_Deductible,
    GC_INS_OutstandingLoan: GC_INS_OutstandingLoan,
    GC_INS_LossPayeeInfo: GC_INS_LossPayeeInfo,
    GC_INS_LossPayeeName: GC_INS_LossPayeeName,
    GC_INS_Country: GC_INS_Country,
    GC_INS_State: GC_INS_State,
    GC_INS_Street_Address: GC_INS_Street_Address,
    GC_INS_City: GC_INS_City,
    GC_INS_Zip_Code: GC_INS_Zip_Code,
    GC_INS_IsForestryMachine: GC_INS_IsForestryMachine,
    GC_INS_YES: GC_INS_YES,
    GC_INS_NO: GC_INS_NO,
    GC_INS_Protection_Maintenance: GC_INS_Protection_Maintenance,
    GC_INS_Faux_Checkbox_Group_Error: GC_INS_Faux_Checkbox_Group_Error,
    GC_INS_operating_anti_theft,
    GC_INS_Examples,
    GC_INS_EquipmentTheft,
    GC_INS_FireSuppression,
    GC_INS_RiskOfFire,
    GC_INS_MaintenanceOfEquipment,
    GC_INS_WhoMaintains,
    GC_INS_MaintenanceMethod,
    GC_INS_OperatorTraining,
    GC_INS_ConstructionOperations,
    GC_INS_YearsExperience
  };
  //isForestry;
  @api showOptionalCoverage;
  @api equipNo;
  @api cardId;
  @api resetValues;
  @api request;
  @api singleEquipment;
  @api equipData = [];
  deductibleOptions;
  deductibleOptionsToShow = [];
  loggingMachineYes;
  loggingMachineNo;

  sRecordId;
  year;
  yearValidated = false;
  model;
  deductible;
  lossPayeeName;

  make;
  description;
  serialNo;
  insuredValue;
  loggingMachine;
  radioName;
  loanRadioName;
  showLossPayeeSection = false;
  showriskOfFire = false;
  countries = [];
  equipmentDetail = {};
  selectedCountry = "US";
  selectedState = "";
  states = [];
  lossPayeeName2 = "";
  streetAddress = "";
  citySelected = "";
  zipCode = "";
  zipCodeValidated = false;
  noLossPayeeErrors = true;
  stateLocations = [];
  outstandingLoan;
  noErrors = false; // created this object to verify required details filled before user clicks on Save button

  antitheft;
  equipmentTheft;
  fireSuppression = [];
  riskOfFire;
  maintenanceOfEquipment;
  whoMaintains;
  showwhoMaintains;
  maintennaceMethod = "";
  operatorTraining;
  constructionOPerations;
  yearExperience;

  loggingMachineErrorClass = "slds-hidden";
  outstandingLoanErrorClass = "slds-hidden";

  yesornoOption = [
    { label: GC_INS_YES, value: "Yes" },
    { label: GC_INS_NO, value: "No" }
  ];

  get suppressionDeviceOptions() {
    return [
      { label: GC_INS_YES_Extinguishers, value: "Yes - Extinguishers" },
      {
        label: GC_INS_YES_Fire_Suppression,
        value: "Yes - Automatic Fire Suppression Devices"
      },
      { label: GC_INS_NO, value: "No" }
    ];
  }
  get maintainedByOPtions() {
    return [
      { label: gc_INS_Me, value: "Owner Employees" },
      { label: gc_INS_MyEmployees, value: "Cat Dealer" },
      { label: gc_INS_RepairShop, value: "Repair Shop" },
      { label: GC_INS_Other, value: "Other" }
    ];
  }

  get yearExperienceOptions() {
    return [
      { label: gc_INS_Lessthan1, value: "Less than 1" },
      { label: gc_INS_1_2Years, value: "1 - 2" },
      { label: gc_INS_3_5_Years, value: "3 - 5" },
      { label: gc_INS_6OrMoreYears, value: "6 or more" }
    ];
  }

  loggingOptions = [
    { label: GC_INS_YES, value: "Yes" },
    { label: GC_INS_NO, value: "No" }
  ];

  enteredFS = {
    'Yes - Extinguishers': false,
    'Yes - Automatic Fire Suppression Devices': false,
    'No': false,
  }

  connectedCallback() {
    this.radioName = "logging-machine" + this.equipNo;
    this.loanRadioName = "loan-radio" + this.equipNo;
    loadStyle(this, gC_Ins_Css + "/CustomerForm.css");
    this.displayExistingEquipmentData();
    this.validateDataEntered();
    this.selectedCountry = "US";
  }

  renderedCallback() {
    if(this.loggingMachine !=null){
      this.loggingMachineErrorClass = "slds-hidden";
    }
    if(this.outstandingLoan !=null){
      this.outstandingLoanErrorClass = "slds-hidden";
    }
    this.updateStatus();
    this.populatefireSuppressionCheckboxes();
  }

  displayExistingEquipmentData() {
    this.sRecordId = this.equipData.sRecordId;
    this.year = this.equipData.year;
    this.make = this.equipData.make;
    this.model = this.equipData.model;
    this.lossPayeeName = this.equipData.lossPayeeName;
    this.description = this.equipData.description;
    this.serialNo = this.equipData.serialNo;
    this.insuredValue = this.equipData.insuredValue;
    this.deductible =
      this.equipData.deductible == null && this.equipData.loggingMachineYes ? "$5,000"
        : this.equipData.deductible == null && this.equipData.loggingMachineNo ? "$1,000"
        : this.equipData.deductible;
    this.loggingMachine = this.equipData.loggingMachine;
    this.lossPayeeName2 = this.equipData.lossPayeeName2;
    this.citySelected = this.equipData.citySelected;
    this.selectedState = this.equipData.selectedState;
    this.zipCode = this.equipData.zipCode;
    this.streetAddress = this.equipData.streetAddress;
    this.showLossPayeeSecYes = this.equipData.showLossPayeeSecYes;
    this.showLossPayeeSecNo = this.equipData.showLossPayeeSecNo;
    this.showLossPayeeSection = this.equipData.showLossPayeeSec;
    this.loggingMachineYes = this.equipData.loggingMachineYes;
    this.loggingMachineNo = this.equipData.loggingMachineNo;
    this.outstandingLoan = this.equipData.outstandingLoan;

    this.antitheft = this.equipData.antitheft;
    this.showEquipmentTheft = this.equipData.antitheft == "Yes" ? false 
      : this.equipData.antitheft == "No" ? true 
      : this.showEquipmentTheft;
    this.equipmentTheft = this.equipData.equipmentTheft;
    this.fireSuppression = this.equipData.fireSuppression == null ? this.fireSuppression : this.equipData.fireSuppression;
    this.fireSuppression.forEach(entry => {
      this.enteredFS[entry] = true;
    });
    this.riskOfFire = this.equipData.riskOfFire;
    this.showriskOfFire = this.fireSuppression.includes("No") ? true : false;
    //console.log('Old values--> '+this.fireSuppression);
    this.populatefireSuppressionCheckboxes();
    this.maintenanceOfEquipment = this.equipData.maintenanceOfEquipment;

    this.showwhoMaintains = this.equipData.maintenanceOfEquipment == "No" ? true
        : this.equipData.maintenanceOfEquipment == "Yes" ? false
        : this.showwhoMaintains;
    this.whoMaintains = this.equipData.whoMaintains;
    this.showmaintennaceMethod = this.equipData.whoMaintains == GC_INS_Other ? true : false;
    this.maintennaceMethod =
      typeof this.equipData.maintennaceMethod != "undefined"
        ? this.equipData.maintennaceMethod
        : "";
    this.operatorTraining = this.equipData.operatorTraining;
    // this.showconstructionOPerations = this.questionsData.operatorTraining
    //   ? false
    //   : true;
    this.constructionOPerations = this.equipData.constructionOPerations;
    this.yearExperience = this.equipData.yearExperience;
  }

  @wire(getStateList, { countryName: "$selectedCountry" })
  pa_statelist({ error, data }) {
    if (data) {
      this.states = data.map((item) => ({
        label: item.label,
        value: item.label
      }));
    } else {
     // console.log(error);
    }
  }

  @wire(getStateLocationList, {})
  pa_stateLocations({ error, data }) {
    if (data) {
      this.stateLocations = data.map((item) => ({
        label: item.label,
        value: item.label
      }));
    } else {
     // console.log(error);
    }
  }

  handleInputChange(event) {
    const value = event.target.value;
    const name = event.target.dataset.id;
    this[name] = value;

    if (name == "lossPayeeName") {
      event.target.classList.remove("addressOptionInfo");
    } else if (name == "deductible") {
      event.target.classList.remove("addressOptionInfo");
    } else if (name == "country") {
      event.target.classList.remove("addressOptionInfo");
    } else if (name == "state") {
      event.target.classList.remove("addressOptionInfo");
    } else if (name == "antitheft") {
      this.showEquipmentTheft = value === "No"
    } else if (name == "fireSuppression") {
      const instance = this;
      this.fireSuppression = [];
      this.showriskOfFire = false;
      this.enteredFS["Yes - Extinguishers"] = false;
      this.enteredFS["Yes - Automatic Fire Suppression Devices"] = false;
      this.enteredFS['No'] = false;
      this.template.querySelectorAll('lightning-input.business-involved-checkbox').forEach((box) => {
        if(box.checked){
          const fireGroup = this.template.querySelector(".faux-checkbox-group.business-involved-checkbox-group");
          const helpSText = fireGroup.querySelector("[data-help-message]");
          fireGroup.classList.remove("slds-has-error");
          fireGroup.removeAttribute("aria-invalid")
          helpSText.textContent = "";
          helpSText.style.display = "none";
          instance.fireSuppression.push(box.value);
          if(box.value == "No"){
            this.showriskOfFire = true;
          }
          this.enteredFS[box.value] = true;
        }
      });
      this.populatefireSuppressionCheckboxes();
    }
    else if (name == "fireSuppression1") {
      this.showriskOfFire = value === "No"; 
    } else if (name == "whoMaintains") {
      this.showmaintennaceMethod = value === "Other";
    } else if (name == "operatorTraining") {
      this.showconstructionOPerations = value === "No";
    }

    if (value == null || value == "" || value == "undefined") {
      event.target.classList.add("addressInfo");
      event.target.classList.add("required-data");
    } else {
      event.target.classList.remove("addressInfo");
      event.target.classList.remove("required-data");
    }
    if(this.loggingMachine !=null){
      this.loggingMachineErrorClass = "slds-hidden";
    }
    if(this.outstandingLoan !=null){
      this.outstandingLoanErrorClass = "slds-hidden";
    }
    this.validateDataEntered();
    this.reportFieldValidity(name);
  }

  validateDataEntered() {
    const zipRegex = /^[0-9]{5}(-[0-9]{4})?$/;
    const yearRegex = /^\d{4}$/;
    this.zipCodeValidated = zipRegex.test(this.zipCode);
    this.yearValidated = yearRegex.test(this.year);

    if (this.showLossPayeeSection) {
      this.noLossPayeeErrors = (
        this.lossPayeeName2 != "" &&
        this.streetAddress != "" &&
        this.citySelected != "" &&
        this.selectedState != "" &&
        this.zipCodeValidated
      )
    }
    const hasfireSuppressionChecked  = Array.from(
      this.template.querySelectorAll("lightning-input.business-involved-checkbox")
      ).some(box => box.checked);

    if (
      this.yearValidated &&
      this.make != "" &&
      this.model != "" &&
      this.lossPayeeName != "" &&
      this.description != "" &&
      this.serialNo != "" &&
      this.insuredValue &&
      this.deductible != "" &&
      this.loggingMachine != undefined &&
      this.noLossPayeeErrors &&
      this.outstandingLoan != undefined &&
      this.antitheft &&
      hasfireSuppressionChecked &&
      this.fireSuppression &&
      this.maintenanceOfEquipment &&
      this.operatorTraining
    ) {
      if(this.showEquipmentTheft && (this.equipmentTheft === undefined || this.equipmentTheft === "" || this.equipmentTheft === null)) {
        this.noErrors = false;
      } else if(this.showriskOfFire && (this.riskOfFire === undefined || this.riskOfFire === null)) {
        this.noErrors = false;
      } else if(this.showwhoMaintains) {
        if(this.whoMaintains === undefined || this.whoMaintains === null) {
          this.noErrors = false;
        } else if (this.showmaintennaceMethod && (this.maintennaceMethod === undefined || this.maintennaceMethod === null)) {
          this.noErrors = false;
        } else {
          this.noErrors = true;
          this.handleErrorMessage();
        }
      } else {
        this.noErrors = true;
        this.handleErrorMessage();
      }
    } else {
      this.noErrors = false;
    }
  }

handleErrorMessage() {
  
this.dispatchEvent(
            new CustomEvent('clearerror', {
                bubbles: true,
                composed: true,
                detail: { source: 'super-child' } // optional metadata
            })
        );

}

  reportFieldValidity(fieldName) {
    if(fieldName == 'all') {
      this.template.querySelectorAll('lightning-input.equip-field').forEach((field) => {
        if (this[field.name] == null || this[field.name] == "") {
          field.classList.add("slds-has-error");
          field.setCustomValidity("Complete this field");
          if(field.name == "insuredValue") {
            this.template.querySelector('[data-id="error-message-id-50"]').classList.remove("help-text");
          }
        } else {
          if(field.classList.contains("slds-has-error")) {
            field.classList.remove("slds-has-error")
          };
          if(field.name == "lossPayeeName") {
            this.template.querySelector('[data-id="error-message-id-49"]').classList.remove("help-text");
          } else if(field.name == "insuredValue") {
            this.template.querySelector('[data-id="error-message-id-50"]').classList.add("help-text");
          }
          field.setCustomValidity("");
        }
        field.reportValidity();
      });

      this.template.querySelectorAll('lightning-combobox').forEach((field) => {
        if (this[field.dataset.id] == null || this[field.dataset.id] == "") {
          field.classList.add("slds-has-error");
          field.setCustomValidity("Complete this field");
          if(field.name == "deductible") {
            this.template.querySelector('[data-id="error-message-id-50"]').classList.remove("help-text");
          }
        } else {
          if(field.classList.contains("slds-has-error")) {
            field.classList.remove("slds-has-error")
          };
          if(field.name == "deductible") {
            this.template.querySelector('[data-id="error-message-id-50"]').classList.add("help-text");
          }
          field.setCustomValidity("");
        }
        field.reportValidity();
      });

      this.template.querySelectorAll('lightning-radio-group.equip-field').forEach((field) => {
        if (this[field.dataset.id] == null || this[field.dataset.id] == "") {
          field.classList.add("slds-has-error");
          field.setCustomValidity("Complete this field");
        } else {
          if(field.classList.contains("slds-has-error")) {
            field.classList.remove("slds-has-error")
          };
          field.setCustomValidity("");
        }
        field.reportValidity();
      });

      if (this.loggingMachine == null || this.loggingMachine == undefined) {
        this.loggingMachineErrorClass =
          "slds-form-element__help slds-text-color_error";
      } else {
        this.loggingMachineErrorClass = "slds-hidden";
      }
      if (this.outstandingLoan == null || this.outstandingLoan == undefined) {
        this.outstandingLoanErrorClass =
          "slds-form-element__help slds-text-color_error";
      } else {
        this.outstandingLoanErrorClass = "slds-hidden";
      }

      this.handlefireSuppressionValidation();
      const fireGroup = this.template.querySelector(".faux-checkbox-group.business-involved-checkbox-group");
      const helpSText = fireGroup.querySelector("[data-help-message]");
      const hasFireSuppressionChecked = Array.from(
        this.template.querySelectorAll("lightning-input.business-involved-checkbox")
      ).some(box => box.checked);

      if(!hasFireSuppressionChecked){
        fireGroup.classList.add("slds-has-error");
        fireGroup.setAttribute("aria-invalid", "true");
        if(helpSText){
          helpSText.textContent = this.label.GC_INS_Faux_Checkbox_Group_Error;
          helpSText.style.display = "block";
        }
      } else{
        fireGroup.classList.remove("slds-has-error");
        //fireGroup.this.remove("aria-invalid");
        if(helpSText){
          helpSText.textContent = "";
          helpSText.style.display = "none";
        }
      }
      
      if (this.showLossPayeeSection) {
        this.template.querySelectorAll('lightning-input.loss-payee-field').forEach((field) => {
          if (this[field.name] == null || this[field.name] == "") {
            field.classList.add("slds-has-error");
            field.setCustomValidity("Complete this field");
          } else {
            if(field.classList.contains("slds-has-error")) {
              field.classList.remove("slds-has-error")
            };
            field.setCustomValidity("");
          }
          field.reportValidity();
        });
      }
    } else {
      const updatedField = this.template.querySelector('[data-id="' + fieldName + '"]');

      if (this[updatedField.dataset.id] == null || this[updatedField.dataset.id] == "") {
        updatedField.classList.add("slds-has-error");
        updatedField.setCustomValidity("Complete this field");
      } else {
        if(updatedField.classList.contains("slds-has-error")) {
          updatedField.classList.remove("slds-has-error")
        };
        updatedField.setCustomValidity("");
      }
      updatedField.reportValidity();
    }
  }

  @api isCardValidated() {
    this.validateDataEntered();
    this.reportFieldValidity('all');
    return this.noErrors;
  }

  populatefireSuppressionCheckboxes() {
    const instance = this;
    let naChecked = this.fireSuppression.includes("No");
    if(naChecked){
      this.fireSuppression = ["No"];
      this.template.querySelectorAll('lightning-input.business-involved-checkbox').forEach((box)=>{
        if(box.value=="No"){
          box.checked = true;
          box.classList.remove("disabled");
          box.disabled = false;
        } else {
          box.checked = false;
          box.classList.add("disabled");
          box.disabled = true;
        }
      });
    } else {
      if(this.fireSuppression.length == 0){
        this.template.querySelectorAll('lightning-input.business-involved-checkbox').forEach((box) => {
          box.classList.remove("disabled");
          box.disabled = false;
          box.checked = false;
        });
      } else {
        this.template.querySelectorAll('lightning-input.business-involved-checkbox').forEach((box) => {
          if(box.value=="No"){
            box.checked = false;
            box.classList.add("disabled");
            box.disabled = true;
          } else {
            box.classList.remove("disabled");
            box.disabled = false;
            box.checked = instance.fireSuppression.includes(box.value);
          }
        });
      }
    }

    this.fireSuppression.forEach((involvement) => {
        instance.enteredFS[involvement] = true;
    });
    if(this.fireSuppression.length){
        //this.handlefireSuppressionValidation();
    }
  }

  handlefireSuppressionValidation() {
    let hasfireSuppressionIn = false;
    this.template.querySelectorAll("lightning-input.business-involved-checkbox").forEach((child) => {
      if(child.checked){
        hasfireSuppressionIn = true;
      }
    });
    const hasfireSuppressionInGroup = this.template.querySelector(".faux-checkbox-group.business-involved-checkbox-group");
    if(hasfireSuppressionIn){
      hasfireSuppressionInGroup.classList.remove('slds-has-error');
    } else {
      hasfireSuppressionInGroup.classList.add('slds-has-error');
    }
  }

  handlefireSuppressionFocus() {
    const fireSuppressionGroup = this.template.querySelector(".faux-checkbox-group.business-involved-checkbox-group");
    fireSuppressionGroup.classList.add('has-focus');
  }

  handlefireSuppressionBlur() {
    const fireSuppressionGroup = this.template.querySelector(".faux-checkbox-group.business-involved-checkbox-group");
    fireSuppressionGroup.classList.remove('has-focus');
    const instance = this;
    window.setTimeout(function() {
        let shouldUpdate = true;
        if(fireSuppressionGroup.classList.contains("has-focus")){
            shouldUpdate = false;
        }
        if(shouldUpdate){
            instance.handlefireSuppressionValidation();
        }
    }, 300);
  }

  handleOutstandingLoan(event) {
    this.outstandingLoan = event.target.value;
    this.showLossPayeeSection = event.target.value == "Yes" ? true : false;
    this.noLossPayeeErrors = event.target.value == "Yes" ? false : true;
    this.validateDataEntered();
  }

  handleDelete() {
    const deleteEvent = new CustomEvent("delete", {
      detail: {
        cardId: this.cardId,
        equipNo: this.equipNo,
        sRecordId: this.sRecordId
      }
    });
    this.dispatchEvent(deleteEvent);
  }

  @api resetCardValues() {
    this.year = "";
    this.make = "";
    this.model = "";
    this.lossPayeeName = "";
    this.description = "";
    this.serialNo = "";
    this.insuredValue = "";
    this.deductible = "";
    this.antitheft = null;
    this.equipmentTheft = null;
    this.fireSuppression = [];
    this.riskOfFire = null;
    this.maintenanceOfEquipment = null;
    this.whoMaintains = null;
    this.maintennaceMethod = "";
    this.operatorTraining = null;
    this.constructionOPerations = null;
    this.yearExperience = null;

    if (this.showLossPayeeSection) {
      this.lossPayeeName2 = "";
      this.citySelected = "";
      this.streetAddress = "";
      this.selectedCountry = "US";
      this.zipCode = "";
      this.selectedState = "";
    }
    this.noErrors = false;
  }

  @api getEquipmentDetails() {
    this.equipmentDetail = {
      sRecordId: this.sRecordId,
      year: this.year,
      make: this.make,
      model: this.model,
      lossPayeeName: this.lossPayeeName,
      description: this.description,
      serialNo: this.serialNo,
      insuredValue: this.insuredValue,
      deductible: this.deductible,
      loggingMachine: this.loggingMachine,
      lossPayeeName2: this.lossPayeeName2,
      citySelected: this.citySelected,
      selectedState: this.selectedState,
      selectedCountry: this.selectedCountry,
      zipCode: this.zipCode,
      streetAddress: this.streetAddress,
      showLossPayeeSection: this.showLossPayeeSection,
      outstandingLoan: this.outstandingLoan,
      cardId: this.cardId,
      antitheft: this.antitheft,
      equipmentTheft: this.equipmentTheft,
      fireSuppression: this.fireSuppression,
      riskOfFire: this.riskOfFire,
      maintenanceOfEquipment: this.maintenanceOfEquipment,
      whoMaintains: this.whoMaintains,
      maintennaceMethod: this.maintennaceMethod,
      operatorTraining: this.operatorTraining,
      constructionOPerations: this.constructionOPerations,
      yearExperience: this.yearExperience
    };
    return this.equipmentDetail;
  }

  handleLogging(event) {
    this.loggingMachine = event.target.value;
    this.handleDeductibleOptions(this.loggingMachine);
  }

  @wire(getDeductibleList, {})
  wiredRatingPicklistValues({ error, data }) {
    if (data) {
      // Map the data to an array of options
      this.deductibleOptions = data.map((option) => {
        return {
          label: option.label,
          value: option.value
        };
      });
    } else if (error) {
     // console.log(error);
    }
  }

  handleDeductibleOptions(value) {
    if (value == "Yes") {
      this.template
        .querySelector('[data-id="deductible"]')
        .classList.remove("addressOptionInfo");
      this.deductibleOptionsToShow = [];
      this.deductible = "$5,000";
      this.validateDataEntered();

      let options = [];
      this.deductibleOptions.forEach(function (option) {
        if (option.value == "$5,000" || option.value == "$10,000") {
          let i = { label: option.label, value: option.value };
          options.push(i);
        }
      });
      this.deductibleOptionsToShow = options;
    } else {
      this.template
        .querySelector('[data-id="deductible"]')
        .classList.remove("addressOptionInfo");
      this.deductibleOptionsToShow = [];
      this.deductible = "$1,000";
      this.validateDataEntered();

      this.deductibleOptionsToShow = this.deductibleOptions.map((option) => {
        return {
          label: option.label,
          value: option.value
        };
      });
    }
  }

  updateStatus() {
    this.template.querySelectorAll("lightning-input").forEach((child) => {
      let inputVal = child.value;
      if (inputVal == null || inputVal == "" || inputVal == "undefined") {
        child.classList.add("addressInfo");
        child.classList.add("required-data");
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