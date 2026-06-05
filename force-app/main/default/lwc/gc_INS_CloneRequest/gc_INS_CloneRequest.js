import { LightningElement ,api,wire} from 'lwc';
import cloneRequestwithRelatedList from '@salesforce/apex/GC_INS_CloneRequestController.cloneRequestwithRelatedList';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import QUOTEENVEXPDATE from '@salesforce/schema/Request__c.Quote_Envelope_Expiration_Date__c';
import CUSTOMERDECLINED from '@salesforce/schema/Request__c.Customer_Declined__c';
import MOREINFONEEDED from '@salesforce/schema/Request__c.More_Information_Needed__c';
import GC_INS_CloneSuccess from "@salesforce/label/c.GC_INS_CloneSuccess";
import GC_INS_CloneError from "@salesforce/label/c.GC_INS_CloneError";

export default class Gc_INS_CloneRequest extends NavigationMixin(LightningElement) {
@api recordId;
quoteExpDate;
customerDeclineDate;
moreinfoNeededDate;
todayDate = new Date(); 
@api invoke() {
this.handleClone();
}


@wire(getRecord, {recordId: '$recordId', fields: [QUOTEENVEXPDATE,CUSTOMERDECLINED,MOREINFONEEDED ]}) 
wiredRecord({ error, data }) {
    if (data) {
        this.quoteExpDate = getFieldValue(data, QUOTEENVEXPDATE);
        this.customerDeclineDate = getFieldValue(data, CUSTOMERDECLINED);
        this.moreinfoNeededDate = getFieldValue(data, MOREINFONEEDED);
    }
}
// Function to format date in YYYY-MM-DD
formatDate(date) {
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0'); // Months are zero-indexed
    const day = String(date.getDate()).padStart(2, '0');
    return `${year}-${month}-${day}`;
}


handleClone() {
/* console.log('############');    
console.log(this.formatDate(this.todayDate));
console.log( (this.quoteExpDate));
console.log(this.formatDate(this.todayDate) <(this.quoteExpDate));
console.log (this.customerDeclineDate);
console.log( this.moreinfoNeededDate);
*/
if(this.formatDate(this.todayDate) < (this.quoteExpDate) && (this.customerDeclineDate !=null || this.moreinfoNeededDate != null))
{
    console.log( 'inside');

    cloneRequestwithRelatedList({ reqID: this.recordId })
    .then(result => {
        
    console.log( 'inside'+result);
    if (result) {  // Check if result is not null
        this.dispatchEvent(new ShowToastEvent({
            title: 'Success',
            message: GC_INS_CloneSuccess,
            variant: 'success'
        }));
        
        // Navigate to new record
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: result,
                objectApiName: 'Request__c',
                actionName: 'view'
            }
        });
    } else {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Error',
            message: 'Failed to clone request',
            variant: 'error'
        }));
    }
})
.catch(error => {
    this.dispatchEvent(new ShowToastEvent({
        title: 'Error',
        message: error.body.message,
        variant: 'error'
    }));
});

}
else
{
    this.dispatchEvent(new ShowToastEvent({
        title: 'Error',
        message: GC_INS_CloneError,
        variant: 'error'
    }));
    
}
}
}