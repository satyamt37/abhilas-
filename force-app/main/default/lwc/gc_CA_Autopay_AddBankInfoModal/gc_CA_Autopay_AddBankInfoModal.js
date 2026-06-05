import { LightningElement,wire,track,api } from 'lwc';
import CPImages from "@salesforce/resourceUrl/CPImages";
import MaskingAcctNumber from "@salesforce/apex/GC_AutoPaySideBarMenuController.MaskingAcctNumber";
import EncryptAcctNumber from "@salesforce/apex/GC_AutoPaySideBarMenuController.EncryptAcctNumber";
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
//labels
import CBA_Submit from "@salesforce/label/c.GC_AutoPay_CBA_Submit";
import Close from "@salesforce/label/c.GC_AutoPay_CatCard_Close";
import Enroll from "@salesforce/label/c.Enroll";
import AcctName from "@salesforce/label/c.GC_AutoPay_AcctName";
import AcctName_Req from "@salesforce/label/c.GC_AutoPay_AcctName_Req";
import CheckingAccount from "@salesforce/label/c.GC_AutoPay_CheckingAccount";
import CheckingAccount_Req from "@salesforce/label/c.GC_AutoPay_CheckingAccount_Req";
import BankName from "@salesforce/label/c.GC_AutoPay_BankName";
import BankName_Req from "@salesforce/label/c.GC_AutoPay_BankName_Req";
import TransitNumber from "@salesforce/label/c.GC_AutoPay_TransitNumber";
import TransitNumber_Req from "@salesforce/label/c.GC_AutoPay_TransitNumber_Req";
import AccoutNumber from "@salesforce/label/c.GC_AutoPay_AccoutNumber";
import AccoutNumber_Req from "@salesforce/label/c.GC_AutoPay_AccoutNumber_Req";
import AccountNumber_Confirm from "@salesforce/label/c.GC_AutoPay_AccountNumber_Confirm";
import SpecialInstructions from "@salesforce/label/c.GC_AutoPay_SpecialInstructions";
import authorizeCatFinancial_Req from "@salesforce/label/c.GC_AutoPay_authorizeCatFinancial_Req";
import AccountNumberMisMatching from "@salesforce/label/c.GC_AutoPay_AccountNumberMisMatching";
import Plse_entr_valid_transt_routing_num from "@salesforce/label/c.Plse_entr_valid_transt_routing_num";

import USUpdateForChangeBankAccount from "@salesforce/apex/GC_AutoPaySideBarMenuController.USUpdateForChangeBankAccount";
import Duplicate_PrimaryMessage from "@salesforce/label/c.GC_AutoPay_Duplicate_PrimaryMessage";
import Duplicate_SecondaryMessage from "@salesforce/label/c.GC_AutoPay_Duplicate_SecondaryMessage";


export default class Gc_CA_Autopay_AddBankInfoModal extends LightningElement {
    usIMG=  CPImages + '/Check_US.PNG';
    @api LogInUserCountryCheckingUS;
     @api enrollHeader;
     @api enrollSelectedData=[];
     @api tableTitle;
     accountData=[];
     enrollSubHeader='';
     cancelmodalPopUpData=[];
    @api acdata;
    @track acdata;
    @api primmsg;
    @api secondmsg;
    fmsg='';
    smsg='';
     LogInUserCountryChecking=true;
    AcctName='';
    BankName='';
    TransitRoutingNumber='';
    AcctNumber='';
    ConfirmAcctNumber='';
    AcctNumbermask='';
    ConfirmAcctNumbermask='';
    AcctNumberencrypted='';
    ConfirmAcctNumberencrypted='';
    SpecialInstrucitons='';
    @api authorizeCatFinancial;
    @track checingAcctValue=false;
    @track CatFinancialChekBox=false;
    @track AcctNameRequired=false;
    @track BankNamerequired=false;
    @track TransitRoutingNumberRequired=false;
    @track AcctNumberRequired=false;
    @track ConfirmAcctNumberRequired=false;
    @track checingAcctValuerequired=false;
    @track CatFinancialChekBoxRequired=false;
    canceleventValue=false;
    isLoaded=true;
    //enrollSubmit modall popup
    EnrollSubmitModelPopUpOpen=false;
    transitmsg=false;
    Requiredlables = {
      Close,Enroll,AcctName,AcctName_Req,CheckingAccount,CheckingAccount_Req,
      BankName,BankName_Req,TransitNumber,TransitNumber_Req,AccoutNumber,AccoutNumber_Req,
      AccountNumber_Confirm,SpecialInstructions,
      authorizeCatFinancial_Req,AccountNumberMisMatching,Plse_entr_valid_transt_routing_num,CBA_Submit}
      
       AcctNamechange(event)
       {
         this.AcctName=event.target.value;
         if(this.AcctName==null||this.AcctName =='')
         {
              this.AcctNameRequired=true;
         }
         else{
           this.AcctNameRequired=false;
         }
 
       }
       checingAcctValuemethod(event)
       {
         this.checingAcctValue=event.target.checked;         
       }
       BankNamechange(event)
       {
            this.BankName=event.target.value;
            if(this.BankName==null||this.BankName =='')
            {
                 this.BankNamerequired=true;
            }
            else{
              this.BankNamerequired=false;
            }
    
       }
       TransitRoutingNumberchange(event)
       {
            this.TransitRoutingNumber=event.target.value;
            // console.log(this.TransitRoutingNumber.length);
            if(this.TransitRoutingNumber.length<9 && this.TransitRoutingNumber.length>=1)
            {
                  this.transitmsg=true;
            }
            else{
              this.transitmsg=false;
            }
            if(this.TransitRoutingNumber==null||this.TransitRoutingNumber =='')
              {
                    this.TransitRoutingNumberRequired=true;
              }
            else{
              this.TransitRoutingNumberRequired=false;
            }
       }
       AcctNumberchange(event)
       {
            this.AcctNumber=event.target.value;
       }
       AcctNumberBlur(event)
       {
        if(this.AcctNumber==null||this.AcctNumber =='')
        {
             this.AcctNumberRequired=true;
        }
        else{
          this.AcctNumberRequired=false;
        }   
         MaskingAcctNumber({AcctNumber:this.AcctNumber})
         .then((result)=>{
          this.AcctNumbermask=result;
          // console.log('masked number 162 '+this.AcctNumbermask);
         })
         EncryptAcctNumber({AcctNumber:this.AcctNumber})
         .then((result)=>{
          this.AcctNumberencrypted=result;
          })
 
       }
       AccoutNumberRemove()
       {
          this.AcctNumber='';
          this.AcctNumbermask='';
       }
       ConfirmAcctNumberchange(event)
       {
            this.ConfirmAcctNumber=event.target.value;
       }
       ConfirmAcctNumberBlur(event)
       {
        if(this.ConfirmAcctNumber==null||this.ConfirmAcctNumber =='')
        {
             this.ConfirmAcctNumberRequired=true;
        }
        else{
          this.ConfirmAcctNumberRequired=false;
        }   
         MaskingAcctNumber({AcctNumber:this.ConfirmAcctNumber})
         .then((result)=>{
          this.ConfirmAcctNumbermask=result;
          // console.log('masked number 179 '+this.ConfirmAcctNumbermask);
 
         })
         EncryptAcctNumber({AcctNumber:this.ConfirmAcctNumber})
         .then((result)=>{
          this.ConfirmAcctNumberencrypted=result;
          })
 
       }
       ConfirmAccoutNumberRemove()
       {
        this.ConfirmAcctNumber='';
        this.ConfirmAcctNumbermask='';
       }
       SpecialInstrucitonschange(event)
       {
         this.SpecialInstrucitons=event.target.value;
       }
       CatFinancialChekBoxmethod(event)
       {
         this.CatFinancialChekBox=event.target.checked;
       }
       
       canceldispatchevt()
       {
        this.dispatchEvent(new CustomEvent("cancelevent",{detail:true}));

       }
       AddbankInfoCancel(event)
       {
         this.LogInUserCountryChecking=false;
         this.AcctName='';
         this.BankName='';
         this.AcctNumber=''
         this.ConfirmAcctNumber='';
         this.AcctNumbermask='';
         this.ConfirmAcctNumbermask='';
         this.checingAcctValue=false;
         this.CatFinancialChekBox=false;
         this.TransitRoutingNumber='';
         this.AcctNameRequired=false;
         this.BankNamerequired=false;
         this.TransitRoutingNumberRequired=false;
         this.AcctNumberRequired=false;
         this.ConfirmAcctNumberRequired=false;
         this.checingAcctValuerequired=false;
         this.CatFinancialChekBoxRequired=false;
         this.transitmsg=false;
         this.canceldispatchevt();
 
       }
       AddbankInfoSubmit(event)
       {
        if(this.AcctNumber != this.ConfirmAcctNumber)
        {
            const evt = new ShowToastEvent({
              message: AccountNumberMisMatching,
              variant: "error",
              mode: "sticky"
            });
            this.dispatchEvent(evt);
        }
        else
        {
          this.AcctNameRequired = this.AcctName == '' ? true : false;
          this.checingAcctValuerequired = this.checingAcctValue == '' ? true : false;
          this.BankNamerequired = this.BankName == '' ? true : false;
          this.TransitRoutingNumberRequired = this.TransitRoutingNumber == '' ? true : false;
          this.AcctNumberRequired = this.AcctNumber == '' ? true : false;
          this.ConfirmAcctNumberRequired = this.ConfirmAcctNumber == '' ? true : false;
          this.CatFinancialChekBoxRequired = this.CatFinancialChekBox == '' ? true : false;
          if(this.AcctNameRequired||this.checingAcctValuerequired||this.BankNamerequired||
            this.TransitRoutingNumberRequired ||this.AcctNumberRequired||this.ConfirmAcctNumberRequired||
            this.CatFinancialChekBoxRequired||this.transitmsg)
          {
             // console.log('error');
          }
          else
          { 
            this.isLoaded=false;
                    this.fmsg=this.primmsg;
                    this.smsg=this.secondmsg;
                    this.enrollSubHeader=this.enrollHeader;
                    this.accountData=this.enrollSelectedData;
                    this.LogInUserCountryChecking=false;
                    // this.AccountNumberMatches();
                    USUpdateForChangeBankAccount({
                      returnacctlist : JSON.stringify(this.enrollSelectedData),
                      AcName:this.AcctName,
                      checkacctCheckBox:this.checingAcctValue,
                      BName:this.BankName,
                      TransitNumber:this.TransitRoutingNumber,
                      Acnumber:this.AcctNumberencrypted,
                      confirmAcNumber:this.ConfirmAcctNumberencrypted,
                      SI:this.SpecialInstrucitons,
                      catcheckBox:this.CatFinancialChekBox,
                      DescriptionTitle:this.enrollHeader
                    })
                    .then(result => {
                     // console.log('[SB] USUpdateForChangeBankAccount::result: ' + result);
                      let success = result;
                      if (success) {
                        this.isLoaded=true;
                         this.EnrollSubmitModelPopUpOpen = true;
                      //  console.log('[SB] case created');
                      } 
                      else {
                        this.isLoaded=true;
                        const evt = new ShowToastEvent({
                          title: Duplicate_PrimaryMessage,
                          message: Duplicate_SecondaryMessage,
                          variant: "error",
                          mode: "sticky"
                        });
                        this.dispatchEvent(evt);
                        this.EnrollSubmitModelPopUpOpen = false;
                        this.canceldispatchevt();
                      }
                    })
                    .catch(error => {
                      this.error = error;
                    });

                    //  this.EnrollModelPopUpOpen=false;
                    // console.log('new popup '+this.EnrollSubmitModelPopUpOpen);
                    // console.log('enrollSelectedData'+JSON.stringify(this.accountData));
            }
          }  
        }
       cancelevent(event)
       {
        //  // console.log('cancel event 374 '+event.detail);
         this.canceleventValue=event.detail;
         this.canceldispatchevt();
        //  if(this.canceleventValue==true)
       }
       
}