import { LightningElement,api } from 'lwc'; 
import managePaymentMandates  from "@salesforce/label/c.GC_CA_ManagePaymentMandates";
export default class Gc_CA_ManagePaymentMandatesMain extends LightningElement {
    managePaymentMandatesLables = {
        managePaymentMandates
    }
    isMobileNumSet=false;
    mobileNumber;
    contactId;
    mobileCode;

    getPhoneFlag(event){
        this.isMobileNumSet=event.detail.phoneFlagValue;
        this.mobileNumber=event.detail.mobileNumber;
        this.contactId=event.detail.contactId;
        this.mobileCode=event.detail.mobileCode;
        this.template.querySelector('c-gc-_-c-a-_-manage-payment-mandates-enrolled-contracts').setMobileFlagFromParent(event,this.isMobileNumSet, this.mobileNumber, this.contactId, this.mobileCode);
    }
}