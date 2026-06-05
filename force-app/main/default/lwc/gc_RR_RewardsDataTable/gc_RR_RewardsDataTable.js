import { LightningElement,track,api } from 'lwc';
import noDataAvailable from '@salesforce/label/c.GC_CA_No_Data_Available';
import credit_number from '@salesforce/label/c.GC_CA_CreditNumber';
import credit_amount from '@salesforce/label/c.GC_CA_CreditAmount';
import availabel_balance from '@salesforce/label/c.GC_CA_Balance';
import expiration_date from '@salesforce/label/c.GC_CA_ExpirationDate';
import date_label from '@salesforce/label/c.GC_CA_Authorization_Date';
import dealer_label from '@salesforce/label/c.GC_CA_Authorization_Dealer';
import amount_label from '@salesforce/label/c.GC_CA_AmountLabel';
import cat_car_detail_label from '@salesforce/label/c.GC_CA_CATCardDetailLabel';

import { loadStyle } from "lightning/platformResourceLoader";
import gC_generic_Css from "@salesforce/resourceUrl/GC_Generic_CSS";

import CatVantageRedeemAmountCss from "@salesforce/resourceUrl/GC_RR_RewardsRedeemAmountCSS";

// Commented for US-51655 security vulnerabilities--> start
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
// Commented for US-51655 security vulnerabilities--> start

import { ShowToastEvent } from "lightning/platformShowToastEvent";
import resendSMCEmailCertificate from "@salesforce/apex/GC_RR_RewardRedeemController.resendSMCEmailCertificate";
//import updateCreditCertificateEmailStatus from "@salesforce/apex/GC_RR_RewardRedeemController.updateCreditsEmailCertificateStatus";
import getRewardsTransactionData from "@salesforce/apex/GC_RR_RewardRedeemController.getRewardTransactionsModelData";
import getCatCreditTransactionsData from "@salesforce/apex/GC_RR_RewardRedeemController.getCatCreditTransactionsData";
import resendConfirmationPopupMessage  from '@salesforce/label/c.GC_RR_ResendConfirmationPopupMessage';
import cancel_button from '@salesforce/label/c.GC_CA_CancelBtn';
import confirm_button from '@salesforce/label/c.GC_CA_ConfirmBtn';

import rewardModelCreditNumber from '@salesforce/label/c.GC_CA_RewardModelCreditNumber';
import rewardModelEmail from '@salesforce/label/c.GC_CA_RewardModelEmail';
import rewardModelAmountIssued from '@salesforce/label/c.GC_CA_RewardModelAmountIssued';
import rewardModelAmountAvailable from '@salesforce/label/c.GC_CA_RewardModelAmountAvailable';
import rewardModalResendCatCredit from '@salesforce/label/c.GC_RR_ResendCatCredit'; 
import catCreditsTransactions from '@salesforce/label/c.GC_RR_CatCreditsTransactions'; 
import transactionDate from '@salesforce/label/c.GC_RR_TransactionDate'; 
import dealerInvNumber from '@salesforce/label/c.GC_RR_DealerInvoiceNumber';

const transColumn=[
     {
        label: transactionDate,
        fieldName: "Transaction_Date__c",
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
     {
        label: dealer_label,
        fieldName: "Transacting_Dealer_Name_TSYS__c",
        type: "text",
        sortable: true,
        wrapText: true,
        cellAttributes: {
          alignment: "left"
        }
      },
      {
        label: dealerInvNumber,   // US 35169: Added new column
        fieldName: "Dealer_Inv_Number_TSYS__c",
        type: "text",
        sortable: true,
        wrapText: true,
        typeAttributes: {
          timeZone: "GMT"
        },
        cellAttributes: {
          alignment: "left"
        }
      },
      {
        label: amount_label,
        fieldName: "Original_Amount_TSYS__c",
        type: "currency",
        sortable: true,
        typeAttributes: {
          currencyCode: {
            fieldName: "CurrencyIsoCode"
          },
          currencyDisplayAs: "code",
          style: "currency"
        },
        cellAttributes: {
          alignment: "left",
          class: "cellWrapClass"
        }
      }
];

const transColumnINT=[
  {
     label: transactionDate,
     fieldName: "transactionDate",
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
  {
     label: dealer_label,
     fieldName: "dealer",
     type: "text",
     sortable: true,
     wrapText: true,
     cellAttributes: {
       alignment: "left"
     }
   },
   {
     label: dealerInvNumber,
     fieldName: "dealerInvNumber",
     type: "text",
     sortable: true,
     wrapText: true,
     typeAttributes: {
       timeZone: "GMT"
     },
     cellAttributes: {
       alignment: "left"
     }
   },
   {
     label: amount_label,
     fieldName: "amount",
     type: "currency",
     sortable: true,
     typeAttributes: {
       currencyCode: {
         fieldName: "CurrencyIsoCode"
       },
       currencyDisplayAs: "code",
       style: "currency"
     },
     cellAttributes: {
       alignment: "left",
       class: "cellWrapClass"
     }
   }
];

export default class Gc_RR_RewardsDataTable extends LightningElement {
    @track emptymessage = false;
    @api columnList;
    @api rewardsPrepaidCreditsData;
    @api loadSpinners=false;
    @track sortBy;
    @track sortDirection;
    @track columns = this.columnList;
    @api accountId;
    isMoreInfoModalOpen=false;
    loadSpinnersMoreInfoModal=false;
    isResendModalOpen=false;
    rowData;
    
    @api contEmail; 
    label = {
      noDataAvailable,
      credit_number,
      credit_amount,
      availabel_balance,
      expiration_date,
      date_label,
      dealer_label,
      amount_label,
      cat_car_detail_label,
      cancel_button,
      confirm_button,
      rewardModelCreditNumber,
      rewardModelEmail,
      rewardModelAmountIssued,
      rewardModelAmountAvailable,
      rewardModalResendCatCredit,
      catCreditsTransactions
    }

     isSpinner = false;
     loadSpinners = false;
     searchPlaceholderLabel = "";
     isBlankDataFound
     isSearch=false;
     isBlankDataFound=false;
     @api setFlag;
     setFlag=true;
     email;
     CurrencyIsoCode;
     //Security fixes
     @api ltyAccountId; //ltyID

    /* Popup Changes : Start */
    @track modalHeader = catCreditsTransactions;
    transColumnList=transColumn;
    transColumnListINT = transColumnINT;
    pageSizeVisible=false;
    peginationVisible=false;
    accountDetails=[];
    @track details;
    model_creditNum;
    model_CreditAmt;
    model_AvailBal;
    model_ExpDate;
    @api transResponse=[];
    @api isINTUser;
    // transResponse=[{ "Transaction_Date__c": "03/12/2021", "Transacting_Dealer_Name_TSYS__c": "Thompson Tractor", "Original_Amount_TSYS__c": 1000 },{ "Transaction_Date__c": "08/10/2021", "Transacting_Dealer_Name_TSYS__c": "Thompson Tractor", "Original_Amount_TSYS__c": 200 }];
    /* Popup Changes : End*/

     modelTransRecrodLen;// //after implementing web service calculate it dynamically
     //Generic main table
     setBigHeaderFlag=false;
     pageSizeVisibleInDataTable=true;
     peginationVisibleInDataTable=true;
     
     styleLoaded = false;
     
    connectedCallback(){
        loadStyle(this, gC_generic_Css + "/prepaidcredittransactions.css");
        
        if (this.rewardsPrepaidCreditsData.length == 0) {
            this.emptymessage = true;
        }else{
            this.emptymessage = false;
        }
        this.loadSpinners=true;
    }

    renderedCallback() {
      if (!this.styleLoaded) {
          loadStyle(this, CatVantageRedeemAmountCss);
          this.styleLoaded = true;
      }
    }

    handleRowAction(event) {
        //const actionName = event.detail.action.name;
        const row = event.detail.row;
        this.rowData = row;
									
        if (event.detail.action.value == 'CreditNumberVal') {
            this.isMoreInfoModalOpen = true;
            this.loadSpinnersMoreInfoModal = true;
            this.model_creditNum = row.CreditNumber;
            this.model_CreditAmt = row.Amount;
            this.model_AvailBal = row.Balance;
            this.model_ExpDate = row.ExpirationDate;
        }
        if (event.detail.action.value == 'ResendLink') {
            this.accountId = row.Id;
            this.isResendModalOpen = true;
            this.model_creditNum = row.CreditNumber;
            this.email = this.contEmail;
            this.model_CreditAmt = row.Amount;
            this.model_AvailBal = row.Balance;
        }
    }

    openMoreInfoModel(event){
      this.loadSpinnersMoreInfoModal=false;
      var rowdata=event.detail.rowDetails;
      this.isMoreInfoModalOpen=true;
      // passing the row details (cat credit details/virtual account details) to the popup
      this.accountDetails = [
        {
          label: credit_number,
          value: rowdata.CreditNumber,
          text: true // Define datatype attribute to be true for conditional rendering of field tags on popup
        },
        {
          label: credit_amount,
          value: rowdata.Amount,
          currency: true,
          currencyIsoCode: rowdata.AccountCurrency
        },
        {
          label: availabel_balance,
          value: rowdata.Balance,
          currency: true,
          currencyIsoCode: rowdata.AccountCurrency

        },
        {
          label: expiration_date,
          value: rowdata.ExpirationDate,
          datetime: true
        }
      ];
      //var rowMapDetails = 
      // Commented for US-51655 security vulnerabilities--> start
      const rowMapDetails = {
      // Commented for US-51655 security vulnerabilities--> end
        vanNumber: rowdata.VanNumber,
        panNumber: rowdata.PanNumber,
        id: rowdata.Id // Added Id parameter for querying the cat credit details based on it
      };

    // Commented for US-51655 security vulnerabilities--> start
      const rowMapDetailsdata = btoa(JSON.stringify(rowMapDetails));

    // Call Apex controller method to link contract
      getsignedEncryption({
        token: rowMapDetailsdata
        })
      .then((result) => {
        // this.encryptedData = result; // Store the result in a variable
       // Checking for international user or not
       // Commented for US-51655 security vulnerabilities--> end
        if(!this.isINTUser){
          // Commented for US-51655 security vulnerabilities--> start
          this.getRewardsTransData(result);
        }else{
          this.getINTRewardsTransData(result);
        } 
      }).catch((error) => {
          this.showErrorToast(error.message);
          //this.hideSpinner();
      });
    }
    // Commented for US-51655 security vulnerabilities--> end

    openResendModel(event) {
        let rowdata = event.detail.rowDetails;
        this.accountId = rowdata.Id;
        this.isResendModalOpen = true;
        this.model_creditNum = rowdata.CreditNumber;
        this.email = this.contEmail;
        this.model_CreditAmt = rowdata.Amount;
        this.model_AvailBal = rowdata.Balance;
        this.CurrencyIsoCode = rowdata.AccountCurrency;
    }

    closeMoreInfoModal(event) {
        this.isMoreInfoModalOpen=event.detail;
        this.transResponse=[];
    }

    closeResendModal(event) {
      this.isResendModalOpen=false;
    }
 
    showSuccessToast(message) {
        const evt = new ShowToastEvent({
            message: message,
            variant: "success",
            mode: 'dismissable'
        });
        this.dispatchEvent(evt);
    }

    submitConfirmDetails() {
      this.isResendModalOpen = false;
      this.loadSpinners =false;
      resendSMCEmailCertificate({
        loyaltyAccountId : this.ltyAccountId,
        catCreditId : this.accountId,
        emailToSend : this.contEmail,
        isINT : this.isINTUser
      })
      .then((result) => {
        this.showSuccessToast(resendConfirmationPopupMessage);
        this.loadSpinners = true;
      })
      .catch((error) => {
        this.loadSpinners=true;
      });
    }

      //to get Rewards Transaction Data from Transaction History Object
      getRewardsTransData(rowDetails) {
        getRewardsTransactionData({
          token:rowDetails
        }).then((result) => {
             if (result != undefined && result != null) {
              // sorting data
              result.sort((x, y) => {
                x = x['Transaction_Date__c'] ? x['Transaction_Date__c'] : ''; // handling null values
                y = y['Transaction_Date__c'] ? y['Transaction_Date__c'] : '';

                // sorting values based on direction
                return -1 * ((x > y) - (y > x));
              });

              this.transResponse=[...result];

              this.modelTransRecrodLen=this.transResponse.length;
            } 
            this.loadSpinnersMoreInfoModal=true;
        }).catch((error) => {
          this.loadSpinnersMoreInfoModal=true;
        });
      }

      //To get Transaction Data from Cat Credit Transactions Object
      getINTRewardsTransData(rowDetails) {
        getCatCreditTransactionsData({
          token:rowDetails
        }).then((result) => {
          if (result != undefined && result != null) {
            let catCreditTransactions = [];
            for(let i=0; i <result.length; i++){
              catCreditTransactions.push({
                transactionDate: result[i].CPC_Transaction_Date__c,
                dealer: result[i].CPC_Prepaid_Credit_POS_Order__r.Dealer_Name__c,
                dealerInvNumber: result[i].CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Invoice_Number__c,
                amount: result[i].CPC_Transaction_Amount__c
              });
            }
            // sorting data
            catCreditTransactions.sort((x, y) => {
              x = x['transactionDate'] ? x['transactionDate'] : ''; // handling null values
              y = y['transactionDate'] ? y['transactionDate'] : '';

              // sorting values based on direction
              return -1 * ((x > y) - (y > x));
            });
            this.transResponse = catCreditTransactions;
          }
          this.loadSpinnersMoreInfoModal=true;
        })
        .catch((error) => {
          this.loadSpinnersMoreInfoModal=true;
        });
      }
}