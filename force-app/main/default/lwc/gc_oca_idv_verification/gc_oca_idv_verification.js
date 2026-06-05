import { LightningElement, api, wire, track } from 'lwc';
import ID_VerificationHeader from '@salesforce/label/c.GC_OCA_ID_Verification';
import IDV_CompleteText from '@salesforce/label/c.GC_OCA_IDV_Complete';
import Start_IDV from '@salesforce/label/c.GC_OCA_StartIDVerification';
import IDV_CompleteText2 from '@salesforce/label/c.GC_OCA_IDV_Complete2';
import varificationMessage from '@salesforce/label/c.GC_OCA_IDV_Message';//Added to get Status of IDV Story 68927
import Phone_Num from '@salesforce/label/c.GC_OCA_IDV_PhoNum';
import Confirm_MOB from '@salesforce/label/c.GC_OCA_Confirm_Mobile';
import StartIDV_Popup1 from '@salesforce/label/c.GC_OCA_StartIDV_Popup1';
import Cancel from '@salesforce/label/c.GC_OCA_Button_Label_Cancel';
import Confirm from '@salesforce/label/c.GC_OCA_Confirm';
import Expire_text from '@salesforce/label/c.GC_OCA_IDV_ExpireTxt';
import InvalidPhone from '@salesforce/label/c.GC_Phone_Invalid_Error';
import InProgress from '@salesforce/label/c.GC_OCA_IDV_InProgress';
import LinkSent from '@salesforce/label/c.GC_OCA_IDV_SentLink';
import InprogressText from '@salesforce/label/c.GC_OCA_IDV_InProgressText';
import VerificationComplete from '@salesforce/label/c.GC_OCA_IDV_VerificationComplete';
import CompleteIDVContinue from '@salesforce/label/c.GC_OCA_CompleteIDVContinue';
import CompleteVerification from '@salesforce/label/c.GC_OCA_CompletedVerification';
import FinishIDVProcess from '@salesforce/label/c.GC_OCA_FinishIDVProcess';
import NewLink from '@salesforce/label/c.GC_OCA_NewVerificationLink';
import VerfNotComplete from '@salesforce/label/c.GC_OCA_VerfNotComplete';
import LinkExpired from '@salesforce/label/c.GC_OCA_LinkExpired';
import NeedHelp from '@salesforce/label/c.GC_OCA_NeedHelp';
import NeedHelpNum from '@salesforce/label/c.GC_OCA_NeedHelpNum';
import IDVCommonIssues from '@salesforce/label/c.GC_OCA_IDVCommonIssues';
import VerfLimitReach2 from '@salesforce/label/c.GC_OCA_VerfLimitReach2';
import StillNotComplete from '@salesforce/label/c.GC_OCA_IDVStillNotComplete';
import UploadedID from '@salesforce/label/c.GC_OCA_UploadedID';
import SendNewLink from '@salesforce/label/c.GC_OCA_SendNewLink';
import VerfLimitReach from '@salesforce/label/c.GC_OCA_VerfLimitReach';
import VerfLimitReach1 from '@salesforce/label/c.GC_OCA_VerfLimitReach1';
import saveIDVData from '@salesforce/apex/GC_OCA_IDVerification_Controller.updateIDVData';
import { loadStyle } from "lightning/platformResourceLoader";
import gc_oca_css from "@salesforce/resourceUrl/GC_OCA_CSS";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
//import triggerDocVerificationStatus from '@salesforce/apex/GC_OCA_IDVerification_Controller.triggerDocVerificationStatus';
//import triggerDocVerificationCheck from '@salesforce/apex/GC_OCA_IDVerification_Controller.triggerDocVerificationCheck';
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
import triggerDocVerificationCheckToken from '@salesforce/apex/GC_OCA_IDVerification_Controller.triggerDocVerificationCheckToken';
import triggerDocVerificationStatusToken from '@salesforce/apex/GC_OCA_IDVerification_Controller.triggerDocVerificationStatusToken';
//import fetchIdvverificationStatus from '@salesforce/apex/GC_OCA_IDVerification_Controller.fetchIdvverificationStatus';
const tileArray = ['tile1', 'tile2', 'tile3'];

export default class Gc_oca_idv_verification extends LightningElement {
  label = {
    ID_VerificationHeader,
    IDV_CompleteText,
    Start_IDV,
    IDV_CompleteText2,
    Phone_Num,
    Confirm_MOB,
    StartIDV_Popup1,
    Cancel,
    Confirm,
    InvalidPhone,
    Expire_text,
    InProgress,
    LinkSent,
    InprogressText,
    VerificationComplete,
    varificationMessage,
    CompleteIDVContinue,
    CompleteVerification,
    FinishIDVProcess,
    UploadedID,
    NewLink,
    LinkExpired,
    VerfNotComplete,
    NeedHelp,
    IDVCommonIssues,
    NeedHelpNum,
    StillNotComplete,
    SendNewLink,
    VerfLimitReach,
    VerfLimitReach1,
    VerfLimitReach2
  }
  phoneLink;
  showTrackerCalloutSpinner = false;
  NeedHelpNumlink;
  interval;
  btnIDVStarted = false;
  pollingCount = 0;
  showMobConfirmPopup = false;
  @api showIdvCalloutSpinner = false;
  showInProgressSpinner = false;
  showInProgressPopup;
  ShowFirstModel;
  checkIDVStarted;
  phoneNumber;
  @api idvCalloutCompleted = false;
  phoneCode;
  phoneCodeToShow;
  Livenessattempt = false;
  ShowSecondModel = false;
  ShowThirdModel = false;
  @api currentoca;
  @api primaryowneroca;
  @track isPhoneValid;
  @api showprogressmessage;//Added to get Status of IDV Story 68927
  @api showinprogressstatuscoapp;
  @api guestuser = false;
  showInProgressIdvPopup = false;
  continueIDVbtn = true;
  @api defaultCountryCode;
  @track showPhoneField = true;
  @api isprimaryowner;
  @api recordId;
  @track isLoading = false;
  shouldAutoProceed = false;
  isDITKountComplete = false;
  documentVerificationTrust;
  statusCode;
  maxAttemptValue;

  connectedCallback() {
    loadStyle(this, gc_oca_css + "/idv_section.css");
    this.initialiseScreenData();
     //console.log('currentoca data is:' + this.showinprogressstatuscoapp);
      //console.log('currentoca data is:' + this.showprogressmessage);
    if (this.showprogressmessage || this.showinprogressstatuscoapp) {
      this.showInProgressIdvPopup = true;
    }
  }
  initialiseScreenData() {
    //console.log('>> Default country set to12222:@@@', JSON.stringify(this.primaryowneroca));

    this.phoneLink = `tel:${encodeURIComponent(Phone_Num)}`;
    this.NeedHelpNumlink = `tel:${encodeURIComponent(NeedHelpNum)}`; // US: 79571
    if(this.primaryowneroca.Document_Verification_Trust_Status__c != null && this.primaryowneroca.Document_Verification_Trust_Status__c != '')
    {
     this.btnIDVStarted = true; 
     this.checkIDVStarted = false;
    }
   // if (this.primaryowneroca.IDV_Mobile_Number__c != null && this.primaryowneroca.IDV_Mobile_Number__c != '' && this.primaryowneroca.IDV_Mobile_Number__c != undefined && this.primaryowneroca.IDV_Mobile_Number__c != 'undefined') {
      //this.btnIDVStarted = true; Commenting US: 79571
      this.sendIDVStartedVal({ checkIdvStarted: this.checkIDVStarted, calloutDITKout: false });
  //  }
  }

  @api idvCalloutResponseTracker() {
    //console.log('im here in idv response');
    this.idvCalloutCompleted = true;
    this.showIdvCalloutSpinner = false;
    
    // Auto-proceed if user was waiting
    if (this.shouldAutoProceed) {
       //console.log('inside 146');
      this.shouldAutoProceed = false; // Reset flag
      
      // Small delay to ensure UI updates smoothly
      setTimeout(() => {
        if (this.isPhoneValid === false) {
          const event = new ShowToastEvent({
            variant: 'error',
            title: 'Online Application',
            message: InvalidPhone,
          });
          this.dispatchEvent(event);
        } else {
          //console.log('inside 158');
          this.proceedWithVerification();
        }
      }, 500);
    }
  }


  startIDVerification() {
    //this.btnIDVStarted = true; Commenting US: 79571
    this.checkIDVStarted = false;
    // this.showMobConfirmPopup = true;
    ////console.log('>> Default country set to12222:@@@', this.primaryowneroca);

    if (this.primaryowneroca.IDV_Mobile_Number__c == null || this.primaryowneroca.IDV_Mobile_Number__c === '' || this.primaryowneroca.IDV_Mobile_Number__c === undefined) {
      this.phoneCode = this.currentoca?.Business_Contact__r?.Mobile_Country_Code__c;
      this.phoneNumber = this.currentoca?.Business_Contact__r?.MobilePhone;

    }
    const rawCode = this.primaryowneroca?.Online_Credit_Application__r?.Business_Contact__r?.Mobile_Country_Code__c;
    this.defaultCountryCode = rawCode ? rawCode.split(' ')[0] : undefined;

    if (!this.defaultCountryCode) {
      const ocaLocale = this.primaryowneroca?.Online_Credit_Application__r?.OCA_Locale__c;
      if (ocaLocale && ocaLocale.includes('_')) {
        const countryFromLocale = ocaLocale.split('_')[1];
        this.defaultCountryCode = countryFromLocale;
      }
    }
     //console.log('Overe heere 187:'+ this.primaryowneroca.Track_Maximum_Number_of_Attempts__c + '' + this.maxAttemptValue);
    if(this.primaryowneroca.Track_Maximum_Number_of_Attempts__c == 4 || this.maxAttemptValue == 4)
    {
     this.ShowThirdModel = true;
    }
    else{
    this.showMobConfirmPopup = true;
    }

    setTimeout(() => {
      this.showPhoneField = true;
    }, 0); // Ensure phoneCode is set before component loads

    this.sendIDVStartedVal({ checkIdvStarted: this.checkIDVStarted, calloutDITKout: true });
    // console.log('check phone number field', this.phoneNumber);
    // console.log('check phone code field', this.phoneCode);
    // console.log('check phone link field', this.phoneLink);
  }

  handlePhoneClick(event) {
    const Name = event.currentTarget.name;
     //console.log('check phone Name',Name);
    if(Name === 'PhoneNum') {
      //console.log('check PhoneNum',Name);
      window.open(this.phoneLink, '_self');
    }
    else if(Name === 'NeedHelp') { // US: 79571
      // console.log('check NeedHelp',Name);
      window.open(this.NeedHelpNumlink, '_self');
    }
  }

  get modalClass() {
    return this.showMobConfirmPopup ? 'slds-modal slds-fade-in-open' : 'slds-modal';
  }
  get backdropClass() {
    return this.showMobConfirmPopup ? 'slds-backdrop slds-backdrop_open' : 'slds-backdrop';
  }
  get modalClassInProgress() {
    return this.showInProgressPopup ? 'slds-modal slds-fade-in-open' : 'slds-modal';
  }
  get modalClassFirstModel() {
    return this.ShowFirstModel ? 'slds-modal slds-fade-in-open' : 'slds-modal';
  }
  get modalClassSecondModel() {
    return this.ShowSecondModel ? 'slds-modal slds-fade-in-open' : 'slds-modal';
  }
  get modalClassThirdModel() {
    return this.ShowThirdModel ? 'slds-modal slds-fade-in-open' : 'slds-modal';
  }
  get backdropClassInProgress() {
    return this.showInProgressPopup ? 'slds-backdrop slds-backdrop_open' : 'slds-backdrop';
  }
  get backdropClassFirstModel() {
    return this.ShowFirstModel ? 'slds-backdrop slds-backdrop_open' : 'slds-backdrop';
  }
  get backdropClassSecondModel() {
    return this.ShowSecondModel ? 'slds-backdrop slds-backdrop_open' : 'slds-backdrop';
  }
  get backdropClassThirdModel() {
    return this.ShowThirdModel ? 'slds-backdrop slds-backdrop_open' : 'slds-backdrop';
  }
  handleCancel() {
    this.showMobConfirmPopup = false;
  }
  getPhoneFlag(event) {
    this.isPhoneValid = event.detail.phoneFlagValue;
    this.phoneCode = event.detail.selectedCountryCode;
    this.phoneNumber = event.detail.mobileNumber;
    this.phoneCodeToShow = event.detail.mobileCode;
  }

  handleConfirm() {
     if(this.primaryowneroca.ID_Check_Complete__c != '' && this.primaryowneroca.ID_Check_Complete__c != undefined && this.primaryowneroca.ID_Check_Complete__c != null)
    {
      this.isDITKountComplete = true;
    }
    if(this.idvCalloutCompleted == false && this.isDITKountComplete == false) {
      // Show spinner and set flag to auto-proceed once callout completes
      this.showIdvCalloutSpinner = true;
      this.shouldAutoProceed = true;
    } else if (this.isPhoneValid === false) {
      // console.log('coming here inside 265');
      const event = new ShowToastEvent({
        variant: 'error',
        title: 'Online Application',
        message: InvalidPhone,
      });
      this.dispatchEvent(event);
    } else {
      //console.log('coming here inside 271');
      // Proceed immediately since callout is already complete
      this.proceedWithVerification();
    }
  }

  proceedWithVerification() {
   //console.log('coming here inside 282');  
    this.showInProgressPopup = true;
    this.showInProgressSpinner = true;
    this.showMobConfirmPopup = false;
    this.saveIDVPhone();
    // Aishwarya added Call Apex to trigger callout US:65046: START 
    const referenceId = crypto.randomUUID();
    sessionStorage.setItem('referenceTransactionId', referenceId);

    const isPrimary = this.isprimaryowner;
    let ocaId = this.currentoca?.Id;
    if (!ocaId || ocaId === undefined) {
      ocaId = this.primaryowneroca.Online_Credit_Application__c;
    }
 //console.log('coming here inside ocaId' + ocaId);
    if (ocaId) {
      setTimeout(() => {
        // if (this.isprimaryowner === false || this.isprimaryowner === 'false')  {
        // Guest user (co-applicant) - use tokenization
        const tokenPayload = {
          ocaId: ocaId,
          referenceTransactionId: referenceId,
          ownerId: this.primaryowneroca.Id,
          isPrimary: isPrimary
        };
        this.tokenPayload = btoa(JSON.stringify(tokenPayload));

        getsignedEncryption({ token: this.tokenPayload })
          .then((result) => {
            this.encryptedData = result;
            triggerDocVerificationCheckToken({ token: this.encryptedData })
              .then((result) => {
                //console.log('second callout response is'+ result); 
                this.maxAttemptValue = result;  
                this.showInProgressSpinner = false;
              })
              .catch(error => {
                   this.showInProgressSpinner = false;
               //console.error('Error calling coapp token-based callout:', error);
              });
          })
          .catch(error => {
            // this.showInProgressSpinner = false;
            // console.error('Error encrypting coapp token:', error);
          });
        /* } else {
             // Primary user - direct callout
             triggerDocVerificationCheck({
                 ocaId: ocaId,
                 referenceTransactionId: referenceId,
                 ownerId: this.primaryowneroca.Id,
                 isPrimary: isPrimary
             })
                 .then(() => {
                     
                 })
                 .catch(error => {
                     //console.error('Error triggering callout:', error);
                 });
         }*/
      }, 1500);
    }
     //console.log('coming here inside ocaId 344' + ocaId);
    // Aishwarya added Call Apex to trigger callout US:65046: END 
  }

  saveIDVPhone() {
    // console.log('Check current OCA', this.currentoca);
    //  console.log('Check current OCA1', this.primaryowneroca.Online_Credit_Application__c.Id);
    // console.log('Primary Owner OCA', JSON.stringify(this.primaryowneroca));
    const isPrimary = this.isprimaryowner;
    // console.log('isPrimary@' +isPrimary);
    if (!this.currentoca || !this.currentoca.Id) {
      // console.error('Missing currentoca or currentoca.Id. Cannot proceed with saveIDVPhone.');
      //  var currentoca = this.primaryowneroca.Online_Credit_Application__c.Id;
      var currentoca = this.primaryowneroca.Online_Credit_Application__c;
    }
    else {
      var currentoca = this.currentoca.Id;
    }
    //console.log('currentoca final @@:' +currentoca);
    //console.log('@@@currentocaa'+this.primaryowneroca.Online_Credit_Application__c.Id);
    //**Tokenization for saveIDVData start ******/
    const tokenPayload = {
      ownerId: this.primaryowneroca.Id,
      ocaId: currentoca,
      idvPhone: this.phoneNumber,
      idvPhoneCode: this.phoneCode,
      isPrimary: isPrimary
    };
    this.tokenPayload = btoa(JSON.stringify(tokenPayload));

    getsignedEncryption({ token: this.tokenPayload })
      .then((result) => {
        this.encryptedData = result;
        saveIDVData({ token: this.encryptedData })
          .then(() => {
            //console.log('saveIDVData TOKENIZATION Triggered????');

          })
          .catch(error => {
            // console.error('Error saveIDVData TOKENIZATION  callout:', error);
          });
      })
      .catch(error => {
        // console.error('Error encrypting saveIDVData TOKENIZATION  token:', error);
      });

    //**Tokenization for saveIDVData END ******/
    // saveIDVData({         
    //   ownerId: this.primaryowneroca.Id,
    //   ocaId : currentoca,   
    //   idvPhone : this.phoneNumber,
    //   idvPhoneCode : this.phoneCode,
    //   isPrimary: isPrimary,
    //     }).then(result => {
    //     // console.log('check result' + JSON.stringify(result));
    //     }).catch(error=>{
    //     // console.log('error11--'+JSON.stringify(error));
    //   });  
  }
  sendIDVStartedVal(value) {
    const event = new CustomEvent('idvverificationstarted', {
      detail: value
    });
    this.dispatchEvent(event);
  }

  @api startIdvVerification() {
    this.showInProgressPopup = false;
    this.ShowFirstModel = true;
    this.Livenessattempt = true;
    const referenceId = crypto.randomUUID();
    sessionStorage.setItem('referenceTransactionId', referenceId);
  }

  triggerDocVerificationStatusTokenCallout() {
    this.showTrackerCalloutSpinner = true;

    /*const referenceId = sessionStorage.getItem('referenceTransactionId');
    if (!referenceId) {
      return;
    }*/

    const isPrimary = this.isprimaryowner;
    let ocaId = this.currentoca?.Id;
    // console.log('ocaId>>>',ocaId);
    if (!ocaId || ocaId == undefined) {
      ocaId = this.primaryowneroca.Online_Credit_Application__c;
    }
    if (ocaId) {
      // Added by harshdeep for bfx story 87818 to show Mobile confirmation popup if second tile is selected
      if (this.Livenessattempt == false) {
        this.ShowFirstModel = false;
        this.showMobConfirmPopup = true;
        this.showTrackerCalloutSpinner = false;
        this.continueIDVbtn = true;
      }
      else {
        setTimeout(() => {
        // if (this.isprimaryowner === false || this.isprimaryowner === 'false')  {
        // Guest user (co-applicant) - use tokenization
        const tokenPayload = {
          ocaId: ocaId,
          //referenceTransactionId: referenceId,
          ownerId: this.primaryowneroca.Id,
          isPrimary: isPrimary
        };
        this.tokenPayload = btoa(JSON.stringify(tokenPayload));

        getsignedEncryption({ token: this.tokenPayload })
          .then((result) => {
            this.encryptedData = result;
            triggerDocVerificationStatusToken({ token: this.encryptedData })
              .then((result) => {
                this.documentVerificationTrust = result.documentVerificationTrust;
                this.statusCode = result.status_code;
                this.showTrackerCalloutSpinner = false;
                this.continueIDVbtn = true;
                //console.log('reiterated call'+ JSON.stringify(result));
                if (this.documentVerificationTrust == null && this.documentVerificationTrust == undefined && this.statusCode != null && this.statusCode != ''){   
                  this.ShowFirstModel = false;
                  this.ShowSecondModel = true;
                }
                if( this.documentVerificationTrust != null && this.documentVerificationTrust != '' && this.documentVerificationTrust != undefined)
                {
                  this.handleIDVVerfContinue();
                }
              })
              .catch(error => {
                //console.error('Error calling coapp token-based token callout:', error);
                this.showTrackerCalloutSpinner = false;
              })
          })
          .catch(error => {
            // console.error('Error encrypting coapp token:', error);
            this.isLoading = false;
          });
      }, 1500);
    }
    }
  }

  handleVerificationComplete() {
    this.showInProgressSpinner = true; // Show spinner 
    // Aishwarya added Call Apex to trigger callout US:65046: START  
    /*const referenceId = sessionStorage.getItem('referenceTransactionId');
    if (!referenceId) {
      return;
    }*/

    const isPrimary = this.isprimaryowner;
    let ocaId = this.currentoca?.Id;
    // console.log('ocaId>>>',ocaId);
    if (!ocaId || ocaId == undefined) {
      ocaId = this.primaryowneroca.Online_Credit_Application__c;
    }
    if (ocaId) {
      setTimeout(() => {
        // if (this.isprimaryowner === false || this.isprimaryowner === 'false')  {
        // Guest user (co-applicant) - use tokenization
        const tokenPayload = {
          ocaId: ocaId,
          //referenceTransactionId: referenceId,
          ownerId: this.primaryowneroca.Id,
          isPrimary: isPrimary
        };
        this.tokenPayload = btoa(JSON.stringify(tokenPayload));

        getsignedEncryption({ token: this.tokenPayload })
          .then((result) => {
            this.encryptedData = result;
            triggerDocVerificationStatusToken({ token: this.encryptedData })
              .then((result) => {
                this.documentVerificationTrust = result.documentVerificationTrust;
                this.statusCode = result.status_code;
                  // console.log(' this.documentVerificationTrust????'+  this.documentVerificationTrust);  
                  // console.log('this.statusCode ????'+ this.statusCode );    
                  // console.log('triggerDocVerificationStatusToken Triggered????'+ result); 
                 this.showInProgressPopup = false;
                 if (this.documentVerificationTrust == null && this.documentVerificationTrust == undefined && this.statusCode != null && this.statusCode != ''){
                   //if(this.statusCode == 200){
                    //console.log('overe here????'+ this.maxAttemptValue );    
                  if(this.maxAttemptValue  == 1)
                  {
                  this.ShowFirstModel = true;
                  }
                  else if(this.maxAttemptValue  == 2 || this.maxAttemptValue  == 3)
                  {
                  this.ShowSecondModel = true;
                  this.Livenessattempt = false;
                  //console.log(' this.Livenessattempt');
                  }
                  else if(this.maxAttemptValue  == 4)
                  {
                  this.ShowThirdModel = true;
                  }
                 }
                 if( this.documentVerificationTrust != null && this.documentVerificationTrust != '' && this.documentVerificationTrust != undefined)
                 {
                      this.btnIDVStarted = true;
                 }
                  this.showInProgressSpinner = false;
              })
              .catch(error => {
                //console.error('Error calling coapp token-based token callout:', error);
                this.showInProgressSpinner = false;
              })
              // .finally(() => {
              //   // Have to call method to fetch document trust status after that set loading false and first model to true
              //   this.isLoading = false; // Hide spinner  
              //   this.ShowFirstModel = true; // Show First Model if Doc Trust value is Null or callout failed
              // });
          })
          .catch(error => {
            // console.error('Error encrypting coapp token:', error);
            this.isLoading = false;
          });
        /*  } else {
              // Primary user - direct callout
              triggerDocVerificationStatus({
                  ocaId: ocaId,
                  referenceTransactionId: referenceId,
                  ownerId: this.primaryowneroca.Id,
                  isPrimary: isPrimary
              })
                  .then(() => {
                      
                  })
                  .catch(error => {
                     // console.error('Error triggering callout:', error);
                  });
          }*/
      }, 1500);
    }
    // Aishwarya added Call Apex to trigger callout US:65046: END 
  }
  handleDataReceived(event) {
    const data = event.detail;
    // Process the received data
    // console.log('Data received from child:', data);
  }
  serviceSelectionHandler(event) {
    var clickedTile = event.currentTarget.name;
    this.template.querySelector('.' + clickedTile).classList.add('section-active');

    if (clickedTile != 'tile3') {
      tileArray.forEach(tile => {
        if (tile != clickedTile && tile != 'tile3') {
          this.template.querySelector('.' + tile).classList.remove('section-active');
        }
      });
    }
  }
  handleIDVVerfContinue(event) {
    // this.ShowFirstModel = false;
    // this.ShowSecondModel = true;
    //this.ShowThirdModel = true;
    // if(this.Livenessattempt == true)
    // {
    //   console.log('inside handleIDVVerfContinue');
    // const referenceId = sessionStorage.getItem('referenceTransactionId');
    // if (!referenceId) {
    //   return;
    // }
    // const isPrimary = this.isprimaryowner;
    // let ocaId = this.currentoca?.Id;
    // //console.log('ocaId>>>', ocaId);
    // if (!ocaId || ocaId == undefined) {
    //   ocaId = this.primaryowneroca.Online_Credit_Application__c;
    // }
    // if (ocaId) {
    //   setTimeout(() => {
    //     const tokenPayload = {
    //       ocaId: ocaId,
    //       referenceTransactionId: referenceId,
    //       ownerId: this.primaryowneroca.Id,
    //       isPrimary: isPrimary
    //     };
    //     this.tokenPayload = btoa(JSON.stringify(tokenPayload));

    //     getsignedEncryption({ token: this.tokenPayload })
    //       .then((result) => {
    //         this.encryptedData = result;
    //         triggerDocVerificationCheckToken({ token: this.encryptedData })
    //           .then(() => {
    //             //console.log('triggerDocVerificationStatusToken Triggered????');
    //           })
    //           .catch(error => {
    //             //console.error('Error calling coapp token-based token callout:', error);
    //           })
    //           .finally(() => { });
    //       })
    //       .catch(error => {
    //         //console.error('Error encrypting coapp token:', error);
    //       });
    //   }, 1500);
    //   }
    // }
      if (this.Livenessattempt == false) {
        this.showMobConfirmPopup = true;
      }
      this.ShowFirstModel = false;
      this.ShowSecondModel = false;
  };
  tile1Handler(event) {
    this.continueIDVbtn = false;
    this.Livenessattempt = true;
    //console.log('continueIDVbtn:' + this.continueIDVbtn);
    var clickedTile = event.currentTarget.name;
    //console.log('clickedTile:' + clickedTile);
    this.template.querySelector('.' + clickedTile).classList.add('section-active');

    if (clickedTile != 'tile3') {
      tileArray.forEach(tile => {
        if (tile != clickedTile && tile != 'tile3') {
          this.template.querySelector('.' + tile).classList.remove('section-active');
        }
      });
    }
  };

  tile2Handler(event) {
    this.continueIDVbtn = false;
    this.Livenessattempt = false;
    //console.log('continueIDVbtn:' + this.continueIDVbtn);
    var clickedTile = event.currentTarget.name;
    //console.log('clickedTile:' + clickedTile);
    this.template.querySelector('.' + clickedTile).classList.add('section-active');

    if (clickedTile != 'tile3') {
      tileArray.forEach(tile => {
        if (tile != clickedTile && tile != 'tile3') {
          this.template.querySelector('.' + tile).classList.remove('section-active');
        }
      });
    }
  };
  handleCancelFirstModel() {
    this.ShowFirstModel = false;
    this.continueIDVbtn = true;
    //console.log('this.ShowFirstModel:'+ this.ShowFirstModel);
  };
 handleCancelSecondModel() {
    this.ShowSecondModel = false;
    //console.log('this.ShowSecondModel:'+ this.ShowSecondModel);
  };
  handleClose() {
    this.ShowThirdModel = false;
}
}