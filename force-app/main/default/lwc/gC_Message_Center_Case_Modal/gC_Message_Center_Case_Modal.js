import { LightningElement,wire, api, track } from 'lwc';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import ACC_ID_FIELD from "@salesforce/schema/Case.AccountId";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';
import retrieveContacts from '@salesforce/apex/GC_Message_Center_Modal_Controller.retrieveCaseContacts';
import retrieveAllowedFormat from '@salesforce/apex/GC_Message_Center_Modal_Controller.retrieveAllowedFormat';
import subject  from "@salesforce/label/c.GC_Subject";
import securemessage  from "@salesforce/label/c.GC_NewSecureMessage";
import PIIConsent  from "@salesforce/label/c.GC_MessagePIIConsent";
import notificationtype  from "@salesforce/label/c.GC_TypeofNotification";
import message  from "@salesforce/label/c.GC_Message";
import Recipient  from "@salesforce/label/c.GC_Recipient";
import role  from "@salesforce/label/c.GC_Role";
import name  from "@salesforce/label/c.GP_Name";
import receiveemail  from "@salesforce/label/c.GC_ReceiveEmail";
import documentsrequest  from "@salesforce/label/c.GC_DocumentsRequest";
import documentsavailable  from "@salesforce/label/c.GC_DocumentsAvailable";
import general  from "@salesforce/label/c.GC_General";
import none from "@salesforce/label/c.GC_None";
import searchcontacts from "@salesforce/label/c.GC_SearchCaseContacts";
import messagesubject from "@salesforce/label/c.GC_MessageSubject";
import messageBodyPlaceholder from "@salesforce/label/c.GC_MessageBodyPlaceholder";
import { deleteRecord,getRecordNotifyChange  } from 'lightning/uiRecordApi';
import sendSecureMessage from '@salesforce/apex/GC_Message_Center_Modal_Controller.sendSecureMessage';
import SOURCE_FIELD from '@salesforce/schema/Case.Source_Database__c';
import noContactsErrorMessage from "@salesforce/label/c.GC_Message_Center_Error_No_Active_Contacts";
import msgtoRegisterContacts from "@salesforce/label/c.GC_Message_Center_Error_No_Active_Contacts_Continued";
import SECURE_MESSAGE_ALERTS_FIELD from "@salesforce/schema/Contact.PC_Email_Alert_13__c";
import GC_MessageCenter_Email from '@salesforce/label/c.GC_MessageCenter_Email';
import requiresReply from "@salesforce/label/c.GC_Requires_Reply";
import requirereply from "@salesforce/label/c.GC_RequireReply";
import selectoption from '@salesforce/label/c.GC_CA_SelectOption';
const fields = [ACC_ID_FIELD, SOURCE_FIELD];
const contactFields = [SECURE_MESSAGE_ALERTS_FIELD];
const columns = [
    { label: name, fieldName: 'Name' },
    { label: GC_MessageCenter_Email, fieldName: 'Email'},
    { label: receiveemail, fieldName: 'PC_Email_Alert_13__c', type:'text' },
];

export default class Gc_Message_Center_Modal extends LightningElement {
   @api recordId;
   @track data;
   @track error;
   @track columns = columns;
   @track searchString;
   @track initialRecords;
   @track messageBody;
   //@track disableSendButton = true;
   @track searchText;
   @track subject;
   @track isRecipientSelected = false;
   @track consentvalue = false;
   @track  radioselected = false;
   @track accountName ;
   @track messageRecordId;
   @track multipleUpload = true;
   @track documentCount = 0;
   @track acceptedFormats = [];
   fileUpload = false;
   columns = columns;
   selectedRecipient;
   selectedRecipientsmail;
   selectedRecipientsReceiveMail;
   selectedRecipientsName;
   isLoading = false;


    label = {
        notificationtype,
        subject,
        PIIConsent,
        message,
        Recipient,
        role,
        name,
        receiveemail,
        documentsrequest,
        documentsavailable,
        general,
        securemessage,
        searchcontacts,
        messagesubject,        
        messageBodyPlaceholder,
        GC_MessageCenter_Email,
        requiresReply,
        requirereply,
        selectoption
    };

    @wire(getRecord, {
        recordId: "$recordId",
        fields
      })
    caseData;

    @wire(getRecord, {
        recordId: "$recordId",
        contactFields
    })
    contact;

    get accountId() {
        return getFieldValue(this.caseData.data, ACC_ID_FIELD);
    }

    get receiveEmailPreferences() {
        return getFieldValue(this.contact.data, SECURE_MESSAGE_ALERTS_FIELD);
    } 

    get caseSourceDB(){
        return getFieldValue(this.caseData.data, SOURCE_FIELD);
    }

    connectedCallback(){
        retrieveAllowedFormat().then((data)=>{
            this.acceptedFormats = data;
        })
    }
     /*Change for US 57576 starts*/
    renderedCallback() {
        // Dynamically inject HTML for the label
        const labelContainer = this.template.querySelector('.custom-label');
        if (labelContainer) {
            labelContainer.innerHTML = PIIConsent;
        }
    }
    /*Change for US 57576 ends*/

    @wire(retrieveContacts, {caseId : '$recordId'})
    wiredAccount({ error, data }) {
        if (data) {
            if (data === null || data.length==0 ||typeof data === undefined) {
                this.showErrorToast(noContactsErrorMessage,msgtoRegisterContacts);
            }
            else{
            this.data = data;
            this.accountName = this.data[0].Account.Name;
            this.initialRecords = data;
            
            let dataList  = JSON.parse(JSON.stringify(this.data));

            dataList.map(item =>{ 
                item.PC_Email_Alert_13__c = item.PC_Email_Alert_13__c == true ? 'Yes' : 'No';
            })
            this.data = dataList;

            this.error = undefined;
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
        getRecordNotifyChange([{recordId: this.recordId}]);
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'MCF Secure Messages has been published',
                variant: 'success'
            })
        );
    }

    get options() {
        return [
            {label: none, value: none},
            { label: general, value: general },
        ];
    }

    /*get acceptedFormats() {
        return ['.pdf', '.png','.jpg','.jpeg', '.xlsx', '.xls', '.csv', '.doc', '.docx'];
    }*/
 
   /* requiredFieldsFilled(){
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
        const trimmedsubject = sanitizeHtml(this.subject);
        return (this.isRecipientSelected && trimmedsubject && trimmedMessageBody && this.consentvalue &&   this.radioselected );
    }*/
    

    requiredFieldsFilled(){
        return (this.isRecipientSelected && this.subject && this.messageBody && this.consentvalue &&   this.radioselected );
    }

    get disableSendButton(){
        return !(this.requiredFieldsFilled());
    }

    
    handleRowSelection(event){
        var selectedRecipients=event.detail.selectedRows;
        this.selectedRecipient = [];
        this.selectedRecipientsReceiveMail = new Map();
        this.selectedRecipientsmail = new Map();
        this.selectedRecipientsName = new Map();
        for(let recipient of selectedRecipients){
            this.selectedRecipient.push(recipient.Id);
            this.selectedRecipientsReceiveMail[recipient.Id] = recipient.PC_Email_Alert_13__c;
            this.selectedRecipientsmail[recipient.Id] = recipient.Email;
            this.selectedRecipientsName[recipient.Id] = recipient.Name;
        }
        this.isRecipientSelected = selectedRecipients.length > 0;  
    }

    @track files = [];
    @track documentIdList = [];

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
        console.log('is checked ', event.target.checked);
        this.consentvalue = event.target.checked;
    }

    @track notificationType;
    selecteRadioGroup(event) {
        const selectedOption = event.detail.value;
        if (selectedOption != '' || selectedOption != undefined)
        {
            this.notificationType = selectedOption;
            this.radioselected = true
        }
        else{
            this.notificationType = '';
            this.radioselected = false;
        }
    }

    handleSearch(event) {
        const searchKey = event.target.value.toLowerCase();
 
        if (searchKey) {
            this.data = this.initialRecords;
 
            if (this.data) {
                let searchRecords = [];
 
                for (let record of this.data) {
                    let valuesArray = Object.values(record);
 
                    for (let val of valuesArray) {
                        
                        let strVal = String(val);
 
                        if (strVal) {
 
                            if (strVal.toLowerCase().includes(searchKey)) {
                                searchRecords.push(record);
                                break;
                            }
                        }
                    }
                }

                this.data = searchRecords;
            }
        } else {
            this.data = this.initialRecords;
        }
    }

    handleCancel(){
        this.confirmPopup = false;
        this.isLoading = false;
    }

    handlecloseModal() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
    handleReplyValue(event) {
        this.replyValue = event.target.checked;
    }
    handleFinalSend(){
        this.isLoading = true;
        let _args = {
            notificationType: this.notificationType,
            subject:this.subject,
            messageBody:this.messageBody,
            files: this.files,
            recipientIds: this.selectedRecipient,
            accountId: this.accountId,
            documentIds: this.documentIdList,
            receiveemail: this.selectedRecipientsReceiveMail,
            sourceDB: this.caseSourceDB,
            recepientEmail : this.selectedRecipientsmail,
            recepientName: this.selectedRecipientsName,
            requiresReply: this.replyValue 
        }
        
        sendSecureMessage({mSecureMessageWrapperString: JSON.stringify(_args)})
        .then(()=>{
            this.handleSuccess();
        }).catch(error=>{ 
            this.isLoading = false;
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: error,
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