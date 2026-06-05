import { LightningElement, api, track, wire } from 'lwc';
import pageTitle from "@salesforce/label/c.GC_StatementOfAccount";
import btnLabel from "@salesforce/label/c.GP_View_All";
import contractName from "@salesforce/label/c.GP_Contract";
import accountName from "@salesforce/label/c.GP_Account_Name";
import getContractData from "@salesforce/apex/GC_StatementOfAccountController.getContract";
import getPathPrefix from "@salesforce/apex/GC_StatementOfAccountController.getPathPrefix";
import getStatementOfAccountPDF from '@salesforce/apex/GC_StatementOfAccountController.getStatementOfAccountPDF';
import getGtmInfo from "@salesforce/apex/GC_StatementOfAccountController.getGtmInfo";
import { CurrentPageReference } from 'lightning/navigation';
import { loadStyle } from "lightning/platformResourceLoader";
import { loadScript } from 'lightning/platformResourceLoader'; 
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import downloadjs from '@salesforce/resourceUrl/downloadjs';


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
       value:'accountStatementPdfUrl',
       class: 'btnPdfStmt',
       iconName: 'doctype:pdf',
      },
      cellAttributes: {
        iconPosition:'left',
        alignment: 'left'
      }
  }
]; 

export default class Gc_StatementOfAccount extends LightningElement {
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
    accName;
    accNumber;
    @track isSpinner = false;
    totalpages = [1];
    isMobile = false;

    connectedCallback() {
        //this.recordId = this.contractId;
        loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
        //  Using downloadjs    
        loadScript(this, downloadjs)
        .then(() => {
            console.log('Successfully loaded downloadjs');
        })
        .catch(error => {
            // eslint-disable-next-line no-console
            console.error({
            message: 'Error occured when loading downloadjs',
            error
            });
        });

        this.isMobile = /Android|webOS|iPhone|iPad|iPod|BlackBerry|IEMobile|Opera Mini/i.test(navigator.userAgent);

        var date = new Date();
        //date.setDate(date.getDate() + -15);
        let shortMonth = date.getUTCMonth() + 1; 
        let dated = date.getUTCDate();
        let year = date.getUTCFullYear();
        var dateFrom = this.label.pageTitle+" "+dated+"/"+shortMonth+"/"+year;

        var statements = {
          statementDate: dateFrom,
          contractId: this.recordId 
        }
        this.Statementdata.push(statements);
        console.log('Statementdata: '+JSON.stringify(this.Statementdata));
        getGtmInfo({ contractId: this.recordId })
        .then((result) => {
          if (result.isDealer){
                document.dispatchEvent(new CustomEvent
                                    ("fireDealerDetails", 
                                        { "detail" : 
                                            { event: "dealerDetails", 
                                                templateName: 'MCF_StatmentOfAccount_Dealer', 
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
                                                templateName: 'MCF_StatmentOfAccount', 
                                                customerID: result.customerID, 
                                                companyName: result.companyName
                                            },
                                            bubbles: true, 
                                            composed: true
                                        } 
                                    )
                                );
            }
        })
        .catch((error) => {
          console.log("In GTM Error");
          console.log(error);
          this.isSpinner=true;
        });
    }

    getContractInfo(){
        getContractData({ contractId: this.recordId })
        .then((result) => {
          if (result != undefined && result != null && result != 0) {
            this.accName = result.Name;
            this.accNumber = result.Account__r.Name;
          }
          this.isSpinner=true;
        })
        .catch((error) => {
          console.log("In GC_StatementOfAccountController Controller ");
          console.log(error);
          this.isSpinner=true;
        });
    }
    onClickRowAction(event){
        if(event.detail.action.value == 'accountStatementPdfUrl'){
            if(this.isMobile){
                this.isSpinner = false;
                getStatementOfAccountPDF({ contractId: this.recordId })
                .then((result) => {
                    this.isSpinner = true;
                    window.open("data:application/pdf;base64," + result, '_self');
                })
                .catch((error) => {
                    this.isSpinner = true;
                    alert('Service is currently unavailable. Please try again later.');
                });
            }else{  
                this.isSpinner = false;
                getStatementOfAccountPDF({ contractId: this.recordId })
                .then((result) => {
                    this.isSpinner = true;
                    download("data:application/pdf;base64," + result, "StatementOfAccount.pdf", "application/pdf");

                })
                .catch((error) => {
                    this.isSpinner = true;
                    alert('Service is currently unavailable. Please try again later.');
                });
            }
        }
    }
}