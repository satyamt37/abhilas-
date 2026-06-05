import { LightningElement, wire, api } from "lwc";
import { getPicklistValues } from "lightning/uiObjectInfoApi";
import getStatgingData from "@salesforce/apex/gc_CVA_StagingWizardController.getGenerationField";
import displayAccountCallout from "@salesforce/apex/GC_CVA_StagingCostDetails.displayAccountCallout";
import getSettings from "@salesforce/apex/GC_CVA_Utilities.getSettings";
import isFeatureActive from '@salesforce/apex/GC_CVA_Utilities.isFeatureActive';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { updateRecord } from "lightning/uiRecordApi";
import ID from "@salesforce/schema/CVA_EBS_Staging__c.Id";
import MACHINE_STATUS from "@salesforce/schema/CVA_EBS_Staging__c.Machine_Status__c";
import EFFECTIVE_DATE from "@salesforce/schema/CVA_EBS_Staging__c.Effective_Date__c";
import MODEL from "@salesforce/schema/CVA_EBS_Staging__c.Model__c";
import TERM from "@salesforce/schema/CVA_EBS_Staging__c.Term__c";
import ASSET_LOCATION from "@salesforce/schema/CVA_EBS_Staging__c.Asset_Location__c";
import MACHINE_STATUS_STAMP from "@salesforce/schema/CVA_EBS_Staging__c.Machine_Status_TimeStamp__c";
import SERIAL_NUMBER from "@salesforce/schema/CVA_EBS_Staging__c.Serial_Number__c";
import CVA_HOURS from "@salesforce/schema/CVA_EBS_Staging__c.CVA_Hours__c";
import DIGITAL_SERVICE from "@salesforce/schema/CVA_EBS_Staging__c.Digital_Service__c";
import GENERATION from "@salesforce/schema/CVA_EBS_Staging__c.Generation__c";
import PM_DESCRIPTION from "@salesforce/schema/CVA_EBS_Staging__c.PM_Description__c";
import CONTRACT_TYPE from "@salesforce/schema/CVA_EBS_Staging__c.Contract_Type__c";
import STARTING_HOURS from "@salesforce/schema/CVA_EBS_Staging__c.CVA_Starting_Hours__c";
import EQUIPMENT_CONFIGURATION from "@salesforce/schema/CVA_EBS_Staging__c.Equipment_Configuration__c";
import MACHINE_CONNECTIVITY from "@salesforce/schema/CVA_EBS_Staging__c.Machine_Connectivity__c";
import DEALER_NAME from "@salesforce/schema/CVA_EBS_Staging__c.Dealer_Name__c";
import DEALER_CODE from "@salesforce/schema/CVA_EBS_Staging__c.Dealer_Code__c";
import STARTING_INTERVAL_POSITION from "@salesforce/schema/CVA_EBS_Staging__c.Starting_Interval_Position__c";
//import CVA_ErrorText_DWH from "@salesforce/label/c.CVA_ErrorText_DWH";
import GC_CVA_Missing_Effective_Date from "@salesforce/label/c.GC_CVA_Missing_Effective_Date";
import GC_CVA_Machine_Status_TimeStamp_label from "@salesforce/label/c.GC_CVA_Machine_Status_TimeStamp_label";
import GC_CVA_Asset_Location from "@salesforce/label/c.GC_CVA_Asset_Location";
import GC_CVA_Starting_Hours from "@salesforce/label/c.GC_CVA_Starting_Hours";
import GC_CVA_CVA_Details from "@salesforce/label/c.GC_CVA_CVA_Details";
import GC_CVA_Starting_Interval_Position from "@salesforce/label/c.GC_CVA_Starting_Interval_Position";
import GC_CVA_Generation from "@salesforce/label/c.GC_CVA_Generation";
import GC_CVA_Machine_Connectivity from "@salesforce/label/c.GC_CVA_Machine_Connectivity";

import { NavigationMixin } from "lightning/navigation";

export default class Gc_CVA_StagingQuoteDetailsScreen extends NavigationMixin(
  LightningElement
) {
  stagingRecord;
  @api recordId;
  machineStatus = MACHINE_STATUS;
  effectiveDate = EFFECTIVE_DATE;
  model = MODEL;
  term = TERM;
  serialNumber = SERIAL_NUMBER;
  cvaHours = CVA_HOURS;
  digitalService = DIGITAL_SERVICE;
  generation;
  pmDescription = PM_DESCRIPTION;
  cvaStartingHours = STARTING_HOURS;
  contractType = CONTRACT_TYPE;
  equipmentConfig = EQUIPMENT_CONFIGURATION;
  startingIntervalNew;
  startingIntervalUsed;

  contractTypeValue;
  equipmentConfigValue = "";
  cvaStartingHoursValue = "";
  assetLocationValue = "";
  machineConnectivityValue;
  startingIntervalPositionValue;
  showSpinner = false;
  showPrevious = true;
  showNext = true;
  generationVAl;
  exitWizard = false;
  picklistRecordId = "";
  showeffectiveDateError = false;
  assetLocation = ASSET_LOCATION;
  machineStatusStampRaw = MACHINE_STATUS_STAMP;
  machineStatusStamp = MACHINE_STATUS_STAMP;
  dealerAccName;
  dealerName = DEALER_NAME;
  dealerCode = DEALER_CODE;
  dealerNotSelectedError = false;
  showDealerField = false;
  productBuilderActive = false;


  labels = {
    //CVA_ErrorText_DWH,
    GC_CVA_Missing_Effective_Date,
    GC_CVA_Machine_Status_TimeStamp_label,
    GC_CVA_Starting_Hours,
    GC_CVA_Asset_Location,
    GC_CVA_CVA_Details,
    GC_CVA_Starting_Interval_Position,
    GC_CVA_Generation,
    GC_CVA_Machine_Connectivity
  };

  @wire(getPicklistValues, {
    recordTypeId: "$picklistRecordId",
    fieldApiName: MACHINE_CONNECTIVITY
  })
  machineConnectivityPicklistValues;

  @wire(getPicklistValues, {
    recordTypeId: "$picklistRecordId",
    fieldApiName: STARTING_INTERVAL_POSITION
  })
  startingIntervalPositionPicklistValues;

  get formattedMachineStatusStamp() {
    if (this.machineStatusStamp instanceof Date) {
        // Format the Date object as needed
        return this.machineStatusStamp.toLocaleString('en-US', {
            year: 'numeric',
            month: 'numeric',
            day: 'numeric',
            hour: 'numeric',
            minute: 'numeric'
        });
    } else {
        return ''; // Return an empty string if the value is not a valid Date
    }
  }

  connectedCallback() {
    // get generic record type ID and default picklist values
    // THEN get ProductBuilderActive custom setting
    // THEN get staging data
    
    getSettings({
    customSettings: {
      RECORDTYPE: {
        type: "Record Type",
        subType: "Generic Record Type ID",
        apexClass: null
      },
      STARTINGNEW: {
        type: "Field",
        subType: "StartingIntervalNew",
        apexClass: null
      },
      STARTINGUSED: {
        type: "Field",
        subType: "StartingIntervalUsed",
        apexClass: null
      }
    }
    }).then((result) => {
      if (result) {
          if(result.RECORDTYPE && result.RECORDTYPE.length){
              this.picklistRecordId = result.RECORDTYPE[0];
          }
          if(result.STARTINGNEW && result.STARTINGNEW.length){
              this.startingIntervalNew = result.STARTINGNEW[0];
          }
          if(result.STARTINGUSED && result.STARTINGUSED.length){
              this.startingIntervalUsed = result.STARTINGUSED[0];
          }
      }
    })
    .finally(()=>{
        this.getActiveSetting();
    })
  }


  getActiveSetting(){
    isFeatureActive({
        featureName: 'ProductBuilderActive'
    })
    .then(result => {
        if (result) {
            this.productBuilderActive = true;
        }
    })
    .finally(()=>{
        this.getStagingData();
    })
  }

  getStagingData(){
    getStatgingData({ recordId: this.recordId })
    .then((result) => {
      this.generation = result[0].Generation__c;
      this.dealerName = result[0].Dealer_Name__c;
      this.dealerAccName = result[0].Dealer_Name__r.Name;
      this.dealerCode = result[0].Dealer_Code__c;
      this.showDealerField = true;
      this.machineConnectivityValue = result[0].Machine_Connectivity__c ? result[0].Machine_Connectivity__c : "";
      if(this.productBuilderActive){
          this.startingIntervalPositionValue = result[0].Starting_Interval_Position__c ? result[0].Starting_Interval_Position__c :
            ((result[0].Machine_Status__c.toLowerCase() == 'new') ? this.startingIntervalNew : this.startingIntervalUsed);
      }
      this.machineStatusStampRaw = result[0].Machine_Status_TimeStamp__c;
      this.cvaStartingHoursValue = result[0].CVA_Starting_Hours__c;
      this.assetLocationValue = result[0].Asset_Location__c;

      const machineStatusTimestamp = new Date(result[0].Machine_Status_TimeStamp__c);
      if (!isNaN(machineStatusTimestamp.getTime())) {
          this.machineStatusStamp = machineStatusTimestamp;
      } else {
          this.machineStatusStamp = null; // Set to null if not a valid date
      }
    });
  }
  
  isEmpty(value){
    return (value == null || value.length === 0);
  }

  handleNextButton() {
    let effectiveDate = this.template.querySelector("[data-id='effectiveDate']").value;
    let machineStatus= this.template.querySelector("[data-id='machineStatus']").value ;
    let model=       this.template.querySelector("[data-id='model']").value ;
    let term=       this.template.querySelector("[data-id='term']").value ;
    let serialNumber=       this.template.querySelector("[data-id='serialNumber']").value ;
    let cvaHours=       this.template.querySelector("[data-id='cvaHours']").value ;
    let digitalService=       this.template.querySelector("[data-id='digitalService']").value ;
    let generation=       this.template.querySelector("[data-id='generation']").value ;
    let pmDescription=      this.template.querySelector("[data-id='pmDescription']").value ;
    let contractType=      this.template.querySelector("[data-id='contractType']").value ;
    let cvaStartingHours=       this.template.querySelector("[data-id='cvaStartingHours']").value ;
    let equipmentConfig=       this.template.querySelector("[data-id='equipmentConfig']").value ;
    let machineConnectivity=       this.template.querySelector("[data-id='machineConnectivity']").value;
    let machineStatusStamp=       this.machineStatusStampRaw;
    let assetLocation=       this.template.querySelector("[data-id='assetLocation']").value ;
    //let dealerName=       this.template.querySelector("[data-id='dealerName']").value ;
    //let dealerCode=       this.template.querySelector("[data-id='dealerCode']").value ;


    if (effectiveDate == null) {
      this.showeffectiveDateError = true;
    } else {
      this.showeffectiveDateError = false;
    }

	if (this.dealerNotSelectedError) {
		this.dispatchEvent(
			new ShowToastEvent({
			title: "Dealer not selected",
			message: "Please select a dealer to continue.",
			variant: "error"
			})
		);
	} else if(this.dealerCode == "9000") {
		// console.log(this.template.querySelector("[data-id='dealer-name']").value);
		this.dispatchEvent(
			new ShowToastEvent({
			title: "Invalid dealer for booking.",
			message: "Select a new dealer to continue.",
			variant: "error"
			})
		);
	} else {
		let validated = true;
		this.template.querySelectorAll('.validate').forEach((input)=>{
			if(validated){
				validated = input.reportValidity();
			}
		});
		if(!validated){
          this.dispatchEvent(
            new ShowToastEvent({
              title: "Error",
              message: "Please enter values in required entries",
              variant: "error"
            })
          );
        } else {
          this.saveCVAValues();
        }
	}
  }

  handleSaveExit() {
    this.exitWizard = true;
    this.handleNextButton();
  }

  navigateToRecordPage() {
    let sfdcBaseURL = window.location.origin;
    window.open(sfdcBaseURL + "/" + this.recordId, "_self");
  }

  saveCVAValues() {
    this.showSpinner = true;
    const fields = {};
    fields[ID.fieldApiName] = this.recordId;


 
    fields[GENERATION.fieldApiName] = this.template.querySelector("[data-id='generation']"    ).value;  
    fields[MACHINE_STATUS.fieldApiName] = this.template.querySelector("[data-id='machineStatus']"    ).value;
    fields[MACHINE_CONNECTIVITY.fieldApiName] = this.template.querySelector(  "[data-id='machineConnectivity']"    ).value;
    if(this.productBuilderActive){
        fields[STARTING_INTERVAL_POSITION.fieldApiName] = this.template.querySelector(  "[data-id='startingIntervalPosition']"    ).value;
    }
    fields[MODEL.fieldApiName] =   this.template.querySelector("[data-id='model']").value;
    fields[TERM.fieldApiName] =  this.template.querySelector("[data-id='term']").value;
    fields[SERIAL_NUMBER.fieldApiName] = this.template.querySelector(   "[data-id='serialNumber']"  ).value;
    fields[CVA_HOURS.fieldApiName] = this.template.querySelector(  "[data-id='cvaHours']"   ).value;
    fields[DIGITAL_SERVICE.fieldApiName] = this.template.querySelector(  "[data-id='digitalService']" ).value;
    fields[PM_DESCRIPTION.fieldApiName] = this.template.querySelector(    "[data-id='pmDescription']" ).value;
    fields[CONTRACT_TYPE.fieldApiName] = this.template.querySelector(    "[data-id='contractType']"   ).value;
    fields[STARTING_HOURS.fieldApiName] = this.template.querySelector(   "[data-id='cvaStartingHours']"   ).value;
    fields[EQUIPMENT_CONFIGURATION.fieldApiName] = this.template.querySelector(    "[data-id='equipmentConfig']"   ).value;
    fields[EFFECTIVE_DATE.fieldApiName] = this.template.querySelector(      "[data-id='effectiveDate']"   ).value;
    fields[ASSET_LOCATION.fieldApiName] =  this.template.querySelector("[data-id='assetLocation']").value;
    fields[MACHINE_STATUS_STAMP.fieldApiName] =  this.machineStatusStampRaw;
    fields[DEALER_CODE.fieldApiName] =  this.dealerCode;
    fields[DEALER_NAME.fieldApiName] =  this.dealerName;
    //fields[DEALER_CODE.fieldApiName] =  this.template.querySelector("[data-id='dealerCode']").value;
    //fields[DEALER_NAME.fieldApiName] =  this.template.querySelector("[data-id='dealerName']").value;
    

    const recordInput = { fields };
    updateRecord(recordInput)
		.then(() => {
			this.makeCalloutToCostAPI();
		})
		.catch((error) => {
			this.dispatchEvent(
        new ShowToastEvent({
          title: "Error creating record",
          message: error.body.message,
          variant: "error"
        })
			);
		});
  }

  makeCalloutToCostAPI() {
		this.showSpinner = true;
		displayAccountCallout({ stageId: this.recordId })
		.then((result) => {
			if (result === "Success") {
				if(this.exitWizard){
					this.navigateToRecordPage();
				} else {
					let data = { nextScreen: "priceDetailsScreen" };
					const nextScreenEvent = new CustomEvent("nextscreen", {
						detail: data
					});
					this.dispatchEvent(nextScreenEvent);
				}
			} else {
				this.showSpinner = false;
				this.dispatchEvent(
					new ShowToastEvent({
						title: "Error",
						message: "Unable to return result:" + result,
						variant: "error"
					})
				);
			}
		})
		.catch((error) => {
			this.dispatchEvent(
				new ShowToastEvent({
					title: "Error",
					message: error.message,
					variant: "error"
				})
			);
		})
		.finally(()=>{
			this.showSpinner = false;
		})
  }
    
  handlePrevButton() {
    let data = { prevScreen: "installAtAddress" };
    const nextScreenEvent = new CustomEvent("prevscreen", { detail: data });
    this.dispatchEvent(nextScreenEvent);
  }

  
  
  get recordFormClass(){
    if(this.showSpinner){
      return "slds-hidden";
    } else {
      return "";
    }
  }

  getNewDealer(event) {
    this.newDealer = event.detail;
    this.dealerAccName = this.newDealer.record.name;
    this.dealerName = this.newDealer.record.id;
    this.dealerCode =
    this.newDealer.record.code != null ? this.newDealer.record.code : "";
	  this.dealerSupplierNumber = 
	  this.newDealer.record.supplier != null ? this.newDealer.record.supplier : "";
    this.dealerNotSelectedError = false;
  }

  handleDealerRemoved(event) {
    this.dealerNotSelectedError = true;
	  this.dealerCode = "";
  } 
}