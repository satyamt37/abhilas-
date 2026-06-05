import { LightningElement, track } from 'lwc';
import CATCARD from "@salesforce/resourceUrl/GC_CA_CatCardPromotionalImage";
import ACCOUNTSUMMARYICONS from "@salesforce/resourceUrl/AccountSummaryIcons"; // Added for Auto Pay Enrolled Flag indicator - 16042
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import getCatCardAccounts from "@salesforce/apex/GC_CA_AccountSummaryCatCardController.getCatCardAccounts";
import current_balance from "@salesforce/label/c.GC_CA_CurrentBalance";
import nickname from "@salesforce/label/c.GC_CA_Nickname";
import view_accounts from "@salesforce/label/c.GC_CA_ViewAccounts";
import make_payment from "@salesforce/label/c.GC_CA_MakePayment";
import paymnet_due from "@salesforce/label/c.GC_CA_PaymentDue";
import past_due from "@salesforce/label/c.GC_CA_PastDue";
import statement from "@salesforce/label/c.GC_CA_StatementLabel";
import invoice from "@salesforce/label/c.GC_CA_InvoiceLabel";
import account_label from "@salesforce/label/c.GC_CA_AccountsLabel";
import close_label from "@salesforce/label/c.GC_CA_CloseLabel";
import view_acct_details from "@salesforce/label/c.GC_View_Account_Details";
import payment_options from "@salesforce/label/c.GC_PaymentOptions";
import statement_bill from "@salesforce/label/c.GC_CA_Statement_Bill";
import invoice_bill from "@salesforce/label/c.GC_CA_Invoice_Bill";
import payment_due_date from "@salesforce/label/c.GC_CA_PaymentDueDate";
import minimum_payment from "@salesforce/label/c.GC_CA_MinimumPayment";
import { NavigationMixin } from "lightning/navigation";
import autoPayEnrolled from "@salesforce/label/c.GC_CA_AutoPayEnrolled";
import auto_pay_enrolled from "@salesforce/label/c.GC_CA_Auto_Pay_Enrolled"; // Added for Auto Pay Enrolled Flag indicator - 16042
import manage_auto_pay from "@salesforce/label/c.GC_CA_Enroll_Auto_Pay"; // Added for Auto Pay Enrolled Flag indicator - 16042

import rewards from "@salesforce/label/c.GC_CA_Rewards"; 
import redeem from "@salesforce/label/c.GC_CA_Redeem";
import GC_CA_PaymentOptions from "@salesforce/label/c.GC_CA_PaymentOptions";
//Us-63071 starts
import gettooltipDisplay from "@salesforce/apex/GC_CA_AccountSummaryCatCardController.showToolTip";
import CurrentbalanceTooltipContent from "@salesforce/label/c.GC_CA_CurrentbalanceTooltipContent";
//Us-63071 ends

//71180
import catCardPromoPageNewViewTemplate from './gc_CA_CatCardPromoPageNewView.html';
import accountSummaryCatCardDashboardTemplate from './gc_CA_AccountSummaryCatCardDashboard.html';

export default class Gc_CA_AccountSummaryCatCardDashboard extends NavigationMixin(
  LightningElement
)  {
catcardBackground = CATCARD + "/catfinancialcatcard.png";
statementAccounts=[];
invoiceAccounts=[];
allAccounts=[];
isSpinner=true;
isNewView=false;
//Kevin 36849
autoIndicatorView=false;
enableMakeAPayment = false;
enablePaymentOptions = false;
current_bal_label=current_balance.toUpperCase();
paymnet_due_label=paymnet_due.toUpperCase();
past_due_title = past_due.toUpperCase();
statementbill = statement_bill.toUpperCase();
invoicebill = invoice_bill.toUpperCase();
catCardLables = {
  current_balance,
  nickname,
  view_accounts,
  make_payment,
  paymnet_due,
  past_due,
  statement,
  invoice,
  account_label,
  close_label,
  rewards,
  redeem,
  view_acct_details,
  payment_options,
  payment_due_date,
  minimum_payment,
  GC_CA_PaymentOptions,
  CurrentbalanceTooltipContent//63071
};
 makePaymentPage = "gc-ca-makepayment";
 manageAutoPayPage = "gc-autopay-ccasummary"; // Added for Auto Pay Enrolled Flag indicator - 16042
 passDueicon=CATCARD + "/passDueIconImage.png";
 autoPayicon=CATCARD + "/autopayIconImage.png";
 manageAutoPayIcon = ACCOUNTSUMMARYICONS + "/AutopayEnrollnow.png"; // Added for Auto Pay Enrolled Flag indicator - 16042
@track showLabel= "GC_CA_CCASummary"; // updated to GC_CA_CCASummary for US 85381
 @track showLabelRewards = "GC_CA_Rewards";
 @track showLabelPaymentOptions = "GC_CA_PaymentOptions";
 @track cardSummaryPage = "gc-ca-ccasummary"; //updated to gc-ca-ccasummary for US 85381
 @track paymentOptionsPage = "gc-ca-paymentoptions";
 @track rewardsPage = "gc-ca-rewards";
 //Kevin 48608
 @track autoPayVis=false;
 /**Start us:63071 */
  showTooltip = false;
 @track catcardTooltip =false;
 @track showTooltip = false;
 @track allAccounts = [];
 @track isFISVview = false;
 //71180
 showCatCardPromoPageNewView = false;

 /**End us:63071 */
connectedCallback(){
    loadStyle(this, gC_Ca_Css + "/accountsummarycatcard.css");
    this.getAccountData();
    this.getTooltipData();//63071
    this.autoPayVis=true;
    this.allAccounts=this.statementAccounts;
}

//71180
render() {
  return this.showCatCardPromoPageNewView ? catCardPromoPageNewViewTemplate : accountSummaryCatCardDashboardTemplate;
}


getAccountData(){
    getCatCardAccounts({  })
    .then((result) => {
      if (result != undefined && result != null) {
        //71180
        if(result.accountData.length == 0 && result.catCardPromoPageNewView){
          this.showCatCardPromoPageNewView = true;
          this.isSpinner = false;
          return;
        }
         var accData=result.accountData;
         var currentDate=result.todayDate;
        this.isNewView = result.isNewView;
        //Kevin 36849
        this.autoIndicatorView = result.autoIndicatorView; 
        this.enableMakeAPayment = result.enableMakeAPayment; //US 58566
        this.enablePaymentOptions = result.enablePaymentOptions; //US 58566
        for(var j=0;accData.length>j;j++ ){
            // DR
            var key = "isFISVview";
            accData[j][key] = accData[j].SOURCE__c.includes('FISV');
          // DR
            var isInvoie=accData[j].SIC_Code__c == 'IBU' || accData[j].SIC_Code__c == 'IBC'? true:false;
            var key = "ModifiedAccountName";
            accData[j][key] = accData[j].Name+" - "+accData[j].CCAN__c.replace(/\d(?=\d{4})/g, "");
            var key = "IsEvenOrOdd";
            accData[j][key] = j % 2 == 0 ? true:false;
            var key = "IsInvoice";
            accData[j][key] = isInvoie;

            var key = "LastFourDigitAccNum";
            accData[j][key] = accData[j].CCAN__c.replace(/\d(?=\d{4})/g, "");

            var key = "classList";
            accData[j][key] = "slds-display-none "+"ACCOUNTPOPUP"+accData[j].Id;

            var key = "AccountPopup";
            accData[j][key] = "ACCOUNTPOPUP"+accData[j].Id;

            if(accData[j].GC_CA_MCF_Custom_Title__c ==undefined || accData[j].GC_CA_MCF_Custom_Title__c =='undefined' || accData[j].GC_CA_MCF_Custom_Title__c ==null){
              accData[j].GC_CA_MCF_Custom_Title__c ='';
            }
            //Start added code for Minimum Payment Date/Past due indicator -7377
            var accRecordDate=accData[j].Minimum_Payment_Date__c;
            var key='DateIconIndicatorName';

            var newCurrentdate=this.dateConvert(currentDate);

            var accRecordDateNew = new Date(accRecordDate);
            var todayDateNew = new Date(newCurrentdate);
            // Start added code for Auto Pay Enrolled Flag indicator (for Statement) - 16042
            if(!isInvoie){
              if(accData[j].Past_Due_TSYS__c){
                accData[j][key] = past_due;
                var key='redColorIcon';
                accData[j][key] = true;
              } 
              else if(!accData[j].Direct_Debit__c && !accData[j].Past_Due_TSYS__c){
                    accData[j][key] = manage_auto_pay; // 'Enroll/Manage Auto Pay'
                    var key='greyColorIcon';
                    accData[j][key] = true;
                }else if(accData[j].Direct_Debit__c && !accData[j].Past_Due_TSYS__c){
                  accData[j][key] = auto_pay_enrolled; // 'Auto Pay Enrolled'
                  var key='greenColorIcon';
                  accData[j][key] = true;
              }
            }
            // End added code for Auto Pay Enrolled Flag indicator (for Statement) - 16042
            if(isInvoie){
              if(accData[j].Past_Due_TSYS__c){
                accData[j][key] = past_due;
                var key='redColorIcon';
                accData[j][key] = true;
              } else if(accData[j].Direct_Debit__c){  //with icon
              
                  accData[j][key] = autoPayEnrolled;
                  var key='greenColorIcon';
                  accData[j][key] = true;
                  
              }
            }
            //Setting 'Rewards_Balance__c' value to '0.00', if 'Rewards_Balance__c' value is null/undefine/blank
            if(accData[j].Rewards_Balance__c == null || accData[j].Rewards_Balance__c == '' || accData[j].Rewards_Balance__c == undefined){
              accData[j].Rewards_Balance__c = 0.00;
            }
            
            //End added code for Minimum Payment Date/Past due indicator -7377
            if(isInvoie){
                this.invoiceAccounts.push(accData[j]);
            }
            else{
                this.statementAccounts.push(accData[j]);
            }
            
        }
        for(var i=0;this.invoiceAccounts.length>i;i++){
          this.statementAccounts.push(this.invoiceAccounts[i]);
        }
      }
      this.isSpinner = false;
    })
    .catch((error) => {
      this.isSpinner = false;
    });
}
dateConvert(str){
  var date = new Date(str),
    mnth = ("0" + (date.getMonth() + 1)).slice(-2),
    day = ("0" + date.getDate()).slice(-2);
  return [date.getFullYear(), mnth, day].join("-");
}
redirectToMakePaymentPage(event) {
  var acc_num = event.target.getAttribute("data-acc-num");
  var accId = event.target.getAttribute("data-acc-id");
  this[NavigationMixin.Navigate]({
    type: "comm__namedPage",
    attributes: {
      pageName: this.makePaymentPage
    },
    state: {
      show: "GC_CA_MakePayment",
      id: accId,
      accNo: acc_num
    }
  });
}
// Start added code to navigate Mange Auto Pay Page - 16042
redirectToManageAutoPayPage(event) {
  this[NavigationMixin.Navigate]({
    type: "comm__namedPage",
    attributes: {
      pageName: this.manageAutoPayPage
    },
     state: { show: 'GC_AutoPay_CCASummary' }
  });
}
// End added code to navigate Mange Auto Pay Page - 16042
showAccountHierarchy(event){
  try{
  var accNum=event.target.getAttribute("data-account-num");
  var isOpenPopup=event.target.getAttribute("data-popup-open");
  accNum="."+accNum;
  if(isOpenPopup=="openPopup"){ 
    if(this.template.querySelector(accNum).classList.contains("slds-display-none")){
      this.template.querySelector(accNum).classList.remove("slds-display-none");
      this.template.querySelector(accNum).classList.add("slds-display-block");
    }else if(this.template.querySelector(accNum).classList.contains("slds-display-block")){
      this.template.querySelector(accNum).classList.remove("slds-display-block");
      this.template.querySelector(accNum).classList.add("slds-display-none");
    }
  
  }
}catch(e){
}
}
closeAccountHierarchy(event){
  try{
  var accNum=event.target.getAttribute("data-account-num");
  var isClosePopup=event.target.getAttribute("data-popup-close");
  accNum="."+accNum;
  if(isClosePopup=="closePopup"){
  this.template.querySelector(accNum).classList.remove("slds-display-block");
  this.template.querySelector(accNum).classList.add("slds-display-none");
}
}catch(e){
}
}

redirectToCardSummaryPage(event){
  event.preventDefault();
  var accountId=event.currentTarget.dataset.id;
  var accLastFourDigit = event.currentTarget.dataset.accum;

  this[NavigationMixin.Navigate]({
    type: "comm__namedPage",
    attributes: {
      pageName: this.cardSummaryPage
    },
    state: {
      show: this.showLabel,
      id: accountId,
      accNo: accLastFourDigit
    }
  });
 
}
//used to redirect on Payment Options page
redirectToPaymentOptionPage(event){
  event.preventDefault();
  var accountId=event.currentTarget.dataset.id;
  var accLastFourDigit = event.currentTarget.dataset.accum;

  this[NavigationMixin.Navigate]({
    type: "comm__namedPage",
    attributes: {
      pageName: this.paymentOptionsPage
    },
    state: {
      show: this.showLabelPaymentOptions,
      id: accountId,
      accNo: accLastFourDigit
    }
  });
 
}

//used to redirect on Rewards page by Prajakta on 23/11/2021 user story:9217
redirectToRewardsPage(event){
  event.preventDefault();
  var accountId=event.currentTarget.dataset.id;
  var accLastFourDigit = event.currentTarget.dataset.accum;

  this[NavigationMixin.Navigate]({
    type: "comm__namedPage",
    attributes: {
      pageName: this.rewardsPage
    },
    state: {
      show: this.showLabelRewards,
      id: accountId,
      accNo: accLastFourDigit
    }
  });
}
/**Start us:63071  */
getTooltipData(){
    gettooltipDisplay({  })
    .then((result) => {
      if (result != undefined && result != null) {
         this.catcardTooltip=result;
        
      }
      this.isSpinner = false;
    })
    .catch((error) => {
      this.isSpinner = false;
    });
}
mouseActionOnIcon(){
       this.toggleToolTip();
}
toggleToolTip(){
if(this.showTooltip){
    this.showTooltip = false;
} else{
    this.showTooltip = true;
}
}

handleMouseOver(event) {
  const accountId = event.currentTarget.dataset.accountid;
  this.updateTooltipVisibility(accountId, true);
}

handleMouseOut(event) {
  const accountId = event.currentTarget.dataset.accountid;
  this.updateTooltipVisibility(accountId, false);
}

updateTooltipVisibility(accountId, value) {
  this.allAccounts = this.allAccounts.map(acc => {
      return acc.Id === accountId
          ? { ...acc, showTooltip: value }
          : { ...acc, showTooltip: false };rs
  });
}
/**end us:63071 */
}