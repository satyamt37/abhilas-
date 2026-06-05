import { LightningElement,api,wire,track } from 'lwc';
import contractName from "@salesforce/label/c.GP_Contract";
import documentName from "@salesforce/label/c.GC_Document_Name";
import dateLastModified from "@salesforce/label/c.GC_Date_Last_Modified";
import documentCreatedDate from "@salesforce/label/c.GC_Document_Created_Date";
import getInitData from "@salesforce/apex/GC_DS_DocumentsController.getInitWrapper";
import { NavigationMixin  } from 'lightning/navigation';
import searchContractDocuments from "@salesforce/apex/GC_DS_DocumentsController.searchContractDocuments";
import getDocuments from "@salesforce/apex/GC_DS_DocumentsController.getContractDocument";
import { CurrentPageReference } from 'lightning/navigation';
import { loadStyle } from "lightning/platformResourceLoader"; 
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import { loadScript } from 'lightning/platformResourceLoader';
import downloadLibrary from '@salesforce/resourceUrl/downloadjs';
import contractNumberField from '@salesforce/schema/Contract_Document__c.Contract__r.Name';
import AccountNameField from '@salesforce/schema/Contract_Document__c.Contract__r.Account__r.Name';
import { getRecord, getFieldValue  } from 'lightning/uiRecordApi';
import {ShowToastEvent} from "lightning/platformShowToastEvent";
import searchFileError from "@salesforce/label/c.GC_DS_SearchFile_Error";
import getFileError from "@salesforce/label/c.GC_DS_GetFile_Error";

const documentColumns = [
    {
      label: documentName,
      fieldName: "fileName",
      sortable: true,
      type: "button",
      wrapText: false,
      initialWidth: 400,
      typeAttributes: {
          label: {
              fieldName: "fileName"
          },
       variant: 'base',
       disabled:false,
       value:'pifPdfUrl',
       class: 'btnPdfStmt',
       iconName: { fieldName: "dynamicIcon" },
      },
      cellAttributes: {
        iconPosition:'left',
        alignment: 'left',
       class: 'btnPdfStmt',
        
      }
  },
  {
    label: dateLastModified,
    fieldName: "updatedDateString",
    type: "text",
    sortable: true,
    initialWidth: 180,
    cellAttributes: {
      alignment: "center"
    }
  },
  {
    label: documentCreatedDate,
    fieldName: "createdDateString",
    type: "text",
    sortable: true,
    initialWidth: 180,
    cellAttributes: {
      alignment: "center"
    }
  }
]; 
export default class Gc_ds_documents extends NavigationMixin(LightningElement)  {
    label = {
        contractName,
        documentName,
        dateLastModified,
        documentCreatedDate,
        searchFileError,
        getFileError
    }
    @api recordId;
    @track contractNumber;
    @track accountName;
    @track isMobile = false;
    @wire(CurrentPageReference)
    getPageReferenceParameters(currentPageReference) {
        var urlStateParameters = currentPageReference;
        this.recordId = urlStateParameters.attributes.recordId || null;
    }

    @wire(getRecord, {
        recordId: '$recordId',
        fields: [contractNumberField, AccountNameField]
    })
    wiredRecord({ error, data }) {
        if (data) {
            this.contractNumber = getFieldValue(data, contractNumberField);
            this.accountName = getFieldValue(data, AccountNameField);
        }
    }
    @track documentColumnsList = documentColumns;
    @track documentsList = [];
    @track country;
    @track isSearch = false;
    @track isPageSizeVisible = false;
    @track hasDocuments = false;
    @track isLoading = true;
    connectedCallback() {
        this.checkMobile();
        loadStyle(this, gC_Ca_Css);
        loadScript(this, downloadLibrary).then(() => {
            getInitData({ recordId: this.recordId }).then((result) => {
                this.country = result.countryName;
                this.contractNumber = result.contractName;
                this.searchDocuments();
                this.isLoading = false;
            }).catch(error => {
                console.error('Error fetching initial data:', error);
            });
        }).catch(error => {
            console.error('Error loading download library:', error);
            this.isLoading = false;
        });
        
    }
    searchDocuments(){
         searchContractDocuments({ contractName: this.contractNumber, country: this.country })
        .then((result) => {
            this.documentsList = result.data.documents.slice();
            this.hasDocuments = this.documentsList.length > 0;
            this.isLoading = false;
        })
        .catch((error) => {
            console.error('Error fetching contract data:', error);
            this.showToast('Error', this.label.searchFileError, 'error');
            this.isLoading = false;
        });
    }
    getInitData(){
        getInitData({ contractName: this.contractNumber } )
        .then((result) => {
            this.country = result.countryName;
            return result;
        })
        .catch((error) => {
            console.error('Error fetching initial data:', error);
            this.isLoading = false;
        });
    }
    handleRowAction(event){
        this.isLoading = true;
        const row = event.detail.row;
        const documentId = row.documentId;
        const fileName = row.fileName;
        const fileType = row.fileType;
        getDocuments({ fileName: fileName, documentId: documentId, country: this.country, contractNumber: this.contractNumber })
        .then((result) => {
            console.log('Document URL: ', result);
            const resultObject = JSON.parse(result);
            if(this.isMobile){
                this.isLoading = false;
                window.open("data:application/"+ fileType+";base64," + resultObject.pdfBytes, '_self');
            }else{
                var base64String = resultObject.pdfBytes; 
                var byteCharacters = atob(base64String);
                var byteNumbers = new Array(byteCharacters.length);
                for (var i = 0; i < byteCharacters.length; i++) {
                    byteNumbers[i] = byteCharacters.charCodeAt(i);
                }
                var byteArray = new Uint8Array(byteNumbers);
                var blob = new Blob([byteArray], {type: 'application/' + fileType});                   
                var fileURL = window.URL.createObjectURL(blob);
                this.isLoading = false;
                window.open(fileURL, '_blank');
            }
        })
        .catch((error) => {
            console.error('Error fetching document URL:', error);
            this.showToast('Error', this.label.getFileError, 'error');
            this.isLoading = false;
        });
    }
    checkMobile() {
        if(window.innerWidth <= 768) {
            this.isMobile = true;
        } else {
            this.isMobile = false;
        }
    }
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}