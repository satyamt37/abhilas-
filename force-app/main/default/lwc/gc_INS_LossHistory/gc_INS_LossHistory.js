import { LightningElement,api,wire,track } from 'lwc';
import REQUEST_OBJECT from "@salesforce/schema/Request__c";
import { getObjectInfo, getPicklistValues } from "lightning/uiObjectInfoApi";
import SUSTAINED_DAMAGE_FIELD from "@salesforce/schema/Request__c.gc_INS_Sustained_Damage__c";
import CAUSE_OF_LOSS_FIELD from "@salesforce/schema/Request__c.GC_INS_Cause_of_Loss__c";

import GC_INS_Cause_of_Loss_Summary from '@salesforce/label/c.GC_INS_Cause_of_Loss_Summary';
import GC_INS_LossHistory from '@salesforce/label/c.GC_INS_LossHistory';
import GC_INS_Sustained_Damage from '@salesforce/label/c.GC_INS_Sustained_Damage';
import GC_INS_Date_of_Loss from '@salesforce/label/c.GC_INS_Date_of_Loss';
import GC_INS_Information_on_losses from '@salesforce/label/c.GC_INS_Information_on_losses';
import GC_INS_Amount_of_Loss from '@salesforce/label/c.GC_INS_Amount_of_Loss';
import GC_INS_Equipment_Involved from '@salesforce/label/c.GC_INS_Equipment_Involved';
import GC_INS_Cause_of_Loss from '@salesforce/label/c.GC_INS_Cause_of_Loss';
import GC_INS_Future_Loss_Prevention from '@salesforce/label/c.GC_INS_Future_Loss_Prevention';
import GC_INS_Add_Additional_Equipment from '@salesforce/label/c.GC_INS_Add_Additional_Equipment';

export default class Gc_INS_LossHistory extends LightningElement {GC_INS_Add_Additional_Equipment

    requestRecordTypeId;
    error;
    sustainedDamageOption;
    causeofLossOption;
    showLoss;
    lossRecords =[];
    deleteRecords = new Set()

    setSustainedDamage;
    @api lossAmountHistory;
    @api setCauseofLoss;
  

    connectedCallback() {
    }

    lossHistory = {
        'sustaineddamage':'',
        'causeoflosssummary':''
   };

    @api
    set sustainDamage(val) {
        this.setSustainedDamage = val;
        this.showLoss = val  === 'Yes' ? true : false;
    }
        
    get sustainDamage() {
        return this.setSustainedDamage;
    }
   
    @api
    get lossData() {
        return this.request;
    }
    set lossData(value) {
        try {
            let request = JSON.parse(value);
            // this.showLoss = request.hasLoss;
            // this.setSustainedDamage = request.hasLoss ? 'Yes' : 'No';
            this.lossRecords = request.lossRecords;
            this.setIndexOnRecords();
        } catch(error) {
            // console.log(error.message);
        };
        
    }

    label = {
    GC_INS_LossHistory,
    GC_INS_Sustained_Damage,
    GC_INS_Cause_of_Loss,
    GC_INS_Future_Loss_Prevention,
    GC_INS_Equipment_Involved,
    GC_INS_Amount_of_Loss,
    GC_INS_Information_on_losses,
    GC_INS_Date_of_Loss,
    GC_INS_Cause_of_Loss_Summary,
    GC_INS_Add_Additional_Equipment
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

    @wire(getPicklistValues, { recordTypeId: "$requestRecordTypeId", fieldApiName: SUSTAINED_DAMAGE_FIELD })
    getSustained({ error, data }) {
        if (data) {
            this.sustainedDamageOption = data.values;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.sustainedDamageOption = undefined;
            // console.log(error);
        }
    }

    @wire(getPicklistValues, { recordTypeId: "$requestRecordTypeId", fieldApiName: CAUSE_OF_LOSS_FIELD })
    getCauesofLoss({ error, data }) {
        if (data) {
            this.causeofLossOption = data.values;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.causeofLossOption = undefined;
            // console.log(error);
        }
    }

    updateRecord(event){
        let itemId = event.target.dataset.id;
        // console.log(event.target.dataset.id);
         // console.log(event);
         // console.log(event.target.value);
         // console.log(event.target.name);
        var currentRecord = this.lossRecords.find(ele => ele.Id == event.target.dataset.id);
        if(event.target.name === 'lossDateHistory'){
            currentRecord.LossofDate = event.target.value;
        }else if(event.target.name === 'lossAmountHistory'){
            currentRecord.LossofAmount = parseFloat(event.target.value);
        } else if(event.target.name === 'lossEquipmentInvolved'){
            currentRecord.LossEquipment = event.target.value;
        }else if(event.target.name === itemId){
            currentRecord.CauseofLoss = event.target.value;
            this.handleCauseofLossSummary(event);
        } else if(event.target.name === 'causeoflosssummary'){
            currentRecord.CauseofLossSummary = event.target.value;
        } else if(event.target.name === 'futurelossprevention'){
            currentRecord.FutureLossPrevention = event.target.value;
        }

        this.lossRecords = [...this.lossRecords]; 
    }

    getTodayDate() {
        let today = new Date();
        return today.toISOString().split('T')[0];
    }

    handleAddLossRecord() {
        let randomId = 'new_' + Math.random().toString(36).substring(2,20);
        let newRecord = { showcauseoflosssummary: false, LossofDate: this.getTodayDate(), LossofAmount: null, Id: randomId, LossEquipment: "", CauseofLoss: "",CauseofLossSummary: "", FutureLossPrevention: ""};
       
        this.lossRecords = [...this.lossRecords, newRecord];
        this.setIndexOnRecords();
    }

    handleDeleteLossRecord(event){
       
         let itemId = event.target.dataset.id;
         this.lossRecords = this.lossRecords.filter((ele) => {
            return ele.Id !== itemId;
        });

        this.setIndexOnRecords();
        if (!itemId.startsWith('new_')) {
            this.deleteRecords.add(itemId);
        }

    }

    handleSustainedInput(event) {
        const inputName = event.target.name;
        const inputVal = event.target.value;
        this.lossHistory[inputName] = inputVal;
        this.showLoss = this.lossHistory.sustaineddamage === 'Yes';

        if (this.showLoss && this.lossRecords.length == 0) {
            this.handleAddLossRecord();
            this.setIndexOnRecords();
        }

    }


    setIndexOnRecords() {
        this.lossRecords = this.lossRecords.map((item, index) =>( 
            {
                ...item,
                displayIndex: index + 1
            }
        ));
    }

    handleCauseofLossSummary(event) {
         var currentRecord = this.lossRecords.find(ele => ele.Id == event.target.dataset.id);
         
         if(currentRecord.CauseofLoss == 'Other'){
             currentRecord.showcauseoflosssummary = true;
         }
         else{
            currentRecord.showcauseoflosssummary = false;
         }
         
    }

    @api
    getLOSSHISTORY() {
        const result = { 
            hasLoss: this.showLoss, 
            lossRecords: this.lossRecords, 
            deletedRecords: [...this.deleteRecords]
        };
        return result;
    }

    @api
    checkRequiedFields() {
        let allValid = true;
        const inputFields = this.template.querySelectorAll('lightning-input,lightning-radio-group')
        inputFields.forEach(field => {
            if(!field.checkValidity()){
                field.reportValidity();
                allValid = false;
            }
        })
        return allValid;
    }

}