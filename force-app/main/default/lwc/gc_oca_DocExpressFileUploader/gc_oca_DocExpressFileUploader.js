import { LightningElement, api, wire, track } from "lwc";
import getFiles from "@salesforce/apex/GC_OCA_Global_FileUploadController.getFilesToUpload";
import sendFile from "@salesforce/apex/GC_OCA_Global_FileUploadController.sendFileToDocExpress";
import { CloseActionScreenEvent } from "lightning/actions";
import { getRecord } from "lightning/uiRecordApi";
import OCA_Locale from '@salesforce/schema/Online_Credit_Application__c.OCA_Locale__c';
import { refreshApex } from "@salesforce/apex";
import GC_OCA_MX_DocFolder from '@salesforce/label/c.GC_OCA_MX_DocFolder';
import GC_OCA_MX_DocType from '@salesforce/label/c.GC_OCA_MX_DocType';
import { ShowToastEvent } from "lightning/platformShowToastEvent";

import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";

const columns = [
    { label: "Title", fieldName: "title" },
    { label: "Type", fieldName: "extension" },
    { label: "Size", fieldName: "size" },
    {
        type: "button",
        typeAttributes:
        {
            iconName: "utility:send",
            label: "Send",
            name: "SendFile",
            title: "Send File",
            disabled: { fieldName: "sentToDocExpress" }
        },
        cellAttributes: { alignment: "center" }
    }
];


export default class Gc_oca_DocExpressFileUploader extends LightningElement {
    @api recordId;
    filesData = [];
    columns = columns;
    isSending = false;
    isMX = false;
    cols;
    error;
    encryptedData;

    @wire(getRecord, { recordId: "$recordId", fields: [OCA_Locale] })
    ocaRec({ error, data }) {
        if (data) {
            if (data.fields.OCA_Locale__c.value) {
                if (data.fields.OCA_Locale__c.value.includes("_")) {
                    let localesplit = data.fields.OCA_Locale__c.value.split("_");
                    let locale = localesplit[1].toUpperCase();
                    if (locale == 'MX') {
                        this.columnsMX();
                        this.isMX = true;
                    }
                    else {
                        this.cols = columns;
                    }


                }
            }
            else {
                this.cols = columns;
            }
        } else if (error) {
            this.error = error;
        }
    }

    columnsMX() {
        //console.log(` type of ${typeof(GC_OCA_MX_DocFolder)} ~~~ ${GC_OCA_MX_DocFolder}`);
        let DocumentFolders = JSON.parse(GC_OCA_MX_DocFolder);
        let DocumentTypes = JSON.parse(GC_OCA_MX_DocType);
        let mxCols = [
            { label: "Title", fieldName: "title", type: "text" },
            { label: "Type", fieldName: "extension", type: "text" },
            { label: "Size", fieldName: "size", type: "text" },
            {
                label: "Document Folder", type: "pickListType",
                typeAttributes: {
                    options: DocumentFolders, context: { fieldName: "Id" }, typeName: "documentFolder", placeholder: "Select"
                }
            },
            {
                label: "Document Type", type: "pickListType",
                typeAttributes: {
                    options: DocumentTypes, context: { fieldName: "Id" }, typeName: "documentType", placeholder: "Select"
                }
            },
            {
                type: "button",
                typeAttributes:
                {
                    iconName: "utility:send",
                    label: "Send",
                    name: "SendFile",
                    title: "Send File",
                    disabled: { fieldName: "sentToDocExpress" }
                },
                cellAttributes: { alignment: "center" }
            }
        ];
        this.cols = mxCols;

    }


    connectedCallback() {
        setTimeout(() => {
            getFiles({ ocaId: this.recordId }).then((result) => {
                this.filesData = result;
            }).catch((error) => {
                //console.log("error");
            });
        }, 5);
    }
    picklistchanged(event) {
        //console.log(`~~~ picklist changed value change doc folder ${JSON.stringify(event.detail.data)}`);

        //console.log(`~~~ before document folder ${JSON.stringify(this.filesData)}`);
        for (const file of this.filesData) {
            if (file.Id == event.detail.data.context) {
                file[event.detail.data.typeName] = event.detail.data.value;
            }
        }
        //console.log(`~~~ after document folder ${JSON.stringify(this.filesData)}`);
    }


    handleRowAction(event) {
        this.isSending = true;
        const recId = event.detail.row.Id;
        if (this.isMX) {
            for (const file of this.filesData) {
                if (file.Id == recId && !file.documentType) {
                    this.showToast("Please Select Document Type", "", "error");
                    this.isSending = false;
                    return;
                }
            }
        }

        const ocaFileUpload = {
            ocaId: this.recordId,
            cvId: recId,
            existingFilesList: JSON.stringify(this.filesData)
        }

        this.ocaFileUpload = btoa(JSON.stringify(ocaFileUpload));

        getsignedEncryption({
            token: this.ocaFileUpload
        })
        .then((result) => {
            this.encryptedData = result; // Store the result in a variable
            sendFile({ token: this.encryptedData })
                .then((result) => {
                    this.isSending = false;
                    this.filesData = result;
                }).catch((error) => {
                    this.isSending = false;
                });
        })

    }

    closeAction() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(evt);
    }
}