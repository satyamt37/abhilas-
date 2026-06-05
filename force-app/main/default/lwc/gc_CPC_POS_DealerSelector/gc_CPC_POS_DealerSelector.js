import { LightningElement, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import CPC_Point_Of_Sale from "@salesforce/label/c.CPC_Point_Of_Sale";
import GC_POS_No_Dealer_Selected from "@salesforce/label/c.GC_POS_No_Dealer_Selected"; 

import getDeafultDealer from "@salesforce/apex/GC_CPC_POS_AuthInputController.getDefaultDealer";
import getAllDealers from "@salesforce/apex/GC_CPC_POS_AuthInputController.getAllDealers";

export default class Gc_CPC_POS_DealerSelector extends LightningElement {
    @track allDealers = [];
    deafultDealerName;
    dealerId;
    showModal = false;
    
    // Labels
    labels = {
        CPC_Point_Of_Sale,
        GC_POS_No_Dealer_Selected
    };
    get isDefaultSelected(){
        return this.dealerId;
    }
    connectedCallback(){
        getDeafultDealer().then((data) =>{
            if(data && data.Dealer_Location_Name__c){
                this.deafultDealerName = data.Dealer_Location_Name__c;
                this.dealerId = data.Id;
                this.fireSelectedDealerEvent();
            }
        }).catch((error)=>{
            //Update Kevin A
            this.showErrorToast(error && error.body && error.body.message ? error.body.message : '');
        })
        getAllDealers().then((data) => {
            this.allDealers = [];
            data.forEach(dt => {
                this.allDealers.push({
                    label : dt.Dealer_Location_Name__c,
                    value : dt.Id,
                    upperCaseLabel : dt.Dealer_Location_Name__c ? dt.Dealer_Location_Name__c.toUpperCase() : dt.Dealer_Location_Name__c
                })
            });
        }).catch((error)=>{
            this.showErrorToast(error && error.body && error.body.message ? error.body.message : '');
        })
    }
    openModal(){
        this.showModal = true;
    }
    closeModal(event){

        if(event && event.detail && event.detail.Id){
            let selectedValue = this.allDealers.filter(dealer => {
                return event.detail.Id == dealer.value
            });
            if(!selectedValue || selectedValue.length < 1){
                return;
            }
           // console.log(selectedValue);
            this.dealerId = selectedValue[0].value;
            this.deafultDealerName = selectedValue[0].label;
            this.fireSelectedDealerEvent();
        }
        this.showModal = false;
    }
    fireSelectedDealerEvent(){
        const newEvt = new CustomEvent('selecteddealer', {detail: this.dealerId});
        this.dispatchEvent(newEvt);
    }

    showErrorToast(message){
        const event = new ShowToastEvent({
            variant: 'error',
            message: message
        });
        this.dispatchEvent(event);
    }
}