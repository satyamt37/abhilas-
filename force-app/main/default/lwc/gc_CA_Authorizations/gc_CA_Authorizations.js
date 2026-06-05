import { LightningElement, api, track, wire } from "lwc";

import allCardBtnLabel from '@salesforce/label/c.GC_CA_AllCard';
import amount_column from "@salesforce/label/c.GC_CA_Authorization_Amount";
// import dealer_column from "@salesforce/label/c.GC_CA_Authorization_Dealer";
import status_column from "@salesforce/label/c.GC_CA_Status";
import getAuthorizationData from "@salesforce/apex/GC_CA_AuthorizationController.getAuthorizationData";
import authorization_declines from "@salesforce/label/c.GC_CA_Authorizations";
import date from "@salesforce/label/c.GC_CA_Authorization_Date";
import pendingtransactions from "@salesforce/label/c.GC_CA_Pending_Transactions";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import search_value_label from "@salesforce/label/c.CPC_POS_Search";
import approvedLbl from "@salesforce/label/c.Approved";
//Kevin 61614
import label_dealer from "@salesforce/label/c.GC_CP_Dealer";
import getUserCountry from "@salesforce/apex/GC_CA_TransactionsController.getUserCountry";
import getAccountNumber from "@salesforce/apex/GC_CA_TransactionsController.getAccountNumber";
import getOutStandingAuthDetails from "@salesforce/apex/GC_CA_Fiserv_OutStandingAuthInqCtrl.getOutStandingAuthDetails";
const pendingPaymentColumns = [

  {
    label: date,
    fieldName: "effDate",
    type: "date",
    sortable: true,
    wrapText: true,
    type: 'date-local',
    typeAttributes: {
      timeZone: "GMT",
      day: '2-digit',
      month: 'short',
      year: 'numeric'
    },
    cellAttributes: {
      alignment: "left"
    }
  },
  {
    label: amount_column,
    fieldName: "authAmt",
    type: "currency",
    sortable: true,
    wrapText: true,
    typeAttributes: {
      currencyCode: {
        fieldName: "currencyCode"
      },
      currencyDisplayAs: "code",
      style: "currency"
    },
    cellAttributes: {
      alignment: "left"
    }
  },
  {
    label: label_dealer,
    fieldName: "mercNameLoc",
    type: "text",
    sortable: true,
    cellAttributes: {
      alignment: "left"
    }
  },
  {
    label: status_column,
    fieldName: "finalActn",
    type: "text",
    sortable: true,
    cellAttributes: {
      alignment: "left"
    }
  }
];


const columns = [
  {
    label: date,
    fieldName: "dateTimev",
    type: "date",
    sortable: true,
    wrapText: true,
    typeAttributes: {
      timeZone: "GMT"
    },
    cellAttributes: {
      alignment: "left"
    }
  },
  // {
  //   label: dealer_column,
  //   fieldName: "merchant_categoryCode",
  //   type: "text",
  //   sortable: true,
  //   cellAttributes: {
  //     alignment: "center"
  //   }
  // },
  {
    label: amount_column,
    fieldName: "amount_value",
    type: "currency",
    sortable: true,
    typeAttributes: {
      currencyCode: {
        fieldName: "accountCurrencyCode"
      },
      currencyDisplayAs: "code",
      style: "currency"
    },
    cellAttributes: {
      alignment: "center"
    }
  },
  {
    label: status_column,
    fieldName: "response",
    type: "text",
    sortable: true,
    cellAttributes: {
      alignment: "center"
    }
  }
];
export default class Gc_CA_Authorizations extends LightningElement {
  labels={pendingtransactions};
  @track pageTitle = authorization_declines;
  @track btnLabel = allCardBtnLabel;
  @api recordId;
  @api accNumber;
  @api catCardListUrl = "gc-ca-list-catcard";
  @api autohrization_data_list=[];
  columnsList = columns;
  @api isSearch = false;
  isSearch = true;

  @api isSpinner = false;
  @track accountName = "";
  @track currencyv;
  accountId;
  @track isAuthorizationTab = false; // 29837 : remove this condition and html section in if once we disable the mcf page for good

  parameters = {};
  @track accNumber;

  searchPlaceholderLabel = search_value_label;
  emptymessage = false;
  setBigHeaderFlag = false;
  pageSizeVisibleInDataTable = true;
  peginationVisibleInDataTable = true;
  showDatatableHeader = true; 

  //Kevin 61614
  databaseRes;
  accountNumber;
  pendingTransResponse=[];
  pendingPaymentColumnsList= pendingPaymentColumns;
  isAU=false;
  

  connectedCallback() {
    //Kevin 61614
    getUserCountry()
        .then((result) => {
            this.databaseRes=result;
            //console.log('databaseRes:: '+this.databaseRes);
            if(this.databaseRes== 'FISV'){
              this.isAU=true;
              //console.log('isAU:: '+this.isAU)
            }
            if (this.accountId != undefined) {
      
              if(this.databaseRes=='FISV'){
                this.getAUAuthorizationData();
              }else {
                this.getAuthorizationData();
              }
            } else {
              //console.log("Account Id is Null");
              this.isSpinner = true;
            }
        
        })
        .catch((error) => {
            //console.log('Error', error); 
        });

            
    this.parameters = this.getQueryParameters();
    //console.log("check param--" + JSON.stringify(this.parameters));
    if (this.parameters) {
      if (this.parameters.id) {
        this.accountId = this.parameters.id;
      }
      if (this.parameters.accNo) {
        this.accNumber = this.parameters.accNo;
      }
      if(this.parameters.show == 'GC_CA_Authorizations'){
        this.isAuthorizationTab = true;
      }
    }
    
    
  }

  getQueryParameters() {
    var params = {};
    var search = location.search.substring(1);

    if (search) {
      params = JSON.parse(
        '{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}',
        (key, value) => {
          return key === "" ? value : decodeURIComponent(value);
        }
      );
    }

    return params;
  }

  //Kevin 61614
  getAUAuthorizationData(){
    getAccountNumber({
      accId: this.accountId
    }).then((result) => {
      if (result != undefined && result != null) {
        this.accountNumber=result;
        //console.log('result-here:: '+result);
        getOutStandingAuthDetails({
          accountNumber: this.accountNumber
        }).then((result) => {
          //74148 - Added change to check if response is success and response has authGrp. moved ispinner true outside to stop showing it if there is any error in api response.
          if(result != undefined && result != null && result.isSuccess && result.response != null){
            const parsedResponse= JSON.parse(result.response);
            let approvedOutstandingAuths= [];
            if(parsedResponse && parsedResponse.authGrp){
              parsedResponse.authGrp.forEach((item) => {
                if(item.finalActn && item.finalActn == 'A'){
                  item.finalActn = approvedLbl;
                  approvedOutstandingAuths.push(item);
                }
              });
            }
            this.pendingTransResponse= approvedOutstandingAuths;
          }
          this.isSpinner = true;
        }).catch((error) => {
          //console.log("Error in getTransactionsData");
          //console.log('Error::'+JSON.stringify(error));
          this.isSpinner = true;
        });
      }
    }).catch((error) => {
      //console.log(error);
    });
  }

  getAuthorizationData(){
    
    getAuthorizationData({
      accId: this.accountId
    })
      .then((result) => {
        //console.log("Calling GC_CA_AuthorizationController Controller Auth");
        //console.log(JSON.stringify(result));
        if (result != undefined && result != null) {
          this.accountName = result.accList[0].Name;
          //this.currencyv = result.accList[0].accountCurrencyCode;
          //console.log(this.currencyv + 'this.currencyv' );


          var authorizationData=result.paymentAuthorizationResp;

          
          if(authorizationData.isSuccess){
            var authorizationRecordsData=authorizationData.resp.authorizations;
            //this.showSuccessToast(result.message);

            if (authorizationRecordsData) {
              //this is the final array into which the flattened response will be pushed.
              let authorizationsResp = [];
              for (let row of authorizationRecordsData) {
                // shankar.V Added condition for checking pending transactions US:54146
                if(row.status == 'AMOUNT_INCLUDED' || row.status == 'REAL_TIME'){
                  const flattenedRow = {};
                  let rowKeys = Object.keys(row);
                  //iterate
                  rowKeys.forEach((rowKey) => {
                  const singleNodeValue = row[rowKey];
                  if (singleNodeValue.constructor === Object) {
                    this._flatten(singleNodeValue, flattenedRow, rowKey);
                  } else {
                    flattenedRow[rowKey] = singleNodeValue;
                  }
                  });
                  authorizationsResp.push(flattenedRow);
                }
                
              }
              
              this.autohrization_data_list = authorizationsResp;  
                
            
            } else if (error) {
              //console.log("error> " + error);
            }
            ///////////////////////////

          }
          else if(!authorizationData.isSuccess){
            this.showErrorToast(authorizationData.message);
          }
        }

        this.isSpinner = true;
      })
      .catch((error) => {
       // console.log("Error in geAuthorizatioData");
       // console.log(error);
        this.isSpinner = true;
      });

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
  //to show success message
  showSuccessToast(message) {
    const evt = new ShowToastEvent({
      message: message,
      variant: "success",
      mode: "pester"
    });
    this.dispatchEvent(evt);
  }

  _flatten = (nodeValue, flattenedRow, nodeName) => {        
    let rowKeys = Object.keys(nodeValue);
    rowKeys.forEach((key) => {
        let finalKey = nodeName + '_'+ key;
        flattenedRow[finalKey] = nodeValue[key];
    })
}
}