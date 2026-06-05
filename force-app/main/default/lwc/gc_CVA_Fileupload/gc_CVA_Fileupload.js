import { LightningElement, api, track } from 'lwc';
import uploadFileSfdc from '@salesforce/apex/GC_CVA_Global_FileUploadController.uploadFile';
//import uploadFileStatus from '@salesforce/apex/GC_CVA_Global_FileUploadController.uploadFileStatus';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
import CVA_FileUpload_FileName from '@salesforce/label/c.CVA_FileUpload_FileName';
import CVA_FileUpload_FileStatus from '@salesforce/label/c.CVA_FileUpload_FileStatus';
import CVA_FileUpload_FileSuccess from '@salesforce/label/c.CVA_FileUpload_FileSuccess';
import GC_CVA_FileuploadTitle  from '@salesforce/label/c.GC_CVA_FileuploadTitle';
import GC_CVA_Max_Upload from '@salesforce/label/c.GC_CVA_Max_Upload';
import GC_CVA_SupportFileType from '@salesforce/label/c.GC_CVA_SupportFileType';
import {deleteRecord} from 'lightning/uiRecordApi';
import getFiles from '@salesforce/apex/GC_CVA_Global_FileUploadController.getFiles';//US 51875
import { loadStyle } from "lightning/platformResourceLoader";
import GC_CVA_CSS from '@salesforce/resourceUrl/GC_CVA_CSS';
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";//US 51875

const BASE_COLUMNS = [
    { label: CVA_FileUpload_FileName, fieldName: 'name', type: 'text' },
    { fieldName: '', label: CVA_FileUpload_FileStatus, cellAttributes: { iconName: 'action:approval', alignment: 'left', iconLabel: CVA_FileUpload_FileSuccess, class: '_success slds-icon_xx-small' } },
    { type: 'button-icon', cellAttributes: { class: 'slds-text-color_error', iconPosition: 'right' }, typeAttributes: { iconName: 'action:delete', class: 'deleteiconred', name: 'delete', title: 'Delete', alternativeText: 'Delete', variant: 'error' } }
];
 
export default class Gc_CVA_Fileupload extends LightningElement {
 
    @track showModal;
    @api fileUploadLabel;
    @api files = [];
    @track fetchedFiles;
    cvID = '';
    fileUpload = false;
    @track fileExist = false;
    @api recordId;
    @track documentIdList = [];
    @track documentId ;
    //columns = columns; 
    get columns() {
        const isMobile = window.innerWidth <= 768; 
        if (!isMobile) { return BASE_COLUMNS; } 
        
        return [
            { 
                ...BASE_COLUMNS[0], 
                initialWidth: 110, 
                wrapText: true,
                hideDefaultActions : true 
            }, 
            { 
                ...BASE_COLUMNS[1], 
                initialWidth: 90, 
                hideDefaultActions : true
            }, 
            { 
                ...BASE_COLUMNS[2], 
                initialWidth: 30, 
            } 
        ]; 
    }

    get disableButton(){
        return !(this.fileExist);
    }
 
    label = {
        CVA_FileUpload_FileName,
        CVA_FileUpload_FileStatus,
        CVA_FileUpload_FileSuccess,
        GC_CVA_FileuploadTitle,
        GC_CVA_Max_Upload,
        GC_CVA_SupportFileType
    };
 
    connectedCallback() {
        Promise.all([
            //loadStyle(this, gc_cva_fileupload )
            loadStyle(this, GC_CVA_CSS + "/gcCVAFileupload.css" )
        ]).then(() => {
            window.console.log('Files loaded.');
        }).catch(error => {
            loadStyle(this, GC_CVA_CSS  );
            //console.log("Error"+error);
           
        });
       
     
       // this.callGetFileMethod();
    }
    @api show() {
        this.showModal = true;
        this.callGetFileMethod();
    }
 
    @api hide() {
        this.showModal = false;
        if(this.fileExist){
        this.dispatchEvent(new CustomEvent('saveexitfunc', {
            detail: {}
        }));
    }
    }
 
    cancel() {
        this.showModal = false;
         
    }
 
    handleUploadFinished(event) {
        this.fileUpload = true;
        const uploadedFiles = event.detail.files;
        this.cvID = JSON.stringify(event.detail.files[0].documentId).replaceAll('"', '');
        this.documentIdList = this.documentIdList.concat(uploadedFiles[0].documentId);
        let glb_uploadedFileNames = [];
        for (let file of uploadedFiles) {
            glb_uploadedFileNames.push(file.name);
        }
 
        let _args = {
            files: uploadedFiles,
            oppid: this.recordId,
            documentIds: this.documentIdList,
        }
        let _currargs = {
            files: uploadedFiles,
            oppid: this.recordId,
            documentIds: this.documentIdList,
            docid: this.cvID,
        }
 
 
        const cvaFileUpload = {
            fileUploadString: JSON.stringify(_args),
            currentFileUpload: JSON.stringify(_currargs)
        }
        this.cvaFileUpload = btoa(JSON.stringify(cvaFileUpload));
        //US 51875
        getsignedEncryption({
            token: this.cvaFileUpload
        })
        .then((result) => {
            this.encryptedData = result; // Store the result in a variable
        uploadFileSfdc({
                //fileUploadString: JSON.stringify(_args),currentFileUpload: JSON.stringify(_currargs)
                token: this.encryptedData
            })
            .then((data) => {
                this.handleSuccess(event);
                this.fileExist = true;
                this.callGetFileMethod();
            }).catch(error => {
                this.handleError(error);
               
            })
            //US 51875
            })
    }
 
    handleSuccess(event) {
        const uploadedFiles = event.detail.files;
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'Documents uploaded successfully.',
                variant: 'success'
            })
 
        );
 
    }
 
    handleError(error) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Failed',
                message: error?.body?.message,
                variant: 'error',
            })
        );
 
    }
 
    get acceptedFormats() {
 
        return ['.pdf', '.png','.jpg','.jpeg','.csv', '.xlsx','.doc','.txt','.heic'];
 
    }
 
 
    callGetFileMethod() {
        //console.log('recordId'+this.recordId);
        getFiles({
                recordId: this.recordId
            })
            .then(result => {
                if (result == null) {
                    this.fileExist = false;
                } else {
                    this.files = result;
                    this.fileExist = true;
                }
            })
            .catch(error => {
                 //console.log('Error fetching files:', error);
            });
    }
 
    handleRowAction(event) {
        const action = event.detail.action;
        const docId = event.detail.row.documentId;
        if (action.name === 'delete') {
            // delete the record
            deleteRecord(docId)
                .then(() => {
                    // console.log('Record deleted successfully');                    
                    const updatedFiles = this.files.filter(file => file.documentId !== docId);
                   
                    this.files = updatedFiles;
                    this.callGetFileMethod();
                })
                .catch(error => {
                     //console.error('Error deleting file:', error);
                });
 
        }
    }
}