import { LightningElement, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';

import getSupportPhoneNumber from '@salesforce/apex/GC_CPC_TransactionsController.getSupportPhoneNumber';
 /**Us:76809 Starts */
import getEmailVisiblity from "@salesforce/apex/gc_PhoneAndEmailSupportController.getCatCardEmailVisiblity";
 /**Us:76809 Ends */
import CPC_Point_Of_Sale from "@salesforce/label/c.CPC_Point_Of_Sale";
import GC_CPC_Need_Help from '@salesforce/label/c.GC_CPC_Need_Help';
import GC_Send_Us_An_Email from "@salesforce/label/c.GC_SendUsAnEmail";
import GC_Send_Email_URL from "@salesforce/label/c.GC_SendEmailUrl";

import Id from '@salesforce/user/Id';
import USER_CONTACT_ID from '@salesforce/schema/User.ContactId';
import USER_CONTACT_PORTAL from '@salesforce/schema/User.Portal_Country__c';


export default class Gc_CPC_POS_HelpSection extends LightningElement {
    
    // Labels
    labels = {
        CPC_Point_Of_Sale,
        GC_CPC_Need_Help,
        GC_Send_Us_An_Email,
        GC_Send_Email_URL
    };

    userId = Id;
    error;
    supportPhoneNumber = '';
    userPortalCountry = '';
     /**Us:76809 Starts */
    emailVisible=false;
    emailVisibilityChecked = false;
     /**Us:76809 Ends */

    // @wire(getRecord, { recordId: "$userId", fields: [USER_CONTACT_ID] })
    @wire(getRecord, { recordId: '$userId', fields: [USER_CONTACT_ID, USER_CONTACT_PORTAL] })
    userDetails({ error, data }) {
        if (data) {
            // Get user portal country for support phone number
            if (data.fields.Portal_Country__c.value != null) {
                this.userPortalCountry = data.fields.Portal_Country__c.value;
            }
        }else if (error) {
            this.error = error ;
        }
        this.getPhoneNumber();
    }

    connectedCallback() {
        // this.getPhoneNumber();
         this.EnableEmailMethod();//Us:76809
    }

    getPhoneNumber() {
        const countryCode = this.userPortalCountry;
        getSupportPhoneNumber({
            countryCode : countryCode
        }).then((result) => {
            this.supportPhoneNumber = result;
        }).catch((error) => {
          //  console.log("Error in getSupportPhoneNumber: ", error);
        });
    }
     /**Us:76809 Starts */
    EnableEmailMethod()
       {
         getEmailVisiblity({})
            .then((result) => {
                if (result === true) {
                    this.emailVisible = true;
                }
                this.emailVisibilityChecked = true;
            })
            .catch((error) => {
            console.error(error);
            });
        }
     /**Us:76809 Ends */
}