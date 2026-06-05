import { LightningElement,api,track } from 'lwc';
import catPrepaidCredits from '@salesforce/label/c.GC_CA_CatPrepaidCredits';
import active from '@salesforce/label/c.GC_CA_Active';
import inactive from '@salesforce/label/c.GC_CA_Inactive';
import creditNumber  from '@salesforce/label/c.GC_CA_CreditNumber';
import issueDate from '@salesforce/label/c.GC_CA_IssueDate';
import creditType from '@salesforce/label/c.GC_CA_CreditType';
import rewardsAmount from '@salesforce/label/c.GC_CA_RewardsAmount';
import balance from '@salesforce/label/c.GC_CA_Balance';
import expirationDate from '@salesforce/label/c.GC_CA_ExpirationDate';
import resendLabel  from '@salesforce/label/c.GC_CA_Resend';
import rewards_avail_bal_msg  from '@salesforce/label/c.GC_CA_RewardsAvailBalanceUpdateMessage';
import rewards_more_info_msg  from '@salesforce/label/c.GC_CA_RewardsMoreInfoMessage';
import rewards_more_info_url  from '@salesforce/label/c.GC_CA_RewardsMoreInfoURL';
import rewardsMarketingMessageLabel  from '@salesforce/label/c.GC_CA_RewardsMarketingMessage';
import pending_label  from '@salesforce/label/c.GC_CA_PendingLabel';

import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import getPrepaidCreditsData from "@salesforce/apex/GC_CA_RewardRedeemController.getPrepaidCreditsData";

const catPrepaidCreditsActiveColumn = [
  

{
  label: creditNumber,
  fieldName: 'CreditNumber',
  sortable: true,
  type: "button",
  wrapText: true,
  typeAttributes: {
      label: {
          fieldName: "CreditNumber"
      },
   variant: 'base',
   disabled:false,
   value:'CreditNumberVal',
   class: 'buttAccNumber',
   disabled: { fieldName: 'IsPending'},
  },
  cellAttributes: {
      alignment: 'left'
  }
},
    {
      label: issueDate,
      fieldName: "IssueDate",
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
        label: creditType,
        fieldName: "CreditType",
        type: "text",
        sortable: true,
        cellAttributes: {
          alignment: "center",
          class: "cellWrapClass"
        }
      },
    {
      label: rewardsAmount,
      fieldName: "Amount",
      type: "currency",
      sortable: true,
      typeAttributes: {
        currencyCode: {
          fieldName: "AccountCurrency"
        },
        currencyDisplayAs: "code",
        style: "currency"
      },
      cellAttributes: {
        alignment: "center",
        class: "cellWrapClass"
      }
    },
    {
        label: balance,
        fieldName: "Balance",
        type: "currency",
        sortable: true,
        typeAttributes: {
          currencyCode: {
            fieldName: "AccountCurrency"
          },
          currencyDisplayAs: "code",
          style: "currency"
        },
        cellAttributes: {
          alignment: "center",
          class: "cellWrapClass"
        }
      },
      {
        label: expirationDate,
        fieldName: "ExpirationDate",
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
        label: resendLabel,
        fieldName: 'Resend',
        sortable: false,
        type: "button",
        wrapText: true,
        typeAttributes: {
            label: {
                fieldName: "Resend"
            },
         variant: 'base',
         disabled:false,
         value:'ResendLink',
        class: 'buttAccNumber',
        disabled: { fieldName: 'IsPending'},
        },
        cellAttributes: {
            alignment: 'left'
        }
    }
     
  ];

  const catPrepaidCreditsInActiveColumn = [
   
  
  {
    label: creditNumber,
    fieldName: 'CreditNumber',
    sortable: true,
    type: "button",
    wrapText: true,
    typeAttributes: {
        label: {
            fieldName: "CreditNumber"
        },
     variant: 'base',
     disabled:false,
     value:'CreditNumberVal',
     class: 'buttAccNumber',
     disabled: { fieldName: 'IsPending'},
    },
    cellAttributes: {
        alignment: 'left'
    }
  },
      {
        label: issueDate,
        fieldName: "IssueDate",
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
          label: creditType,
          fieldName: "CreditType",
          type: "text",
          sortable: true,
          cellAttributes: {
            alignment: "center",
            class: "cellWrapClass"
          }
        },
      {
        label: rewardsAmount,
        fieldName: "Amount",
        type: "currency",
        sortable: true,
        typeAttributes: {
          currencyCode: {
            fieldName: "AccountCurrency"
          },
          currencyDisplayAs: "code",
          style: "currency"
        },
        cellAttributes: {
          alignment: "center",
          class: "cellWrapClass"
        }
      },
      {
          label: balance,
          fieldName: "Balance",
          type: "currency",
          sortable: true,
          typeAttributes: {
            currencyCode: {
              fieldName: "AccountCurrency"
            },
            currencyDisplayAs: "code",
            style: "currency"
          },
          cellAttributes: {
            alignment: "center",
            class: "cellWrapClass"
          }
        },
        {
          label: expirationDate,
          fieldName: "ExpirationDate",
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
          label: resendLabel,
          fieldName: "Resend",
          type: "text",
          sortable: false,
          cellAttributes: {
            alignment: "center",
            class: "cellWrapClass"
          }  
      }
       
    ];
export default class Gc_CA_CatPrepaidCredits extends LightningElement {
    @api activeLink='active';
    label = { 
      catPrepaidCredits, 
      active, 
      inactive,
      rewardsMarketingMessageLabel,
      rewards_avail_bal_msg,
      rewards_more_info_msg,
      rewards_more_info_url
    };
    @api  loadSpinners=false;
 
    @api columnsList = catPrepaidCreditsActiveColumn;
    @api accountId;
    isSpinner=false;
    @api prepaidCreditsData=[];
    @api prepaidCreditsActiveData=[];
    @api prepaidCreditsInactiveData=[];
    @api contactEmail;
    isSearch=false; // added for reward page view update
    rewardsMoreInforUrl;
    isActiveTabVisible=true;
    activeColumns=catPrepaidCreditsActiveColumn;
    inActiveColumns=catPrepaidCreditsInActiveColumn;

    @api
    reload() {
        //console.log('reloading accounts');
        this.getPrepaidCreditsDetails();
    }
    connectedCallback(){
        loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
        loadStyle(this, gC_Ca_Css + "/prepaidcredittrans.css");
        
        this.getPrepaidCreditsDetails();
    }
    get divClass() {
        return this.activeLink == 'active' ? 'ContractHeader activeLink' : 'ContractHeader';
     }
     get divClass1() {
        return this.activeLink == 'InActive' ? 'ContractHeader activeLink' : 'ContractHeader';
     }
     loadActiveData(event){
        this.activeLink="active";  
        this.prepaidCreditsData=[];
        this.columnsList=[];
        this.columnsList=catPrepaidCreditsActiveColumn;
        this.prepaidCreditsData=this.prepaidCreditsActiveData;
        this.isActiveTabVisible=true;
        
    }
    loadInactiveData(event){
        this.activeLink="InActive";  
        this.prepaidCreditsData=[];
        this.columnsList=[];
        this.columnsList=catPrepaidCreditsInActiveColumn;
        this.prepaidCreditsData=this.prepaidCreditsInactiveData;
         this.isActiveTabVisible=false;
        
    }
    handleActiveTab(event){
        if (event.keyCode == 13) {
          this.prepaidCreditsData=[];
          this.prepaidCreditsData=this.prepaidCreditsActiveData;
            this.activeLink="active";
            this.isActiveTabVisible=true;
        }
    }
    handleInactiveTab(event){
        if (event.keyCode == 13) {
          this.prepaidCreditsData=[];
          this.prepaidCreditsData=this.prepaidCreditsInactiveData;
            this.activeLink="InActive";
            this.isActiveTabVisible=false;
        }
    }
    getPrepaidCreditsDetails(){
      this.activeLink="active"; 
      this.isSpinner = false;
      getPrepaidCreditsData({
          accId: this.accountId
        })
          .then((result) => {
           // console.log("Calling GC_CA_RewardRedeemController Controller");
           // console.log(JSON.stringify(result) + 'RESULT Calling GC_CA_RewardRedeemController Controller');
            var modifiedActivePrepaidResp=[];
            var modifiedInActivePrepaidResp=[];
            
            if (result != undefined && result != null) {
                var activeRecords=result.activeCredits;
                var inActiveRecords=result.inActiveCredits;

                //to get moreInfo URL link
              this.rewardsMoreInforUrl=result.moreInfoUrl
             

                for(var i=0;activeRecords.length>i; i++){
                  var key = "MaskVANNumber";
                  if(activeRecords[i].VAN__c !=null && activeRecords[i].VAN__c !=undefined && activeRecords[i].VAN__c !="" ){
                  activeRecords[i][key] = activeRecords[i].VAN__c.replace(/\d(?=\d{4})/g, "");
                }else{
                  activeRecords[i].VAN__c="";
                }
                  var arrayTemp = {
                    CreditNumber: result.systemCurrentDate<activeRecords[i].Effective_Start_Date__c?pending_label:activeRecords[i].MaskVANNumber,
                    IsPending:result.systemCurrentDate<activeRecords[i].Effective_Start_Date__c? true:false,
                    IssueDate:activeRecords[i].Effective_Start_Date__c,
                    AccountCurrency:activeRecords[i].Prepaid_Currency__c,
                    CreditType:activeRecords[i].Credit_Type__c,
                    Amount:activeRecords[i].Prepaid_Credit_Amount__c,
                    Balance:activeRecords[i].Available_Amount__c,
                    ExpirationDate	:activeRecords[i].Credit_Expiration_Date__c,
                    Resend:resendLabel,
                    Id:activeRecords[i].Id,
                    VanNumber:activeRecords[i].VAN__c,
                    PanNumber:activeRecords[i].PAN__c
                  };
                 
                modifiedActivePrepaidResp.push(arrayTemp);
                 //start added new code for sorting

                 modifiedActivePrepaidResp.sort((x, y) => {
                  x = x['IssueDate'] ? x['IssueDate'] : ''; // handling null values
                  y = y['IssueDate'] ? y['IssueDate'] : '';

                  // sorting values based on direction
                  return -1 * ((x > y) - (y > x));
                });
                 // end new code for sorting

                }
                for(var i=0;inActiveRecords.length>i; i++){
                  var key = "MaskVANNumber";
                  if(inActiveRecords[i].VAN__c !=null && inActiveRecords[i].VAN__c !=undefined && inActiveRecords[i].VAN__c !="" ){
                    inActiveRecords[i][key] = inActiveRecords[i].VAN__c.replace(/\d(?=\d{4})/g, "");
                  }else{
                    inActiveRecords[i].VAN__c="";
                  }
                  var arrayTemp = {
                    CreditNumber: inActiveRecords[i].MaskVANNumber,
                    IssueDate: inActiveRecords[i].Effective_Start_Date__c,
                    CreditType:inActiveRecords[i].Credit_Type__c,
                    Amount:inActiveRecords[i].Prepaid_Credit_Amount__c,
                    Balance:inActiveRecords[i].Available_Amount__c,
                    ExpirationDate	:inActiveRecords[i].Credit_Expiration_Date__c,
                    Resend:resendLabel.toUpperCase(),
                    Id:inActiveRecords[i].Id,
                    VanNumber:inActiveRecords[i].VAN__c,
                    PanNumber:activeRecords[i].PAN__c
                  };
                  modifiedInActivePrepaidResp.push(arrayTemp);
                   //Start added new code for sorting

                   modifiedInActivePrepaidResp.sort((x, y) => {
                     x = x['IssueDate'] ? x['IssueDate'] : ''; // handling null values
                     y = y['IssueDate'] ? y['IssueDate'] : '';

                     // sorting values based on direction
                    return -1 * ((x > y) - (y > x));
                     });
                 // end new code for sorting
                }
                //console.log(modifiedActivePrepaidResp);
                //console.log(modifiedInActivePrepaidResp);
                this.prepaidCreditsActiveData=modifiedActivePrepaidResp;
                this.prepaidCreditsInactiveData=modifiedInActivePrepaidResp;
        
                this.prepaidCreditsData=this.prepaidCreditsActiveData;
               
               
            }
            
            this.isSpinner = true;
          })
          .catch((error) => {
           // console.log("Error in getPrepaidCreditsDetails");
           // console.log(error);
            this.isSpinner = true;
          });
    }
   
}