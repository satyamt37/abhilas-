import { LightningElement, track, wire, api } from 'lwc';
import { loadStyle } from "lightning/platformResourceLoader";
import pageLabel  from "@salesforce/label/c.GC_SecureMessageCenter";
import sortByDate  from "@salesforce/label/c.GC_SortByDate";
import sortByDateDesc from "@salesforce/label/c.GC_SortByDateDesc";
import downloadDocument  from "@salesforce/label/c.GC_DownloadDocument";
import GC_SMC_RetentionPolicyNotice from "@salesforce/label/c.GC_SMC_RetentionPolicyNotice";
import retrieveAllowedFormat from '@salesforce/apex/GC_Message_Center_Modal_Controller.retrieveAllowedFormat';
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import fileIcon from "@salesforce/resourceUrl/gc_smc_file_icon";
import getMessages from '@salesforce/apex/GC_MessageCenterHomeController.retriveCurrentUserSecureMessages';
import getGtmInfo from '@salesforce/apex/GC_MessageCenterHomeController.getAccountInfo';
import setReadState from '@salesforce/apex/GC_MessageCenterHomeController.setReadState';
//import getContentDocumentLink from '@salesforce/apex/GC_MessageCenterHomeController.getContentDocumentLink';
//import getPathPrefix from '@salesforce/apex/GC_CA_MessageCenterHomeController.getPathPrefix';
import messageChannel from '@salesforce/messageChannel/notifycount__c';
import NoMessageIcon from "@salesforce/resourceUrl/NoMessageIcon";
import CatIcon from "@salesforce/resourceUrl/CatFinancial_SMC";
import nomessages  from "@salesforce/label/c.GC_NoMessages";
import nomessageselected  from "@salesforce/label/c.GC_NoMessageSelected";
import reply  from "@salesforce/label/c.GC_Reply";
import replied  from "@salesforce/label/c.GC_Replied";
import requiredField  from "@salesforce/label/c.GP_Description_Required";
import getInTouchLabel from "@salesforce/label/c.GC_GetInContact";
import haveQuestionsLabel from "@salesforce/label/c.GC_HaveQuestions";
import { publish, MessageContext } from 'lightning/messageService';
import {NavigationMixin} from 'lightning/navigation';
import { deleteRecord, getRecordNotifyChange, notifyRecordUpdateAvailable, getRecord, getFieldValue } from 'lightning/uiRecordApi';
import messageBodyPlaceholder from "@salesforce/label/c.GC_MessageBodyPlaceholder";
import { CloseActionScreenEvent } from 'lightning/actions';
import sendSecureMessage from '@salesforce/apex/GC_MessageCenterHomeController.sendSecureReply';
import message  from "@salesforce/label/c.GC_Message";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import attachements  from "@salesforce/label/c.GC_Attachements";
import sendButtonLabel from "@salesforce/label/c.GC_Send";
import closeButtonLabel from "@salesforce/label/c.GC_Close";
import documentNote from "@salesforce/label/c.GC_MessageDocumentNote";
import fileUploadlabel from "@salesforce/label/c.GC_Message_File_Upload";
import successMessage from "@salesforce/label/c.GC_Message_Success";
import GC_SMC_ReplyModelDisclaimer from "@salesforce/label/c.GC_SMC_ReplyModelDisclaimer";
import CVA_FileUpload_FileSuccess from "@salesforce/label/c.CVA_FileUpload_FileSuccess";
import GP_To from "@salesforce/label/c.GP_To";
import GC_SMC_error_occurred from "@salesforce/label/c.GC_SMC_error_occurred";
import GP_Cancel from "@salesforce/label/c.GP_Cancel";
import GC_Remove from "@salesforce/label/c.GP_Remove";
import FORM_FACTOR from "@salesforce/client/formFactor";
import GC_Sort from "@salesforce/label/c.GC_Sort";
import GC_Sending from "@salesforce/label/c.GC_SMC_Sending";
import GC_Sending_Message from "@salesforce/label/c.GC_SMC_Sending_Message";
import GC_Loading from "@salesforce/label/c.GC_Loading";
export default class Gc_MessageCenterHome extends NavigationMixin(LightningElement) {
    
    @track hasMessages = false;
    @track
    menuBar = [];
    isLoading = false;
   
    @track isSubmitting = false;
    @track subLine;
    @track fromLine;
    @track messageBody;
    @track time;
    @track needsReply;
    docDownload= false;
    publicUrl;
    @track previousIndex = '';
    labels = {pageLabel,
             sortByDate,
             sortByDateDesc,
             downloadDocument,
             nomessages,
             nomessageselected,
             GC_SMC_RetentionPolicyNotice,
             messageBodyPlaceholder,
             message,
             reply,
             replied,
             getInTouchLabel,
             haveQuestionsLabel,
             attachements,
             requiredField,
             sendButtonLabel,
             closeButtonLabel,
             documentNote,
             fileUploadlabel,
             successMessage,
             GC_SMC_ReplyModelDisclaimer,
             CVA_FileUpload_FileSuccess,
             GC_SMC_error_occurred,
             GP_Cancel,
             GP_To,
             GC_Remove,
             GC_Sort,
             GC_Sending,
             GC_Sending_Message,
             GC_Loading
    };

    formats = [
        'bold',
        'italic',
        'underline',       
        'align', 
        'list',       
    ];
    @track pathPrefix;
    @track docURL;
    @track documentId;
    @track versionId;
    @track documentList = [];
    @track hasDocList;
    @track replyModal = false;
    @track latestReplyTo;
    @track toName;
    sortOrder = 'DESC';
    @track sortLabel = this.labels.sortByDate;
    messageId;
    
    @track prev = "<";
    @track page = 1;
    
    @api perpage = 10;
    @track pages = [];
    @api isPageSizeVisible;
    isPageSizeVisible=true;
    @api isPaginationVisible;
    isPaginationVisible = false;
    @track totalPages;
    @track data = [];
    menuCount = '';
    @track documentCount=0;
    @track multipleUpload = true;
    @track files = [];
    @track documentIdList = [];
    acceptedFormats = [];
    replyMessageBody ='';
    currentAccountId = '';
    currentParentId = '';
    @api redirectURL = "contactsupport";
    NoMessageURL = NoMessageIcon;
    CatIconImage = CatIcon;
    fileIconImage = fileIcon;
    @api validInput = false;
    @track isMobile = false;
    @track hasChildren = false;
    @track messageStream = [];
    @track childMessages = [];
    @track indexTracker = null;
    @track isLoaded = false;

    get iconName(){
        return this.sortOrder == 'DESC' ? 'utility:chevrondown' : 'utility:chevronup'
    }

    @wire(MessageContext)
    messageContext;

    
    get isSubmitDisabled() {
        return this.isSubmitting || !this.validInput || this.isMessageEmpty;
    }
    
   
    get isMessageEmpty() {
        if (!this.replyMessageBody) return true;
        
        
        const div = document.createElement('div');
        div.innerHTML = this.replyMessageBody;
        const textContent = div.textContent || div.innerText || '';
        return textContent.trim() === '';
    }

   
    get pagesList() {
        return this.pages;
    }
    
    get totalpages() {
        return this.pages;
    }
	
    async connectedCallback() {
        //this.resizeWindow();
        if(FORM_FACTOR != 'Large')
            this.isMobile = true;
        else{
            this.isMoibile = false;
            
            await loadStyle(this, gC_Ca_Css + "/messageCenter.css");
            loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
            this.getUserMessages();       
            retrieveAllowedFormat().then((data)=>{
                this.acceptedFormats = data;
            })    
            //window.addEventListener('resize', this.resizeWindow.bind(this));
            this.getGtmData();
            this.validInput = false;
        }
	}
    resizeWindow(){
        if(FORM_FACTOR != 'Large')
            this.isMobile = true;
        else
           this.isMoibile = false;
    }

    getGtmData(){
        getGtmInfo().then((result)=>{
            if (result.isDealer){
                document.dispatchEvent(new CustomEvent
                                    ("fireDealerDetails", 
                                        { "detail" : 
                                            { event: "dealerDetails", 
                                                templateName: 'MCF_SMC_Dealer', 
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
                                                templateName: 'MCF_SMC', 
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

    getUserMessages(){
        getMessages().then((data)=>{
            this.menuBar = JSON.parse(data);
            if(this.menuBar.length!=0){
                this.hasMessages = true;
                this.isPaginationVisible = true;
                this.data = this.menuBar;
                //Change for US 48430 Starts
                this.data = this.data.map(message => { 
                    const formattedDate = message.latestUpdate.split(' ')[0].replace(',', '');
                    return {
                        ...message, 
                        messageSentDate: formattedDate 
                    };
                });
                //Change for US 48430 ends
                this.pages = [];
                this.page = 1; 
                if(this.menuBar != undefined && this.menuBar != null) {
                    this.setPages(this.data);
                    this.menuCount = "    "+this.menuBar.length+"   ";
                }
                else{
                        this.menuBar = [];
                        this.menuCount = "    ";
                }   
            }
            else{
                this.hasMessages = false;
            }
            this.isLoaded =  true;
        }).catch(error=>{
            this.hasMessages = false;
            this.isPaginationVisible = false;
        }); 
    }

    renderedCallback(){
        let totalMail = this.menuBar.filter(arr=>arr.isReaded == false);
        let message = {unReadMailCount: totalMail.length};
        publish(this.messageContext, messageChannel, message);
        this.renderButtons();
    }
    
    
    renderButtons = () => {
        this.template.querySelectorAll('button[data-id], span.pagination-ellipsis').forEach((but) => {
            if (but.dataset.id) {
                if (but.dataset.id === '...') {
                    // Handle ellipsis element
                    but.className = 'pagination-ellipsis';
                } else if (this.page === parseInt(but.dataset.id, 10)) {
                    // Handle current page button
                    but.className = 'slds-button slds-button_brand1 active';
                } else {
                    // Handle other page buttons
                    but.className = 'slds-button slds-button_neutral';
                }
            }
        });
    }
    
    openReplyModal(){
        this.replyModal = true;
        
        this.validInput = false;
        this.replyMessageBody = ''; // Clear any previous content
        this.template.querySelector('[data-id="mainDiv"]').classList.add("message-content-container");
    }
    
    closeReplyModal(){
        
        this.replyMessageBody = '';
        this.documentIdList = [];
        this.files = [];
        this.replyModal = false;
        this.documentCount = 0;
        this.validInput = false;
    }
    
    get buttonLabel() {
        return this.labels.reply;
    }
    
    onSelectedMessage(event){
        this.closeReplyModal();
        this.messageStream = [];
        var index = event.currentTarget.dataset.item;
        this.indexTracker = index;
        if(this.previousIndex != index){
            if(this.previousIndex != ''){
                this.template.querySelector('[data-item="' + this.previousIndex + '"]').classList.remove("is-active");
            }
            this.template.querySelector('[data-item="' + index + '"]').classList.add("is-active");
            this.previousIndex = index;
        }
        
        //var currentMessage = this.menuBar.at(index);
        var currentMessage = null;
        currentMessage = this.menuBar.at(index);
        this.messageId = currentMessage.messageId;
        // const scrollOptions = {                    
        //     top:document.documentElement.scrollHeight,
        //     behavior: 'smooth'
        // }
        // window.scrollTo(scrollOptions);
        this.currentAccountId = currentMessage.accountId;
        this.currentParentId = this.messageId;        
        this.needsReply = currentMessage.needsReply;  
        //Added for re-reply
        this.messageBody = currentMessage.messageContent;
        this.subLine = currentMessage.subject;
        this.fromLine = currentMessage.fromName;
        this.toName = currentMessage.toName;
        this.time = currentMessage.timeText;
        this.latestReplyTo = currentMessage.latestReplyTo;
        this.documentList = currentMessage.docList;
        this.hasChildren = currentMessage.hasChildren;
        console.log('Doclist--->',currentMessage.docList);
        if(this.documentList != null && this.documentList.length > 0){
            this.hasDocList = true;
        }else{
            this.hasDocList = false;
        }
        if (currentMessage.childMessages != null && currentMessage.childMessages.length > 0) {
            this.messageStream = currentMessage.childMessages;
        } 
        
        let currentMessageId = currentMessage.messageId;
        if(!currentMessage.isReaded){
            for(let message of this.menuBar){
                if(message.messageId == currentMessageId){
                    message.isReaded = true;
                }
            }
            this.data = this.menuBar;
            this.data = this.data.map(message => { 
                const formattedDate = message.latestUpdate.split(' ')[0].replace(',', '');
                return {
                    ...message, 
                    messageSentDate: formattedDate 
                };
            });
            setReadState({messageId: currentMessage.messageId}).then(()=>{}).catch(e=>{
                console.log(0,e);
            });

        }
    } 
    handleDownloadDocument(event) {
        if(event.target.dataset.id != null ){
            this[NavigationMixin.Navigate]({
                type:"standard__webPage",
                attributes:{
                    url:event.target.dataset.id
                }
            });
        }
    }

    handleSort(event){
        this.sortDrum('order',this.sortOrder);
        this.sortOrder = this.sortOrder == 'DESC' ? 'ASC' : 'DESC';  
        if(this.sortOrder == 'ASC'){
            this.sortLabel = this.labels.sortByDateDesc;     
        }else{
            this.sortLabel = this.labels.sortByDate;
        }
    }

    sortDrum(fieldname, order) {
        let parseData = JSON.parse(JSON.stringify(this.menuBar));
       
        let keyValue = (a) => {
            return a[fieldname];
        };
        let isReverse = order === 'ASC' ? 1: -1;
           parseData.sort((x, y) => {
            x = keyValue(x) ? keyValue(x) : ''; 
            y = keyValue(y) ? keyValue(y) : '';
            return isReverse * ((x > y) - (y > x));
        });
        this.data = parseData;
        this.data = this.data.map(message => { 
            const formattedDate = message.latestUpdate.split(' ')[0].replace(',', '');
            return {
                ...message, 
                messageSentDate: formattedDate 
            };
        });
    }
    
    errorCallback(error, stack) {
        console.log('errorCallback::error',error);
        console.log('errorCallback::stack',stack);
    }

    get recordsPerPage(){
		if(this.isPaginationVisible){
			return this.perpage
		} else 
        {if(this.accdata){
                return this.accdata.length;
            }
            else{
                return 0;
            }
		}
	}

    pageData = () => {
        if(this.data){
            let page = this.page;
            let perpage = this.recordsPerPage;
            let startIndex = (page * perpage) - perpage;
            let endIndex = (page * perpage);
            return this.data.slice(startIndex, endIndex);
        }
        else{
            return null;
        }
	}

   
    setPages = (data) => {
        this.pages = [];
        let numberOfPages = Math.ceil(data.length / this.recordsPerPage);
        
       
        if (numberOfPages <= 4) {
            for (let index = 1; index <= numberOfPages; index++) {
                this.pages.push(index); 
            }
        } else {
          
            
    
            this.pages.push(1);
            
            // Calculate range around current page
            let rangeStart = Math.max(2, this.page - 1);
            let rangeEnd = Math.min(numberOfPages - 1, this.page + 1);
            
            // Add ellipsis if needed between page 1 and range start
            if (rangeStart > 2) {
                this.pages.push('...');
            }
            
            // Add pages in the calculated range
            for (let i = rangeStart; i <= rangeEnd; i++) {
                this.pages.push(i);
            }
            
            // Add ellipsis if needed between range end and last page
            if (rangeEnd < numberOfPages - 1) {
                this.pages.push('...');
            }
            
            // Add last page
            this.pages.push(numberOfPages);
        }
    }


    get hasNoPrev() {
        return !this.hasPrev;
    }

    
	get hasNoNext() {
        return !this.hasNext;
    }

	get hasPrev() {
		return this.page > 1;
	}

	get hasNext() {    
		return this.page < this.pages.length
	}

    
	onNext = () => {
		++this.page;
        this.previousIndex = '';
        this.updatePagination();
	}

	onPrev = () => {
		--this.page;
        this.previousIndex = '';
        this.updatePagination();
	}

    
	onPageClick = (e) => {
		if (e.target.dataset.id !== '...') {
            this.page = parseInt(e.target.dataset.id, 10);
            this.updatePagination();
        }
        this.previousIndex = '';
	}

   
    updatePagination = () => {
      
        this.pages = [];
        let numberOfPages = Math.ceil(this.data.length / this.recordsPerPage);
        
        // If 7 or fewer pages, show all page numbers
        if (numberOfPages <= 7) {
            for (let index = 1; index <= numberOfPages; index++) {
                this.pages.push(index);
            }
        } else {
            // Advanced pagination with ellipsis
            this.pages.push(1); // Always show first page
            
            // Calculate range around current page
            let rangeStart = Math.max(2, this.page - 1);
            let rangeEnd = Math.min(numberOfPages - 1, this.page + 1);
            
            // Add ellipsis if needed between page 1 and range start
            if (rangeStart > 2) {
                this.pages.push('...');
            }
            
            // Add pages in the calculated range
            for (let i = rangeStart; i <= rangeEnd; i++) {
                this.pages.push(i);
            }
            
            // Add ellipsis if needed between range end and last page
            if (rangeEnd < numberOfPages - 1) {
                this.pages.push('...');
            }
            
            // Add last page
            this.pages.push(numberOfPages);
        }
    }

	get currentPageData() {
		return this.pageData();
	}
    
    
    handleTextAreaChange(event) {
        this.replyMessageBody = event.target.value;
        
        // Check if content is valid (not empty and has actual text, not just HTML or whitespace)
        if (!this.replyMessageBody) {
            this.validInput = false;
        } else {
            // Create a temp div to extract text content
            const div = document.createElement('div');
            div.innerHTML = this.replyMessageBody;
            const textContent = div.textContent || div.innerText || '';
            
            this.validInput = textContent.trim() !== '';
        }
    }
    
    handleUploadFinished(event) {
        const uploadedFiles = event.detail.files;
        this.documentCount = this.documentCount + uploadedFiles.length;
        if(this.documentCount > 10){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: this.labels.documentNote,
                    variant: 'error',
                }),
                
            );
            return;
        }
        this.files = this.files.concat(uploadedFiles);
        for(let doc of uploadedFiles){
            this.documentIdList = this.documentIdList.concat(doc.documentId);
        }
        
        let glb_uploadedFileNames = [];
        for(let file of uploadedFiles){
            glb_uploadedFileNames.push(file.name);
        }
        this.dispatchEvent(
            new ShowToastEvent({
                title: this.labels.CVA_FileUpload_FileSuccess,
                message: uploadedFiles.length + this.labels.fileUploadlabel + glb_uploadedFileNames.join(',\n '),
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
            console.error('Error deleting file:', error);
        });
    }
    
    
    handleFinalSend(){
       
        if (this.isMessageEmpty) {
            this.validInput = false;
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: this.labels.requiredField,
                    variant: 'error',
                }),
            );
            return;
        }
            
        this.validInput = true;
        this.isSubmitting = true; // Activate spinner
        
        let _args = {
            notificationType: 'none',
            subject: this.subLine,
            messageBody: this.replyMessageBody,
            files: this.files,
            accountId: this.currentAccountId,
            documentIds: this.documentIdList,
            parentId: this.currentParentId,
            replyTo: this.latestReplyTo
        }
        
        sendSecureMessage({mSecureMessageWrapperString: JSON.stringify(_args)})
        .then((data)=>{
            this.handleSuccess();
        }).catch(error=>{ 
            this.isSubmitting = false; // Deactivate spinner
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: error?.body?.message,
                    variant: 'error',
                }),
            );
        });
    }
    
    handleSuccess(e) {
       
        this.isSubmitting = false; // Deactivate spinner
        this.dispatchEvent(new CloseActionScreenEvent());
        if (this.recordId) {
            notifyRecordUpdateAvailable([{recordId: this.recordId}]);
        }
        
        getMessages().then((data)=>{
            this.menuBar = JSON.parse(data);
            if(this.menuBar != null && this.menuBar.length!=0){
                this.hasMessages = true;
                this.isPaginationVisible = true;
                this.data = this.menuBar;
                this.data = this.data.map(message => { 
                    const formattedDate = message.latestUpdate.split(' ')[0].replace(',', '');
                    return {
                        ...message, 
                        messageSentDate: formattedDate 
                    };
                });
                var currentMessage = this.menuBar.at(this.indexTracker);
                if (currentMessage.childMessages != null && currentMessage.childMessages.length > 0) {
                    this.messageStream = currentMessage.childMessages;
                } 
                this.replyModal = false;                
            
                this.replyMessageBody = '';
                this.documentIdList = [];
                this.files = [];
                this.documentCount = 0;
                this.validInput = false;
                
        this.dispatchEvent(
            new ShowToastEvent({
                title: this.labels.CVA_FileUpload_FileSuccess,
                message: this.labels.successMessage,
                variant: 'success'
            })
        );
        }
        else{
            this.hasMessages = false;
        }
        }).catch(error=>{
            this.hasMessages = false;
            this.isPaginationVisible = false;
            console.log('connectedCallback:::error::',error);
        }); 
    }
}