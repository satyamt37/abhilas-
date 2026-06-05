import { LightningElement ,api } from 'lwc';
import getAccountRelatedRecords from '@salesforce/apex/CINS_LWC_GetAccountForCoverNotes.getAccountRelatedRecords';
import getContactNames from '@salesforce/apex/CINS_LWC_GetAccountForCoverNotes.getContactNames';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
export default class CINS_LWC_GenerateCoverNote extends NavigationMixin(LightningElement) {
    @api recordId;
    @api contactInfo;
    @api cargoDescription;
    @api myDate;
	isLoaded = true;
    Contact_Information;
    
   // //console.log('recordid'+ this.recordid);

    connectedCallback() {
        this.myDate= new Date().toISOString().slice(0, 10);
        this.cargoDescription = '';
        this.contactInfo = '';
        setTimeout(() => {
            if (this.recordId) {
                getContactNames({
                    RecordId: this.recordId
                })
                    .then(result => {
                        if(result){
                            this.Contact_Information = result;
                            this.contactInfo = this.Contact_Information;
                        }else{
                            const evt=new ShowToastEvent({
                                title:'There is no contact with role (Billing/Invoice) for this Cover Note',
                                message: this.error,
                                variant:'Warning',
                                mode:'dismissable'
                            });
                            this.dispatchEvent(evt);
                        }
                    });
            }
        }, 5);
    }

    handle_Contact_Information_Change(event) {
        this.contactInfo = event.detail.value;
        //console.log('contactInfo'+ this.contactInfo);                   
     
    }
  
    handle_Cargo_Description_Change(event) {
        this.cargoDescription = event.detail.value;      
    }
    handle_Date_Change(event) {
        this.myDate = event.detail.value;      
    }

    handleLoad() {
		this.isLoaded = false;
        //const isInputsCorrect = [...this.template.querySelector('[data-id="overview"]')]
        const isInputsCorrect = [...this.template.querySelectorAll('[data-id="overview"]')]
         .reduce((validSoFar, inputField) => {
             inputField.reportValidity();
        return validSoFar && inputField.checkValidity();
        }, true);
        if (isInputsCorrect){
    getAccountRelatedRecords({            
        RecordId: this.recordId,ContactInfo:this.contactInfo,CargoDesc:this.cargoDescription,myDate:this.myDate
      
    })
        .then(result => {
           //console.log('recordid: '+this.recordId);
           //console.log('recordid2: '+JSON.stringify(result));
           
           
           this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId:result.cargoFileID,
                objectApiName:'Cargo_Insurance_File__c',
                actionName:'view'
            }
        });
                const evt=new ShowToastEvent({
                    title:'Cover Note Created Successfully',
                    message:this.result,
                    variant:'Success',
                    mode:'dismissable'
            });
            this.dispatchEvent(evt);
            //this.disabled = true; 
        })      
        
        .finally(() =>{
            this.isLoaded = true;
        });
        }else {
        this.isLoaded = true;
        const evt=new ShowToastEvent({
        title:'Contact Information is  empty',
        message: this.error,
        variant:'Error',
        mode:'dismissable'
    });
    this.dispatchEvent(evt); 
 }        
 }
}