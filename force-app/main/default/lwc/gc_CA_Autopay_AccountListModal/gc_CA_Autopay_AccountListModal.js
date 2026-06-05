import { LightningElement,api,wire,track } from 'lwc';

import catcard_AutoPay from "@salesforce/label/c.GC_AutoPay_CatCard";
import Enroll_Header from "@salesforce/label/c.GC_Autopay_CatcardEnrollHeader";
import Enroll_Content from "@salesforce/label/c.DB_Enroll";
import NotEnrolled from "@salesforce/label/c.DB_Not_Enrolled";
import Enrolled from "@salesforce/label/c.DB_Enrolled";
import CancelDirectPay from "@salesforce/label/c.Cancel_Direct_Pay";
import ChangeBankAccount from "@salesforce/label/c.Change_Bank_Account";
import Needtodo from "@salesforce/label/c.GC_Autopay_CatcardNeedtodo";
import Enroll from "@salesforce/label/c.Enroll";
import AccountName_Field from "@salesforce/label/c.GC_Autopay_AccountName";
import PaymentDue_Field from "@salesforce/label/c.GC_Autopay_PaymentDueDate";
import StatementBalance_Field from "@salesforce/label/c.GC_Autopay_StatementBalance";
import MinimumDue_Field from "@salesforce/label/c.GC_Autopay_MinimumDue";
import AccountPassDueMessage from "@salesforce/label/c.GC_Autopay_AccountPassDueMessage";
import EnrollRequestMessage from "@salesforce/label/c.GC_Autopay_EnrollRequestMessage";
import EnrollConfirmationMessage from "@salesforce/label/c.GC_Autopay_EnrollConfirmationMessage";
import EnrollSubHeader from "@salesforce/label/c.GC_AutoPay_Enroll_SubHeader";
import EnrollErrorMsg1 from "@salesforce/label/c.GC_AutoPay_Enroll_ErrorMsg1";
import EnrollErrorMsg2 from "@salesforce/label/c.GC_AutoPay_Enroll_ErrorMsg2";
import Exit from "@salesforce/label/c.GC_Autopay_Exit";
import Cancel from "@salesforce/label/c.GC_AutoPay_CatCard_Cancel";
import ValidationMessage from "@salesforce/label/c.GC_AutoPay_Cancel_ValidationMessage";
import popupHeader from "@salesforce/label/c.GC_AutoPay_Cancel_PopupHeader";
import PopupPrimaryMessage from "@salesforce/label/c.GC_AutoPay_Cancel_PopupPrimaryMessage";
import PopupSecondaryMessage from "@salesforce/label/c.GC_AutoPay_Cancel_PopupSecondaryMessage";
import No from "@salesforce/label/c.GC_AutoPay_Cancel_No";
import Yes from "@salesforce/label/c.GC_AutoPay_Cancel_Yes";
import YesPrimaryMessage from "@salesforce/label/c.GC_AutoPay_Cancel_YesPrimaryMessage";
import YesSecondaryMessage from "@salesforce/label/c.GC_AutoPay_Cancel_YesSecondaryMessage";
import Close from "@salesforce/label/c.GC_AutoPay_CatCard_Close";
import CBA_header from "@salesforce/label/c.GC_AutoPay_ChangeBankAccount";
import CBA_ValidaitonMsg from "@salesforce/label/c.GC_AutoPay_CBAValidationMsg";
import CBA_SubHeader from "@salesforce/label/c.GC_AutoPay_CBA";
import CBA_FirstNameReq from "@salesforce/label/c.GC_AutoPay_CBA_FirstNameReq";
import CBA_LastNameReq from "@salesforce/label/c.GC_AutoPay_LastNameReq";
import CBA_EmailReq from "@salesforce/label/c.GC_AutoPay_CBA_EmailReq";
import CBA_mobileNoReq from "@salesforce/label/c.GC_AutoPay_CBA_mobileNoReq";
import CBA_FirstName from "@salesforce/label/c.GC_AutoPay_CBA_FirstName";
import CBA_LastName from "@salesforce/label/c.GC_AutoPay_CBA_LastName";
import CBA_Email from "@salesforce/label/c.GC_AutoPay_CBA_Email";
import CBA_mobile from "@salesforce/label/c.GC_AutoPay_CBA_mobile";
import CBA_Cancel from "@salesforce/label/c.GC_AutoPay_CBA_Cancel";
import CBA_Submit from "@salesforce/label/c.GC_AutoPay_CBA_Submit";
import CBA_PrimaryMsg from "@salesforce/label/c.GC_AutoPay_CBA_PrimaryMsg";
import CBA_SecondaryMsg from "@salesforce/label/c.GC_AutoPay_CBA_SecondaryMsg";


export default class Gc_CA_Autopay_AccountListModal extends LightningElement {
    // @api EnrollSubmitModelPopUpOpen;
    @track EnrollModelPopUpOpen=false;
     EnrollSubmitModelPopUpOpen =true;
     @api AccountInfo;
     @api acdata=[];
     modalPopUpData=[];
     @api accountHeader;
    //  @track acdata;
    ModalAccountData =[];
    ModalAccountName='';
    ModalAccountNumber='';
    @api primmsg;
    @api secondmsg;
    
    
     headerlables = {
      Enroll_Header, catcard_AutoPay, Enroll_Content,NotEnrolled,Enrolled,
      CancelDirectPay,ChangeBankAccount,Needtodo,Enroll,
      AccountName_Field,PaymentDue_Field,StatementBalance_Field, MinimumDue_Field,
      AccountPassDueMessage,EnrollRequestMessage,EnrollConfirmationMessage,Exit,
      Cancel,ValidationMessage,popupHeader,PopupPrimaryMessage,PopupSecondaryMessage,
      No,Yes,YesPrimaryMessage,YesSecondaryMessage,Close,
      CBA_header,CBA_ValidaitonMsg,CBA_SubHeader,CBA_FirstNameReq,CBA_LastNameReq,CBA_EmailReq,CBA_mobileNoReq,
      CBA_FirstName,CBA_LastName,CBA_Email,CBA_mobile,CBA_Cancel,CBA_Submit,CBA_PrimaryMsg,CBA_SecondaryMsg,
      EnrollSubHeader,EnrollErrorMsg1,EnrollErrorMsg2
    }
   
        
    
      EnrollExitButton(event){
        //console.log('ac data '+JSON.stringify(this.acdata));
        this.amountPassDueChecking=false;
       this.EnrollSubmitModelPopUpOpen=false;
       this.canceldispatchevt();
      }
      canceldispatchevt()
       {
        this.dispatchEvent(new CustomEvent("cancelevent",{detail:true}));

       }
	
}