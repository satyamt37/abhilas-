import { LightningElement, api, wire } from 'lwc';
import { loadScript } from 'lightning/platformResourceLoader';
import GCUTILITY from '@salesforce/resourceUrl/GC_UtilityJs';
import getPhoneNumbers from '@salesforce/apex/gc_PhoneAndEmailSupportController.getPhoneNumbers';
 /**Us:76809 Starts */
import getEmailVisiblity from "@salesforce/apex/gc_PhoneAndEmailSupportController.getCatCreditEmailVisiblity";
 /**Us:76809 Ends */

import get_in_touch_label from "@salesforce/label/c.GC_GetInTouch";
import send_email_label from "@salesforce/label/c.GC_SendUsAnEmail";
import call_us_label from "@salesforce/label/c.Call_us";
import email_url from "@salesforce/label/c.GC_SendEmailUrl";

export default class gc_PhoneAndEmailSupport extends LightningElement {
    getInTouchLabel = get_in_touch_label;
    sendEmailLabel = send_email_label;
    callUsLabel = call_us_label;
    currentPage = '';
    phoneNumbers = [];
    emailurl= email_url;
     /**Us:76809 Starts */
    emailVisible=false;
    emailVisibilityChecked=false;
     /**Us:76809 Ends */

    connectedCallback() {
       this.EnableEmailMethod();//US:76809
        loadScript(this, GCUTILITY)
            .then(() => {
                this.currentPage = _GCUtility.getCurrentPage();
                if(this.currentPage== '')
               {
                 this.currentPage='mqa-home';
               }
                  getPhoneNumbers({ currentPage: this.currentPage })
                    .then((result) => {
                        let phonenumbers = [];
						result.forEach((phone)=>{
							let number = {...phone};
							number.phoneLink = encodeURI('tel:' + number.phoneNumber);
							phonenumbers.push(number);
						})
                        this.phoneNumbers = phonenumbers;
                    })
                    .catch(error => {
                        console.log('Phone Number error: ', error);
                    });
            });
    }
     /**Us:76809 Starts */
     EnableEmailMethod()
   {
        getEmailVisiblity({})
            .then((result) => {
            // console.log('log in country '+result);
            if (result == true) {
                this.emailVisible = true;

            }
            this.emailVisibilityChecked = true;
            })
            .catch((error) => {
        //console.log(error);
        });
    }
     /**Us:76809 Ends */
}