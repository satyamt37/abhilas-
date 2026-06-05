import { LightningElement, api, track, wire } from 'lwc';
import pageTitle from "@salesforce/label/c.GC_PaidInFull";
import paidInFullLetter from "@salesforce/label/c.GC_PaidInFullLetter";
import btnLabel from "@salesforce/label/c.GP_View_All";
import contractName from "@salesforce/label/c.GP_Contract";
import accountName from "@salesforce/label/c.GP_Account_Name";
import documentName from "@salesforce/label/c.GC_Document_Name";
import errorMessage from "@salesforce/label/c.GC_PaymentInFullErrorMessage";
import getContractData from "@salesforce/apex/GC_PaymentInFullController.getContract";
import { CurrentPageReference } from 'lightning/navigation';
import { loadStyle } from "lightning/platformResourceLoader"; 
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import getPathPrefix from "@salesforce/apex/GC_PaymentInFullController.getPathPrefix";
import getPDF from "@salesforce/apex/GC_PaymentInFullController.getPDF";
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getFormFactor from '@salesforce/apex/GC_PaymentInFullController.getFormFactor';
import GC_Androidpdfmessage from "@salesforce/label/c.GC_Androidpdfmessage";

const statementColumns = [
    {
      label: documentName,
      fieldName: 'statementDate',
      sortable: true,
      type: "button",
      wrapText: true,
      typeAttributes: {
          label: {
              fieldName: "statementDate"
          },
       variant: 'base',
       disabled:false,
       value:'pifPdfUrl',
       class: 'btnPdfStmt',
       iconName: 'doctype:pdf',
      },
      cellAttributes: {
        iconPosition:'left',
        alignment: 'left'
      }
  },
]; 

export default class Gc_PaymentInFull extends NavigationMixin(LightningElement) {
    label = {
        pageTitle,
        btnLabel,
        contractName,
        accountName,
        paidInFullLetter,
        GC_Androidpdfmessage
    };
    @track contractId;
    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
       if (currentPageReference) {
         
          this.recordId = currentPageReference.state?.contractId;
          this.getContractInfo();
       }
    }
    deviceType;
     @wire(getFormFactor)
     wiredFormFactor({ error, data }) {
         if (data) {
             this.deviceType = data.includes('Theme4t') ? 'PHONE' : 'DESKTOP';
         } else if (error) {
             console.error(error);
             this.deviceType = 'Unknown';
         }
     }
    @api contractListUrl = "gc-contracts";
    @api loadSpinners = false;
    loadSpinners = true;
    @api Statementdata = [];
    @api statementColumnsList = statementColumns;
    @api isSearch = false;
    @api isPageSizeVisible = false;
    @track recordId;
    @track contractName;
    accName;
    accNumber;
    @track isSpinner = false;
    totalpages = [1];


    isAndroid = false;
    connectedCallback() {
        //this.recordId = this.contractId;
        loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
		this.detectDevice();
        var date = new Date();
        //date.setDate(date.getDate() + -15);
        let shortMonth = date.toLocaleString('en-us', { month: 'short' }); /* Jun */ 
        let dated = date.getUTCDate();
        let year = date.getUTCFullYear();
        
        let dateFrom = this.label.paidInFullLetter;
        if(this.isAndroid == true){
          dateFrom = this.label.paidInFullLetter + ' ' + this.label.GC_Androidpdfmessage;
        }
        
        var statements = {
          statementDate: dateFrom,
          contractId: this.recordId, 
          
        }
        this.Statementdata.push(statements);


    }

    detectDevice() {
      const userAgent = navigator.userAgent || window.opera; 
      this.isAndroid = /android/i.test(userAgent); //Detect Android device
    }

    getContractInfo(){
        getContractData({ contractId: this.recordId })
        .then((result) => {
          if (result != undefined && result != null && result != 0) {
            this.accName = result.Name;
            this.accNumber = result.Account__r.Name;
            this.contractName=result.Name;
          }
          this.isSpinner=true;
        })
        .catch((error) => {
          
          this.isSpinner=true;
        });

    }
    onClickRowAction(event){
      try{
        if(event.detail.action.value == 'pifPdfUrl'){
        var contractId = event.detail.row.contractId;
        
        getPDF({contractid: this.accName})
        // getPDF({contractid: '001-70045986'})
        .then((result) => {
         
          if(result != 'No Document Found') {
            if(this.deviceType == 'DESKTOP'){
              this[NavigationMixin.GenerateUrl]({
                  type: "standard__recordPage",
              }).then(url => {
                  window.open(result, "_blank");
              });
            }else if(this.deviceType == 'PHONE'){
              this[NavigationMixin.GenerateUrl]({
                  type: "standard__recordPage",
              }).then(url => {
                  window.open(result, "_parent");
              });
            }
          } else {
            const evt = new ShowToastEvent({
                title: '',
                message: errorMessage,
                variant: 'error',
            });
            this.dispatchEvent(evt);
          }
        })
        .catch((error) => {
            
        });
      }
      } catch(error) {
        
      }
    }

}