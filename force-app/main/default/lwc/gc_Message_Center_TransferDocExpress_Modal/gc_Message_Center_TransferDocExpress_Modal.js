import { LightningElement,track,api,wire } from 'lwc';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { CloseActionScreenEvent } from 'lightning/actions';
import GC_Transfer_to_DocExpress  from "@salesforce/label/c.GC_Transfer_to_DocExpress"; 
import GC_Close from "@salesforce/label/c.GC_Close"; 
import GC_CA_Type from "@salesforce/label/c.GC_CA_Type";
import GC_Size from "@salesforce/label/c.GC_Size";
import GC_Title from "@salesforce/label/c.GC_Title";
import GC_NoFilesToTransfer from "@salesforce/label/c.GC_NoFilesToTransfer";
import GC_DocExpressDisclaimer from "@salesforce/label/c.GC_DocExpressDisclaimer";

// Apex Methods 
import getFiles from "@salesforce/apex/GC_TransferDocExpressController.getFilesToUpload";
import sendFile from "@salesforce/apex/GC_TransferDocExpressController.sendFileToDocExpress";
import sendAllFiles from "@salesforce/apex/GC_TransferDocExpressController.sendAllFilesToDocExpress";
import updateFileTransferStatus from "@salesforce/apex/GC_TransferDocExpressController.updateFileTransferStatus";

import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
import getTimeOutDuration from "@salesforce/apex/GC_TransferDocExpressController.getTimeOutDurationForDocExpress";

const columns = [
    { label: GC_Title, fieldName: 'title', type: 'text' },
    { label: GC_CA_Type, fieldName: 'extension', type: 'text' },
    { label: GC_Size, fieldName: 'size', type: 'text' },
    {
        label: 'Action',
        type: 'button',
        typeAttributes: {
            iconName: 'utility:send',
            label: 'Send',
            name: 'send',
            variant: 'neutral',
            title: 'Send Document',
            disabled:{ fieldName: 'SendDocumentDisabled' }
            
        }
    }
];
export default class Gc_Message_Center_TransferDocExpress_Modal extends LightningElement {
    columns = columns;
    @api recordId;
    fileData;
    isLoading = false;
    noFilestoTransfer = false;
    timeout=5000; // default timeout duration
    label = {
        GC_Transfer_to_DocExpress,
        GC_Close,
        GC_CA_Type,
        GC_Size,
        GC_Title,
        GC_NoFilesToTransfer,
        GC_DocExpressDisclaimer
    }

    connectedCallback() {
        setTimeout(() => {
            getFiles({ fileId: this.recordId })
                .then((result) => {
                    this.fileData = result;
                    this.fileData = this.fileData.map((file) => ({ ...file, SendDocumentDisabled: file.sentToDocExpress }));
                    // if no files are returned, set noFilestoTransfer to true 
                    if (this.fileData.length === 0) {
                        this.noFilestoTransfer = true;
                    }
                    return getTimeOutDuration();
                })
                .then((timeoutResult) => {
                    this.timeout = timeoutResult;
                })
                .catch((error) => {
                    console.log("error", error);
                });
        }, 1);
    }


    handleRowAction(event) {
        const recId = event.detail.row.Id;

        const fileUpload = {
            secureMessageId: this.recordId,
            cvId: recId,
            existingFilesList: JSON.stringify(this.fileData)
        }
        this.isLoading = true;

        this.fileUpload = btoa(JSON.stringify(fileUpload));

        getsignedEncryption({
            token: this.fileUpload
        })
        .then((result) => {
            this.encryptedData = result; 
            sendFile({ token: this.encryptedData })
                .then((result) => {
                    this.fileData = result;
                    this.isLoading = false;
                    this.showToast("File Uploaded Successfully ", "", "success");
                    return getFiles({ fileId: this.recordId });
                }).then((updatedFiles) => {
                   
                    this.fileData = updatedFiles.map(file => ({
                        ...file,
                        SendDocumentDisabled: file.sentToDocExpress
                    }));
                   
                    if (updatedFiles.length === 0) {
                        updateFileTransferStatus({ messageId: this.recordId })
                            .then(() => {
                                console.log('File transfer status updated successfully');
                            })
                            .catch(error => {
                                console.error('Failed to update transfer status:', error);
                            });
                    }
                })
                .catch((error) => {
                    this.isLoading = false;
                    this.showToast("Something went wrong", "", "error");
                });
        })
    }
    
    handleCancel(){
    this.isLoading = false;

    // Close the modal
    this.dispatchEvent(new CloseActionScreenEvent());

 // Force page refresh
    eval("$A.get('e.force:refreshView').fire();");
    }

    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(evt);
    }

    handleSendAllFiles() {
        if (!this.fileData || this.fileData.length === 0) {
            this.showToast("No files to send", "", "warning");
            return;
        }
    
        this.isLoading = true;
    
        // create payload for all files
        const fileUploads = this.fileData.map(file => ({
            secureMessageId: this.recordId,
            cvId: file.Id,
            existingFilesList: JSON.stringify(this.fileData)
        }));
    
        // Send each file 
        Promise.all(
            fileUploads.map(fileUpload => {
                const encodedFileUpload = btoa(JSON.stringify(fileUpload));
                return getsignedEncryption({ token: encodedFileUpload })
                    .then(result => {
                        const encryptedData = result;
                        return sendAllFiles({ token: encryptedData });
                    });
            })
        ).then(results => {
                // wait for 3 seconds before calling the getFiles method
                return new Promise(resolve => {
                    setTimeout(() => {
                        resolve();
                    }, this.timeout);
                });
            }).then(() => {
                // Call getFiles to refresh the file list
                return getFiles({ fileId: this.recordId });
               
            }).then(updatedFiles => {  this.fileData = updatedFiles.map(file => ({
                ...file,
                SendDocumentDisabled: file.sentToDocExpress
            }));
            
            this.isLoading = false; // hide spinner
           // if updatedFiles is empty means all files were sent
           
            if (updatedFiles.length === 0) {
                this.showToast("All files uploaded successfully", "", "success");
                updateFileTransferStatus({ messageId: this.recordId })
                    .then(() => {
                        console.log('File transfer status updated successfully');
                    })
                    .catch(error => {
                        console.error('Failed to update transfer status:', error);
                    });
            } else {
                this.showToast("Some files were not uploaded", "", "warning");
                this.noFilestoTransfer = false;
            }
          
        }).catch(error => {
            console.error("Error uploading files: ", error);
            this.showToast("Something went wrong while uploading files", "", "error");
            this.isLoading = false; // hide spinner
        });
    }
}