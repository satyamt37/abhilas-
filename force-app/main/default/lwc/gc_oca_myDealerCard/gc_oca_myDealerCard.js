import { LightningElement } from 'lwc';
import getMyDealerInfo from '@salesforce/apex/GC_OCA_SubmittedApplicationController.getMyDealerCardInfo';
import GC_OCA_My_Dealer from "@salesforce/label/c.GC_OCA_My_Dealer";
import assets from '@salesforce/resourceUrl/GC_OCA_Images';

export default class Gc_oca_myDealerCard extends LightningElement {
    label = {
        GC_OCA_My_Dealer
    }
    avatarUrl = `${assets}/images/avatar.png`;
    isLoading = true;
    acc;
    dealerEmail;
    dealerPhone;
    connectedCallback() {
        this.loadData();
    }
    async loadData() {
        this.isLoading = true;
        try {
            const result = await getMyDealerInfo();
            if(result != null) {
                this.dealerEmail = 'mailto:' + result.Dealer_Email__c;
                this.dealerPhone = 'tel:' + result.Dealer_Main_Phone__c;
                this.acc = result;
                this.isLoading = false;
            }
        } catch (error) {
            // console.log('Error', error);
        }
    }
}