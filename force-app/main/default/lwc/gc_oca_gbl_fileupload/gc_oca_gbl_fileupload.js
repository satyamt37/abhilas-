import { LightningElement, api, track, wire } from 'lwc';
import uploadFileSfdc from '@salesforce/apex/GC_OCA_Global_FileUploadController.uploadFile';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import GBL_FileUpload_FileTypes_Notice from '@salesforce/label/c.GBL_FileUpload_FileTypes_Notice';
import GBL_FileUpload_FileSize_Notice from '@salesforce/label/c.GBL_FileUpload_FileSize_Notice';
import GBL_FileUpload_SupportedFileTypes_Notice from '@salesforce/label/c.GBL_FileUpload_SupportedFileTypes_Notice'; // 66479

import GBL_FileUpload_FileName from '@salesforce/label/c.GBL_FileUpload_FileName';
import GBL_FileUpload_Status from '@salesforce/label/c.GBL_FileUpload_Status';
import GBL_FileUpload_Actions from '@salesforce/label/c.GBL_FileUpload_Actions';
import GBL_FileUpload_Success from '@salesforce/label/c.GBL_FileUpload_Success';
import GBL_FileUpload_Success_Message from '@salesforce/label/c.GBL_FileUpload_Success_Message';
import GBL_FileUpload_Failed from '@salesforce/label/c.GBL_FileUpload_Failed';

import { deleteRecord } from 'lightning/uiRecordApi';
import getFiles from '@salesforce/apex/GC_OCA_Global_FileUploadController.getFiles';
import deleteFile from '@salesforce/apex/GC_OCA_Global_FileUploadController.deleteFile';
import { loadStyle } from "lightning/platformResourceLoader";
import gc_oca_css from "@salesforce/resourceUrl/GC_OCA_CSS";
/// import fileUploadCSS from "@salesforce/resourceUrl/FILE_UPLOAD_CSS";

import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";

const columns = [
    { label: GBL_FileUpload_FileName, fieldName: 'name', type: 'text' },
    { fieldName: '', label: GBL_FileUpload_Status, cellAttributes: { iconName: 'action:approval', alignment: 'left', iconLabel: GBL_FileUpload_Success, class: '_success slds-icon_xx-small ' } },
    { type: 'button-icon', cellAttributes: { class: 'slds-text-color_error', iconPosition: 'right' }, typeAttributes: { iconName: 'action:delete', class: 'deleteiconred', name: 'delete', title: 'Delete', alternativeText: 'Delete', variant: 'error' } }
];


export default class Gc_oca_gbl_fileupload extends LightningElement {
    @api acceptedFormats = ['.pdf', '.png', '.jpg', '.jpeg', '.csv', '.xlsx', '.doc', '.txt', '.heic']; // 66479
    @api overwriteFileFormat = false; // 66479
    @api fileUploadLabel;
    @api section;
    @api files = [];
    @track fetchedFiles;
    fileUpload = false;
    @api recordId;
    @api ocaId;
    columns = columns;
    @track documentIdList = [];
    displayfiles = false;
    label = {
        GBL_FileUpload_FileTypes_Notice,
        GBL_FileUpload_SupportedFileTypes_Notice,
        //GBL_FileUpload_FileSize_Notice,
        GBL_FileUpload_FileName,
        GBL_FileUpload_Status,
        GBL_FileUpload_Actions,
        GBL_FileUpload_Success,
        GBL_FileUpload_Success_Message,
        GBL_FileUpload_Failed,
    };
    encryptedData;

    connectedCallback() {
        loadStyle(this, gc_oca_css + "/fileupload.css");
        this.callGetFileMethod();

    }


    handleUploadFinished(event) {
        this.fileUpload = true;
        // Get the list of uploaded files
        const uploadedFiles = event.detail.files;
        //console.log(`uploaded files: ${JSON.stringify(uploadedFiles)}`);
        this.files = this.files ? this.files.concat(uploadedFiles) : uploadedFiles;
        //console.log('check file param--'+JSON.stringify(event.detail.files));
        this.documentIdList = this.documentIdList.concat(uploadedFiles[0].documentId);
        let glb_uploadedFileNames = [];
        for (let file of uploadedFiles) {
            glb_uploadedFileNames.push(file.name);
        }

        let _args = {
            files: this.files,
            ocaId: this.recordId,
            documentIds: this.documentIdList,
        }
        let _currargs = {
            files: uploadedFiles,
            ocaId: this.recordId,
            documentIds: this.documentIdList,
        }

        const ocaFileUpload = {
            fileUploadString: JSON.stringify(_args),
            currentFileUpload: JSON.stringify(_currargs),
            uploadSection: this.section
        }
   console.log(' this.ocaFileUpload 93 :' +  ocaFileUpload );
        this.ocaFileUpload = btoa(JSON.stringify(ocaFileUpload));
         console.log(' this.ocaFileUpload 111:' +  JSON.stringify(ocaFileUpload) );
        console.log(' this.ocaFileUpload :' +  this.ocaFileUpload );

        getsignedEncryption({
            token: this.ocaFileUpload
        })
        .then((result) => {
            this.encryptedData = result; // Store the result in a variable
            uploadFileSfdc({ token: this.encryptedData })
            .then((data) => {
                //console.log(`~~~ Return ${data}`);
                if (data != "Success") {
                    this.callGetFileMethod();
                    this.handleError(data);
                    return;
                }
                this.callGetFileMethod();
                this.handleSuccess();
                this.displayfiles = true;

            }).catch(error => {
                this.callGetFileMethod();
                this.handleError(error);
            })
        })

        
    }

    handleSuccess(e) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: GBL_FileUpload_Success,
                message: GBL_FileUpload_Success_Message,
                variant: 'success'
            })

        );

    }

    handleError(error) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: GBL_FileUpload_Failed,
                message: error,
                variant: 'error'
            })
        );

    }

    /*
    get acceptedFormats() {

        return ['.pdf', '.png', '.jpg', '.jpeg', '.csv', '.xlsx', '.doc', '.txt', '.heic'];

    }*/

    callGetFileMethod() {
        //console.log('gbl file upload section name  --'+this.section );

        getFiles({ recordId: this.recordId, uploadSection: this.section })
            .then(result => {
                // console.log('gbl file upload result --'+JSON.stringify(result));
                this.files = result;
                if (this.files.length > 0)
                    this.displayfiles = true;
            })
            .catch(error => {
                //console.log('Error fetching files:', JSON.stringify(error));
            });
    }
    handleRowAction(event) {
        const action = event.detail.action;
        const docId = event.detail.row.contentVersionId;

        if (action.name === 'delete') {
            // delete the record
            deleteFile({ cvId: docId, ocaId: this.recordId })
                .then(() => {
                    // console.log('Record deleted successfully');                    
                    const updatedFiles = this.files.filter(file => file.contentVersionId !== docId);
                    this.files = updatedFiles;
                    if (this.files.length == 0)
                        this.displayfiles = false;
                })
                .catch(error => {
                    // console.error('Error deleting file:', error);
                });
        }
    }
    // US:82570 Added to make sure the AU DL File is uploaded
    @api
    validate() {
        if (!this.files || this.files.length === 0) {
            //console.log('this.files:' + this.files);
            return false;
        }
        //console.log('this.files in true:' + this.files);
        return true;
    }
}