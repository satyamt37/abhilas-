import { LightningElement, track, wire, api } from "lwc";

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
import GC_INS_YES from "@salesforce/label/c.GC_Ins_Yes";
import GC_INS_NO from "@salesforce/label/c.GC_Ins_No";
import GC_INS_Other from "@salesforce/label/c.GC_INS_Other";
import gc_INS_Me from "@salesforce/label/c.gc_INS_Me";
import gc_INS_MyEmployees from "@salesforce/label/c.gc_INS_MyEmployees";
import gc_INS_Lessthan1 from "@salesforce/label/c.gc_INS_Lessthan1";
import gc_INS_RepairShop from "@salesforce/label/c.gc_INS_RepairShop";
import gc_INS_1_2Years from "@salesforce/label/c.gc_INS_1_2Years";
import gc_INS_3_5_Years from "@salesforce/label/c.gc_INS_3_5_Years";
import gc_INS_6OrMoreYears from "@salesforce/label/c.gc_INS_6OrMoreYears";

import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ins_Css from "@salesforce/resourceUrl/GC_INS_CSS";

export default class Gc_INS_EquipmentQuestions extends LightningElement {
  antitheft;
  equipmentTheft;
   fireSuppression = [];
  riskOfFire;
  maintenanceOfEquipment;
  whoMaintains;
  maintennaceMethod = "";
  operatorTraining;
  constructionOPerations;
  yearExperience;
  @api request = {};
  @api detailsFilled = false;
  @api questionsData;
  noError = false;

  error;
  @track showEquipmentTheft = false;
  @track showriskOfFire = false;
  @track showmaintennaceMethod = false;
  @track showconstructionOPerations = false;
  @track showwhoMaintains = false;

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
      { label: gc_INS_Me, value: "Self" },
      { label: gc_INS_MyEmployees, value: "Employees" },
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

  label = {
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

  enteredFS = {
  'Yes - Extinguishers':false,
    'Yes - Automatic Fire Suppression Devices':false,
    'No':false,
  }

  connectedCallback() {
    //debugger;
    loadStyle(this, gC_Ins_Css + "/CustomerForm.css");
    this.displayExistingValues();

   // debugger;
  }

  renderedCallback() {
    this.updateStatus("all");
     this.populatefireSuppressionCheckboxes();


  }
  displayExistingValues() {
    if (this.request.partialDataSaved) {
      this.antitheft = this.questionsData.antitheft;
      this.showEquipmentTheft =
        this.questionsData.antitheft == "Yes"
          ? false
          : this.questionsData.antitheft == "No"
          ? true
          : this.showEquipmentTheft;
      this.equipmentTheft = this.questionsData.equipmentTheft;
      this.fireSuppression =
        this.questionsData.fireSuppression == null
          ? this.fireSuppression
          : this.questionsData.fireSuppression;
      this.riskOfFire = this.questionsData.riskOfFire;
      this.showriskOfFire = this.fireSuppression.includes("No")? true : false;
      //console.log('Old values--> '+this.fireSuppression);
      this.populatefireSuppressionCheckboxes();
      this.maintenanceOfEquipment = this.questionsData.maintenanceOfEquipment;

      this.showwhoMaintains =
        this.questionsData.maintenanceOfEquipment == "No"
          ? true
          : this.questionsData.maintenanceOfEquipment == "Yes"
          ? false
          : this.showwhoMaintains;
      this.whoMaintains = this.questionsData.whoMaintains;
      this.showmaintennaceMethod =
        this.questionsData.whoMaintains == GC_INS_Other ? true : false;
      this.maintennaceMethod =
        typeof this.questionsData.maintennaceMethod != "undefined"
          ? this.questionsData.maintennaceMethod
          : "";
      this.operatorTraining = this.questionsData.operatorTraining;
      // this.showconstructionOPerations = this.questionsData.operatorTraining
      //   ? false
      //   : true;
      this.constructionOPerations = this.questionsData.constructionOPerations;
      this.yearExperience = this.questionsData.yearExperience;
      this.enableSubmitButton();
    }
  }

  @api enableSubmitButton() {
    let antiTheftEquipments = false;
    let fireSuppressionriskOfFire = false;
    let dealerForMaintenance = false;
    let operatorTraining = false;
    let yearsExp = false;
    if (
      this.antitheft == "Yes" ||
      (this.antitheft == "No" &&
        this.equipmentTheft != "" &&
        typeof this.equipmentTheft != "undefined")
    ) {
      antiTheftEquipments = true;
    }

    if (
      this.enteredFS["Yes - Extinguishers"] ||
      this.enteredFS["Yes - Automatic Fire Suppression Devices"] ||
      (this.enteredFS["No"] &&
        this.riskOfFire != "" &&
        typeof this.riskOfFire != "undefined")
    ) {
      fireSuppressionriskOfFire = true;
    }

    if (
      this.maintenanceOfEquipment == "Yes" ||
      (this.maintenanceOfEquipment == "No" &&
        this.whoMaintains != null &&
        (this.whoMaintains == "Self" ||
          this.whoMaintains == "Employees" ||
          this.whoMaintains == "Repair Shop" ||
          (this.whoMaintains == "Other" && this.maintennaceMethod !== "")))
    ) {
      dealerForMaintenance = true;
    }

    if (this.operatorTraining != null) {
      operatorTraining = true;
    }

    if (this.yearExperience != null) {
      yearsExp = true;
    }

    //
    if (
      antiTheftEquipments &&
      fireSuppressionriskOfFire &&
      dealerForMaintenance &&
      operatorTraining &&
      yearsExp
    ) {
      this.dispatchEvent(
        new CustomEvent("enablesubmit", { detail: "requestquestions" })
      );
    } else {
      this.disableSubmitButton();
    }
  }

  @api disableSubmitButton() {
    this.detailsFilled = false;
    this.dispatchEvent(new CustomEvent("disablesubmit"));
  }

  handleInputChange(event) {
    //debugger;
    const { name, value } = event.target;
    if (name === "antitheft") {
      this.antitheft = event.target.value;
      this.showEquipmentTheft = value === "No";
     
      //console.log(this.antitheft);
    } 
    else if (name === "fireSuppression") {
     // console.log('fdfsdfd --> ' + JSON.stringify(event.target.value))
     // this.fireSuppression = event.target.value;
       const instance = this;
        this.fireSuppression = [];
        this.showriskOfFire = false;
        this.enteredFS["Yes - Extinguishers"] = false;
        this.enteredFS["Yes - Automatic Fire Suppression Devices"] = false;
        this.enteredFS['No'] = false;
        this.template.querySelectorAll('lightning-input.business-involved-checkbox').forEach((box)=>{
            if(box.checked){
                instance.fireSuppression.push(box.value);
                if(box.value == "No"){
                  this.showriskOfFire = true;
                }
                this.enteredFS[box.value] = true;
            }
        });
        this.populatefireSuppressionCheckboxes();
    }
    else if (name === "fireSuppression1") {
      this.fireSuppression = event.target.value;
      this.showriskOfFire = value === "No";
      
    }
     else if (name === "whoMaintains") {
      this.whoMaintains = event.target.value;
      this.showmaintennaceMethod = value === "Other";
    } else if (name === "operatorTraining") {
      this.operatorTraining = event.target.value;
      this.showconstructionOPerations = value === "No";
    } else if (name === "equipmentTheft") {
      this.equipmentTheft = event.target.value;
    } else if (name === "riskOfFire") {
      this.riskOfFire = event.target.value;
    } else if (name === "maintenanceOfEquipment") {
      this.maintenanceOfEquipment = event.target.value;
      this.showwhoMaintains = value === "No";
      this.showmaintennaceMethod =
        this.maintenanceOfEquipment == "Yes"
          ? false
          : this.showmaintennaceMethod;
      this.whoMaintains =
        this.maintenanceOfEquipment == "Yes" ? false : this.whoMaintains;
    } else if (name === "maintennaceMethod") {
      this.maintennaceMethod = event.target.value;
    } else if (name === "constructionOPerations") {
      this.constructionOPerations = event.target.value;
    } else if (name === "yearsExperience") {
      this.yearExperience = event.target.value;
    }

    var inputVal = event.target.value;
    if (inputVal == null || inputVal == "" || inputVal == "undefined") {
      event.target.classList.add("addressInfo");
      event.target.classList.add("required-data");
    } else {
      event.target.classList.remove("addressInfo");
      event.target.classList.remove("required-data");
    }

    if (name == "constructionOPerations") {
      if (inputVal == null || inputVal == "" || inputVal == "undefined") {
        event.target.classList.add("addressInfo");
        event.target.classList.remove("required-data");
      } else {
        event.target.classList.remove("addressInfo");
        event.target.classList.remove("required-data");
      }
    }

    this.enableSubmitButton();
  }

  updateStatus(event) {
    if (event == "all") {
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
    }
    if (name == "constructionOPerations") {
      if (inputVal == null || inputVal == "" || inputVal == "undefined") {
        event.target.classList.add("addressInfo");
        event.target.classList.remove("required-data");
      } else {
        event.target.classList.remove("addressInfo");
        event.target.classList.remove("required-data");
      }
    }
  }

  verifyDataBeforeSave() {
    if (
      this.antitheft &&
      this.equipmentTheft &&
      this.fireSuppression &&
      this.riskOfFire &&
      this.maintenanceOfEquipment &&
      this.whoMaintains &&
      this.maintennaceMethod &&
      this.operatorTraining &&
      this.constructionOPerations
    ) {
      this.noError = true;
      this.enableSubmitButton();
    } else {
      this.noError = false;
    }
  }

  @api saveEquipmentQuestion() {
    let equipmentQuestions = {
      antitheft: this.antitheft,
      equipmentTheft: this.equipmentTheft,
      fireSuppression: this.fireSuppression,
      riskOfFire: this.riskOfFire,
      maintenanceOfEquipment: this.maintenanceOfEquipment,
      whoMaintains: this.whoMaintains,
      maintennaceMethod: this.maintennaceMethod,
      operatorTraining: this.operatorTraining,
      constructionOPerations: this.constructionOPerations,
      yearExperience: this.yearExperience,
     // extinguishers : this.enteredFS['Yes - Extinguishers'], 
      //noFireSuppressionDevices : this.enteredFS['Yes - Automatic Fire Suppression Devices'],
     // fireSuppressionDevices : this.enteredFS['No']
    };
    this.dispatchEvent(
      new CustomEvent("saveequipments", {
        detail: equipmentQuestions
      })
    );
   // console.log("equipmentQuestions 157" + JSON.stringify(equipmentQuestions));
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

 populatefireSuppressionCheckboxes( ){

  // debugger;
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
            this.template.querySelectorAll('lightning-input.business-involved-checkbox').forEach((box)=>{
                box.classList.remove("disabled");
                box.disabled = false;
                box.checked = false;
            });
        } else {
            this.template.querySelectorAll('lightning-input.business-involved-checkbox').forEach((box)=>{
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
    this.fireSuppression.forEach((involvement)=>{
        instance.enteredFS[involvement] = true;
    });
    if(this.fireSuppression.length){
        //this.handlefireSuppressionValidation();
    }
 }
 handlefireSuppressionValidation(){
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

 handlefireSuppressionFocus(){
    const fireSuppressionGroup = this.template.querySelector(".faux-checkbox-group.business-involved-checkbox-group");
    fireSuppressionGroup.classList.add('has-focus');
 }

 handlefireSuppressionBlur(){
    const fireSuppressionGroup = this.template.querySelector(".faux-checkbox-group.business-involved-checkbox-group");
    fireSuppressionGroup.classList.remove('has-focus');
    const instance = this;
    window.setTimeout(function(){
        let shouldUpdate = true;
        if(fireSuppressionGroup.classList.contains("has-focus")){
            shouldUpdate = false;
        }
        if(shouldUpdate){
            instance.handlefireSuppressionValidation();
        }
    },300);
 }

}