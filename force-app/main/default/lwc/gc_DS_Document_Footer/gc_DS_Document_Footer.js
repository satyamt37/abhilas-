import { LightningElement,api,wire,track } from 'lwc';
import { NavigationMixin  } from 'lightning/navigation';
import { getRecord, getFieldValue  } from 'lightning/uiRecordApi';
import BrazilMessage from '@salesforce/label/c.GC_FN_BrazilMessage';
import PleaseContact from '@salesforce/label/c.GC_FN_Please_Contact';
import CustomerService from '@salesforce/label/c.GC_FN_Customer_Service';
import Assistance from '@salesforce/label/c.GC_FN_Assistance';
import FooterMessage from '@salesforce/label/c.GC_FN_Footer_Message';
import { CurrentPageReference } from "lightning/navigation";
import currentUserId from '@salesforce/user/Id';
import userCountry from '@salesforce/schema/User.Portal_Country__c';
export default class Gc_DS_Document_Footer extends NavigationMixin(LightningElement) {
    label = {
        BrazilMessage : BrazilMessage,
        PleaseContact : PleaseContact,
        CustomerService : CustomerService,
        Assistance : Assistance,
        FooterMessage : FooterMessage
    };
    @api userId = currentUserId;
    @track userCountry;
    @track isBR = false;
    @wire(getRecord, {
      recordId: '$userId',
      fields: [userCountry]
    })
    wiredRecord({ error, data }) {
        if (data) {
            this.userCountry = getFieldValue(data, userCountry);
        }
    }
    goToContactSupport(event){
        const pageLink = '/contactsupport';
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: pageLink
            }
        });
    }
    connectedCallback() {
        console.log('User Country: ' + this.userCountry);
        if (this.userCountry === 'BR') {
            this.isBR = true;
        } else {
            this.isBR = false;
        }
    }
}