import { LightningElement, track, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import changeConsoleLogStatus from '@salesforce/apex/GC_DebugUtilitiesController.updateConsoleLogStatus';

const FIELDS = [
    'JS_Setting__mdt.Disabled__c',
];

export default class Gc_Debug_Utilities extends LightningElement {
    dataAccessed = false;
    buttonDisabled = false;
    @track consoleLogEnabled;

    // TODO: This hard-coded recordId may be different in other orgs
    // Pass this dynamically
    recordId = 'm0K05000000Cktx';

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    jsSetting({ error, data }) {
        if (data) {
            this.dataAccessed = true;
            this.consoleLogEnabled = data.fields.Disabled__c.value ? false : true
        } else if (error) {
            this.buttonDisabled = true;
        }
    }

    changeToggle(event) {
        changeConsoleLogStatus({
            isDisabled: this.consoleLogEnabled,
        })
        .then((result) => {
            const evt = new ShowToastEvent({
                message: 'Deployment is in progress for \'JS Setting\' metadata update',
                variant: 'success'
            });
            this.dispatchEvent(evt);
            this.consoleLogEnabled = !this.consoleLogEnabled;
        })
        .catch((error) => {
            console.log('[SB] Error in changeConsoleLogStatus');
            console.log(error);
        });    
    }
}