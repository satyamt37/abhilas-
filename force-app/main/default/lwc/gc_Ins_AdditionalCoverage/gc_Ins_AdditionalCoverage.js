import { LightningElement, api, wire } from "lwc";
import { getObjectInfo, getPicklistValues } from "lightning/uiObjectInfoApi";
import { loadStyle } from "lightning/platformResourceLoader";

import gC_Ins_Css from "@salesforce/resourceUrl/GC_INS_CSS";

import REQUEST_OBJECT from "@salesforce/schema/Request__c";
import MACHINES_RENTED_ANNUALLY_FIELD from "@salesforce/schema/Request__c.Machines_Rented_Annually__c";
import DEDUCTIBLE_PICKLIST from "@salesforce/schema/Request__c.Deductible__c";
//US 50145
//custom labels
import additionalCoverage from "@salesforce/label/c.GC_INS_AdditionalCoverage";
import totalAnnualCost from "@salesforce/label/c.GC_INS_AnnualTotalCost";
import avgValue from "@salesforce/label/c.GC_INS_AverageValue";
import borrowedCoverage from "@salesforce/label/c.GC_INS_BorrowedCoverage";
import limitDeductible from "@salesforce/label/c.GC_INS_DesiredDeductible";
import limitDeductible1 from "@salesforce/label/c.GC_INS_DesiredDeductible1";
import highValue from "@salesforce/label/c.GC_INS_HighestValue";
import desiredValue from "@salesforce/label/c.GC_INS_DesiredValue";
import perEmployeeValue from "@salesforce/label/c.GC_INS_PerEmployeeLimit";
import decutibleValue from "@salesforce/label/c.GC_INS_Deductible2";
import perOccurenceValue from "@salesforce/label/c.GC_INS_PerOccurenceLimit";
import miscToolsClothing from "@salesforce/label/c.GC_INS_MiscToolsCoverage";
import numAnnualRentals from "@salesforce/label/c.GC_INS_NoOfAnnualRentals";
import deductible from "@salesforce/label/c.GC_INS_Deductible1";
import otherDeductible from "@salesforce/label/c.GC_INS_OtherDeductible";
import otherEquipDesc from "@salesforce/label/c.GC_INS_OtherEquipDesc";
import equipTypes from "@salesforce/label/c.GC_INS_EquipmentTypes";
import GC_INS_OnlyNumbers from "@salesforce/label/c.GC_INS_OnlyNumbers";
import GC_INS_YES from "@salesforce/label/c.GC_Ins_Yes";
import GC_INS_NO from "@salesforce/label/c.GC_Ins_No";
import GC_INS_SmallTools_Generators from "@salesforce/label/c.GC_INS_SmallTools_Generators";
import GC_INS_Excavators from "@salesforce/label/c.GC_INS_Excavators";
import GC_Ins_Forestry from "@salesforce/label/c.GC_Ins_Forestry";
import GC_INS_CompactConsutructionEquipments from "@salesforce/label/c.GC_INS_CompactConsutructionEquipments";
import GC_INS_Backhoes from "@salesforce/label/c.GC_INS_Backhoes";
import GC_INS_TrackTypeTractors from "@salesforce/label/c.GC_INS_TrackTypeTractors";
import GC_INS_OffRoadTrucks from "@salesforce/label/c.GC_INS_OffRoadTrucks";
import GC_INS_PavingEquipment from "@salesforce/label/c.GC_INS_PavingEquipment";
import GC_INS_Other from "@salesforce/label/c.GC_INS_Other";
import GC_INS_10_1_5_Limit from "@salesforce/label/c.GC_INS_10_1_5_Limit";
import GC_INS_20_2_1_Limit from "@salesforce/label/c.GC_INS_20_2_1_Limit";
import GC_INS_MaxLimitGreater from "@salesforce/label/c.GC_INS_MaxLimitGreater";
import optionalCoverage from "@salesforce/label/c.GC_ins_OptionalCoverage";
import GC_Ins_TypeofEquiprental from "@salesforce/label/c.GC_Ins_TypeofEquiprental";
import GC_ins_EquipmentCoverage from "@salesforce/label/c.GC_ins_EquipmentCoverage";
import miscToolsClothing1 from "@salesforce/label/c.GC_INS_MiscToolsCoverage1";
import GC_INS_PerOccurenceMaxLimit from "@salesforce/label/c.GC_INS_PerOccurenceMaxLimit";
import GC_INS_PerOccurenceError from "@salesforce/label/c.GC_INS_PerOccurenceError";
import GC_INS_Requested_Policy_Date from "@salesforce/label/c.GC_INS_Requested_Policy_Date";
import GC_INS_SelectADate from "@salesforce/label/c.GC_INS_SelectADate";

export default class Gc_Ins_AdditionalCoverage extends LightningElement {
  //loggingMachineResponse;
  requestRecordTypeId;
  //form fields
  @api showOptionalCoverage;
  @api additionalCoverage;
  @api coverageData;
  @api request;
  borrowedEquipCoverage;
  equipmentTypes = [];
  otherEquipDesc;
  annualRentals;
  deductible1;
  totalCost;
  averageValue;
  highestValue;
  desiredLimit;
  miscToolsCoverage;
  limitAndDeductible;
  //perOccurenceLimit;
  maxLimit;
  otherEquipDescription = "";
  perOccurenceLimit;
  perEmployeeLimit;
  deductibleLimit;
  requestedPolicyDate;
  today;
  labels = {
    additionalCoverage,
    totalAnnualCost,
    avgValue,
    borrowedCoverage,
    limitDeductible,
    limitDeductible1,
    highValue,
    desiredValue,
    decutibleValue,
    perEmployeeValue,
    perOccurenceValue,
    miscToolsClothing,
    miscToolsClothing1,
    numAnnualRentals,
    deductible,
    otherDeductible,
    otherEquipDesc,
    equipTypes,
    GC_INS_OnlyNumbers,
    GC_INS_10_1_5_Limit,
    GC_INS_20_2_1_Limit,
    GC_INS_MaxLimitGreater,
    optionalCoverage,
    GC_Ins_TypeofEquiprental,
    GC_ins_EquipmentCoverage,
    GC_INS_PerOccurenceError,
    GC_INS_PerOccurenceMaxLimit,
    GC_INS_Requested_Policy_Date,
    GC_INS_SelectADate
  };

  //getters for deciding which parts of the LWC to disply
  get showOtherDesc() {
    return this.equipmentTypes.includes("Other");
  }

  get showMaxLimit() {
    return this.limitAndDeductible == "greater";
  }

  get showMiscTools() {
    return this.miscToolsCoverage == "Yes";
  }

  get showBorrowed() {
    return this.borrowedEquipCoverage == "Yes";
  }

  //picklist/radio and checkbox group options
  borrowedOptions = [
    { label: GC_INS_YES, value: "Yes" },
    { label: GC_INS_NO, value: "No" }
  ];

  miscToolsOptions = [
    { label: GC_INS_YES, value: "Yes" },
    { label: GC_INS_NO, value: "No" }
  ];

  equipmentOptions = [
    { label: GC_INS_SmallTools_Generators, value: "small tools" },
    {
      label: GC_INS_CompactConsutructionEquipments,
      value: "compact"
    },
    { label: GC_INS_Backhoes, value: "backhoes" },
    { label: GC_INS_Excavators, value: "excavators" },
    { label: GC_INS_TrackTypeTractors, value: "track type" },
    { label: GC_INS_OffRoadTrucks, value: "off road" },
    { label: GC_INS_PavingEquipment, value: "paving" },
    { label: GC_INS_Other, value: "Other" }
  ];
  
  deductibleOptions = [
    {
      label: GC_INS_10_1_5_Limit,
      value: "10-1-5"
    },
    {
      label: GC_INS_20_2_1_Limit,
      value: "20-2-1"
    },
    { label: GC_INS_MaxLimitGreater, value: "greater" }
  ];
  deductibleOptions1 = [
    
  ];

  annualRentalsOptions;
  deductible1Options = [];

  forestryYesOptions = [
    {label: "$ 5,000", value: "$ 5,000"},
    {label: "$ 10,000", value: "$ 10,000"}
  ];

  forestryNoOptions = [
    {label: "$ 500", value: "$ 500"},
    {label: "$ 1,000", value: "$ 1,000"},
    {label: "$ 2,500", value: "$ 2,500"},
    {label: "$ 5,000", value: "$ 5,000"},
    {label: "$ 10,000", value: "$ 10,000"}
  ];

  forestryYesWithOtherOptions = [
    {label: "$ 500", value: "$ 500"},
    {label: "$ 1,000", value: "$ 1,000"},
    {label: "$ 2,500", value: "$ 2,500"},
    {label: "$ 5,000", value: "$ 5,000"},
    {label: "$ 10,000", value: "$ 10,000"}
  ];

  @wire(getObjectInfo, { objectApiName: REQUEST_OBJECT })
  getRequestRecId({ error, data }) {
    if (data) {
      this.requestRecordTypeId = data.defaultRecordTypeId;
      this.error = undefined;
    } else if (error) {
      this.error = error;
      this.accountRecordTypeId = undefined;
      //console.log(error);
    }
  }

  @wire(getPicklistValues, {
    recordTypeId: "$requestRecordTypeId",
    fieldApiName: MACHINES_RENTED_ANNUALLY_FIELD
  })
  
  getAnnualRentalOptions({ error, data }) {
    if (data) {
      this.annualRentalsOptions = data.values;
      this.error = undefined;
    } else if (error) {
      this.error = error;
      this.annualRentalsOptions = undefined;
      //console.log(error);
    }
  }

  @wire(getPicklistValues, {
    recordTypeId: "$requestRecordTypeId",
    fieldApiName: DEDUCTIBLE_PICKLIST
  })
 /* handleIsForestryonAddCoverageEvent(event) {
    //this.deductible1 = event.detail;
    this.loggingMachineResponse = event.detail;
    //this.deductible1 = this.loggingMachineResponse
  }*/
  getDeductibleOptions({ error, data }) {
    if (data) {
      this.deductible1Options = data.values;
      this.error = undefined;
    } else if (error) {
      this.error = error;
      this.deductible1Options = undefined;
      //console.log(error);
    }
  }

  updateDeductible1Options(){
    if(this.equipmentTypes.length === 0){
      this.deductible1Options = [];
      this.deductible1 = null;
      return;
    }
    if(this.equipmentTypes.includes("bforestry")){
      if(this.equipmentTypes.length === 1){
      this.deductible1Options = this.forestryYesOptions;
      this.deductible1 = "$ 5,000";
      }
   else{
      this.deductible1Options = this.forestryYesWithOtherOptions;
      this.deductible1 = "$ 1,000";
    }
  }else{
      this.deductible1Options = this.forestryNoOptions;
      this.deductible1 = "$ 1,000";
    }
  }

  connectedCallback() {
    loadStyle(this, gC_Ins_Css + "/CustomerForm.css");
    this.updateDeductible1Options();
    if (this.additionalCoverage) {
      for (const item in this.additionalCoverage) {
        this[item] = this.additionalCoverage[item];
      }
    }
    //console.log("this.coverageData " + JSON.stringify(this.coverageData));
    this.displayExistingValues();
    if(this.showOptionalCoverage){
     this.equipmentOptions = [ { label: GC_INS_Backhoes, value: "backhoes" },
                                {
                                    label: GC_INS_CompactConsutructionEquipments,
                                    value: "compact"
                                  },
                                { label: GC_INS_Excavators, value: "excavators" },
                                { label: GC_Ins_Forestry, value: "bforestry" },
                                { label: GC_INS_OffRoadTrucks, value: "off road" },
                                { label: GC_INS_PavingEquipment, value: "paving" },
                                { label: GC_INS_SmallTools_Generators, value: "small tools" },
                                { label: GC_INS_TrackTypeTractors, value: "track type" },
                                { label: GC_INS_Other, value: "Other" }];
    }
    this.today = new Date().toISOString().slice(0,10);
  }

  displayExistingValues() {
    if (this.request.partialDataSaved) {
      this.equipmentTypes = this.coverageData.equipmentTypes;
      this.totalCost = this.coverageData.totalCost;
      this.averageValue = this.coverageData.averageValue;
      this.highestValue = this.coverageData.highestValue;
      this.desiredLimit = this.coverageData.desiredLimit;
      this.miscToolsCoverage = this.coverageData.miscToolsCoverage;
      this.showMiscTool =
        this.coverageData.miscToolsCoverage == "Yes"
          ? true
          : this.coverageData.miscToolsCoverage == "No"
          ? false
          : this.showMiscTool;

      this.limitAndDeductible = this.coverageData.limitAndDeductible;
      this.perOccurenceLimit = this.coverageData.perOccurenceLimit;
      this.perEmployeeLimit = this.coverageData.perEmployeeLimit;
      this.deductibleLimit = this.coverageData.deductibleLimit;
      this.maxLimit = this.coverageData.maxLimit;
      this.borrowedEquipCoverage = this.coverageData.borrowedEquipCoverage;
      this.otherEquipDescription = this.coverageData.otherEquipDescription;
      this.annualRentals = this.coverageData.annualRentals;
      this.deductible1 = this.coverageData.deductible1;
      this.requestedPolicyDate = this.coverageData.requestedPolicyDate;
      this.validateEnteredValues();
    }
  }

  handleInput(event) {
    const value = event.target.value;
    const fieldName = event.target.name;
    this[fieldName] = value;
   // console.log(this[fieldName]);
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
    if(fieldName =='perOccurenceLimit'){
    this.perOccurenceLimit = parseFloat(event.target.value);
    this.perEmployeeLimit = this.calculatePercentage(this.perOccurenceLimit, 10);
    this.deductibleLimit = this.calculatePercentage(this.perOccurenceLimit, 5);
    }
   // console.log("this.showBorrowed " + this.showBorrowed);
   /*this.deductible1 = this.borrowedEquipCoverage =="Yes"
   ? "$ 5,000"
   : null;*/
   // console.log("@@@@ET:"+fieldName === "equipmentTypes");
   if(fieldName === "equipmentTypes"){
    this.updateDeductible1Options();
   }
    this.validateEnteredValues();
  }
  calculatePercentage(value, percentage){
    return (value * percentage) / 100;
  }
  validateEnteredValues() {
    if (
      (!this.showBorrowed ||
        (this.showBorrowed && this.showOptionalCoverage &&
          this.equipmentTypes.length > 0 &&
          this.annualRentals &&
          this.totalCost &&
          this.averageValue &&
          this.highestValue &&
          this.desiredLimit &&
          this.deductible1 ) ||
          (this.showBorrowed && !this.showOptionalCoverage &&
            this.equipmentTypes.length > 0 &&
            this.annualRentals &&
            this.totalCost &&
            this.averageValue &&
            this.highestValue )) &&
      (this.miscToolsCoverage == "No" ||
        (this.miscToolsCoverage == "Yes" && this.limitAndDeductible != null ) || (this.miscToolsCoverage == "Yes" && this.perOccurenceLimit != null && this.perOccurenceLimit != "" && this.perOccurenceLimit !== "undefined" && this.perEmployeeLimit != null && this.deductibleLimit != null)) &&
      ((this.showMaxLimit &&
        this.maxLimit != null &&
        typeof this.maxLimit != "undefined") ||
        !this.showMaxLimit) &&
      ((this.showOtherDesc &&
        typeof this.otherEquipDescription != "undefined" &&
        this.otherEquipDescription != "") ||
        !this.showOtherDesc) &&
      this.requestedPolicyDate != null
    ) {
      this.enableSubmit();
    } else {
      this.disableSubmit();
    }
  }

  enableSubmit() {
    this.dispatchEvent(
      new CustomEvent("enablesubmit", { detail: "additionalcoverage" })
    );
  }

  disableSubmit() {
    this.dispatchEvent(
      new CustomEvent("disablesubmit", { detail: "additionalcoverage" })
    );
  }

  @api
  getCoverageValues() {
    return {
      borrowedEquipCoverage: this.borrowedEquipCoverage,
      equipmentTypes: this.equipmentTypes,
      otherEquipDescription: this.otherEquipDescription,
      annualRentals: this.annualRentals,
      totalCost: this.totalCost,
      averageValue: this.averageValue,
      highestValue: this.highestValue,
      desiredLimit: this.desiredLimit,
      deductible1: this.deductible1,
      miscToolsCoverage: this.miscToolsCoverage,
      limitAndDeductible: this.limitAndDeductible,
      perOccurenceLimit: this.perOccurenceLimit,
      perEmployeeLimit: this.perEmployeeLimit,
      deductibleLimit: this.deductibleLimit,
      maxLimit: this.maxLimit,
      requestedPolicyDate: this.requestedPolicyDate
    };
  }

  renderedCallback() {
    this.updateStatus("all");
  }

  updateStatus(event) {
    if (event == "all") {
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