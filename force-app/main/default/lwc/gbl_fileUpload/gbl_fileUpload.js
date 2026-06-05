import { LightningElement, api, track , wire} from 'lwc';
import uploadFileSfdc from '@salesforce/apex/GC_OCA_Global_FileUploadController.uploadFile';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
export default class Gbl_fileUpload extends LightningElement {
    @api acceptedFormats;
    @api fileUploadLabel;
    @track files = [];
    fileUpload =false;
    @api recordId;// = 'a2b7f0000017N9OAAU';
    @ track documentIdList = [];
    handleUploadFinished(event) {
           this.fileUpload = true;
        // Get the list of uploaded files
         const uploadedFiles = event.detail.files;
        this.files = this.files.concat(uploadedFiles);  
        this.documentIdList = this.documentIdList.concat(uploadedFiles[0].documentId);
        let glb_uploadedFileNames = [];
        for(let file of uploadedFiles){
            glb_uploadedFileNames.push(file.name);
        }
    
        let _args = {
            files: this.files,
            ocaId: this.recordId,
            documentIds: this.documentIdList,       
        }
        uploadFileSfdc({fileUploadString: JSON.stringify(_args)})
        .then((data)=>{

            this.handleSuccess();

        }).catch(error=>{

          this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                message: error?.body?.message,
                    variant: 'error',
                }),
            );
        })
    }

    handleSuccess(e) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
               message: 'File uploaded successfully',
             variant: 'success'
            })

        );

    }

    get acceptedFormats() {

        return ['.pdf', '.png','.jpg','.jpeg','.csv'];

    }
   
}