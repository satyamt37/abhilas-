import { LightningElement, api, track, wire } from 'lwc';
import pageTitle from "@salesforce/label/c.GC_ClearanceLetterDocuments";
import paidInFullLetter from "@salesforce/label/c.GC_PaidInFullLetter";
import btnLabel from "@salesforce/label/c.GP_View_All";
import contractName from "@salesforce/label/c.GP_Contract";
import accountName from "@salesforce/label/c.GP_Account_Name";
import documentName from "@salesforce/label/c.GC_Document_Name";
import dateLastModified from "@salesforce/label/c.GC_Date_Last_Modified";
import documentCreatedDate from "@salesforce/label/c.GC_Document_Created_Date";
import getContractData from "@salesforce/apex/GC_ClearanceLetterController.getContract";
import { CurrentPageReference } from 'lightning/navigation';
import { loadStyle } from "lightning/platformResourceLoader"; 
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import getPathPrefix from "@salesforce/apex/GC_ClearanceLetterController.getPathPrefix";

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
  {
    label: dateLastModified,
    fieldName: "lastModifiedDate",
    type: "text",
    sortable: true,
    cellAttributes: {
      alignment: "center"
    }
  },
  {
    label: documentCreatedDate,
    fieldName: "createdDate",
    type: "text",
    sortable: true,
    cellAttributes: {
      alignment: "center"
    }
  }
]; 

export default class Gc_ClearanceLetter extends LightningElement {

    label = {
        pageTitle,
        btnLabel,
        contractName,
        accountName,
        paidInFullLetter
    };
    @track contractId;
    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
       if (currentPageReference) {
         
          this.recordId = currentPageReference.state?.contractId;
          this.getContractInfo();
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

    connectedCallback() {
        //this.recordId = this.contractId;
        loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");

        var date = new Date();
        //date.setDate(date.getDate() + -15);
        let shortMonth = date.toLocaleString('en-us', { month: 'short' }); /* Jun */ 
        let dated = date.getUTCDate();
        let year = date.getUTCFullYear();
        var dateFrom = this.label.paidInFullLetter;
        var dateCreated = shortMonth+" "+dated+", "+year;
        
        var statements = {
          statementDate: dateFrom,
          contractId: this.recordId, 
          lastModifiedDate: dateCreated,
          createdDate: dateCreated
        }

        this.Statementdata.push(statements);

        console.log('Statementdata: '+JSON.stringify(this.Statementdata));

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
          console.log("In GC_ClearanceLetterController Controller ");
          console.log(error);
          this.isSpinner=true;
        });

    }
    onClickRowAction(event){
      var pidf = event.detail.action.value;
              if(event.detail.action.value == 'pifPdfUrl'){
                var contractId = event.detail.row.contractId;
                console.log('row details: '+JSON.stringify(contractId));
                var pathPrefix;
                getPathPrefix()
                .then((result) => {
                    pathPrefix = result;
                    pathPrefix = pathPrefix.replace('/s','');
                    var pdfURL = encodeURI(pathPrefix + "/GC_ClearanceLetterPDF?contractId=" + contractId);
                    console.log('pdfURL '+pdfURL);
                    window.open(pdfURL);
                })
                .catch((error) => {
                    console.log("GC_ClearanceLetterController: getPathPrefix ");
                    console.log(error);
                });
              }

            }

}