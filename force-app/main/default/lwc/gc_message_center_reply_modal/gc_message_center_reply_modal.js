import { LightningElement,wire, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';
import retrieveSMC from '@salesforce/apex/GC_Message_Center_Modal_Controller.retrieveSMC';
import subject  from "@salesforce/label/c.GC_Subject";
import securemessagereply  from "@salesforce/label/c.GC_SecureMessageReply";
import PIIConsent  from "@salesforce/label/c.GC_MessagePIIConsent";
import message  from "@salesforce/label/c.GC_Message";
import Recipient  from "@salesforce/label/c.GC_Recipient";
import name  from "@salesforce/label/c.GP_Name";
import general  from "@salesforce/label/c.GC_General";
import messagesubject from "@salesforce/label/c.GC_MessageSubject";
import messageBodyPlaceholder from "@salesforce/label/c.GC_MessageBodyPlaceholder";
import noContactsErrorMessage from "@salesforce/label/c.GC_Message_Center_Error_No_Active_Contacts";
import msgtoRegisterContacts from "@salesforce/label/c.GC_Message_Center_Error_No_Active_Contacts_Continued";
import { deleteRecord,getRecordNotifyChange, notifyRecordUpdateAvailable,getRecord, getFieldValue} from 'lightning/uiRecordApi';
import sendSecureMessage from '@salesforce/apex/GC_Message_Center_Modal_Controller.sendSecureMessage';
import GC_MessageCenter_Email from '@salesforce/label/c.GC_MessageCenter_Email';
import SECURE_MESSAGE_RECORDTYPE_FIELD from "@salesforce/schema/MCF_Secure_Message_Center__c.RecordTypeId";
import GC_MessageExpired from '@salesforce/label/c.GC_SecureMessageExpired';

const smcFields = [SECURE_MESSAGE_RECORDTYPE_FIELD];
export default class gc_message_center_reply_modal extends LightningElement {
    @api recordId;
    @track data;
    @track parentSMC;
    @track error;
    @track messageBody;
    @track subject;
    @track consentvalue = false;
    @track accountName;
    @track contactName;   
    @track draftMessageRecordId ;
    @track multipleUpload = true;
    @track files = [];
    @track documentIdList = [];
    @track receiveemail;
    @track documentCount=0;  
    @track value='';
    @track previousMessageBody;
    @track receiveemail;
    @track recipientemail;
    @track contactId;
    @track notificationType;
    @track notificationsubtype;
    @track sourceDB;
    @track requiresReply;
    @track accountId;
    @track originDate;
    @track isExpired = false;

   fileUpload = false;
   selectedRecipient;
   selectedRecipientsmail;
   selectedRecipientsReceiveMail;
   selectedRecipientsName;
   isLoading = false;
    

    label = {
        subject,
        PIIConsent,
        message,
        Recipient,
        name,
        general,
        securemessagereply,
        messagesubject,
        messageBodyPlaceholder,
        GC_MessageCenter_Email,
        GC_MessageExpired
    };
    
    @wire(getRecord, {
        recordId: "$recordId",
        smcFields
    })
    smc;

    get smcRecordId(){
        return getFieldValue(this.smc.data, SECURE_MESSAGE_RECORDTYPE_FIELD);
    }

    renderedCallback() {
        // Dynamically inject HTML for the label
        const labelContainer = this.template.querySelector('.custom-label');
        if (labelContainer) {
            labelContainer.innerHTML = PIIConsent;
        }
    }
    
    @wire(retrieveSMC, {smcId : '$recordId'})
    wiredSMC({ error, data }) {
        if (data) {
            if (data === null || data.length==0 || typeof data === undefined) {
                this.showErrorToast(noContactsErrorMessage,msgtoRegisterContacts);
            }
            else{
                this.data = data;
                this.accountName = data[0].Account__r.Name;
                this.accountId = data[0].Account__c;
                this.subject = data[0].Message_Subject__c;
                this.previousMessageBody = data[0].Message_Body__c;
                console.log('data = ', data[0]);
                if(data[0].Parent_Message__c == null || data[0].Parent_Message__c == '' || data[0].Parent_Message__c == undefined){
                    this.contactName = data[0].Contact__r.Name;
                    this.notificationType = data[0].Secure_Message_Alert__c;
                    this.notificationsubtype = data[0].Secure_Message_Alert_Subtype__c;
                    this.sourceDB = data[0].Source_Database__c;
                    this.contactId = data[0].Contact__c;
                    this.requiresReply = data[0].Requires_Reply__c;
                    this.receiveemail = data[0].Receive_Email_Preferences__c == 'Yes'? true:false;
                    this.parentSMC = data[0].Id;
                    this.recipientemail = data[0].Contact__r.Email;
                    this.originDate = data[0].CreatedDate;
                }else{
                    this.contactName = data[0].Parent_Message__r.Contact__r.Name;
                    this.notificationType = data[0].Parent_Message__r.Secure_Message_Alert__c;
                    this.notificationsubtype = data[0].Parent_Message__r.Secure_Message_Alert_Subtype__c;
                    this.sourceDB = data[0].Parent_Message__r.Source_Database__c;
                    this.contactId = data[0].Parent_Message__r.Contact__c;
                    this.requiresReply = data[0].Parent_Message__r.Requires_Reply__c;
                    this.receiveemail = data[0].Parent_Message__r.Receive_Email_Preferences__c == 'Yes'? true:false;
                    this.parentSMC = data[0].Parent_Message__c;
                    this.recipientemail = data[0].Parent_Message__r.Contact__r.Email;
                    this.originDate = data[0].Parent_Message__r.CreatedDate;
                }
                this.selectedRecipient = [];
                this.selectedRecipientsReceiveMail = new Map();
                this.selectedRecipientsmail = new Map();
                this.selectedRecipientsName = new Map();
                this.selectedRecipient.push(this.contactId);
                this.selectedRecipientsReceiveMail[this.contactId] = this.receiveemail;
                this.selectedRecipientsmail[this.contactId] = this.recipientemail;
                this.selectedRecipientsName[this.contactId] = this.contactName;
                var today = new Date();
                var expiredate = today.setDate(today.getDate() - 30);
                if ((Date.parse(this.originDate) < expiredate) ){
                    this.isExpired = true;
                }
            }
        } else if (error) {
            this.error = error;
            this.data = undefined;
        }
    }
 
    handleSuccess(e) {
        // Close the modal window and display a success toast
        this.isLoading = false;
        this.dispatchEvent(new CloseActionScreenEvent());
        notifyRecordUpdateAvailable([{recordId: this.recordId}]);
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'MCF Secure Messages has been published',
                variant: 'success'
            })
        );
    }

    get acceptedFormats() {
        return ['.pdf', '.png','.jpg','.jpeg', '.xlsx', '.xls', '.csv', '.doc', '.docx', '.xml'];
    }
 
    /*requiredFieldsFilled(){
        const sanitizeHtml = (str) => {
        if (!str) return '';
        // Remove HTML tags and decode HTML entities
        let cleaned = str.replace(/<[^>]*>/g, '');
        // Remove potentially dangerous characters that could be used for injection
        cleaned = cleaned.replace(/[<>'"&]/g, '');
        // Additional security: remove script-related content
        cleaned = cleaned.replace(/javascript:/gi, '');
        cleaned = cleaned.replace(/on\w+=/gi, '');
        return cleaned.trim();
        };
        const trimmedMessageBody = sanitizeHtml(this.messageBody);
        return (this.subject && trimmedMessageBody && this.consentvalue );
    }*/


    requiredFieldsFilled(){
        return (this.subject && this.messageBody && this.consentvalue );
    }
    
    get disableSendButton(){
        return !(this.requiredFieldsFilled());       
    }
    
    handleUploadFinished(event) {
        const uploadedFiles = event.detail.files;
        this.documentCount = this.documentCount + uploadedFiles.length;
        if(this.documentCount > 10){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'Only ten Document can be uploaded',
                    variant: 'Error',
                }),
                
            );
            return;
        }
        this.files = this.files.concat(uploadedFiles);
        for(let doc of uploadedFiles){
            this.documentIdList = this.documentIdList.concat(doc.documentId);
        }
        //this.documentIdList = this.documentIdList.concat(uploadedFiles[0].documentId);
        let glb_uploadedFileNames = [];
        //this.selectedRecipients = [];
        for(let file of uploadedFiles){
            glb_uploadedFileNames.push(file.name);
        }
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: uploadedFiles.length + ' Files uploaded Successfully: ' + glb_uploadedFileNames.join(',\n '),
                variant: 'success',
            }),
        );
        
    }

    handleDeleteFileAction(event){
        let deleteRequstedDocId = event.target.dataset.docId;
        deleteRecord(event.target.dataset.docId)
        .then(()=>{
            const _files = this.files.filter(file => {
                return file.documentId !== deleteRequstedDocId;
            });
            this.files = _files;
            const index = this.documentIdList.indexOf(deleteRequstedDocId);
            const _docidList = this.documentIdList.splice(index, 1);
            this.documentCount = this.documentIdList.length;
        }).catch(error=>{
        });
    }
   
    handleClick(event) {
        this.clickedButtonLabel = event.target.label;
    }

    @track confirmPopup = false;
    handleSendSecureMessage = _e =>{
        this.confirmPopup = true;
    }

    handleSubject(event) {
        this.subject = event.target.value;
    }

    handleTextAreaChange(event) {
        this.messageBody = event.target.value;
    } 
    handleConsentValue(event) {
        this.consentvalue = event.target.checked;
    }

    handleCancel(){
        this.confirmPopup = false;
        this.isLoading = false;
    }

    handlecloseModal() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    handleFinalSend(){
        this.isLoading = true;
        let _args = {
            notificationType: this.notificationType,
            notificationsubtype: this.notificationsubtype,
            subject: this.subject,
            messageBody:this.messageBody,
            files: this.files,
            recipientIds: this.selectedRecipient,
            accountId: this.accountId,
            documentIds: this.documentIdList,
            sourceDB:  this.sourceDB,
            recepientEmail: this.selectedRecipientsmail,
            recepientName: this.selectedRecipientsName,
            parentId: this.parentSMC,
            requiresReply: this.requiresReply,
            receiveemail: this.selectedRecipientsReceiveMail
        }
        sendSecureMessage({mSecureMessageWrapperString: JSON.stringify(_args)})
        .then((data)=>{
            this.handleSuccess();

        }).catch(error=>{ 
            this.isLoading = false;
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: error?.body?.message,
                    variant: 'error',
                }),
            );
        })
        
    }
    
    showErrorToast(title,message) {
        const evt = new ShowToastEvent({
          message,
          title,
          variant: "error",
          mode: "sticky"
        });
        this.dispatchEvent(evt);
      }
}