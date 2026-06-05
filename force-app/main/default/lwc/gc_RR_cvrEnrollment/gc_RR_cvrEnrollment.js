import { LightningElement, track, api, wire} from "lwc";

import {getRecord} from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';
import NAME_FIELD from '@salesforce/schema/User.Name';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CurrentPageReference  } from 'lightning/navigation';
import { NavigationMixin  } from 'lightning/navigation';
import Facsimile_Number__c from "@salesforce/schema/Lead.Facsimile_Number__c";
import USER_REQUESTED_DELETE_DATE_FIELD from '@salesforce/schema/User.GC_Requested_Delete_MyAccount_Date__c';

import loadingText from "@salesforce/label/c.Loading";
import link_contract from "@salesforce/label/c.GC_CA_Link_Contract";
import required_field_star from "@salesforce/label/c.GC_RequiredField";
import register_your_info from "@salesforce/label/c.GC_Register_YourInfo";
import welcome_prompt from "@salesforce/label/c.GC_WelcomeMessage";
import welcome_message from "@salesforce/label/c.GC_MCF_Welcome_Email_Subject";
import applycredit_title from "@salesforce/label/c.GC_LoggedOut_Tile4_Title";
import applycredit_descr from "@salesforce/label/c.GC_CreditApp_Descr";
import applycardcredit_title from "@salesforce/label/c.GC_ApplyForCatCard";
import applycardcredit_descr from "@salesforce/label/c.GC_CreditApp_Descr";
import catcard_title from "@salesforce/label/c.GC_CA_LinkaCatCard";
import catcard_descr from "@salesforce/label/c.GC_CatCard_Descr";
import contract_title from "@salesforce/label/c.GC_TileTitle_LinkContract";
import cvr_title from "@salesforce/label/c.GC_TileTitle_Rewards";
import manage_rewards_title from "@salesforce/label/c.GC_TileTitle_Manage_Rewards";
import enroll_rewards_title from "@salesforce/label/c.GC_TileTitle_Enroll";
import error_text1 from "@salesforce/label/c.gc_RR_Error_Text1";
import error_text2 from "@salesforce/label/c.gc_RR_Error_Text2";
import error_point1 from "@salesforce/label/c.gc_RR_Error_Point1";
import error_point1_2 from "@salesforce/label/c.gc_RR_Error_Point1_2";
import error_point2 from "@salesforce/label/c.gc_RR_Error_Point2";
import error_point3 from "@salesforce/label/c.gc_RR_Error_Point3";
import partsLink from "@salesforce/label/c.GC_RR_PartsLink";


import contract_descr from "@salesforce/label/c.GC_Contract_Descr";
import contract_link_success from "@salesforce/label/c.GC_Contract_Link_Success";
import contract_link_success_copy from "@salesforce/label/c.GC_Contract_Link_Success_Copy";
import show_contracts_button from "@salesforce/label/c.GC_Show_Contracts";
import menu_header from "@salesforce/label/c.GC_CA_MenuHeader";
import contract_number_label from "@salesforce/label/c.GC_CA_Contract_Number";
import serial_number_label from "@salesforce/label/c.GC_CA_SerialNumber";
import effective_date from "@salesforce/label/c.GC_CA_Effective_Date";
import submitButtonLabel from "@salesforce/label/c.GC_CA_SubmitLabel";
import link_cat_card from "@salesforce/label/c.GC_CA_LinkCatCard";
import showoptions from "@salesforce/label/c.GC_ShowOptions";
import hideoptions from "@salesforce/label/c.GC_HideOptions";
import parts_cat_com from "@salesforce/label/c.gc_RR_Parts_Cat_com";

import Already_Linked_Account from "@salesforce/label/c.GC_RR_Already_Linked_Account";
import AccountNotFound from "@salesforce/label/c.GC_RR_AccountNotFound";
import AccountNotEligible from "@salesforce/label/c.GC_RR_AccountNotEligible";
import CantProvideAccess from "@salesforce/label/c.GC_RR_Cant_Provide_Access";
import GC_RR_Enroll_SubHeader from "@salesforce/label/c.GC_RR_Enroll_SubHeader";
import GC_RR_Enroll_MoreInfo from "@salesforce/label/c.GC_RR_Enroll_MoreInfo";
import GC_RR_Enroll_LearnMore from "@salesforce/label/c.GC_RR_Enroll_LearnMore";
import GC_RR_Enroll_TermsAndConditions from "@salesforce/label/c.GC_RR_Enroll_TermsAndConditions";
import GC_RR_RewardsMoreInfoURL from "@salesforce/label/c.GC_RR_RewardsMoreInfoURL";
import GC_RR_Enroll_TermsURL from "@salesforce/label/c.GC_RR_Enroll_TermsLink";
import GC_RR_Enroll_Welcome from "@salesforce/label/c.GC_RR_Enroll_Welcome";




import { loadStyle } from "lightning/platformResourceLoader";

import managecardcredit_title from "@salesforce/label/c.GC_ManageCatCard";
import managecontract_title from "@salesforce/label/c.GC_ManageContract";

import apply_catcard from "@salesforce/resourceUrl/GC_AddAccounts_ApplyForCatCard";
import link_catcard from "@salesforce/resourceUrl/GC_AddAccounts_LinkACatCard";
import link_acontract from "@salesforce/resourceUrl/GC_AddAccounts_LinkAContract";
import enroll_rewards from "@salesforce/resourceUrl/GC_AddAccounts_EnrollCatRewards";
import manage_rewards from "@salesforce/resourceUrl/GC_AddAccounts_ManageCatRewards"; 

import Enroll_Cancel from "@salesforce/label/c.GC_AutoPay_CBA_Cancel";
import Enroll_Button from "@salesforce/label/c.Enroll";
import Enroll_description from "@salesforce/label/c.GC_RR_Enroll_Description";
import Enroll_BusinessInfo from "@salesforce/label/c.GC_RR_Enroll_BusinessInformation";
import Enroll_LoyaltyAcccountPresent_Active from "@salesforce/label/c.GC_RR_LoyaltyAcccountPresent_Active";
import Enroll_LoyaltyAcccountPresent_InActive from "@salesforce/label/c.GC_RR_LoyaltyAcccountPresent_InActive";
import Enroll_LoyaltyAccount_SuccessMsg from "@salesforce/label/c.GC_RR_LoyaltyAccount_SuccessMsg";
import Enroll_Country_Not_Matched from "@salesforce/label/c.GC_RR_Country_Not_Matched";
import Enroll_SystemErrorMsg from "@salesforce/label/c.GC_RR_SystemErrorMsg";



import contractLinkCss from "@salesforce/resourceUrl/GC_CA_LinkContract";
import linkContract from "@salesforce/apex/GC_ValidateContractController.addContract";
//import showHideLinkCatCardMenu from "@salesforce/apex/GC_CA_LinkCatCardController.showHideCatCardMenu";
import setMenuByCountry from "@salesforce/apex/GC_CA_LinkCatCardController.setMenuByCountry";
import getOCAStatus from  "@salesforce/apex/GC_CA_LinkCatCardController.getOCAStatus";
import getCCID from "@salesforce/apex/GC_RR_LinkVantageController.getCCID";
import getCantProvideAccessCustomLabel from "@salesforce/apex/GC_CA_LinkCatCardController.getCantProvideAccessCustomLabel";

import getEnrollOrgDetails from "@salesforce/apex/GC_RR_LinkVantageController.getEnrollOrgnizationDetails";
import getBusinessLocation from "@salesforce/apex/GC_RR_LinkVantageController.getBusinessLocation";
import CreateLoyaltyAccount from "@salesforce/apex/GC_RR_LinkVantageController.CreateLoyaltyAccount";
import CheckingExistingLoyaltyAccountBeforeCreation from "@salesforce/apex/GC_RR_LinkVantageController.CheckingExistingLoyaltyAccountBeforeCreation";
import getExistingLoyaltyAccount from "@salesforce/apex/GC_RR_LinkVantageController.checkExistingLoyaltyAccount";
import GetSupportPhoneNumber from "@salesforce/apex/GC_RR_LinkVantageController.GetSupportPhoneNumber";
import GetFormattedSubHeader from "@salesforce/apex/GC_RR_LinkVantageController.GetFormattedSubHeader";

import agreebutton from "@salesforce/label/c.GC_GC_OCA_Privacy_Agree";
import disagreebutton from "@salesforce/label/c.GC_OCA_Privacy_Disagree";
import modalDesc from "@salesforce/label/c.GC_GC_OCA_Privacy_Disclaimer";
import getCustomSettings from '@salesforce/apex/GC_CA_LinkCatCardController.getCustomSettings';

const fields = [USER_REQUESTED_DELETE_DATE_FIELD];

export default class Gc_CA_LinkContracts extends NavigationMixin(LightningElement) {
  @track contract_number_label_placeholder = "* ".concat(contract_number_label);
  @track serial_number_label_placeholder = "* ".concat(serial_number_label);

  
  labelsArr = {
    GC_RR_Enroll_Welcome,
    GC_RR_RewardsMoreInfoURL,
    GC_RR_Enroll_TermsURL,
    GC_RR_Enroll_MoreInfo,
    GC_RR_Enroll_LearnMore,
    GC_RR_Enroll_TermsAndConditions,
    GC_RR_Enroll_SubHeader,
    loadingText,
    link_contract,
    required_field_star,
    register_your_info,
    contract_link_success,
    contract_link_success_copy,
    show_contracts_button,
    menu_header,
    contract_number_label,
    serial_number_label,
    effective_date,
    submitButtonLabel,
    link_cat_card,
    welcome_message,
    welcome_prompt,
    applycredit_title,
    applycredit_descr,
    applycardcredit_title,
    applycardcredit_descr,
    catcard_title,
    managecontract_title,
    catcard_descr,
    contract_title,
    contract_descr,
    showoptions,
    hideoptions ,
    agreebutton,
    disagreebutton,
    modalDesc,
    managecardcredit_title,
    manage_rewards_title,
    cvr_title,
    enroll_rewards_title,
    error_text1,
    error_text2,
    error_point1,
    error_point1_2,
    error_point2,
    error_point3,
    parts_cat_com,
    Enroll_Cancel,
    Enroll_Button,
    Enroll_BusinessInfo,
    Enroll_description,
    Already_Linked_Account,
    AccountNotFound,
    AccountNotEligible,
    CantProvideAccess,
    Enroll_LoyaltyAcccountPresent_Active,
    Enroll_LoyaltyAcccountPresent_InActive,
    Enroll_LoyaltyAccount_SuccessMsg,
    Enroll_Country_Not_Matched,
    Enroll_SystemErrorMsg,
    partsLink
  };

  imagesArr = {
    apply_catcard,
    link_catcard,
    link_acontract,
    enroll_rewards,
    manage_rewards
  };

  @track showManageCatVanatge = false;
  @track showApplyRewards = false;
  @track showLinkContract = false;
  @track showApplyOCA = false;
  @track showError = false;
  @track showLinkCatCard = false;
  @track menulabelLinkContract;
  @track menuLabelLinkCatCard;
  @track startYear;
  @track endYear;
  @track contractNumber = "";
  @track serialNumber = "";
  @track selectedYear;
  @track selectedMonth;
  @track isSpinner = false;
  @track contractVariant = "label-hidden";
  @track serialVariant = "label-hidden";
  @track isLinkContractSuccess = false;
  @api contractNumberHelpText="";
  @api serialNumberHelpText="";
  @api contractURL="/gc-contracts";
  @track hasRewards = false; //lways set to false
  @track hasOCA = false;
  @track hasCatCard = false;
  @track hasCatCardOCA = false;
  @track hascontract = false;
  @track hasEnroll = false;
  @track formattedSubheader;
  @track numberLoaded = false;

  //@track hasOCAOnly = false;
  @track linkContractHeading=link_contract.toUpperCase();
  @track isCollapsed = false;
  @track showModal = false;
  @track currentPageReference = null; 
  @track  urlParameters = null;
  @track  getSelectLinkCatCard = false;
  @track  flag = false;
  @track ocaStatus;
  @track ccid;
  @track ocaURL;
  //enroll Cat Vantage elements
    Enrollresult=[];
    BusinessName="";
    addressValue="";
    cityNameValue ="";
    StateName ="";
    postalCode ="";
    ContryCode ="";
    BusinessName1="";
    addressValue1="";
    cityNameValue1 ="";
    StateName1 ="";
    postalCode1 ="";
    ContryCode1 ="";
    transformedCountryCode="";
   @track BusinessLocationResult;
   @track ExistingLoyaltyAccountResult; //needs to come from apex controller
   @track LoyaltyAccountResultForCreation;
   CreatedLoyaltyAccountNumber;
   SupportPhoneNumber;
   @track cantProvideAccessCustomLabel = "";
  @wire(CurrentPageReference)

  getUrlParameters(currentPageReference) {
     if (currentPageReference) {
        this.urlParameters = currentPageReference.state;
        if(this.urlParameters.catcard){
        this.getSelectLinkCatCard=this.urlParameters.catcard;
        
      }
     }
  }

  connectedCallback() {
    //Used to Import external css
    loadStyle(this, contractLinkCss + "/linkcontract.css");
    this.menulabelLinkContract = this.camelCase(link_contract);
    this.menuLabelLinkCatCard = this.camelCase(link_cat_card);

    //calculating start year and end year
    var currentYear = new Date().getFullYear();
    this.startYear = (currentYear - 30).toString();
    this.endYear = (currentYear + 1).toString();
    this.showAndHideMenu();
    this.getOCAStatusNow();
    this.getCCIDNow();
    this.myCustomSettingsNow();
    this.getExistingLoyaltyAccountNow();
    this.GetLoyaltyAcctDetails();
    this.GetSupportPhoneDetails();
    this.GetFormattedSubHeader();
  }

  toggleCollapse(){
    //alert('this.isCollapsed ' + this.isCollapsed);
    this.isCollapsed = !this.isCollapsed;
  }

  get navFieldsetClass(){
    return this.isCollapsed ? 'slds-hide' : 'slds-show';
  }

  get showEmpty(){
    if(this.showLinkContract || this.showManageCatVanatge || this.showLinkCatCard || this.showApplyOCA || this.showApplyRewards){
      return false;
    } else {
      return true;
    }
  }

 
 
  @track name;
  @track requestdate;

  @wire(getRecord, {
      recordId: USER_ID,
      fields: [NAME_FIELD, USER_REQUESTED_DELETE_DATE_FIELD]
  }) wireuser({
      error,
      data
  }) {
      if (error) {
         this.error = error ; 
      } else if (data) {
          this.name = data.fields.Name.value;
          this.requestdate = data.fields.GC_Requested_Delete_MyAccount_Date__c.value;
      }
  }

  get numberloaded(){
    if(this.numberLoaded = false){
      return false;
    } else{
      return true;
    }
  }

  get requesteddate(){
    if(this.requestdate != null ){
      return true;
    } else {
      return false;
    }
  }
 
  //Handle Link Contract Submit
  handleSubmit() {
    this.showSpinner();
   
    if (!this.isDataMissing()) {
      var valueOfYearMonth = this.template
        .querySelector("c-gc-_-c-a-_-year-Month-Picker")
        .getYearMonthValue();
      //Call Apex controller method to link contract
      linkContract({
        contractNum: this.contractNumber,
        serialNum: this.serialNumber,
        effectiveYear: valueOfYearMonth.year,
        effectiveMonth: valueOfYearMonth.month
      })
        .then((result) => {

          if (!result.isSuccess) {
            this.showErrorToast(result.message);
          } else {
            this.isLinkContractSuccess = true;
            this.showSuccessToast(this.labelsArr.contract_link_success);
          }
          this.hideSpinner();
        })
        .catch((error) => {
          this.showErrorToast(error.message);
          this.hideSpinner();
        });
    } else {
      this.hideSpinner();
    }
  }

  renderedCallback() {
    if(/*this.showHideMenu &&*/ this.getSelectLinkCatCard && !this.flag){
      this.showLinkContract = false;
      this.showLinkCatCard = true;
      this.template.querySelector(".linkcontract").classList.remove("is-active");
      this.template.querySelector(".linkcatcard").classList.add("is-active");
      this.contractNumber="";
      this.serialNumber="";
      this.flag=true;

      //for Dropdown
        if (this.template.querySelectorAll('[data-item="dropDownMenuTab"]')) {
          this.template
            .querySelectorAll('[data-item="dropDownMenuTab"]')
            .forEach((ele) => {
              if (ele.value) {
                ele.value = this.menuLabelLinkCatCard;
              }
            });
        }
      
    }
  }


  myCustomSettingsNow()
  {
    getCustomSettings({  })
      .then((result) => {
        this.ocaURL =  result;
       
      })
      .catch((error) => {
        this.hideSpinner();
      });
  
  }

  getOCAStatusNow(){
   
    getOCAStatus({  })
      .then((result) => {
        this.ocaStatus = result;
     })
      .catch((error) => {
        this.hideSpinner();
      });
  
  }

  getCCIDNow(){   
    getCCID({  })
      .then((result) => {
        this.ccid = result;
     })
      .catch((error) => {
        this.hideSpinner();
      });
    }


    getExistingLoyaltyAccountNow(){   

      getExistingLoyaltyAccount({  })
        .then((result) => {
          this.ExistingLoyaltyAccountResult = result;
       })
        .catch((error) => {
          this.hideSpinner();
        });
      }
 

  getEnrollOrgDetailsnow(){
    this.showSpinner();
    getEnrollOrgDetails({ccid:this.ccid})
      .then((result) => {
        if(result !="false"&&(result == undefined || result == null||result ==''||
                 result[0]==undefined || result[0]==null|| result[0]==''||
                 result[1]==undefined || result[1]==null||result[1]==''||
                 result[2]==undefined || result[2]==null||result[2]==''||
                 result[3]==undefined || result[3]==null||result[3]==''||
                 result[4]==undefined || result[4]==null||result[4]==''||
                result[5]==undefined || result[5]==null||result[5]==''))
        {
            this.showApplyRewards=false;
            this.showError=true;
        }
        else if (result != undefined && result != null&& result !='')
        {
          let temp ="false";
            if(temp==result)
            {
              this.showApplyRewards=false;
              this.showError=false;
              this.showErrorToast(Enroll_SystemErrorMsg+' '+this.SupportPhoneNumber);
            }
            else{
              this.BusinessName1=result[0];
              this.addressValue1=result[1];
              this.cityNameValue1=result[2];
              this.StateName1=result[3];
              this.postalCode1=result[4];
              this.ContryCode1=result[5];
              this.BusinessName='* '+result[0];
              this.addressValue='* '+result[1];
              this.cityNameValue='* '+result[2];
              this.StateName='* '+result[3];
              this.postalCode='* '+result[4];
              this.ContryCode=result[5];
              if(this.ContryCode == 'USA'||this.ContryCode == 'United States'||this.ContryCode == 'United States  of America')
              {
                this.ContryCode ='* US';
              }
              else if(this.ContryCode == 'Canada' || this.ContryCode == 'CAN')
              {
                this.ContryCode ='* CA';
              }
            }
        }
          this.hideSpinner();
     })
      .catch((error) => {
      });
  
  }
  EnrollCancel(event)
  {
    this.showApplyRewards=false;
    this.template.querySelector(".applyRewards").classList.remove("is-active");
  }
  GetLoyaltyAcctDetails()
  {
    CheckingExistingLoyaltyAccountBeforeCreation({})
    .then((result) => {
      if(result!=null || result !=undefined)
      {
        this.LoyaltyAccountResultForCreation=result;
      }
    })
  }
  GetFormattedSubHeader(){
    GetFormattedSubHeader({}).then((result) => {
      if(result != null || result != undefined){
        this.formattedSubheader = result;
        this.numberLoaded = true;
      }
    })
  }
  GetSupportPhoneDetails()
  {
    GetSupportPhoneNumber({})
    .then((result) => {
      if(result!=null || result !=undefined)
      {
        this.SupportPhoneNumber=result;
      }
    })
  }

  EnrollSubmit(event)
  {
   this.transformedCountryCode=this.ContryCode.substring(2);
    getBusinessLocation({Countrycode: this.transformedCountryCode})
    .then((result) => {
        this.BusinessLocationResult=result;
        if(this.BusinessLocationResult ==false)
        {
          this.showErrorToast(Enroll_Country_Not_Matched); 
        }
       else{
            if(this.LoyaltyAccountResultForCreation== 'ActiveResult')
            {
              this.showErrorToast(Enroll_LoyaltyAcccountPresent_Active);
            }
            else if(this.LoyaltyAccountResultForCreation=='InActiveResult')
            {
              this.showErrorToast(Enroll_LoyaltyAcccountPresent_InActive);
            }
            else{
              CreateLoyaltyAccount({BusinessName:this.BusinessName1,AddressName:this.addressValue1,
                CityName : this.cityNameValue1,StateName:this.StateName1,
                PinCode:this.postalCode1,CountryName:this.transformedCountryCode})
              .then((result) => {
                if(result != null || result != undefined)
                {
                  if(result!='Error')
                  {
                    this.CreatedLoyaltyAccountNumber=result;
                    this.showApplyRewards=false;
                    this.showSuccessToast(Enroll_LoyaltyAccount_SuccessMsg+' '+this.CreatedLoyaltyAccountNumber);
                    this.transferRewards();
                  }
                  else{
                    this.showErrorToast(Enroll_SystemErrorMsg+' '+this.SupportPhoneNumber);
                  }
                }
                else{
                  this.showErrorToast(Enroll_SystemErrorMsg+' '+this.SupportPhoneNumber);
                }
              })
            }
        }

      })

  }
  transferRewards(){
    this[NavigationMixin.Navigate]({
      type: 'comm__namedPage',
      attributes: {
          pageName: 'gc-RR-Summary'
      }
  });
  }

 showAndHideMenu(){
    this.showSpinner();
    //Call Apex controller method to get value for Hide and Show Menu
    //showHideLinkCatCardMenu({  })
    setMenuByCountry({  })
      .then((result) => {
        //this.hasRewards = true;
        this.hasRewards = result.hasRewards;
        this.hasCatCard = result.hasCatCard;
        this.hasCatCardOCA = result.hasCatCardOCA;
        this.hascontract = result.hascontract;
        this.hasEnroll=result.hasEnroll;

        if(this.hasCatCardOCA){
          this.hasOCA = false; //break the OCA tile for now if we already have the card oca option. This may change in the future.
        } else {
          this.hasOCA = result.hasOCA;
        }
         this.hideSpinner();
      })
      .catch((error) => {
        this.hideSpinner();
      });
  
  }

  //to maintain menu selection
  linkContract(event) {
    this.showLinkContract = true;
    this.showLinkCatCard = false;
    this.showApplyOCA = false;
    this.showApplyRewards = false;
    this.showManageCatVanatge = false;

    this.isCollapsed = true;
    this.showError = false;
    this.template.querySelector(".linkcontract").classList.add("is-active");
    this.template.querySelector(".linkcatcard").classList.remove("is-active");
    this.template.querySelector(".linkApplyOCA").classList.remove("is-active");
    this.template.querySelector(".applyRewards").classList.remove("is-active");
    this.template.querySelector(".ManageRewards").classList.remove("is-active");

  }

  //to maintain menu selection
  linkCatCard(event) {
    this.showLinkCatCard = true;
    this.showApplyOCA = false;
    this.showLinkContract = false;
    this.showApplyRewards = false;
    this.showManageCatVanatge = false;

    this.isCollapsed = true;
    this.showError = false;
    this.template.querySelector(".linkcatcard").classList.add("is-active");
    this.template.querySelector(".linkcontract").classList.remove("is-active");
    this.template.querySelector(".linkApplyOCA").classList.remove("is-active");
    this.template.querySelector(".applyRewards").classList.remove("is-active");
    this.template.querySelector(".ManageRewards").classList.remove("is-active");

    this.contractNumber="";
    this.serialNumber="";
  }

  //to maintain menu selection
  linkApplyOCA(event) {
    this.showApplyOCA = true;
    this.showLinkContract = false;
    this.showLinkCatCard = false;
    this.showApplyRewards = false;
    this.showManageCatVanatge = false;

    this.isCollapsed = true;
    this.showError = false;
    this.template.querySelector(".linkApplyOCA").classList.add("is-active");
    this.template.querySelector(".linkcatcard").classList.remove("is-active");
    this.template.querySelector(".linkcontract").classList.remove("is-active");
    this.template.querySelector(".applyRewards").classList.remove("is-active");
    this.template.querySelector(".ManageRewards").classList.remove("is-active");

    this.contractNumber="";
    this.serialNumber="";
  }

    //to maintain menu selection
    linkApplyOCA(event) {
      this.showApplyOCA = true;
      this.showLinkContract = false;
      this.showLinkCatCard = false;
      this.showApplyRewards = false;
      this.showManageCatVanatge = false;

      this.isCollapsed = true;
      this.showError = false;
      this.template.querySelector(".linkApplyOCA").classList.add("is-active");
      this.template.querySelector(".linkcatcard").classList.remove("is-active");
      this.template.querySelector(".linkcontract").classList.remove("is-active");
      this.template.querySelector(".applyRewards").classList.remove("is-active");
      this.template.querySelector(".ManageRewards").classList.remove("is-active");

      this.contractNumber="";
      this.serialNumber="";
    }

    //to maintain menu selection
    ApplyRewards(event) {
      if(this.ExistingLoyaltyAccountResult == 'Active'){
       this.showErrorToast(Already_Linked_Account);
      }else if(this.ExistingLoyaltyAccountResult == 'CatCard'){
        this.showErrorToast(Enroll_LoyaltyAcccountPresent_Active);          
       }else if(this.ExistingLoyaltyAccountResult == 'Inactive'){
       this.showErrorToast(AccountNotEligible);          
      }else 
      if (this.ccid != null) {
            this.getEnrollOrgDetailsnow(this.ccid);
          this.showError = false;
          this.showApplyOCA = false;
          this.showLinkContract = false;
          this.showLinkCatCard = false;
          this.showManageCatVanatge = false;
          this.showApplyRewards = true;

          this.isCollapsed = true;

          this.template.querySelector(".applyRewards").classList.add("is-active");
          this.template.querySelector(".linkcatcard").classList.remove("is-active");
          this.template.querySelector(".linkcontract").classList.remove("is-active");
          this.template.querySelector(".linkApplyOCA").classList.remove("is-active");
          this.template.querySelector(".ManageRewards").classList.remove("is-active");
          this.contractNumber="";
          this.serialNumber="";
       }
       else if(this.ccid == null || this.ccid ==undefined || this.ccid=='') {
          this.showError = true;
          this.showApplyOCA = false;
          this.showLinkContract = false;
          this.showLinkCatCard = false;
          this.showManageCatVanatge = false;

          //this.showApplyRewards = true;
          this.isCollapsed = true;
          this.template.querySelector(".applyRewards").classList.add("is-active");
          this.template.querySelector(".linkcatcard").classList.remove("is-active");
          this.template.querySelector(".linkcontract").classList.remove("is-active");
          this.template.querySelector(".linkApplyOCA").classList.remove("is-active");
          this.template.querySelector(".ManageRewards").classList.remove("is-active");

          this.contractNumber="";
          this.serialNumber="";
        }
 
    }

      //to maintain menu selection
      ManageRewards(event) {
          if(this.ExistingLoyaltyAccountResult == 'Active'){
            this.showErrorToast(Already_Linked_Account);
          }else if(this.ExistingLoyaltyAccountResult == 'Inactive'){
            this.showErrorToast(AccountNotEligible);          
          } else if (this.ccid == null) {
            //Get "CantProvideAccess" custom label
            this.getCantProvideAccessLabel();
               
          }else{
            this.showError = false;
            this.showApplyOCA = false;
            this.showLinkContract = false;
            this.showLinkCatCard = false;
            this.showApplyRewards = false;
            this.showManageCatVanatge = true;
            this.isCollapsed = true;
            
            this.template.querySelector(".applyRewards").classList.remove("is-active");
            this.template.querySelector(".linkcatcard").classList.remove("is-active");
            this.template.querySelector(".linkcontract").classList.remove("is-active");
            this.template.querySelector(".linkApplyOCA").classList.remove("is-active");
            this.template.querySelector(".ManageRewards").classList.add("is-active");

            this.contractNumber="";
            this.serialNumber="";
      
      }
     } 
 
    
  showPopUp(){
   this.showModal= true;
  }

  
  keyEnterLinkContract(event){
    if(event.keyCode==13) {
      this.linkContract();
    }
  }
  
  keyEnterLinkCatCard(event){
    if(event.keyCode==13) {
      this.linkCatCard();
    }
  }

  keyEnterApplyOCA(event){
    if(event.keyCode==13) {
      this.linkApplyOCA();
    }
  }
  keyEnterapplyRewards(event){
    if(event.keyCode==13) {
      this.applyRewards();
    }
  }

  keyEnterManageRewards(event){
    if(event.keyCode==13) {
      this.ManageRewards();
    }
  }


  //for dropdown menu
  selectMenu(event){
    var selectedValue=event.target.value;
    if(this.menulabelLinkContract==selectedValue){
      this.linkContract();
    }
    if(this.menuLabelLinkCatCard==selectedValue){
      this.linkCatCard();
    }
  }

  //to convert sentence into Camel Case
  camelCase(str) {
    return str
      .toLowerCase()
      .split(" ")
      .map(function (word) {
        return word.charAt(0).toUpperCase() + word.slice(1);
      })
      .join(" ");
  }

  //to enableing and disabling input text label for contract and serial number
  itemsChange(event) {
    var itemName = event.target.name;
    var itemvalue = event.target.value;

    if (itemvalue != null && itemvalue != "" && itemvalue != "undefined") {
      if (itemName == contract_number_label) {
        this.contractVariant = "";
        this.contractNumber = itemvalue;
      } else if (itemName == serial_number_label) {
        this.serialVariant = "";
        this.serialNumber = itemvalue;
      }
    } else {
      if (itemName == contract_number_label) {
        this.contractVariant = "label-hidden";
      } else if (itemName == serial_number_label) {
        this.serialVariant = "label-hidden";
      }
    }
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

  //to show success message
  showSuccessToast(message) {
    const evt = new ShowToastEvent({
      message: message,
      variant: "success",
      duration:'3000'
    });
    this.dispatchEvent(evt);
  }

  //to show spinner
  showSpinner() {
    this.isSpinner = true;
  }

  //to hide spinner
  hideSpinner() {
    this.isSpinner = false;
  }

  //check required data on form is missing or not
  isDataMissing() {
    var missingDataCheck = false;
    var contractNumCheck = this.template.querySelector(".checkContractValue");
    var serialNumCheck = this.template.querySelector(".checkSerialValue");

    // Check for Contract Number
    if (
      this.contractNumber === "" ||
      this.contractNumber == null ||
      this.contractNumber == undefined
    ) {
      missingDataCheck = true;
      contractNumCheck.showHelpMessageIfInvalid();
    }
    // Check for Serial Number
    if (
      this.serialNumber === "" ||
      this.serialNumber == null ||
      this.serialNumber == undefined
    ) {
      missingDataCheck = true;
      serialNumCheck.showHelpMessageIfInvalid();
    }
    var checkYearMonth = this.template
      .querySelector("c-gc-_-c-a-_-year-Month-Picker")
      .checkYearMonthMissing();
    missingDataCheck = missingDataCheck || checkYearMonth;
    return missingDataCheck;
  }

  showContractsList(event) {
      this[NavigationMixin.Navigate]({
          type: 'comm__namedPage',
          attributes: {
              pageName: 'gc-contracts'
          }
      });

  }
    //US OCA 10508 policy/T&C pop up
    redirectOCA(event) {
      this.showModal= true;
    }
    
    confirmModal(event) {
      if(this.ocaStatus !=null && this.ocaStatus =='final')
      {
      this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                pageName: this.ocaURL
            }
        });
      }
      else  if(this.ocaStatus !=null && this.ocaStatus =='process'){
        if(this.hasCatCard)
        {
          this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                pageName: 'gc-online-credit-application'
            }, state: {
              catcard: 'true'
          }
        });
        }
        else
        {
          this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                pageName: 'gc-online-credit-application'
            }
        });

        }
        
      }
    }
     
    cancelModal(event) {
      this.showModal=false;
      document.forms[0].reset();
   }
  
   @track showSearchComponent = false;
   showSearch() {
     this.showSearchComponent = true;
   }

   cancelNewModal(event) {
    this.showModal=false;
    document.forms[0].reset();
  }

  getCantProvideAccessLabel(){
    //Call apex method to create "CantProvideAccess" custom label
    getCantProvideAccessCustomLabel().then(returnedLabel => {
      this.cantProvideAccessCustomLabel = returnedLabel;
      this.showErrorToast(this.cantProvideAccessCustomLabel);       
    }).catch(error =>{

    });

  }
 //US OCA 10508 policy/T&C pop up
}