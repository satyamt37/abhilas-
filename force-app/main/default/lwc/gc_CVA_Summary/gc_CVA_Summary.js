import { LightningElement, wire, track } from 'lwc';
import { NavigationMixin, CurrentPageReference } from 'lightning/navigation'; 
import TIME_ZONE from '@salesforce/i18n/timeZone';

import CVA_Label from "@salesforce/label/c.GC_CVA_Customer_Value_Agreement";
import GC_PreventativeMaint from "@salesforce/label/c.GC_CVA_Preventative_Maint";
import SummaryHeadding from '@salesforce/label/c.GC_CVA_Summary_Page_Headiing';
import cva_Model from "@salesforce/label/c.GC_CVA_Model";
import cva_SerialNumber from "@salesforce/label/c.GC_CVA_Serial_Number";
import cva_Status from "@salesforce/label/c.GC_CVA_Status_Label";

import getAsset from '@salesforce/apex/GC_CVA_SummaryController.getAsset';

export default class Gc_CVA_Summary extends NavigationMixin(LightningElement) {
    @track assestData;
    @track recordId;
    isActive = false;
    timeZone = TIME_ZONE;

    headerlables = {
        CVA_Label,
        GC_PreventativeMaint,
        SummaryHeadding
    }

    labels = {
        cva_Model,
        cva_SerialNumber,
        cva_Status
    };

    @wire(CurrentPageReference)
    WiredgetStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.state.Id;
        }
    }

    @wire(getAsset,{ recordId: '$recordId'})
    wiredgetAsset({error,data}){
        if(data) {
            //console.log('data-->',data);
            this.assestData = data;
            if(data[0].status == 'ACTIVE'){
                this.isActive = true;
            }
        }
        if(error) {
            //console.log('error--->',error);
        }
    }

    
}