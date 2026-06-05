import { LightningElement,track,api,wire } from 'lwc';
import statementsBilPageTitle from "@salesforce/label/c.GC_CA_StatementsBill";
import { getRecord} from 'lightning/uiRecordApi';
import btnLabel from "@salesforce/label/c.GC_CA_AllCard";
import statements_Ending_On from "@salesforce/label/c.GC_CA_Statements_Ending_On";
import invoiceBillCopiesPageTitle from "@salesforce/label/c.GC_CA_Invoice"; 
import invoiceDate from "@salesforce/label/c.GC_CA_InvoiceDate";    
import getAccountAndStatementsBillData from "@salesforce/apex/GC_CA_StatementBillController.getAccountAndStatementsBillData";
import getCountryDetails from "@salesforce/apex/GC_CA_StatementBillController.getCountryDetails";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import start_date from "@salesforce/label/c.GC_CA_StartDate";
import end_date from "@salesforce/label/c.GC_CA_EndDate";
import reset from "@salesforce/label/c.GC_CA_Reset";
import apply_filter from "@salesforce/label/c.GC_CA_ApplyFilter";
import userCountry from '@salesforce/schema/User.Portal_Country__c';
import please_choose_date_range from "@salesforce/label/c.GC_CA_PleaseChooseDateRangeForDateFiltering";
import StartDate_EndDate_validation_message from "@salesforce/label/c.GC_CA_ErrorMessageForStartAndEndDateValidation";
import StartDate_EndDate_blank_value_validation_message from "@salesforce/label/c.GC_CA_PleaseEnterBothStartDateAndEndDate";
import statementBillContactUs from "@salesforce/label/c.GC_CA_Statement_Bill_Contact_Us";
import reviewThe from "@salesforce/label/c.GC_CA_Review_The";
import newStatementGuide from "@salesforce/label/c.GC_CA_New_Statement_Guide";
import pdfIcon from "@salesforce/resourceUrl/RD_PDFNewicon";
import Id from '@salesforce/user/Id';
import pdfStatementLink from "@salesforce/label/c.CC_PDF_StatementLink";
import isThisOCAOfRetailType from '@salesforce/apex/GC_OCA_ApplicantInformationController.isThisOCAOfRetailType';
//58569
import isFisvService from "@salesforce/apex/GC_CA_Web_FISV_GetStatements.isFisvService";
import getDWHFisvAccountStatementsList from "@salesforce/apex/GC_CA_Web_FISV_GetStatements.getDWHFisvAccountStatementsList";
import statementDateFormat from "@salesforce/label/c.GC_CA_Fiserv_Cat_Card_Customer_View_StatementDate_Format";
//71166
import getDWHFisvAccountStatementPDFLetter from "@salesforce/apex/GC_CA_Web_FISV_GetStatements.getDWHFisvAccountStatementPDFLetter";

const statementsColumns = [
    {
      label: statements_Ending_On,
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
       value:'statementPdfUrl',
       class: 'btnPdfStmt',
       iconName: 'doctype:pdf'
      },
      cellAttributes: {
        iconPosition:'left',
        alignment: 'left',
      }
  }
  ];
    const invoiceColumns = [
   
          {
            label: invoiceDate,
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
             value:'statementPdfUrl',
             class: 'btnPdfStmt',
             iconName: 'doctype:pdf',
            },
            cellAttributes: {
              iconPosition:'left',
              alignment: 'left'
            }
        }
      ];

//58569
const fisvStatementsColumns = [
  {
    label: statements_Ending_On,
    fieldName: 'fisvStatementDate',
    sortable: true,
    type: "button",
    wrapText: true,
    typeAttributes: {
        label: {
            fieldName: "fisvStatementDate"
        },
      variant: 'base',
      disabled:false,
      value:'fisvStatementDate',
      class: 'btnPdfStmt',
      iconName: 'doctype:pdf'
    },
    cellAttributes: {
      iconPosition:'left',
      alignment: 'left',
    }
  }
];
const fisvInvoiceColumns = [
  {
    label: invoiceDate,
    fieldName: 'fisvStatementDate',
    sortable: true,
    type: "button",
    wrapText: true,
    typeAttributes: {
        label: {
            fieldName: "fisvStatementDate"
        },
      variant: 'base',
      disabled:false,
      value:'fisvStatementDate',
      class: 'btnPdfStmt',
      iconName: 'doctype:pdf',
    },
    cellAttributes: {
      iconPosition:'left',
      alignment: 'left'
    }
  }
];
export default class Gc_CA_StatementBill extends LightningElement {
    label = {
      invoiceBillCopiesPageTitle,
        btnLabel,
        statementsBilPageTitle,
        start_date,
        end_date,
        reset,
        apply_filter,
        please_choose_date_range,
        statementBillContactUs,
        reviewThe,
        newStatementGuide,
        pdfStatementLink
    }
    imageIcon = {
      pdfIcon,
    }
    @track isSearch=false;
    @api loadSpinners = false;
    loadSpinners = true;
    @track accName;
    @track accNumber;
    @track accountId;
    @api catCardListUrl = "gc-ca-list-cca";
    @api columnsList;
    @api invoicecolumnsList=invoiceColumns;
    @api statementscolumnsList=statementsColumns;
    @api Statementdata=[];
    @track isInvoice=false;
    @track isDataLoad=false;
    @track isMX = false;
    startDate;
    endDate;
    startDateTemp;
    endDateTemp;
    isSpinner=false;
    isFilter=true;
    hrefLink;
    userCountryValue;
    showStatementPdf = false;
    showPaperlessBilling = false;
    //58569
    isFiserv = false;

    @wire(getRecord, { recordId: Id, fields: [userCountry]})
    userDetails({error, data}) {
        if (data) {
            
            this.userCountryValue = data.fields.Portal_Country__c.value;
            this.getCountryDetails();
        } else if (error) {
            this.error = error ;
        }
    }

    connectedCallback(){
      loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
      this.hrefLink= '../sfc/servlet.shepherd/document/download/'+pdfStatementLink+'?operationContext=S1';
      //openTab.onload = function() { this.document.title = "Title"; }

    /*START Set Default Date Range  */
    //Start Date
    var startDate= new Date();
    startDate.setDate(startDate.getDate() - 60);
    var dd = String(startDate.getDate()).padStart(2, '0');
    var mm = String(startDate.getMonth() + 1).padStart(2, '0');
    var yyyy = startDate.getFullYear();
    //2020-12-02
    startDate = yyyy+"-"+mm+"-" + dd ;
    this.startDate=startDate;
    this.startDateTemp=startDate;

    ///end date
    var today = new Date();
    var dd = String(today.getDate()).padStart(2, '0');
    var mm = String(today.getMonth() + 1).padStart(2, '0');
    var yyyy = today.getFullYear();
    //2020-12-02
    today = yyyy+"-"+mm+"-" + dd ;
    this.endDate=today;
    this.endDateTemp=today;
    /*END Set Default Date Range  */
      
        this.parameters = this.getQueryParameters();
        if(this.parameters) {
          if(this.parameters.id) {
            this.accountId = this.parameters.id;
          } 
        }
        if (this.parameters.accNo) {
            this.accNumber = this.parameters.accNo;
          }
          if (this.accountId != undefined) {
            //58569 Get Statements based on API Service Type
            isFisvService().then(result => {
              this.isFiserv = result;
              if(this.isFiserv) {
                this.invoicecolumnsList = fisvInvoiceColumns;
                this.statementscolumnsList = fisvStatementsColumns;
              }
              this.fetchStatementsList();
            }).catch(error => {
                this.error = error;
                this.isSpinner = true;
            });
          }
          //this.isSpinner=true;
    }

    getCountryDetails(){
      //console.log('user country:: '+this.userCountryValue);
      getCountryDetails({countryName: this.userCountryValue})
        .then((result) => {
          if(result.Show_Statement_PDF__c === true){
            this.showStatementPdf = true;
          }

          if(result.Show_Paperless_Billing_Enrollment__c === true){
            this.showPaperlessBilling = true;
          }
          //console.log('showPaperlessBilling: '+this.showPaperlessBilling);
        })
        .catch((error) => {
            this.error = error;
            //console.log('ErrorpdfStatement:: '+this.showStatementPdf);
        });
      }

    getAccAndStatementData(){
      var mapDetails = {
        startDate: this.startDate,
        endDate: this.endDate
      };
      

      var paramStr = JSON.stringify(mapDetails);
        getAccountAndStatementsBillData({ accId: this.accountId , filterDates:paramStr})
        .then((result) => {
          //console.log('>> '+ JSON.stringify(result));
            if (result != undefined && result != null) {
                this.accName = result.accList[0].Name;
                var isInvoiceBill=result.isInvoice;
                this.isInvoice=isInvoiceBill;
                var stmtData=result.statementsResp;
                
                if (!stmtData.isSuccess) {
                    this.showErrorToast(stmtData.message);
                    this.isDataLoad=true;
                  } else {
                if(stmtData != undefined && stmtData != null){
                   var stmtDataRecord=stmtData.resp.statements.monthlyStatements;
                  
                  var filterStmtDataRecord=[];  
                  var startDate=new Date(this.startDate);
                  var endDate=new Date(this.endDate);

                  // new code
                  for(var j=0;stmtDataRecord.length>j;j++ ){
                    var key = "CardNumber";
                    stmtDataRecord[j][key] = result.accList[0].CCAN__c;
                    let inputDate = stmtDataRecord[j].statementDate;
                    let[yearInput,monthInput,dayInput] = inputDate.split('-').map(Number);
                   let date = new Date(Date.UTC(yearInput,monthInput-1,dayInput)); 
                    let shortMonth = date.toLocaleString('en-us', { month: 'short' ,timeZone:'UTC'}); /* Jun */
                    let dated = date.getUTCDate();
                    let year=date.getUTCFullYear();
                    var stmtDate=shortMonth+" "+dated+" "+year;
                    stmtDataRecord[j].statementDate=stmtDate;

                   //to filter data on actual Start Date and End Date Start (User story 7200) 
                    if(date >= startDate && date <= endDate){
                      filterStmtDataRecord.push(stmtDataRecord[j]);
                    }
                    //to filter data on actual Start Date and End Date END  (User story 7200)
                  }
                // end 


                  this.isDataLoad=true;
                  this.isSpinner = true;
                  this.Statementdata=filterStmtDataRecord;
                  this.isFilter=true;
                
                  
                }
            }
            }
            this.isSpinner = true;
        })
        .catch((error) => {
          // console.log("Error In getAccountAndStatementsBillData ");
          // console.log(error);
          this.isDataLoad=true;
          this.isSpinner = true;
          this.isFilter=true;

        });
    }
    
   

    loadDatatable() {
       // console.log("in loadDatatable");
        this.template.querySelector("c-gc-_-c-a-_-data-table-generic").initDataLoad(this.Statementdata, true);
      }
      //to show error message
  showErrorToast(message) {
    const evt = new ShowToastEvent({
      message: message,
      variant: "error",
      mode: "pester"
    });
    this.dispatchEvent(evt);
  }
    getQueryParameters() {
        var params = {};
        var search = location.search.substring(1);
        if (search) {
            params = JSON.parse('{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}', (key, value) => {
                return key === "" ? value : decodeURIComponent(value)
            });
        }
        return params;
    }

    
  onStartDateChange(event) {
    this.startDate = event.target.value;
  }

  onEndDateChange(event) {
    this.endDate = event.target.value;
  }
  resetDates() {
    this.isSpinner = false;
    this.startDate = this.startDateTemp;
    this.endDate = this.endDateTemp;

    this.isFilter=false;
    this. fetchStatementsList();//58569
    this.loadDatatable();
  }

  checkEndDateGreaterThanStartDate() {
    if (
      this.endDate == null ||
      this.endDate == undefined ||
      this.endDate == "" ||
      this.startDate == null ||
      this.startDate == undefined ||
      this.startDate == ""
    ) {
      this.showErrorToast(StartDate_EndDate_blank_value_validation_message);
    } else if (Date.parse(this.endDate) <= Date.parse(this.startDate)) {
      this.showErrorToast(StartDate_EndDate_validation_message);
    } else {
      this.transResponse = [];
      this.transResponseTemp = [];
     
      this.isSpinner = false;
      this.isFilter=false;
      this. fetchStatementsList();//58569
    }
  }
  applyFilter() {
    this.checkEndDateGreaterThanStartDate();
  }

  //58569 fetch statments based on api service type
  fetchStatementsList(){
    if(this.isFiserv){
      this.getFisvStatementsList();
    } else {
      this.getAccAndStatementData();
    }
  }

  getFisvStatementsList(){
    this.isSpinner = false;
    this.isDataLoad = false;
    this.isFilter = false;
    this.Statementdata = [];

    var mapDetails = {
      fromDate: this.startDate,
      toDate: this.endDate
    };
    

    var paramStr = JSON.stringify(mapDetails);
    getDWHFisvAccountStatementsList({accId: this.accountId, filterDates: paramStr})
    .then((result) => {
      if (result != undefined && result != null) {
        if(result.accList.length > 0) {
          this.accName = result.accList[0].Name;
        }
        
        this.isInvoice = result.isInvoice;

        if(result.isSuccess){
          let fisvStatementsList = [];
          result.statementDates.forEach(statementDateStr => {
            if(statementDateStr){
              let[yearInput,monthInput,dayInput] = statementDateStr.split('-').map(Number);
              let statementDate = new Date(Date.UTC(yearInput,monthInput-1,dayInput)); 
              let statementDateUTCShortMonth = statementDate.toLocaleString('en-us', { month: 'short' ,timeZone:'UTC'}); /* JUN */
              let statementDateUTCDate = statementDate.getUTCDate();
              let statementDateUTCYear = statementDate.getUTCFullYear();
              let formattedStatementDateUTC = '';
              if(statementDateFormat && statementDateFormat.includes('mm') && statementDateFormat.includes('dd') && statementDateFormat.includes('yyyy')) {
                let statementDateFormatStr = statementDateFormat;
                statementDateFormatStr = statementDateFormatStr.replace('mm', statementDateUTCShortMonth);
                statementDateFormatStr = statementDateFormatStr.replace('dd', statementDateUTCDate);
                statementDateFormatStr = statementDateFormatStr.replace('yyyy', statementDateUTCYear);
                formattedStatementDateUTC = statementDateFormatStr;
              } else {
                formattedStatementDateUTC = statementDateUTCShortMonth + " " + statementDateUTCDate + " " + statementDateUTCYear;//Default format Ex: JUN 15 2025
              }

              let fisvStatementRecord = {
                "fisvStatementDate": formattedStatementDateUTC,
                "fisvStatementDateFromListAPI": statementDateStr
              };
              fisvStatementsList.push(fisvStatementRecord);

            }
          });
          this.Statementdata = fisvStatementsList;
        } else {
          this.showErrorToast(result.message);
        }
      }
      this.isDataLoad = true;
      this.isSpinner = true;
      this.isFilter = true;
    })
    .catch((error) => {
      this.isDataLoad = true;
      this.isSpinner = true;
      this.isFilter = true;
    });
  }
  //58569 ends.
  //71166
  handleViewStatement(event){
    let statementRowData = event.detail.rowDetails;
    let statementDate = statementRowData.fisvStatementDateFromListAPI;
    
    this.isSpinner = false;
    this.isDataLoad = false;
    this.isFilter = false;

    getDWHFisvAccountStatementPDFLetter({accId: this.accountId, statementDate: statementDate})
    .then((result) => {
      if (result != undefined && result != null) {
        if(result.isSuccess && result.base64EncodedPdfStatementLetter){
          this.printPreview(result.base64EncodedPdfStatementLetter);
        } else {
          this.showErrorToast(result.message);
        }
      }
      this.isDataLoad = true;
      this.isSpinner = true;
      this.isFilter = true;
    })
    .catch((error) => {
      // console.log('error'+JSON.parse(JSON.stringify(error)));
      this.isDataLoad = true;
      this.isSpinner = true;
      this.isFilter = true;
    });
  }
  
  printPreview(data){
    var type = 'application/pdf';
    const blobURL = URL.createObjectURL( this.pdfBlobConversion(data, type));
    const theWindow = window.open(blobURL);
    const theDoc = theWindow.document;
    const theScript = document.createElement('script');
    function injectThis() {
      window.print();
    }
    theScript.textContent = 'window.onload = ${injectThis.toString()};';
    theDoc.body.appendChild(theScript);
  }

  //converts base64 to blob type
  pdfBlobConversion(b64Data, contentType) {
    contentType = contentType || '';
    var sliceSize = 512;
    //decode base64 data
    var byteCharacters = window.atob(b64Data);
    var byteArrays = [];

    for ( var offset = 0; offset < byteCharacters.length; offset = offset + sliceSize ) {
      var slice = byteCharacters.slice(offset, offset + sliceSize);

      var byteNumbers = new Array(slice.length);
      for (var i = 0; i < slice.length; i++) {
        byteNumbers[i] = slice.charCodeAt(i);
      }

      var byteArray = new Uint8Array(byteNumbers);

      byteArrays.push(byteArray);
    }

    var blob = new Blob(byteArrays, { type: contentType });
    return blob;
  }
  //71166
}