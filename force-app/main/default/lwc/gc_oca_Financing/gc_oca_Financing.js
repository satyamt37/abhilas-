import { LightningElement, api, wire, track } from 'lwc';
import getScreenSettings from '@salesforce/apex/GC_OCA_ApplicantInformationController.getApplicantScreenDetails';
import getSaveSettings from '@salesforce/apex/GC_OCA_ApplicantInformationController.saveInformation';
import DocverificationDoneCheck from '@salesforce/apex/GC_OCA_ApplicantInformationController.isDocverificationDone';
import getCountryData from '@salesforce/apex/GC_OCA_ApplicantInformationController.getCurrentUserCountryData'; // US:65928
import save_exit from '@salesforce/label/c.GC_OCA_Button_Label_Save_And_Exit';
import save from '@salesforce/label/c.GC_OCA_Button_Label_Save_And_Exit';
import getRetailRecordType from '@salesforce/apex/GC_OCA_ApplicantInformationController.isThisOCAOfRetailType';
import verificationStatusComplete from '@salesforce/apex/GC_OCA_IDVerification_Controller.verificationStatusComplete';//Added to get Status of IDV Story 68927
import { NavigationMixin } from "lightning/navigation";
import GC_OCA_Financing_Requirements_Title from '@salesforce/label/c.GC_OCA_Financing_Requirements_Title';
import GC_OCA_Model_Additional_Auth_User_Name from '@salesforce/label/c.GC_OCA_Model_Additional_Auth_User_Name';
import GC_OCA_Financing_Requirements_Summary from '@salesforce/label/c.GC_OCA_Financing_Requirements_Summary';
import GC_OCA_Model_Financial_Statement_Info_Dual from '@salesforce/label/c.GC_OCA_Model_Financial_Statement_Info_Dual';
import GC_OCA_CatCard_Header from '@salesforce/label/c.GC_OCA_CatCard_Header';
import GC_OCA_Final_Disclosure_Note from '@salesforce/label/c.GC_OCA_Final_Disclosure_Note';
import GC_OCA_Equipment_Finacning_Header from '@salesforce/label/c.GC_OCA_Equipment_Finacning_Header';
import GC_OCA_Dual_Add_Auth_user from '@salesforce/label/c.GC_OCA_Dual_Add_Auth_user';
import GC_NewCreditApplication_Exit from "@salesforce/label/c.GC_NewCreditApplication_Exit";
import GC_OCA_Additional_Owner_Save_Exit_Modal_Message from "@salesforce/label/c.GC_OCA_Additional_Owner_Save_Exit_Modal_Message";
import GC_NewCreditApplication_Cancel from "@salesforce/label/c.GC_NewCreditApplication_Cancel";
import GC_NewCreditApplication_Save from "@salesforce/label/c.GC_NewCreditApplication_Save";
import CreditLimitError from "@salesforce/label/c.GC_OCA_Model_otherCreditAmpInfo";
import ID_Verification_Limit_Reached from "@salesforce/label/c.ID_Verification_Limit_Reached";
import ID_Verification_Limit_Reached_Message from "@salesforce/label/c.ID_Verification_Limit_Reached_Message";
//port GC_OCA_IDVUnsupportedbusinesstypes from "@salesforce/label/c.GC_OCA_IDVUnsupportedbusinesstypes";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import gc_oca_css from "@salesforce/resourceUrl/GC_OCA_CSS";
import { loadStyle } from 'lightning/platformResourceLoader';
import ditKountCallout from '@salesforce/apex/GC_OCA_ApplicantInformationController.ditKountCallout'; //
import kountSDK from "c/kountWebClientSdk"; //
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
/* START 80983 - SKYC Search Get Data Callout */ 
import getDataSKYCSearchCallout from "@salesforce/apex/GC_OCA_SKYC_getDataWrapper.skycGetDataCallout"; 
/* END 80983 - SKYC Search Get Data Callout */ 

export default class gc_oca_financing extends NavigationMixin(LightningElement) {
    @track _sectionDetail;
    encryptedData;
    isUSLocale = false;
    @api
    set sectionDetail(value) {
        this._sectionDetail = { ...value };
    }
    get sectionDetail() {
        return this._sectionDetail;
    }
    showMaxAttemptPopup = false;
    sectionDetailUpdated;
    @api index;
    @api currentIndex;
    @api nextsectionLabel;
    @api ocaDataObj;
    @api primaryOwner;
    @track screenData;
    @track showConfirmPopup = false;
    @track recId;
    @track ocaWrapper;
    @api displayScreen = false;
    @track isLoading = true;
    @api screenName;
    @api componentName = 'Financing';
    @track  currentComponent = 'GC_OCA_Model'; // Used to initiate integration 
    @track displayDisclosure = false;
    @track isRetail = false;
    @track isCatCard = false;
    uuid; //
    ditSetting;//
    isAdditionalUserName = false;
    currentData = {};
    ocaId;
    accbillingstate;
    accshippingstate;
    @track idVerificationEnabled = false; // US:65928
    receivedIDVValue = false;// US:65928
    @api progressStepper;
    @track showFieldHelp = false;
    @track fieldLevelHelp = '';
    showprogressmessage = false;
    isBusinessVerEnabled = false;
    label = {
        save_exit,
        save,
        GC_OCA_Financing_Requirements_Title,
        GC_OCA_Financing_Requirements_Summary,
        GC_OCA_Model_Financial_Statement_Info_Dual,
        GC_OCA_CatCard_Header,
        GC_OCA_Equipment_Finacning_Header,
        GC_OCA_Dual_Add_Auth_user,
        GC_OCA_Model_Additional_Auth_User_Name,
        GC_NewCreditApplication_Exit,
        GC_OCA_Additional_Owner_Save_Exit_Modal_Message,
        GC_NewCreditApplication_Cancel,
        GC_NewCreditApplication_Save,
        CreditLimitError,
        GC_OCA_Final_Disclosure_Note,
        ID_Verification_Limit_Reached,
        ID_Verification_Limit_Reached_Message
    };


    connectedCallback() {
        //console.log('Fin Con 1');
        if (this.index === this.currentIndex) {
            //console.log('Fin Con 2');
            this.initialiseScreen();
          
            loadStyle(this, gc_oca_css + "/tooltip.css");
        }
    }


    handleChange(event) {
        let targetId = event.target.dataset.index;
        // let targetsId = event.target.dataset.targetId;
        // console.log('check field name1--' + event.target.name);
        // console.log('check field name3 val--' + event.detail.value);
        // console.log('check targefieldname 2--' + event.target.dataset.fieldname);
        //  console.log('check targefieldname 3--' + targetId);

        //if condition added by ankita for story number 65280 
        // if(event.target.name ==='billingOptions'){
        //     let value = event.target.value;
        //     let withoutTags = value.replace(/<[^>]*>/g, '').replace(/<script/i, ''); 
        //      let onlyWords = withoutTags.replace(/[^a-zA-Z\s]/g, '');
        //      let cleaned = onlyWords.replace(/\s+/g, ' ').trim();
        //           const fieldVal = this.sectionDetail.fieldDisplayList.find(f => f.fieldApiName === 'Billing_Preference__c');
        //          let matchedOption = fieldVal.picklistOptions.find(opt => {
        //              let plainValue = opt.value.replace(/<[^>]*>/g, '').trim().replace(/<script/i, '');
        //                 return plainValue === cleaned;
        //          });
        //          if (fieldVal.picklistOptions.some(opt => opt.label.includes(matchedOption.value) )) {
        //              this.sectionDetail.fieldDisplayList.find(f => f.fieldApiName === 'Billing_Preference__c').fieldValue = cleaned;     
                 
        //     //  console.log('in 147'+this.sectionDetail.fieldDisplayList.find(f => f.fieldApiName === 'Billing_Preference__c').fieldValue);

        //       }
        //  }else{
            let fieldValue = event.detail.value;

          if (event.target.dataset.fieldname == 'Credit_Amount__c' || event.target.name == 'Credit_Amount__c') {

            if(event.target.dataset.other){
                this.sectionDetail.fieldDisplayList[targetId].otherValue = event.detail.value;
                this.sectionDetail.fieldDisplayList[targetId].otherVariant = fieldValue ? '' : 'label-hidden';
                //console.log('check other value @@@1' + this.sectionDetail.fieldDisplayList[targetId].otherValue);
            } else {
                this.sectionDetail.fieldDisplayList[targetId].isOther = (event.detail.value == 'Other');
                this.sectionDetail.fieldDisplayList[targetId].fieldValue = event.detail.value;
                this.sectionDetail.fieldDisplayList[targetId].otherVariant ='label-hidden';
                this.sectionDetail.fieldDisplayList[targetId].otherValue = undefined;
                
                this.sectionDetail.fieldDisplayList[targetId].variant = fieldValue ? '' : 'label-hidden';
            }
            // console.log('In FIeld', this.sectionDetail.fieldDisplayList[targetId].isOther)
        } else if (event.target.type === 'checkbox') {

            this.sectionDetail.fieldDisplayList[targetId].fieldValue = event.target.checked;
            this.sectionDetail.fieldDisplayList[targetId].variant = typeof fieldValue !== undefined && fieldValue !== null && fieldValue !== '' ? '' : 'label-hidden';

        } else {

            if (this.sectionDetail.fieldDisplayList[targetId].isOther && event.target.name != 'Billing_Preference__c') {  //added by navaneeth 52697
                // console.log('check ta@@@rgetId111--' + event.detail.value);
                this.sectionDetail.fieldDisplayList[targetId].otherValue = event.detail.value;
                
            }

            else {
                // console.log('check ta@@@rgetId222--' + event.detail.value);
                this.sectionDetail.fieldDisplayList[targetId].fieldValue = event.detail.value;
                this.sectionDetail.fieldDisplayList[targetId].variant = typeof fieldValue !== undefined && fieldValue !== null && fieldValue !== '' ? '' : 'label-hidden';
            }
      //  }
       }

        /* if (event.target.dataset.fieldname == 'Credit_Amount__c' && !event.target.dataset.other) {

            this.sectionDetail.fieldDisplayList[targetId].isOther = (event.detail.value == 'Other');
            this.sectionDetail.fieldDisplayList[targetId].variant = typeof fieldValue !== undefined && fieldValue !== null && fieldValue !== '' ? '' : 'label-hidden';

            console.log('In FIeld', this.sectionDetail.fieldDisplayList[targetId].isOther)
        } */
         
        const classkey = event.target.dataset.entry;

        if(this.sectionDetail.fieldDisplayList[targetId].helpText != undefined && this.sectionDetail.fieldDisplayList[targetId].helpText.length > 0) {  //updated by navaneeth 52697
            if (fieldValue.length == 0) {       
                this.fieldLevelHelp ='';  //added to set field-level-help blank
                var elementVar = this.template.querySelector('[data-classkey="' + classkey + '"]');
                elementVar.classList.add('slds-hide');
                 

             } else {   
            
                this.fieldLevelHelp = this.sectionDetail.fieldDisplayList[targetId].helpText; 
                var elementVar = this.template.querySelector('[data-classkey="' + classkey + '"]');
                elementVar.classList.remove('slds-hide');
              
             }
        }
       
    }
   //added to hide tooltip on load
    // get fieldLevelHelp() {
    //     return this.fieldLevelHelp ? this.fieldName.helpText : '';
    // }

    @api
    handleCheckRequireFields() {
        this.currentData = {};
        const allValid = [...this.template.querySelectorAll('lightning-input,lightning-combobox')]
            .reduce((validSoFar, inputCmp) => {
                let isVaild = false;
                let value = inputCmp.value;
                let isReuqired = inputCmp.required;
                let fieldName = inputCmp.fieldName;
                this.currentData[fieldName] = value;
                isVaild = isReuqired ? !!value : true;
                //console.log('fieldName:'+ inputCmp.name + 'inputCmp.value:' + inputCmp.value);
                if (!isVaild && inputCmp.name != 'Credit_Amount__c' ) {
                    inputCmp.checkValidity();
                    inputCmp.setCustomValidity('Required fields are missing');
                    inputCmp.reportValidity();
                }
                else {
                    inputCmp.setCustomValidity('');
                    inputCmp.reportValidity();
                }

                return validSoFar && isVaild && inputCmp.checkValidity();
            }, true);
        // if (this.sectionDetail.contactRole) {
        //     this.currentData['Contact_Role_Multi__c'] = this.sectionDetail.contactRole;
        // }
        return allValid;
    }

    @api getSectionData() {
        // console.log({ 'objectApiName': this.sectionDetail.objectApiName, 'data': this.currentData, 'sectionApiName': this.sectionDetail.sectionApiName });
        return { 'objectApiName': this.sectionDetail.objectApiName, 'data': this.currentData, 'sectionApiName': this.sectionDetail.sectionApiName };
    }

    get sectionTitle() {
        if (this.sectionDetail) {
            let customLabel = getLabel(this.sectionDetail.sectionApiName);
            if (customLabel !== "") {
                return customLabel;
            } else {
                return this.sectionDetail.sectionTitle;
            }
        }
        return "";
    }

    @api
    updateText(event , calledByStepper, jumpToIndex) {
        
        let allvalid = this.handleCheckRequireFields();
        if (!allvalid) {
            const event = new ShowToastEvent({
                variant: 'error',
                title: 'Online Application',
                message:
                    'Required fields are missing',
            });
            this.dispatchEvent(event);
        } 
        else {
            let docCheck = {
                ocaId  : this.ocaId
            };

            docCheck = btoa(JSON.stringify(docCheck));

            getsignedEncryption({ token: docCheck })
            .then((result) => {
                this.encryptedData = result;

                DocverificationDoneCheck({
                    token: this.encryptedData
                }).then(result => {
                    //console.log('result value is' + JSON.stringify(this.sectionDetail.primaryOwner));
                    //console.log('result value is'+ result);
                    // console.log('result value is'+ result+ '>>Flag'+ this.idVerificationEnabled);
                    //console.log('result value is'+ result+ '>>Flag'+ this.isUSLocale);
                    if((this.idVerificationEnabled && result == '') || !this.idVerificationEnabled || !this.isUSLocale) {
                        this.showMaxAttemptPopup = false;
                        this.isLoading = true;
                        let indexNumber;
                            if(calledByStepper) {
                                indexNumber = jumpToIndex;
                            } else {
                                indexNumber = this.currentIndex + 1;
                            }
                        const steps = this.progressStepper;
                        const currentStep = steps[indexNumber].name;
                        //console.log(JSON.stringify(this.sectionDetail));
                        //Added by Ashwini US - 29147 - calledFromNext and currentComponent added to initiate callout's on financing page 

                        let saveSetting = {
                                    screenDetailsData : JSON.stringify(this.sectionDetail),
                                    currentComponent  : this.currentComponent,
                                    calledFromNext    : true,
                                    sectionIndex      : indexNumber,
                                    screenName        : currentStep,
                                    doEQFBusinessVerificationCallout: this.isBusinessVerEnabled
                                };

                        saveSetting = btoa(JSON.stringify(saveSetting));

                        getsignedEncryption({ token: saveSetting })
                        .then((result) => {
                        this.encryptedData = result;

                            getSaveSettings({
                                token: this.encryptedData
                            }).then(result => {
                                this.handleNextScreen();
                                this.isLoading = false;
                                // console.log('currindex--' + this.currentIndex);
                                //  this.hideSpinner = true;
                            }).catch(error => {
                                this.isLoading = false;
                                // console.log('error--' + error);
                                // console.log('error11--' + JSON.stringify(error));
                                const event = new ShowToastEvent({
                                    variant: 'error',
                                    title: 'Online Application',
                                    message: error.body.message,
                                });
                                this.dispatchEvent(event); 
                            });

                        })
                        .catch(error => {
                            // console.error('Error verificationStatusComplete token:', error);
                        });
                    } 

                    else if(this.idVerificationEnabled && result == 'Max attempt reached') {
                        this.showMaxAttemptPopup = true;
                    } else if(this.idVerificationEnabled && result == 'Callout Pending') {
                        this.showMaxAttemptPopup = false;
                        this.template.querySelector("c-gc_oca_idv_verification").startIdvVerification();
                    }

                    //  else if(this.idVerificationEnabled && this.sectionDetail.primaryOwner.Document_Verification_Trust_Status__c == null && this.sectionDetail.primaryOwner.Track_Maximum_Number_of_Attempts__c == 4) {
                    //     console.log('inside the 343');
                    //     this.showMaxAttemptPopup = true;
                    // }   else if(this.idVerificationEnabled && this.sectionDetail.primaryOwner.Document_Verification_Trust_Status__c == null && (this.sectionDetail.primaryOwner.Track_Maximum_Number_of_Attempts__c == null || this.sectionDetail.primaryOwner.Track_Maximum_Number_of_Attempts__c < 4)) {
                    //      console.log('inside the 346');
                    //     this.showMaxAttemptPopup = false;
                    //     this.template.querySelector("c-gc_oca_idv_verification").startIdvVerification();
                    // }
                    // console.log('inside this.idVerificationEnabled:' + this.idVerificationEnabled);
                    // console.log('inside this.Document_Verification_Trust_Status__c:' + this.sectionDetail.primaryOwner.Document_Verification_Trust_Status__c);
                    // console.log('inside this.Track_Maximum_Number_of_Attempts__c:' + this.sectionDetail.primaryOwner.Track_Maximum_Number_of_Attempts__c);
                });
            });

                /* START 80983 - SKYC Search Get Data Callout */
                if(this.sectionDetail.ocaDataObj.Business_Type__c == 'Company' || this.sectionDetail.ocaDataObj.Business_Type__c == 'Trust' || this.sectionDetail.ocaDataObj.Business_Type__c == 'Sole Trader' || this.sectionDetail.ocaDataObj.Business_Type__c == 'Partnership'){
                    getDataSKYCSearchCallout({
                        ocaId: this.sectionDetail.ocaDataObj.Id,
                        ocaName: this.sectionDetail.ocaDataObj.Name,
                        ownerId: this.sectionDetail.ocaDataObj.OwnerId
                    }).then((result) => {

                    }).catch(error => {
                                    // console.error('Error verificationStatusComplete token:', error);
                                });
                }
                /* END 80983 - SKYC Search Get Data Callout */

        }

        
        

        return allvalid;

    }

    closeIdvmodalpopup() {
        this.showMaxAttemptPopup = false;
    }

    initialiseScreen() {
        this.isLoading = true;
        this.displayScreen = false;
        getScreenSettings({
            screenName: this.componentName,
            ocaType: 'catcard'

        }).then(result => {
            this.sectionDetail = result;
           //console.log('sessionid=' + JSON.stringify(this.sectionDetail.OCA_Locale__c));
            this.ocaDataObj = this.sectionDetail.ocaDataObj;
            this.isUSLocale = this.sectionDetail.ocaDataObj.OCA_Locale__c != null && this.sectionDetail.ocaDataObj.OCA_Locale__c.toLowerCase().includes('us') ? true: false;
            this.primaryOwner = this.sectionDetail.primaryOwner;
           // console.log('[#] this.primaryOwner: '+  JSON.stringify(this.sectionDetail.primaryOwner));
              
            this.callGetRetailRecordType();
            if (this.index === this.currentIndex) {
                this.displayScreen = true;
            }
            this.uuid = this.sectionDetail.uuid; //
            this.ditSetting = this.sectionDetail.ditKountSetting;
            this.recId = result.recordId;
            this.sectionDetailUpdated = result;
            this.ocaWrapper = result.ocaWrapper;
            this.ocaId = this.sectionDetail.ocaDataObj.Id;
            this.accbillingstate = this.sectionDetail.ocaDataObj.Account__r.BillingState;
            //if (this.accbillingstate != '' && this.accbillingstate != null) {
              // if (this.accbillingstate == 'NY' || this.accbillingstate == 'CA') {
               //    this.displayDisclosure = true;
               //}
           // } Commented above lines as credit limit is no longer available-Navaneeth 64533
          
                   //added to hide and show tooltip on page load
            this.sectionDetail.fieldDisplayList.forEach(field => {
                
                   
                if (field.fieldApiName === 'Cat_Card_Promo_Code__c') {
                  
                    //set Are_you_oca_owner__c to undefined if Prior_Bankruptcy__c is undefined
                    const fieldValue = this.sectionDetail.fieldDisplayList.find(f => f.fieldApiName === 'Cat_Card_Promo_Code__c');
                  
                    if (fieldValue.fieldValue === undefined) {
                       
                        this.fieldLevelHelp =''; 
                    }else{
                        this.fieldLevelHelp = fieldValue.helpText; 
                    }
                }
               /* if (field.fieldApiName === 'Billing_Preference__c') { //added by ankita story number 65280 
                    const fieldValue = this.sectionDetail.fieldDisplayList.find(f => f.fieldApiName === 'Billing_Preference__c');
                    fieldValue.picklistOptions = fieldValue.picklistOptions.map(opt => {
                        const cleanValue = opt.value.replace(/<[^>]*>/g, '').replace(/:/g, '').trim().replace(/<script/i, '');
                        return {
                            ...opt,
                            isChecked: cleanValue === fieldValue.fieldValue,
                            id:fieldValue.fieldSequence
                        };
                    });
                }*/
            });
            this.checkIDVerificationStatus();
            this.getIDVBusinessEnabled();
        });
        
    }
    checkIDVerificationStatus(){ //Added to get Status of IDV Story 68927

        const tokenPayload = {
            currentOcaId: this.ocaDataObj.Id
        };
        this.tokenPayload = btoa(JSON.stringify(tokenPayload));

        getsignedEncryption({ token: this.tokenPayload })
            .then((result) => {
                    this.encryptedData = result;
                                    verificationStatusComplete({ token: this.encryptedData })
                                          .then((result) => {
                                            this.showprogressmessage = result;
                                            this.getIDVerificationEnabled();// US: 65928 Calling the IDV enable check method
                                           // console.log('verificationStatusComplete Triggered????');
                                              
                                          })
                                          .catch(error => {
                                             // console.error('Error verificationStatusComplete callout:', error);
                                          });
                                  })
                                  .catch(error => {
                                     // console.error('Error verificationStatusComplete token:', error);
                                  });
              

       /* verificationStatusComplete({
        currentOcaId: this.ocaDataObj.Id
        }).then((result) => {
            this.showprogressmessage = result;
            this.getIDVerificationEnabled();// US: 65928 Calling the IDV enable check method
        })*/
    } 
    handleNextScreen() {
        const ocaInfo = this.ocaWrapper;
        this.dispatchEvent(new CustomEvent('nextclicked', {
            detail: ocaInfo
        }));
    }

    handlePrevScreen() {
        const ocaInfo = this.ocaWrapper;
        this.dispatchEvent(new CustomEvent('prevclicked', {
            detail: ocaInfo
        }));
    }

    openConfirmBox() {
        this.showConfirmPopup = true;
    }


    saveandexit(event) {
        
        // console.log('Save and exit called!');
        const indexNumber = this.currentIndex;
        const steps = this.progressStepper;
        const currentStep = steps[indexNumber].name;
        this.isLoading = true; // Show spinner

        let saveSetting = {
                        screenDetailsData : JSON.stringify(this.sectionDetail),
                        currentComponent  : this.currentComponent,
                        calledFromNext    : false,
                        sectionIndex      : indexNumber,
                        screenName        : currentStep
                    };

                    saveSetting = btoa(JSON.stringify(saveSetting));

        getsignedEncryption({ token: saveSetting })
        .then((result) => {
            this.encryptedData = result;
            getSaveSettings({
                token: this.encryptedData 
            }).then(async result => {
                // console.log('check result=='+JSON.stringify(result));

                this[NavigationMixin.Navigate]({
                    type: 'comm__namedPage',
                    attributes: {
                        name: 'GC_OCA_Tab__c'
                    }
                });
                this.isLoading = false;
            }).catch(error => {
                // console.log('error=='+error);
                this.isLoading = false;
                const event = new ShowToastEvent({
                    variant: 'error',
                    title: 'Online Application',
                    message: error.body.message,
                });
                this.dispatchEvent(event);
            });
            this.showConfirmPopup = false;
        })
        .catch(error => {
            // console.error('Error verificationStatusComplete token:', error);
        });
    }

    closemodalpopup() {
        this.showConfirmPopup = false;
    }

    showAdditionalUserName() {
        this.isAdditionalUserName = true;
    }

    handleAdditionalUNChange(event) {
        //this.ocaWrapper.ocaDataObj.Additional_Authorized_User_Name__c = event.target.value;
    }

    callGetRetailRecordType() {
        
        getRetailRecordType({
            ocaRecordTypeID: this.ocaDataObj.RecordTypeId
		}).then(result => {
            if(result == true){
                this.isRetail = true;
            } else{
                this.isRetail = false;
            }
            this.isLoading = false;
        }).catch(error=>{

        });
    }
    getIDVBusinessEnabled()
    {
      
        getCountryData()
        .then(result => {
            var invalidBusinessTypes = result.IDV_unsupported_business_types__c != null ? result.IDV_unsupported_business_types__c.split(';'):[];
            if( result.Enable_IDV_ID_Verification__c  && !invalidBusinessTypes.includes(this.sectionDetail.ocaDataObj.Business_Type__c) 
             ) { //Added by navaneeth 69285/70163 
                this.isBusinessVerEnabled = true;
            } 
         
        })
        .catch(error => {
            //console.error('Error in getIDVerification:', error);
        });   
    }
    // US:65928 Added by harshdeep
    getIDVerificationEnabled()
    {
        getCountryData()
        .then(result => {
            var invalidBusinessTypes = result.IDV_unsupported_business_types__c != null ? result.IDV_unsupported_business_types__c.split(';'):[];
            if(!result.Unsupported_business_type_for_BVC__c.includes(this.sectionDetail.ocaDataObj.Business_Type__c)){
                this.isBusinessVerEnabled = true;
            } else {
                this.isBusinessVerEnabled =false;
             }// added  by ankita 75306
            if( result.Enable_IDV_ID_Verification__c && this.sectionDetail.primaryOwner != undefined && !invalidBusinessTypes.includes(this.sectionDetail.ocaDataObj.Business_Type__c) && this.sectionDetail.ocaDataObj.Are_you_oca_owner__c //Added by navaneeth 69285/70163
               ) { //Added by navaneeth 69285/70163// added  by ankita 75306

                this.idVerificationEnabled = true;
                this.receivedIDVValue = !this.showprogressmessage;
            }  
           // console.log(' in line 488:' + this.sectionDetail.ocaDataObj.IDV_BusinessVerf_Unsupported_Types__c);
         
        })
        .catch(error => {
            //console.error('Error in getIDVerification:', error);
        });
    }
// Added by harshdeep to fetch if id verification started US:65928
    handleIDV_Verification(event) {
        //console.log('received event data'+ JSON.stringify(event.detail));
        this.receivedIDVValue = event.detail.checkIdvStarted;
        
        if(event.detail.calloutDITKout) {
                 const kountConfig = {
                    clientID: this.ditSetting.ClientID,
                    environment : this.ditSetting.Env,
                    isSinglePageApp: true,
                    //isDebugEnabled: true
                 };
                 kountSDK(kountConfig, this.uuid); //

            let calloutSetting = {
                ocaId: this.ocaDataObj.Id,
                currentComponent: this.currentCmp,
                sessionId: this.uuid,
                skipCallhistorytracker: false,
                OwnerEmail: null,
                ownerDob: null,
                ownerSsn: null,
                ownerFirstname: null,
                ownerLastname: null,
                ownermailingCountry: null,
                ownermailingStreet: null,
                ownermailingCity: null,
                ownermailingState: null,
                ownermailingPostal: null
            };

            calloutSetting = btoa(JSON.stringify(calloutSetting));
            //console.log('this.calloutSetting =='+this.calloutSetting );

            getsignedEncryption({
                token: calloutSetting
            })
            .then((result) => {
                this.encryptedData = result;
                //console.log('Step 3 - Encrypted token received:', this.encryptedData);
                ditKountCallout({
                token: this.encryptedData
                   /* ocaId: this.ocaDataObj.Id,
                    currentComponent: this.currentCmp,
                    sessionId: this.uuid,
                    skipCallhistorytracker: false,
                    OwnerEmail: null,
                    ownerDob: null,
                    ownerSsn: null*/
                }).then(result => {
                    // console.log('Step 3 - result:', result);
                    if(result == true) {
                        this.template.querySelector("c-gc_oca_idv_verification").idvCalloutResponseTracker();
                    }
                   //console.log('success dit response'+ JSON.stringify(result));
                }).catch(error => {
                    const event = new ShowToastEvent({
                        variant: 'error',
                        title: 'Online Application',
                        message: error.body.message,
                    });
                    this.dispatchEvent(event); 
                });
            }).catch((error) => {
                // console.error(`~~~ 182 ${JSON.stringify(error)}`);
                this.showErrorToast(error.message);
            })
        }
    }

}