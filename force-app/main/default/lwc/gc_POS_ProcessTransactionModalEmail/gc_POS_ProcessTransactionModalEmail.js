import { LightningElement ,wire,track,api} from 'lwc';
// import getUserEmailAddress from '@salesforce/apex/gc_POS_ProcessTransactionModalController.getUserEmailAddress';
import getTransactionStatus from '@salesforce/apex/gc_POS_ProcessTransactionModalController.getTransactionStatus';
//labels
import TrxRecipt from "@salesforce/label/c.GC_POS_Transaction_Receipt";
import OrderSuccess from "@salesforce/label/c.GC_POS_Ordersuccess";
import OrderSuccessMsg from "@salesforce/label/c.GC_POS_OrdersuccessMSG";
import OrderProcess from "@salesforce/label/c.GC_POS_OrderProcess";
import OrderProcessMSG from "@salesforce/label/c.GC_POS_OrderProcessMSG";
import posEmailMSG from "@salesforce/label/c.GC_CVA_Valid_Email_Alert";
import posClose from "@salesforce/label/c.GC_AutoPay_CatCard_Close";
import posPrint from "@salesforce/label/c.GC_POS_Print";
import posEmail from "@salesforce/label/c.GC_POS_email";
import posSend from "@salesforce/label/c.MQA_SendLetter";
import posEmailTR from "@salesforce/label/c.GC_POS_EmailTransactionReceipt";
/* START: Added for under 31783 */
import getTransactionLetter from '@salesforce/apex/gc_POS_ProcessTransactionModalController.getTransactionLetter';
import toSendEmail from '@salesforce/apex/gc_POS_ProcessTransactionModalController.toSendEmail';
/* END: Added for under 31783 */
import GC_POS_EmailAddress from "@salesforce/label/c.GC_POS_EmailAddress"; //Added for US 50716
import DefaultExceptionMsg from '@salesforce/label/c.GC_CA_Web_DefaultExceptionMsg';//US:69294


export default class Gc_POS_ProcessTransactionModalEmail extends LightningElement {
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
    /* START: Added for under 31783 */
    @api trxId;
    @track docId;
    @track emailStatus;
    @track emailIdToSend = [];
    /* END: Added for under 31783 */

    //labels
    customLabels={
        TrxRecipt,OrderSuccess,OrderSuccessMsg,
        OrderProcess,OrderProcessMSG,
        posEmail,posClose,posPrint,posEmailMSG,
        posSend, posEmailTR, 
        GC_POS_EmailAddress, //Added for US 50716
        DefaultExceptionMsg
    };


    connectedCallback()
    {
       this.isLoaded = true;
       this.popupcolors=false;
       getTransactionStatus({trxId: this.modalvalueid })
       .then((result) => {
        const element = result[0]; // Accessing the first (and only) element of the array
        const fieldsMap = result[0].fieldsMap;
        let m1=(fieldsMap['CurrentUserMail']);
        // console.log('m1 result '+ m1);
        this.emailId.push({ email: m1, uniq: Date.now() });
        // console.log('mail id '+ JSON.stringify(this.emailId));
        let s1= (fieldsMap['Status']);
        // console.log('s1 '+s1);
        if(s1==true){
            this.modalvalue = false;
        } else {
            this.modalvalue = true;
        }
        this.modalop=true;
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
        //this.trxId = [{Id:'a5pdn00000003ltAAA'}];
        let trxIds = [];
        trxIds.push(this.trxId);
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
                 //console.log('[#] docId 1 >>> ' + this.docId);
            /*let docCheck = result.length > 3 ? result.substring(0, 3) : 'error';
            if(docCheck == '015'){
                this.docId = result;
                this.handleGenerateQuote();
            }else{
                this.showToast(DefaultExceptionMsg, 'error');
            }
            }else{
            this.showToast(DefaultExceptionMsg, 'error');*/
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
        // console.log('[#] emailIdToSend >>> ' + JSON.stringify(this.emailIdToSend));
        toSendEmail({
            documentId: this.docId,
            toAddreses: this.emailIdToSend
        })
        .then((result) => {
            //this.isLoaded = false;
            this.emailStatus = result;
             //console.log('[#] toSendEmail >>> ' + JSON.stringify(result));
             this.isLoaded=false;
            this.dispatchEvent(
                new CustomEvent('emailstatus',{detail:{status:this.emailStatus}})
            );
        })
        .catch((error) => {
            this.isLoaded = false;
            this.showToast(DefaultExceptionMsg, 'error');
            //console.log('[#] error email>>> ' + JSON.stringify(error));
            this.hideModalBox();
        });

        this.hideModalBox();
    }
    /* END: Added for under 31783 */
  }