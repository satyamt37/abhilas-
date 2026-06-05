import { LightningElement ,api } from 'lwc';
import getParticipantInvoiceRelatedRecords from '@salesforce/apex/CINS_LWC_GetParticipantInvoice.getParticipantInvoiceRelatedRecords';
import getContactNames from '@salesforce/apex/CINS_LWC_GetParticipantInvoice.getContactNames';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
export default class CINS_LWC_GenerateInvoice extends NavigationMixin (LightningElement) {
    @api recordId;
    @api contactName;    
    @api myDate;    
    isLoaded = true;
    Contact_Name;
    constructor() {
        super();
        //console.log('recordid2: '+this.recordId);
    }
    connectedCallback() {
        //console.log('recordid2: ' + this.recordId);

        setTimeout(() => {
            if (this.recordId) {
                getContactNames({
                    RecordId: this.recordId
                })
                    .then(result => {
                        if(result){
                            this.Contact_Name = result;
                            this.contactName = this.Contact_Name;

                        }else{
                            const evt=new ShowToastEvent({
                                title:'There is no contact with role (Billing/Invoice) for this Invoice',
                                message: this.error,
                                variant:'Warning',
                                mode:'dismissable'
                            });
                            this.dispatchEvent(evt);
                        }
                    });
            }
        }, 5);


        this.myDate = new Date().toISOString().slice(0, 10);
    }

    handle_Contact_Name_Change(event) {
        this.contactName = event.detail.value;
        //console.log('contactName '+ this.contactName);
        
    }
    handle_Date_Change(event) {
        this.myDate = event.detail.value;    
    }

    
  
    
    handleInvoiceLoad() {
        
        //console.log('handleInvoiceLoad recordid2: '+this.recordId);
        this.isLoaded = false;
        
        const isInputsCorrect = [...this.template.querySelectorAll('[data-id="contactName"]')]
        .reduce((validSoFar, inputField) => {
            inputField.reportValidity();
       return validSoFar && inputField.checkValidity();
       }, true);
       if (isInputsCorrect){
        getParticipantInvoiceRelatedRecords({
            RecordId:this.recordId,ContactName:this.contactName,MyDate:this.myDate
        })
            .then(result => {
                //console.log('recordid: '+this.recordId);
               //console.log('recordid2: '+JSON.stringify(result));
               

               this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId:result.cargoInvoiceFileID,
                    objectApiName:'Cargo_Insurance_File__c',
                    actionName:'view'
                }
            });

            const evt=new ShowToastEvent({
                title:'Invoices Created Successfully',
                message:this.result,
                variant:'Success',
                mode:'dismissable'
            });
            this.dispatchEvent(evt);
                //this.accounts = result;                 
            })
                      
            .catch(error => {
                    const evt=new ShowToastEvent({
                    title:'Some unexpected error',
                    message:this.error,
                    variant:'Error',
                    mode:'dismissable'
                });
                this.dispatchEvent(evt);
            })
            .finally(() =>{
				this.isLoaded = true;
			});
            }else {
            this.isLoaded = true;
            const evt=new ShowToastEvent({
            title:'Contact Name is empty',
            message: this.error,
            variant:'Error',
            mode:'dismissable'
        });
        this.dispatchEvent(evt);
    }
    }
    
}