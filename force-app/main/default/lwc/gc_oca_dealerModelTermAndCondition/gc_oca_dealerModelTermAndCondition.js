import { LightningElement,api } from 'lwc';

export default class Gc_oca_dealerModelTermAndCondition extends LightningElement {
    closeModal() {
        this.openModel = false;
        console.log('in line 63'+ this.openModel);
        this.displayDealerTNCModel = false; 

    }
}