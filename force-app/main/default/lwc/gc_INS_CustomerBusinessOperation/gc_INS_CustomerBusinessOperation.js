import { LightningElement,api,wire,track } from 'lwc';
import getBusinessInvolved from "@salesforce/apex/gc_InsuranceController.getBusinessInvolved";
import { getObjectInfo, getPicklistValues } from "lightning/uiObjectInfoApi";
import REQUEST_OBJECT from "@salesforce/schema/Request__c";
import JOBSITE_FIELD from "@salesforce/schema/Request__c.Jobsites__c";
import JOBSITE_RADIUS_FIELD from "@salesforce/schema/Request__c.Jobsite_Radius__c";
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ins_Css from "@salesforce/resourceUrl/GC_INS_CSS";

import GC_INS_BusinessOperation from '@salesforce/label/c.GC_INS_BusinessOperation';
import GC_INS_EquipmentDamage from '@salesforce/label/c.GC_INS_EquipmentDamage';
import GC_INS_BusinessInvolved from '@salesforce/label/c.GC_INS_BusinessInvolved';
import GC_INS_SITES_OFFICE from '@salesforce/label/c.GC_INS_SITES_OFFICE';
import GC_INS_SITES from '@salesforce/label/c.GC_INS_SITES';
import GC_INS_LendEquipment from '@salesforce/label/c.GC_INS_LendEquipment';
import GC_INS_SafetyDirector from '@salesforce/label/c.GC_INS_SafetyDirector';
import GC_INS_YES from "@salesforce/label/c.GC_Ins_Yes";
import GC_INS_NO from "@salesforce/label/c.GC_Ins_No";
import GC_INS_Faux_Checkbox_Group_Error from "@salesforce/label/c.GC_INS_Faux_Checkbox_Group_Error";
import GC_INS_SiteForeman from '@salesforce/label/c.GC_INS_SiteForeman';

export default class Gc_INS_CustomerBusinessOperation extends LightningElement {

enteredBO = {
        'jobsite':'',
    'jobsiteradius':'',
    'Demolition':false,
    'MulchProcessing':false,
    'Forestry':false,
    'NoneListed':false,
    'equipmentdamage':'',
    'lendequipment':'',
    'safetydirector':'',
    'siteforeman':''};
    
    @api equipmentdamage;
    @api lendequipment;
    @api safetydirector;
    @api siteforeman;
    @api demo;
    @api mulch;
    @api forestry;
    @api nonelisted;
    @track enteredAddressError;
    requestRecordTypeId;
    BOError;    
    @track businessinvolvedval = new Array();
    @api setjobsite;
    @api setjobsiteradius;
    jobsiteRadiusOption;
    jobsiteOption;
    showCheckboxes = false;
    hasRenderedCheckboxes = false;

    yesornoOption = [
		{ label: GC_INS_YES, value: "Yes" },
        { label: GC_INS_NO, value: "No" }
    ];

    label = {
    GC_INS_BusinessOperation,
    GC_INS_EquipmentDamage,
    GC_INS_BusinessInvolved,
    GC_INS_SITES_OFFICE,
    GC_INS_SITES,
    GC_INS_LendEquipment,
    GC_INS_SafetyDirector,
    GC_INS_Faux_Checkbox_Group_Error,
    GC_INS_SiteForeman
    };

@wire(getObjectInfo, { objectApiName: REQUEST_OBJECT })
getRequestRecId({ error, data }) {
    if (data) {
        this.requestRecordTypeId = data.defaultRecordTypeId;
        this.error = undefined;
    } else if (error) {
        this.error = error;
        this.requestRecordTypeId = undefined;
        // console.log(error);
    }
}

@wire(getPicklistValues, { recordTypeId: "$requestRecordTypeId", fieldApiName: JOBSITE_FIELD })
getJobsite({ error, data }) {
    if (data) {
        this.jobsiteOption = data.values;
        this.error = undefined;
    } else if (error) {
        this.error = error;
        this.jobsiteOption = undefined;
        // console.log(error);
    }
}

@wire(getPicklistValues, { recordTypeId: "$requestRecordTypeId", fieldApiName: JOBSITE_RADIUS_FIELD })
getJobsiteRadius({ error, data }) {
    if (data) {
        this.jobsiteRadiusOption = data.values;
        this.error = undefined;
    } else if (error) {
        this.error = error;
        this.jobsiteRadiusOption = undefined;
        // console.log(error);
    }
}

@wire(getBusinessInvolved, {})
wiredBusinessInvolved({ error, data }) {
    if (data) {
        this.businessinvolvedOptions = data.map((option) => {
            return {
            label: option.label,
            value: option.value
            };
        });
        this.showCheckboxes = true;
    } else if (error) {
        // console.log(error);
    }
}
connectedCallback() {
    loadStyle(this, gC_Ins_Css + "/CustomerForm.css");
    this.safetydirectorval = this.safetydirector;
    this.siteforemanval = this.siteforeman;
    this.lendequipmentval = this.lendequipment;
    this.equipmentdamageval = this.equipmentdamage;
    this.enteredBO['jobsite'] = this.setjobsite;
    this.enteredBO['jobsiteradius'] = this.setjobsiteradius;
    this.enteredBO['safetydirector'] = this.safetydirector;
    this.enteredBO['siteforeman'] = this.siteforeman;
    this.enteredBO['lendequipment'] = this.lendequipment;
    this.enteredBO['equipmentdamage'] = this.equipmentdamage;
    if(this.demo || this.mulch || this.forestry || this.nonelisted)
    {
        if (this.demo)
        {
            this.businessinvolvedval.push('Demolition');
            this.enteredBO['Demolition'] = true;
        }
        if (this.mulch)
        {
            this.businessinvolvedval.push('MulchProcessing');
            this.enteredBO['MulchProcessing'] = true;
        }
        if (this.forestry)
        {
            this.businessinvolvedval.push('Forestry');
            this.enteredBO['Forestry'] = true;
        }
        if (this.nonelisted)
        {
            this.businessinvolvedval.push('NoneListed');
            this.enteredBO['NoneListed'] = true;
        }
    }
    this.updateStatus();
}

renderedCallback() {
    this.updateStatus();
    this.template.querySelectorAll("lightning-input").forEach((child) => {
        let inputVal = child.value;
        if (inputVal == null || inputVal == "" || inputVal == "undefined") {
            child.classList.add("addressInfo");
            child.classList.add("required-data");
            child.classList.add("equip-field");

        } else {
            child.classList.remove("addressInfo");
            child.classList.remove("required-data");
            child.classList.remove("equip-field");
        }
    });
    
    if(this.showCheckboxes && !this.hasRenderedCheckboxes){
        this.hasRenderedCheckboxes = true;
        this.populateBusinessInvolvedCheckboxes();
    }
}
 
setBOOptionValue(value,fld) {
    //assign the radio button value
    if (value == null || value === "" || value == "undefined") {
        return '';
    } else
    {   
        let returnVal =value ? 'Yes' : 'No';
        this.enteredBO[fld] = value;
        return returnVal;
    }
}

setBOCheckboxValue(chkvalue) {
    if (chkvalue != null && chkvalue != "") {
        this.value.push(chkvalue);
    }
}

@api getBODetails() {
    return this.enteredBO;
}

handleBOinput(event) {
    const inputName = event.target.name;
    if (inputName == 'businessinvolved') {
        const instance = this;
        this.businessinvolvedval = [];
        this.enteredBO['Demolition'] = false;
        this.enteredBO['MulchProcessing'] = false;
        this.enteredBO['Forestry'] = false;
        this.enteredBO['NoneListed'] = false;
        this.template.querySelectorAll('lightning-input.business-involved-checkbox').forEach((box)=>{
            if(box.checked){
                instance.businessinvolvedval.push(box.value);
                this.enteredBO[box.value] = true;
            }
        });
        this.populateBusinessInvolvedCheckboxes();
    } else {
        const inputVal = event.target.value;
        this.enteredBO[inputName] = inputVal;
    }
    
    //update CSS classes on the losses inputs
    if(event.target.classList.contains('addressOptionInfo')) {
        event.target.classList.remove("addressOptionInfo");
        event.target.classList.remove("required-data");
    } else {
        let inputVal = event.detail.value;
        if (inputVal == null || inputVal == "" || inputVal == "undefined") {
            event.target.classList.add("addressInfo");
            if (inputName != 'businessinvolved')
                event.target.classList.add("required-data");

        } else {
            event.target.classList.remove("addressInfo");
            event.target.classList.remove("required-data");
            
        }
    }

    this.updateStatus();
}

updateStatus() {
    const currentYear = new Date().getFullYear();
    this.BOError = false;
    if (this.enteredBO['Demolition'] == false &&
        this.enteredBO['MulchProcessing'] == false &&
        this.enteredBO['Forestry'] == false &&
        this.enteredBO['NoneListed'] == false) {
        this.BOError = true;
    }
    this.template.querySelectorAll("lightning-radio-group").forEach((child) => {
        let inputVal = child.value;
        if (inputVal == null || inputVal == "" || inputVal == "undefined")  {
            this.BOError = true;
        } 
    });
    const selectEvent = new CustomEvent('boevent', {
        detail: {
            isBOhasFormError: this.BOError
        }
    });
    this.dispatchEvent(selectEvent);
 }
 @api
 checkRequiedFields() {
      this.template.querySelectorAll("lightning-input").forEach((child) => {
           child.reportValidity();
      });
      this.template.querySelectorAll("lightning-combobox").forEach((child) => {
         child.reportValidity();
     });
     this.template.querySelectorAll("lightning-radio-group.addressInfo").forEach((child) => {
        child.reportValidity();
       
    });
    this.template.querySelectorAll("lightning-checkbox-group").forEach((child) => {
        child.reportValidity();
       
    });
    this.handleBusinessInvolvedValidation();
}

handleBusinessInvolvedValidation(){
    let hasBusinessInvolvedIn = false;
    this.template.querySelectorAll("lightning-input.business-involved-checkbox").forEach((child) => {
        if(child.checked){
            hasBusinessInvolvedIn = true;
        }
    });
    const businessInvolvedGroup = this.template.querySelector(".faux-checkbox-group.business-involved-checkbox-group");
    if(hasBusinessInvolvedIn){
        businessInvolvedGroup.classList.remove('slds-has-error');
    } else {
        businessInvolvedGroup.classList.add('slds-has-error');
    }
 }

 handleBusinessInvolvedFocus(){
    const businessInvolvedGroup = this.template.querySelector(".faux-checkbox-group.business-involved-checkbox-group");
    businessInvolvedGroup.classList.add('has-focus');
 }

 handleBusinessInvolvedBlur(){
    const businessInvolvedGroup = this.template.querySelector(".faux-checkbox-group.business-involved-checkbox-group");
    businessInvolvedGroup.classList.remove('has-focus');
    const instance = this;
    window.setTimeout(function(){
        let shouldUpdate = true;
        if(businessInvolvedGroup.classList.contains("has-focus")){
            shouldUpdate = false;
        }
        if(shouldUpdate){
            instance.handleBusinessInvolvedValidation();
        }
    },300);
 }

 populateBusinessInvolvedCheckboxes(){
    const instance = this;
    let naChecked = this.businessinvolvedval.includes("NoneListed");
    if(naChecked){
        this.businessinvolvedval = ["NoneListed"];
        this.template.querySelectorAll('lightning-input.business-involved-checkbox').forEach((box)=>{
            if(box.value=="NoneListed"){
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
        if(this.businessinvolvedval.length == 0){
            this.template.querySelectorAll('lightning-input.business-involved-checkbox').forEach((box)=>{
                box.classList.remove("disabled");
                box.disabled = false;
                box.checked = false;
            });
        } else {
            this.template.querySelectorAll('lightning-input.business-involved-checkbox').forEach((box)=>{
                if(box.value=="NoneListed"){
                    box.checked = false;
                    box.classList.add("disabled");
                    box.disabled = true;
                } else {
                    box.classList.remove("disabled");
                    box.disabled = false;
                    box.checked = instance.businessinvolvedval.includes(box.value);
                }
            });
        }
    }
    this.businessinvolvedval.forEach((involvement)=>{
        instance.enteredBO[involvement] = true;
    });
    if(this.businessinvolvedval.length){
        this.handleBusinessInvolvedValidation();
    }
 }
}