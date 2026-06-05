import { LightningElement, api, track, wire } from 'lwc';
import pageTitle from "@salesforce/label/c.GC_CustomerStatement";
import btnLabel from "@salesforce/label/c.GP_View_All";
import getContractData from "@salesforce/apex/GC_CustomerStatementController.getContract";
//import getCustomerStatementData from "@salesforce/apex/GC_CustomerStatementController.getCustomerStatement";
import getPathPrefix from "@salesforce/apex/GC_CustomerStatementController.getPathPrefix";
import contractName from "@salesforce/label/c.GP_Contract";
import accountName from "@salesforce/label/c.GP_Account_Name";
import { CurrentPageReference } from 'lightning/navigation';
import { loadStyle } from "lightning/platformResourceLoader"; 
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

const statementColumns = [
    {
      label: pageTitle,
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
       value:'customerStatementPdfUrl',
       class: 'btnPdfStmt',
       iconName: 'doctype:pdf',
      },
      cellAttributes: {
        iconPosition:'left',
        alignment: 'left'
      }
  }
]; 

export default class Gc_customerStatement extends LightningElement {
    label = {
        pageTitle,
        btnLabel,
        contractName,
        accountName
    };
    @track contractId;

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
       if (currentPageReference) {
          this.recordId = currentPageReference.state?.contractId;
          console.log("recordId id" , this.recordId);
          this.getContractInfo();
          //this.getCustomerStatementInfo();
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
    accName;
    accNumber;
    @track isSpinner = false;
    totalpages = [1];

    connectedCallback() {
        //this.recordId = this.contractId;
        loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");

        var date = new Date();
        date.setDate(date.getDate() + -15);
        let shortMonth = date.toLocaleString('en-us', { month: 'short' }); /* Jun */
        let dated = date.getUTCDate();
        let year = date.getUTCFullYear();
        var dateFrom = shortMonth+", "+dated+" "+year;

        var statements = {
          statementDate: dateFrom,
          contractId: this.recordId 
        }
        this.Statementdata.push(statements);
        console.log('Statementdata: '+JSON.stringify(this.Statementdata));
    }

    getContractInfo(){
      getContractData({ contractId: this.recordId })
      .then((result) => {
        //console.log("Result retruned from controller is" + JSON.stringify(result));
        if (result != undefined && result != null && result != 0) {
          this.accName = result.Name;
          this.accNumber = result.Account__r.Name;
        }
        this.isSpinner=true;
      })
      .catch((error) => {
        console.log("In GC_CustomerStatementController Controller ");
        console.log(error);
        this.isSpinner=true;
      });
    }

    onClickRowAction(event){
      if(event.detail.action.value == 'customerStatementPdfUrl'){
        var contractId = event.detail.row.contractId;
        console.log('row details: '+JSON.stringify(contractId));
        var pathPrefix;
        getPathPrefix()
        .then((result) => {
            pathPrefix = result;
            pathPrefix = pathPrefix.replace('/s','');
            var pdfURL = encodeURI(pathPrefix + "/GC_CustomerStatementPDF?contractId=" + contractId);
            window.open(pdfURL);
        })
        .catch((error) => {
            console.log("In GC_CustomerStatementController Controller: getPathPrefix ");
            console.log(error);
        });

      }

    }

}