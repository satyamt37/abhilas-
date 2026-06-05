import { LightningElement,api, track, wire } from 'lwc';
import { NavigationMixin  } from 'lightning/navigation';
import rewards_promo from "@salesforce/label/c.GC_CA_RewardsPageTitle";
import btnLabel from '@salesforce/label/c.GC_CA_AllCard';
import {ShowToastEvent} from "lightning/platformShowToastEvent";
import getRewardsBalAndAccountDetails from "@salesforce/apex/GC_CA_RewardRedeemController.getRewardsBalAndAccountDetails";

const CORPORATE="Corporate";
const FOACCOUNT = "FO";
const SUBACCOUNT = "Sub Account";
const QB="QB";
export default class Gc_CA_RewardsRedeemMain extends NavigationMixin(LightningElement) {
    @api accNumber;
    @track pageTitle = rewards_promo;
    @track btnLabel = btnLabel;
    @track accName;
    @track accountId;
    @track accountDetails;
    @track accountCurrency;
    isDataLoaded=false;
    catCardListUrl = "gc-ca-list-cca";
    isLoaded = false;
    isCorporateAccount=false;
    isFOSubAccount=false;
    isVIPAccount=false;
    isMangedAccount=false;
    isAutoRedeem = false;
    catCardSummaryUrl='gc-ca-ccasummary';
    showCatCardSummary='GC_CA_CCASummary';
    rewardsBalanceValue=0;
    rewardContactEmail;
    connectedCallback() {
        this.isLoaded = false;

        this.parameters = this.getQueryParameters();
       // console.log('check param-- '+ JSON.stringify(this.parameters));
        if(this.parameters) {
            if(this.parameters.id) {
                this.accountId = this.parameters.id;
               // console.log('check param 22-- '+ this.parameters.id);
               this.getAccountAndRewardBalanceData();
            } 
            if (this.parameters.accNo) {
                this.accNumber = this.parameters.accNo;
              }
        }
    }
   
    amountRedeemed() {
      this.getAccountAndRewardBalanceData();//to refresh Balance
        this.template.querySelector('c-gc_-c-a_-rewards-cat-prepaid-credits').reload();
    }

    getQueryParameters() {
        var params = {};
        var search = encodeURI(location.search.substring(1));
    
        if (search) {
            params = JSON.parse('{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}', (key, value) => {
                return key === "" ? value : decodeURIComponent(value)
            });
        }
    
        return params;
    }
    
    getAccountAndRewardBalanceData() {
      
      getRewardsBalAndAccountDetails({
          accId: this.accountId
        })
          .then((result) => {
           // console.log("Calling GC_CA_RewardRedeemController Controller");
           //  console.log('---result auto---'+JSON.stringify(result));

            if (result != undefined && result != null) {

              //Account Data
                this.accountDetails=result.accountDetailList[0];
               this.accName=result.accountDetailList[0].Name;
               this.accountDetails=result.accountDetailList[0];
               this.accountCurrency = result.accountDetailList[0].CurrencyIsoCode;
               this.isDataLoaded=true;
               this.isAutoRedeem = result.isAutoRedeem;
               var accData=this.accountDetails;
               //account classification 
               var accountType   =accData.Account_Classification_TSYS__c; // Account Classification
               var isMangedAccount  =accData.GC_CA_ManagedAccount__c;// Is manage Account Flag set
               var isVIPAccount  =accData.VIP_Name_TSYS__c=="" || accData.VIP_Name_TSYS__c==null || accData.VIP_Name_TSYS__c==undefined?false:true;//contains VIP Name
               var isQuebec =accData.Account_Ship_To_State_Province__c!=QB || accData.Account_AR_State__c!=QB? true:false;//Quebec
              

            
               this.isVIPAccount=isVIPAccount;//if  isVIPAccount is true then it's VIP account otherwise not
               this.isMangedAccount=isMangedAccount;// if isMangedAccount is true then its Manage account otherwise not
               //corporate account
               if(accountType==CORPORATE && !isMangedAccount && !isVIPAccount && isQuebec){
                 this.isCorporateAccount=true;//this is an corporate account
               }
               //console.log('***this.isCorporateAccount***'+this.isCorporateAccount);
               //sub account or FO

               if((accountType==FOACCOUNT || accountType==SUBACCOUNT) && !isMangedAccount && !isVIPAccount && isQuebec){
                this.isFOSubAccount=true; //this is an sub account or FO account
                }
              

                if(this.isMangedAccount){
                  this.gotoCatCardSummary();
                }

                // Rewards Contact
                this.rewardContactEmail=result.contactEmail;
                //Rewards Data 

                var rewardsResponse=result.rewardsBalance;
            if(rewardsResponse!=undefined && rewardsResponse!=null && rewardsResponse!=""){
              if(rewardsResponse.isSuccess){
                //console.log("In Success Reward BAL");
               
                var rewardResp=rewardsResponse.resp;
                //console.log(rewardsResponse);
                var totalRewardsEarn=rewardResp.rewardsBalance;
                var availabel=totalRewardsEarn.available;
                this.rewardsBalanceValue=parseFloat(availabel.value);
               // console.log('*****'+parseFloat(availabel.value));
              }
              else{
                this.showErrorToast(rewardsResponse.message);
               // console.log("Account Not Found while getting Rewards Balance "+ rewardsResponse.error);
                this.rewardsBalanceValue=parseFloat(0);
              }
            }else{
             // console.log("Invalid Response for Rewards Balance");
            }

              }
            
            this.isLoaded = true;
          })
          .catch((error) => {
           // console.log("Error in getAccountAndRewardBalanceData");
           // console.log(error);
            this.isLoaded = true;
          });
      }

      gotoCatCardSummary() {
        this[NavigationMixin.Navigate]({
          type: "comm__namedPage",
          attributes: {
            pageName: this.catCardSummaryUrl
          },
          state: { show: this.showCatCardSummary, id: this.accountId, accNo: this.accNumber }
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
}