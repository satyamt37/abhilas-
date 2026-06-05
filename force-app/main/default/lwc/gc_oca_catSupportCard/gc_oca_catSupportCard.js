import { LightningElement } from 'lwc';

import getCatSupportPhoneNumber from '@salesforce/apex/GC_OCA_SubmittedApplicationController.getCatSupportPhoneNumber';

import GC_OCA_CAT_Commercial_Account from "@salesforce/label/c.GC_OCA_CAT_Commercial_Account";
import GC_OCA_General_Support from "@salesforce/label/c.GC_OCA_General_Support";
import GC_OCA_CAT_Support from "@salesforce/label/c.GC_OCA_CAT_Support";

export default class Gc_oca_catSupportCard extends LightningElement {
    label = {
        GC_OCA_CAT_Commercial_Account,
        GC_OCA_General_Support,
        GC_OCA_CAT_Support
    }
    isLoading = true;
    catSupportData;

    connectedCallback() {
        this.laodData();
    }

    async laodData() {
        try {
            const result = await getCatSupportPhoneNumber();
            // console.log('check support number', result);
            this.isLoading = false;
            this.catSupportData = result;
        } catch (error) {
            // console.log('Error Check Support Phone Number', error);
        } finally {
           
        }
    }
}