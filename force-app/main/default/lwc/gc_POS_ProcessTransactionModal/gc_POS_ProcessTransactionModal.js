/*
 * Author: Sanfiya Begum (Perficient)
 * May - 2024
 * Description : This component in used for after Auth/Sale transaction
 * Last Modified on:May - 05- 2024
 * Last Modified by: Sanfiya Begum (us- 43171)
 */
import { LightningElement ,wire,track,api} from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
// import getUserEmailAddress from '@salesforce/apex/gc_POS_ProcessTransactionModalController.getUserEmailAddress';
import getTransactionStatus from '@salesforce/apex/gc_POS_ProcessTransactionModalController.getTransactionStatus';
import getTransactionLetter from '@salesforce/apex/gc_POS_ProcessTransactionModalController.getTransactionLetter';
import getOrgInfo from '@salesforce/apex/gc_POS_ProcessTransactionModalController.getSandboxDetails';  //US - 45448

//labels
import TrxRecipt from "@salesforce/label/c.GC_POS_Transaction_Receipt";
import OrderSuccess from "@salesforce/label/c.GC_POS_Ordersuccess";
import OrderSuccessMsg from "@salesforce/label/c.GC_POS_OrdersuccessMSG";
import OrderProcess from "@salesforce/label/c.GC_POS_OrderProcess";
import OrderProcessMSG from "@salesforce/label/c.GC_POS_OrderProcessMSG";
import VoidSuccess from "@salesforce/label/c.GC_POS_Void_Success";
import posEmailMSG from "@salesforce/label/c.GC_CVA_Valid_Email_Alert";
import posClose from "@salesforce/label/c.GC_AutoPay_CatCard_Close";
import posPrint from "@salesforce/label/c.GC_POS_Print";
import posEmail from "@salesforce/label/c.GC_POS_email";
/* START: Added under us - 43171 */
import DeclinedLabel from "@salesforce/label/c.GC_OCAStatus_Declined";
/* END: Added under us - 43171 */
import {ShowToastEvent} from "lightning/platformShowToastEvent";
/* START: Added for under 31783 */
import toSendEmail from '@salesforce/apex/gc_POS_ProcessTransactionModalController.toSendEmail';
/* END: Added for under 31783 */
import GC_POS_EmailAddress from "@salesforce/label/c.GC_POS_EmailAddress"; //Added under US 50716
import DefaultExceptionMsg from '@salesforce/label/c.GC_CA_Web_DefaultExceptionMsg';//US:69294


export default class Gc_POS_ProcessTransactionModal extends NavigationMixin(LightningElement) {
    @track isShowModal = false;
    @track emailId=[];
    searchInput = '';
    @track declinedVal = false;
    @track emailAddress=true;
    resultEmailAddress=[];
    @track emailErrMsg=false;
    @api modalop=false;
    @api trxdetailid;
    @api modalvalueid;
    @track popupcolors=false;
    @api transactionsIds;
    @api allSuccess;
    @track modalvalue=true;
    @track isLoaded=false;
        //us- 32611 starts
        @api showbanner;
        @api isVoided;
        //us - 32611 ends
    //us - 43171 starts
    @track redbanner=false;
    @track ylwbanner=false;
    @track grnbanner=false;
    //us - 43171 ends
    /* START: Added for under 31783 */
    @api trxId;
    @track docId;
    @track emailStatus;
    @track emailIdToSend = [];
    @track isSandbox; //US - 45448
    bannerTitle = '';
    /* END: Added for under 31783 */
    //labels
    customLabels={
        TrxRecipt,
        OrderSuccess,
        OrderSuccessMsg,
        OrderProcess,
        OrderProcessMSG,
        VoidSuccess,
        posEmail,
        posClose,
        posPrint,
        posEmailMSG,
        DeclinedLabel,
        GC_POS_EmailAddress,//Added under US 50716
        DefaultExceptionMsg
    };


    connectedCallback()
    {
       this.isLoaded = true;
       this.popupcolors=false;
       getTransactionStatus({trxId: this.modalvalueid })
       .then((result) => {
        const element = result[0]; // Accessing the first (and only) element of the array
        const fieldsMap = result[0].fieldsMap; ;
        let m1=(fieldsMap['CurrentUserMail']);
        // console.log('m1 result '+ m1);
        this.emailId.push({ email: m1, uniq: Date.now() });
        // console.log('mail id '+ JSON.stringify(this.emailId));
        let bannerClr= (fieldsMap['Status']);
        // console.log('bannerClr  status result'+bannerClr);
        //us - 43171 starts
        if(bannerClr=='redclr'){
            this.redbanner=true;
            this.grnbanner=false;
            this.ylwbanner=false;
            //this.modalvalue = false;
        } else if(bannerClr=='yellowclr') {
            this.ylwbanner=true;
            this.redbanner=false;
            this.grnbanner=false;
            //this.modalvalue = true;
        }
        else {   
            if(this.isVoided){
                this.bannerTitle = this.customLabels.VoidSuccess;
            } else{
                this.bannerTitle = this.customLabels.OrderSuccess;
            }
            this.grnbanner=true;
            this.ylwbanner=false;
            this.redbanner=false;
        }
        //us- 43171 ends
        this.modalop=true;
        this.getSandboxInfomethod();  //US - 45448
    //     console.log('modal color value '+this.modalvalue);
       })
        .finally(() => {
            this.popupcolors=true;
            this.isLoaded = false;
            });
    }
    showModalBox() {  
        this.isShowModal = true;
        // this.declinedVal=true;
        // console.log('inside pop ',this.declinedVal);
    }

    hideModalBox() {
        this.dispatchEvent(new CustomEvent('cancelevent',{detail:{value:true}}));
        this.isShowModal = false;
        // this.modalop=false;
        // this.popupcolors=false;
    }
    closeEmail(event)
    {
        //this.emailAddress=false;
        let val= event.target.dataset.initval;
        this.emailId = this.emailId.filter(data => String(data.uniq) != String(val));          
        // this.emailId = this.emailId.filter(data => String(data) != String(val));

    }
    handleSearch(event)
    {
        this.searchInput = event.target.value;
        if(this.searchInput == ''||this.searchInput == null)
        {
            this.emailErrMsg=false;

        }

    }
    handleAddIcon()
    {
        //const emailRegex="[A-Za-z0-9\._\-]+@([A-Za-z0-9\-]+\.)+[A-Za-z]{2,}$";
        const emailRegex=/\w+([\.-]?\w)*@\w+([\.-]?\w)*(\.\w{2,3})+$/; //"[A-Za-z0-9\._-]+@([A-Za-z0-9-]+\.)+[A-Za-z]{2,}$";
        if(!(this.searchInput.match(emailRegex)))
        {
           this.emailErrMsg=true;
        }
        else
        {
            this.emailErrMsg=false;
            this.emailId.push({email:this.searchInput,uniq:Date.now()})
            this.searchInput='';
        }
        
    }
    // 31803 : onClick of print button on the modal Shankar.V
    handleSubmit(){
       // console.log('**In Print **');
        this.isLoaded = true;
        getTransactionLetter({
            trxId: this.modalvalueid
        })
        .then((result) => {
            this.isLoaded = false;
           // console.log("--result--"+JSON.stringify(result));
            if (result != undefined && result != null) {
            let docCheck = result.length > 3 ? result.substring(0, 3) : 'error';
            if(docCheck == '015'){
                this.docId = result;
                this.handleGenerateQuote();
            }else{
                this.showToast(DefaultExceptionMsg, 'error');
            }
            }else{
            this.showToast(DefaultExceptionMsg, 'error');
            //console.log('***Error result**'+result);
            }
        })
        .catch((error) => {
            this.isLoaded = false;
            this.showToast(DefaultExceptionMsg, 'error');
            //console.log('--error--'+JSON.stringify(error));
        });
    
    }
    handleGenerateQuote(event){
        //console.log('**In Print GenerateQuote**');
        let parmString = '';
        let linkUrl = '/apex/GC_POS_TransactionReceipt';
        if (this.isSandbox){        //if (window.location.hostname.includes('sandbox'))
            linkUrl = '/mycatfinancial/apex/GC_POS_TransactionReceipt';
        }
        //console.log('***linkUrl**'+linkUrl);
            parmString = '?id='+this.docId;
            let url = linkUrl+parmString;
           // console.log('***url**'+url);
            this[NavigationMixin.GenerateUrl]({
            type: 'standard__webPage',
            attributes: {
                url: linkUrl+parmString
            }
            }).then(vfURL => {
           // console.log('***vfURL**'+vfURL);
            this.newWin = window.open(vfURL);
            if(!this.newWin || this.newWin.closed || typeof this.newWin.closed === "undefined"){
                this.vfURL = vfURL;
            }
            });
        

    }
    showToast(message, variant) {
        //console.log('**show toast**');
        const evt = new ShowToastEvent({
            message: message,
            variant: variant,
            mode: 'dismissable'
        });
        this.dispatchEvent(evt);
    }

    /* START: Added for under 31783 */
    /* This is to hande Send Email event 
     * getTransactionLetter - Making call to 'gc_POS_ProcessTransactionModalController.getTransactionLetter', using this to genrate pdf and capturing documentId
     * sendEmail - Making call to 'gc_POS_ProcessTransactionModalController.toSendEmail', using this to send email with attachment
     */
    handleSendEmail(){
        this.isLoaded = true;
        // console.log('[#] emailId >>> ' + JSON.stringify(this.emailId));
        for(let i = 0; i < this.emailId.length; i++){
            this.emailIdToSend.push(this.emailId[i].email);
        }
        // console.log('[#] trxId >>> ' + this.trxId);
        let trxIds = [];
        trxIds.push(this.modalvalueid);
        // console.log('[#] trxIds >>> ' + trxIds);
        
        getTransactionLetter({
            trxId: trxIds   //this.trxId
        })
        .then((result) => {
            //this.isLoaded = false;
            // console.log('[#] PDF Id >>> ' + JSON.stringify(result));
            if (result != undefined && result != null) {
                    if(result=='ERROR')
                    {
                        this.isLoaded = false;
                        this.showToast(DefaultExceptionMsg, 'error');
                        this.hideModalBox();
                    }
                    else
                    {
                        this.docId = result;
                        this.sendEmail();
                    }
                // console.log('[#] docId 1 >>> ' + this.docId);
                //console.log('[#] Error result >>> ' + result);
            }
        })
        .catch((error) => {
            this.isLoaded = false;
            this.showToast(DefaultExceptionMsg, 'error');
            //console.log('[#] error >>> ' + JSON.stringify(error));
            this.hideModalBox();
        });

        
    }
    sendEmail(){
        // console.log('[#] docId >>> ' + JSON.stringify(this.docId));
        // console.log('[#] emailIdToSend >>> ' + JSON.stringify(this.emailIdToSend));
        toSendEmail({
            documentId: this.docId,
            toAddreses: this.emailIdToSend
        })
        .then((result) => {
            this.emailStatus = result;
            // console.log('[#] toSendEmail >>> ' + JSON.stringify(result));
            this.isLoaded = false;
            this.dispatchEvent(
                new CustomEvent('emailstatus',{
                    detail:{status:this.emailStatus},
                    bubbles: true, // US 45448 - So Gc_CPC_POS_TransactionFilterTable component can handle this evemt
                    composed: true
                })
            );
          //  console.log('email event sent test 123');
        })
        .catch((error) => {
            this.isLoaded = false;
            this.showToast(DefaultExceptionMsg, 'error');
            //console.log('[#] error >>> ' + JSON.stringify(error));
        });

        this.hideModalBox();
    }
    /* END: Added for under 31783 */

    //Start: // US - 45448
    getSandboxInfomethod()
    {
        getOrgInfo({})
            .then((result) => {
             //   console.log('result of get org info '+result);
                this.isSandbox=result;
            
            })
  }

  //END: // US - 45448
}