import { LightningElement, api, wire } from 'lwc';
import getAllTabConfigs from '@salesforce/apex/UCV_Gen2_Tabs_Controller.getAllTabConfigs';

export default class UcvGen2Tabs extends LightningElement {
    @api recordId; // Current Account Id from the record page
    @api pageSize = 20; // Configurable page size for all tabs
    
    tabs = [];
    error;
    
    @wire(getAllTabConfigs)
    wiredTabs({ error, data }) {
        if (data) {
            this.tabs = data;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.tabs = [];
            console.error('Error loading tab configs:', error);
        }
    }
    
    get hasTabs() {
        return this.tabs && this.tabs.length > 0;
    }
}