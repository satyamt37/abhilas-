import { LightningElement, wire, track } from 'lwc';
import getMetadataRecords from '@salesforce/apex/CustomMetadataRecordsController.getMetadataRecords';
export default class CustomMetadata extends LightningElement {
   @track records;
   @track error;
   @wire(getMetadataRecords)
   wiredRecords({ error, data }) {
       if (data) {
           this.records = data;
           this.error = undefined;
       } else if (error) {
           this.error = error;
           this.records = undefined;
       }
   }
}