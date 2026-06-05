import { LightningElement, wire, api, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import CATCARD from "@salesforce/resourceUrl/GC_CA_CatCardPromotionalImage";
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import { loadScript } from 'lightning/platformResourceLoader';
import LIB_PHONE_NUMBER from '@salesforce/resourceUrl/libphonenumberjsmax'

import CONTACT_OBJECT from '@salesforce/schema/Contact';
import MOBILE_COUNTRY_CODE_FIELD from '@salesforce/schema/Contact.Mobile_Country_Code__c';

import catcard_AutoPay from "@salesforce/label/c.GC_AutoPay_CatCard";
import Enroll_Header from "@salesforce/label/c.GC_Autopay_CatcardEnrollHeader";
import Enroll_Content from "@salesforce/label/c.DB_Enroll2";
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
import MinimiserField from "@salesforce/label/c.GC_AutoPay_MinimiserField";//US:65404


import UpdateForCancelAutoPay from "@salesforce/apex/GC_AutoPaySideBarMenuController.UpdateForCancelAutoPay";
import getCatCardAccounts1 from "@salesforce/apex/GC_AutoPaySideBarMenuController.getCatCardAccounts1";
import getLegalVerbiage from "@salesforce/apex/GC_AutoPaySideBarMenuController.getLegalVerbiage";

import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
//add bank account info
import CPImages from "@salesforce/resourceUrl/CPImages";
import CheckLoginUserCountry from "@salesforce/apex/GC_AutoPaySideBarMenuController.CheckLoginUserCountry";

import Duplicate_PrimaryMessage from "@salesforce/label/c.GC_AutoPay_Duplicate_PrimaryMessage";
import Duplicate_SecondaryMessage from "@salesforce/label/c.GC_AutoPay_Duplicate_SecondaryMessage";


const columns = [
  {
    label: AccountName_Field,
    fieldName: 'accfinalName',
    type: 'text',
    wrapText: true,
  },
  {
    label: PaymentDue_Field,
    fieldName: 'paymentDueDate',
    type: 'date',
    typeAttributes: {
      timeZone: "GMT"
    },
  },
  {
    label: MinimumDue_Field,
    fieldName: 'minimumDue',
    type: 'currency',
    typeAttributes: {
      currencyCode: {
        fieldName: 'CurrencyIsoCode'
      },
      currencyDisplayAs: "code",
      style: "currency",
    }
  }
]


export default class Gc_AutoPay_CatCardSummary extends NavigationMixin(LightningElement) {

  @track error;
  @api columnsList = columns;
  displayTable = false;
  @track notenrolledlist = [];
  @track enrolledlist = [];
  @track selectedRowDetailsNotEnrolled = [];
  @track selectedRowDetailsEnrolled = [];
  @api modalPopUpData = [];
  @track cbatrack = false;
  //Enroll button elements
  @track EnrollModelPopUpOpen = false;
  EnrollSubmitModelPopUpOpen = false;
  @track ModalAccountData = [];
  @track selectedRows = [];
  ModalAccountName = '';
  ModalAccountNumber = '';
  rowSelectionFornotenrolled = "NotEnrolledCatdata";
  rowSelectionForenrolled = "EnrolledCatdata";
  contactSupportPage = 'contactsupport';
  //Cancel auto pay elements
  @track cancelModelPopUpOpen = false;
  @track cancelmodalPopUpData = [];
  @track cancelYesModelPopUpOpen = false;
  @track selectionrows = [];
  //Generic Datatable Elements
  loadSpinners = true;
  isBlankDataFound = false;
  isSearch = false;
  isPageSizeVisible = false;
  showTitle = true;
  peginationVisibleInDataTable = false;
  perpageNotEnrolled;
  perpageEnrolled;
  useCustomDataTypes = true;
  amountPassDueChecking = false;
  passDueicon = CATCARD + "/passDueIconImage.png";
  //Change Bank Account Elements(CBA) Elements
  @track CBAModelPopUpOpen = false;
  @track CBASubmitPopupOpen = false;
  @track CBAData = [];
  FirstNameInput = "";
  lastNameInput = "";
  EmailInput = "";
  @track MobileNoInput;
  CountryCodeInput = "";
  @track firstNameRequired = false;
  @track LastNamerequired = false;
  @track emailrequired = false;
  @track mobileNumberRequired = false;
  @track mobileCountryCodeRequired = false;
  //validaiton mobile elements
  @track isMobileInvalid = false;
  mobileFieldClass = "slds-form-element_1-col";
  mobileFieldError = "";
  @track mobile;
  //Add bank account info
  tableTitle = '';
  usIMG = CPImages + '/Check_US.PNG';
  LogInUserCountryCheckingUS = false;
  @track LogInUserCountryCheckingCA = false;
  LogInUserCountryCheckingAU = false;
  australiaView = false;
  AuButtons = false;
  AcctName = '';
  BankName = '';
  TransitRoutingNumber = '';
  AcctNumber = '';
  ConfirmAcctNumber = '';
  AcctNumbermask = '';
  ConfirmAcctNumbermask = '';
  AcctNumberencrypted = '';
  ConfirmAcctNumberencrypted = '';
  SpecialInstrucitons = '';
  @track checingAcctValue = false;
  @track CatFinancialChekBox = false;
  @track AcctNameRequired = false;
  @track BankNamerequired = false;
  @track TransitRoutingNumberRequired = false;
  @track AcctNumberRequired = false;
  @track ConfirmAcctNumberRequired = false;
  @track checingAcctValuerequired = false;
  @track CatFinancialChekBoxRequired = false;
  enrolltitle = '';
  enrolltitleCA = '';
  PrimaryMessage = '';
  SecondaryMessage = '';
  manageTitle = false;
  canceleventValue = false;
  authorizeCatFinancialField = '';
  isLoaded = true;
  // LogInUserCountryChecking=true;
  // Labels
  headerlables = {
    Enroll_Header, catcard_AutoPay, Enroll_Content, NotEnrolled, Enrolled,
    CancelDirectPay, ChangeBankAccount, Needtodo, Enroll,
    AccountName_Field, PaymentDue_Field, StatementBalance_Field, MinimumDue_Field,
    AccountPassDueMessage, EnrollRequestMessage, EnrollConfirmationMessage, Exit,
    Cancel, ValidationMessage, popupHeader, PopupPrimaryMessage, PopupSecondaryMessage,
    No, Yes, YesPrimaryMessage, YesSecondaryMessage, Close,
    CBA_header, CBA_ValidaitonMsg, CBA_SubHeader, CBA_FirstNameReq, CBA_LastNameReq, CBA_EmailReq, CBA_mobileNoReq,
    CBA_FirstName, CBA_LastName, CBA_Email, CBA_mobile, CBA_Cancel, CBA_Submit, CBA_PrimaryMsg, CBA_SecondaryMsg,
    EnrollSubHeader, EnrollErrorMsg1, EnrollErrorMsg2,MinimiserField
  }
    /**US:65404 Starts */
    extraColumn = { label: MinimiserField,
                    fieldName: 'InterestMinimiser',
                    type: 'currency',
                    initialWidth: 200,
                    typeAttributes: {
                      currencyCode: {
                        fieldName: 'CurrencyIsoCode'
                      },
                      currencyDisplayAs: "code",
                      style: "currency",
                    }
                  }
    /**US:65404 Ends */
  @track showExtraColumn = false;

  // headercheck= EnrollSubHeader;
  connectedCallback() {
    this.getUserCountry();
    loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
    this.getcardsummarydatatable();
    this.getLegalDocverbiage();

  }

  reloadDataTableGeneric(title, data) {
    //console.log('Reloading DataTableGeneric with: ' + JSON.stringify(data));
    const dataTableGeneric = this.template.querySelector('[data-title="' + title + '"]');
    // dataTableGeneric.resetData();
    dataTableGeneric.initDataLoad(data, true);
  }

  //to show error message
  showErrorToast(message) {
    const evt = new ShowToastEvent({
      message: message,
      variant: "error",
      mode: "sticky"
    });
    this.dispatchEvent(evt);
  }

  //datatable
  getcardsummarydatatable() {
    getCatCardAccounts1({})
      .then((result) => {
        if (result != undefined && result != null) {
          this.notenrolledlist = result.enrollList;
          this.perpageNotEnrolled = this.notenrolledlist.length;
          this.enrolledlist = result.denrollList;
          this.perpageEnrolled = this.enrolledlist.length;
          this.reloadDataTableGeneric(this.headerlables.NotEnrolled, this.notenrolledlist);
          this.reloadDataTableGeneric(this.headerlables.Enrolled, this.enrolledlist);
          this.error = undefined;
        }
        else if (error) {
          this.error = result.error;
        }
      })
  }
  //Not enrolled table handle row event
  handleRowSelectNotenrolled(event) {
    this.selectedRowDetailsNotEnrolled = event.detail.selectedRowDetails;
    if (this.selectedRowDetailsNotEnrolled.length > 0) {
      for (const row of this.selectedRowDetailsNotEnrolled) {
        if (row.directdebit == false && row.accountPastDue > 0) {
          this.amountPassDueChecking = true;
        }
      }
    }
    else {
      this.amountPassDueChecking = false;
    }
  }

  //Enroll button code starts here - US - 18407
  EnrollOpenModelPopUp(event) {

    if (this.selectedRowDetailsNotEnrolled.length == 0 && this.selectedRowDetailsEnrolled.length > 0) {
      this.showErrorToast(EnrollErrorMsg1);
      // console.log('Error 1');
    }
    if (this.selectedRowDetailsEnrolled.length == 0 && this.selectedRowDetailsNotEnrolled.length == 0) {
      this.showErrorToast(EnrollErrorMsg2);
      // console.log('Error 1');
    }
    if (this.selectedRowDetailsNotEnrolled.length > 0 && this.selectedRowDetailsEnrolled.length == 0) {
      // let child = this.template.querySelector('c-gc-_-c-a-_-Autopay-_-add-bank-info-modal');
      // child.callFromParent(EnrollSubHeader);
      // console.log('enroll heading 269 '+EnrollSubHeader);
      this.enrolltitle = EnrollSubHeader;
      this.PrimaryMessage = EnrollRequestMessage;
      this.SecondaryMessage = EnrollConfirmationMessage;
      // console.log('selected row data '+JSON.stringify(this.selectedRowDetailsNotEnrolled));
      CheckLoginUserCountry({})
        .then((result) => {
          //  console.log('log in country '+result);
          if (result == 'US') {
            this.LogInUserCountryCheckingUS = true;
          }
          else if (result == 'CA') {
            this.LogInUserCountryCheckingCA = true;
          }
          else if (result.error) {
            // console.log('country check for CA and US error '+this.error);
            this.error = result.error;
          }
          else if (result == 'AU') {
            this.LogInUserCountryCheckingAU = true;
            // console.log('AU User ');
          }

        })
      const acctName = event.detail.selectedRowDetailsNotEnrolled;
      this.modalPopUpData = this.selectedRowDetailsNotEnrolled.filter(x => x.Name == acctName);
      let strres = [];
      this.modalPopUpData.forEach((mpd) => {
        let acd = { ...mpd };
        strres.push(acd);
      })
      this.ModalAccountData = strres;
      //  console.log('selected acct data 294 '+JSON.stringify(this.ModalAccountData));
      // const objChild = this.template.querySelector('c-gc-_-c-a-_-Autopay-_-add-bank-info-modal');
      // objChild.addAccountToList(this.ModalAccountData);
    }
  }
  //Enroll button code ends here - US - 18407
  navigateToContactSupportPage() {
    this[NavigationMixin.Navigate]({
      type: "comm__namedPage",
      attributes: {
        pageName: this.contactSupportPage
      },
    });
  }
  //enrolled table handle row
  handleRowSelectenrolled(event) {
    this.selectedRowDetailsEnrolled = event.detail.selectedRowDetails;
  }

  //Cancel auto pay code starts here - US - 18605
  CancelOpenModel(event) {
    if (this.selectedRowDetailsNotEnrolled.length > 0 && this.selectedRowDetailsEnrolled.length == 0) {
      this.showErrorToast(ValidationMessage);
    }
    if (this.selectedRowDetailsNotEnrolled.length == 0 && this.selectedRowDetailsEnrolled.length > 0) {
      this.cancelModelPopUpOpen = true;
      this.PrimaryMessage = YesPrimaryMessage;
      this.SecondaryMessage = YesSecondaryMessage;
      this.enrolltitle = Cancel;
      const CancelAccDetails = event.detail.selectedRowDetailsEnrolled;
      this.cancelmodalPopUpData = this.selectedRowDetailsEnrolled.filter(x => x.Name == CancelAccDetails);
      let strres = [];
      this.cancelmodalPopUpData.forEach((mpd) => {
        let acd = { ...mpd };
        strres.push(acd);
      })
      this.cancelmodalPopUpData = strres;
    }


  }
  canceldispatchevt() {
    // console.log('heloo checking');
    this.dispatchEvent(new CustomEvent("cancelevent", { detail: true }));

  }
  CancelOpenModelno(event) {
    this.cancelModelPopUpOpen = false;
    const dataTableGeneric = this.template.querySelector('[data-title="' + this.headerlables.Enrolled + '"]');
    dataTableGeneric.resetSelectedRows(event);
  }
  CancelOpenModelyes(event) {
    this.cancelModelPopUpOpen = false;
    this.isLoaded = false;
    UpdateForCancelAutoPay({ returnacctlist: JSON.stringify(this.cancelmodalPopUpData) })
      .then((result) => {
        let success = result;
        if (success) {
          this.isLoaded = true;
          this.cancelYesModelPopUpOpen = true;
          // console.log('[SB] case created');
        } else {
          this.isLoaded = true;
          const evt = new ShowToastEvent({
            title: Duplicate_PrimaryMessage,
            message: Duplicate_SecondaryMessage,
            variant: "error",
            mode: "sticky"
          });
          this.dispatchEvent(evt);
          const dataTableGeneric = this.template.querySelector('[data-title="' + this.headerlables.Enrolled + '"]');
          dataTableGeneric.resetSelectedRows(event);
          this.cancelYesModelPopUpOpen = false;
        }
      })
      .catch(error => {
        // console.log('result response error 368 ' + JSON.stringify(error));
      });

  }
  cancelevent(event) {
    // console.log('cancel event 374 '+event.detail);
    this.canceleventValue = event.detail;
    if (this.canceleventValue == true) {
      this.LogInUserCountryCheckingAU = false;
      this.LogInUserCountryCheckingUS = false;
      this.selectedRowDetailsEnrolled = [];
      this.selectedRowDetailsNotEnrolled = [];
      this.amountPassDueChecking = false;
      this.LogInUserCountryCheckingCA = false;
      // console.log('title 399 '+CBA_SubHeader);
      // console.log('title 400'+this.enrolltitle);
      if (this.enrolltitle == CBA_SubHeader || this.enrolltitle == Cancel) {
        // console.log('cancel event 394 if');
        const dataTableGeneric = this.template.querySelector('[data-title="' + this.headerlables.Enrolled + '"]');
        dataTableGeneric.resetSelectedRows(event);
      }
      else if (this.enrolltitle == EnrollSubHeader) {
        // console.log('cancel event 394 if else ');
        const dataTableGeneric1 = this.template.querySelector('[data-title="' + this.headerlables.NotEnrolled + '"]');
        dataTableGeneric1.resetSelectedRows(event);
      }
      this.canceleventValue = false;

    }
  }
  CBAopenModal(event) {
    // console.log('cba modal called');
    if (this.selectedRowDetailsNotEnrolled.length > 0 && this.selectedRowDetailsEnrolled.length == 0) {
      this.showErrorToast(CBA_ValidaitonMsg);
    }
    if (this.selectedRowDetailsNotEnrolled.length == 0 && this.selectedRowDetailsEnrolled.length > 0) {
      this.enrolltitle = CBA_SubHeader;
      this.PrimaryMessage = CBA_PrimaryMsg;
      this.SecondaryMessage = CBA_SecondaryMsg;
      const CBAAccDetails = event.detail.selectedRowDetailsEnrolled;
      // this.selectedRowDetailsEnrolled=event.detail.selectedRowDetailsEnrolled;
      this.CBAData = this.selectedRowDetailsEnrolled.filter(x => x.Name == CBAAccDetails);
      let strres = [];
      this.CBAData.forEach((mpd) => {
        let acd = { ...mpd };
        strres.push(acd);
      })
      this.CBAData = strres;
      this.selectedRowDetailsNotEnrolled = this.CBAData;
      this.tableTitle = this.headerlables.Enrolled;
      // console.log('selected row data '+JSON.stringify(this.selectedRowDetailsNotEnrolled));
      CheckLoginUserCountry({})
        .then((result) => {
          // console.log('log in country '+result);
          if (result == 'US') {
            this.LogInUserCountryCheckingUS = true;
            // console.log('country check for US '+this.LogInUserCountryCheckingUS);

          }
          else if (result == 'CA') {
            this.LogInUserCountryCheckingCA = true;
            // console.log('country check for CA '+this.LogInUserCountryCheckingCA);

          }
          else if (result.error) {
            this.error = result.error;
            // console.log('country check for CA and US error '+this.error);
          }
          else if (result == 'AU') {
            this.LogInUserCountryCheckingAU = true;
            this.manageTitle = true;
            // console.log('AU User ');
          }

        })
    }

  }
  //User Story - 24299 - Update Label to custom object for Legal Verbiage
  getLegalDocverbiage() {
    getLegalVerbiage({})
      .then((result) => {
        let authorizeCatFinancialField1 = result;
        // console.log('authorze fld '+this.authorizeCatFinancialField);
        this.authorizeCatFinancialField = authorizeCatFinancialField1.replace(/(<([^>]+)>)/gi, "");
      })
      .catch(error => {
        // console.log('result response error  ' + JSON.stringify(error));
      });
  }


  getUserCountry() {
    CheckLoginUserCountry({})
      .then((result) => {
        if (result == 'AU') {
          console.log('AU country');
          this.australiaView = true;
          this.showExtraColumn = true;
          this.setExtraColumn();
          this.displayTable = true;
          // columns.push({
          //   label: 'Amount due to minimise interest charges',
          //   fieldName: 'conditionalField',
          //   type: 'text',
          //   initialWidth: 200
          // });
          // this.columnsList = columns;
          // console.log('this.columns' + JSON.stringify(this.columnsList));

        }
        else{
          this.displayTable = true;
        }
      })
  }

  setExtraColumn() {
    this.columnsList = [...columns];
    if(this.showExtraColumn) {
      this.columnsList.push(this.extraColumn);
    }
    // console.log(this.columnsList);
  }

}