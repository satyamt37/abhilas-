import { LightningElement, wire } from 'lwc';
import getAvailableTabName from '@salesforce/apex/GC_FormsLWC_Controller.getTabNames';
//import getAttachments from '@salesforce/apex/GC_FormsLWC_Controller.getAttachments';
import getAttachments from '@salesforce/apex/GC_FormsLWC_Controller.getContentDocument';
import getCategory from '@salesforce/apex/GC_FormsLWC_Controller.getCategoryValues';
import getDocOptions from '@salesforce/apex/GC_FormsLWC_Controller.getDocOptions';
import getLocale from '@salesforce/apex/GC_FormsLWC_Controller.getLocale';
import getFormFactor from '@salesforce/apex/GC_FormsLWC_Controller.getFormFactor';
import getGtmInfo from '@salesforce/apex/GC_FormsLWC_Controller.getGtmInfo';
import getB2CToken from '@salesforce/apex/GC_FormsLWC_Controller.getB2CToken';

import {NavigationMixin} from 'lightning/navigation';
import RD_PDFicon from '@salesforce/resourceUrl/RD_PDFicon';

/* START: Added under 29214 */
import FORMS from "@salesforce/label/c.Forms";
import GP_Select_Language from "@salesforce/label/c.GP_Select_Language";
/* END: Added under 29214 */
export default class GC_Forms_new extends NavigationMixin(LightningElement) {
    tabs = [];
    attachments = [];
    cdl = [];
    RD_PDFicon = RD_PDFicon;
    currentTab = '';
    docOptions = [];
    locale = '';
    currentLang = '';
    /* START: Added under 29214 */
    labels = { FORMS, GP_Select_Language };
    /* END: Added under 29214 */
    deviceType;
    isMobile = false;
    //Added to fix mobile app pdf download issue. 
     @wire(getFormFactor)
     wiredFormFactor({ error, data }) {
         if (data) {
             this.deviceType = data.includes('Theme4t') ? 'PHONE' : 'DESKTOP';
             console.log('Device Type--->',this.deviceType);
             if(this.deviceType!= null && this.deviceType == 'PHONE' ){
                this.isMobile = true;
             }
         } else if (error) {
             console.error(error);
             this.deviceType = 'Unknown';
         }
     }

      b2c;
        error;

    @wire(getB2CToken)
    wiredgetB2CToken({ data, error }) {
        if (data) {
            console.log('###############'+data);
            this.b2c = data;
            this.error = undefined;
        } else if (error) {
            this.error = error?.body?.message || JSON.stringify(error);
            this.b2c = undefined;
        }
    }

     get linkTarget() { //Set the target value dynamically based on the device.
        return this.isMobile ? '_parent' : '_blank';
    }
    connectedCallback() {
       // console.log('--------------- GCForms test connectedCallback-----------------');
        
        const currentURL = window.location.href;
        const urlParams = new URL(currentURL).searchParams;
        const navbar = urlParams.get('navbar');
        const language = urlParams.get('language');
        //console.log(navbar);
        //console.log(language);
        this.currentTab = navbar;
        this.getGtmInfo();
         // Get Languages
         getDocOptions({}).then(docOp =>{
            this.docOptions = docOp;
            //console.log('---------------DocOptions-----------------');
           // console.log(docOp);
            getLocale({}).then(loc =>{
                this.locale = loc;
                this.currentLang = loc;
                //debugger;
                console.log('---------------Locale-------------');
                console.log(loc);
                //getAttachments({locale: 'US'}).then(res => {
                getAttachments({locale: this.locale}).then(res => {
                    let attids = '';
                    let att = [];
                   // console.log(res.length);
                    for(let i = 0; i < res.length ;i++ )
                    {
                        attids += res[i].Id + ',';
                    }
                    //console.log('-----------Attachments--------------');
                    //console.log(res);
                    //console.log(attids);
                    if(attids.length > 0){
                        getCategory({input: attids}).then(categories => {
                            for(let i = 0; i < res.length ;i++ )
                            {
                                for(let j = 0; j < categories.length ;j++ )
                                {
        
                                    if(res[i].Id == categories[j].ContentDocumentId)
                                    {
                                        res[i].Category = categories[j].Category__c;
                                    
                                        if(res[i].Category == this.currentTab)
                                        {
        
                                            //console.log('---------------CurrentTab-----------------');
                                            //console.log(this.currentTab);
                                            //console.log('---------------Category-----------------');
                                            //console.log(res[i].Category);
                                            //46044 - Fix for showing forms in Mobile
                                            res[i].hrefLink = '../sfc/servlet.shepherd/document/download/'+ res[i].Id+'?operationContext=S1&type=pdf';
                                            att.push(res[i]);
                                            //console.log('---------------Attachments-----------------');
                                            //console.log(this.attachments);
                                        }  
                                    }
                                }
                            }
                            this.attachments = att;
                        });
                    }
                });
            });
        });

            


       // });
       
    }
    getQueryParameters() {

        var params = {};
        var search = location.search.substring(1);
    
        if (search) {
            params = JSON.parse('{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}', (key, value) => {
                return key === "" ? value : decodeURIComponent(value)
            });
        }
    
        return params;
    }
    handleClick(event) {
        const clickedDivId = event.currentTarget.dataset.id;
        //console.log('Clicked Div ID:', clickedDivId);
        this.currentTab = clickedDivId;
        this.attachments = [];
        getAttachments({locale: 'US'}).then(res => {
            let attids = '';
            let att = [];
            //console.log(res.length);
            for(let i = 0; i < res.length ;i++ )
            {
                attids += res[i].Id + ',';
            }
            //console.log('---------------Attachments-----------------');
           // console.log(res);
           // console.log(attids);
            getCategory({input: attids}).then(categories => {
                for(let i = 0; i < res.length ;i++ )
                {
                    for(let j = 0; j < categories.length ;j++ )
                    {

                        if(res[i].Id == categories[j].ContentDocumentId)
                        {
                            res[i].Category = categories[j].Category__c;
                           
                            if(res[i].Category == this.currentTab)
                            {

                                //console.log('---------------CurrentTab-----------------');
                                //console.log(this.currentTab);
                                //console.log('---------------Category-----------------');
                                //console.log(res[i].Category);
                                res[i].hrefLink = '../sfc/servlet.shepherd/document/download/'+ res[i].Id;
                                att.push(res[i]);
                                //console.log('---------------Attachments-----------------');
                                //console.log(this.attachments);
                            }  
                        }
                    }
                }
                this.attachments = att;
            });
        });

    }
    handleLanguageChange(event){
        this.currentLang = event.detail.value;
        getAttachments({locale: this.currentLang}).then(res => {
            let attids = '';
            let att = [];
            //console.log(res.length);
            for(let i = 0; i < res.length ;i++ )
            {
                attids += res[i].Id + ',';
            }
            //console.log('---------------Attachments-----------------');
            //console.log(res);
            //console.log(attids);
            getCategory({input: attids}).then(categories => {
                for(let i = 0; i < res.length ;i++ )
                {
                    for(let j = 0; j < categories.length ;j++ )
                    {

                        if(res[i].Id == categories[j].ContentDocumentId)
                        {
                            res[i].Category = categories[j].Category__c;
                           
                            if(res[i].Category == this.currentTab)
                            {

                               // console.log('---------------CurrentTab-----------------');
                               // console.log(this.currentTab);
                               // console.log('---------------Category-----------------');
                                //console.log(res[i].Category);
                                res[i].hrefLink = '../sfc/servlet.shepherd/document/download/'+ res[i].Id+'?operationContext=S1';
                                att.push(res[i]);
                               // console.log('---------------Attachments-----------------');
                               // console.log(this.attachments);
                            }  
                        }
                    }
                }
                this.attachments = att;
            });
        });
    }
    getGtmInfo(){
        getGtmInfo().then((result)=>{
            if (result.isDealer){
                document.dispatchEvent(new CustomEvent
                                    ("fireDealerDetails", 
                                        { "detail" : 
                                            { event: "dealerDetails", 
                                                templateName: 'MCF_Forms_Dealer', 
                                                dealerCustomerId: result.dealerInfo.dealerCustomerId, 
                                                dealerCode: result.dealerInfo.dealerCode,
                                                dealerName: result.dealerInfo.dealerName
                                            },
                                            bubbles: true, 
                                            composed: true
                                        } 
                                    )
                                );
            }else{
                document.dispatchEvent(new CustomEvent
                                    ("fireAccountDetails", 
                                        { "detail" : 
                                            { event: "accountDetails", 
                                                templateName: 'MCF_Forms', 
                                                customerID: result.customerID, 
                                                companyName: result.companyName
                                            },
                                            bubbles: true, 
                                            composed: true
                                        } 
                                    )
                                );
            }
        });
    }
}