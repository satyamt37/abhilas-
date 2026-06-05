import { LightningElement, track, api } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import saveRequest from "@salesforce/apex/gc_InsuranceController.saveRequest";
import createInsuranceProspect from "@salesforce/apex/GC_INS_CreateProspects.createInsuranceProspect";
import getUserInfo from "@salesforce/apex/GC_INS_CreateProspects.getUserInfo";

import holderName from '@salesforce/label/c.GC_INS_PolicyholderName';
import contactFirstName from '@salesforce/label/c.GC_INS_ContactFirstName';
import contactLastName from '@salesforce/label/c.GC_INS_ContactLastName';
import saveAndExit from '@salesforce/label/c.GC_INS_SaveAndExit';
import saveProgress from '@salesforce/label/c.GC_INS_SaveProgress';
import discard from '@salesforce/label/c.GC_INS_DiscardChanges';
import modalMessage from '@salesforce/label/c.GC_INS_FollowingFields';

export default class Gc_Ins_CustomerInformation extends NavigationMixin(
  LightningElement
) {
  _request = {};
  @track requestDetail = {};
  @track hasRequestDetails = false;
  isLoading = false;
  hasError = false;
  isCustomerRequest = false;
  isDealerRequest = false;
  isInternalRequest = false;
  reqId = '';
  isInsProspectAccSelected = false;
  @api addedEquipments;

  @api
  get request() {
    return this._request;
  }
  set request(value) {
   
    this._request = JSON.parse(JSON.stringify(value));
    if (
      this._request &&
      typeof this._request == "object" &&
      this._request.hasOwnProperty("requestDetail")
    ) {
      this.requestDetail = { ...this._request.requestDetail };
      this.hasRequestDetails = true;
      this.reqId = this._request.id ? this._request.id : '';
    }
  }

  showSaveExitModal = false;
  disableModalSave = true;
  show = {
    policyholderName: true,
    firstName: true,
    lastName: true
  }
  policyholderName
  firstName
  lastName
  @track showCustomerInformation = true;
  @track showEquipmentCoverage = false;
  @track addressDetails
  @track isAddresshasError = true;
  custInfoComplete = false;
  lockAddressFields = false;
  isBOhasError = true;
  nextStep = "Coverage";

  handleOnChange(event) {
    if(!(this.isAddresshasError || !this.custInfoComplete || this.isBOhasError)) {
      this.hasError = false;
    }
  }

  label = {
    holderName,
    contactFirstName,
    contactLastName,
    saveAndExit,
    saveProgress,
    discard,
    modalMessage,
  }

  connectedCallback() {
    getUserInfo()
      .then((result) => {
        this.request.customerRequest = result.isCustomer;
        this.isCustomerRequest = result.isCustomer;
        this.isDealerRequest = result.isDealer;
        this.isInternalRequest = result.isInternalUser;
        
        if(!this.requestDetail.hasOwnProperty("accountInfo")) {
          this.requestDetail.accountInfo = {};
        }
      })
      .catch((error) => {
        if (error) {
        }
      });
  }

  addressSelected(event) {
    this.isAddresshasError = event.detail.enteredAddressError;
  }

  //updates the address fields when an account is selected in the CustomerDetails section
  handleAccountSelection(event) {
    let custAddrDetails = event.detail.addressDetail;
    
    let addDetails = {
      shipToAddress: {
        street: custAddrDetails.paStAddr,
        city: custAddrDetails.paCity,
        state: custAddrDetails.paState,
        postalCode: custAddrDetails.paZipcode,
        country: custAddrDetails.paCountry
      },
      billingAddress: {
        street: custAddrDetails.baStAddr,
        city: custAddrDetails.baCity,
        state: custAddrDetails.baState,
        postalCode: custAddrDetails.baZipcode,
        country: custAddrDetails.baCountry
      }
    }
 
    if(!this.requestDetail.hasOwnProperty("accountInfo")) {
      this.requestDetail.accountInfo = {};
    }
    this.requestDetail.accountInfo.accountId = custAddrDetails.accountId;
    this.requestDetail.accountInfo.accountName = custAddrDetails.policyholderName;
    this.requestDetail.accountInfo.shipToAddress = addDetails.shipToAddress;
    this.requestDetail.accountInfo.billingAddress = addDetails.billingAddress;

    if(!this.requestDetail.hasOwnProperty("contactDetails")) {
      let assigncontDetails = { };
        this.requestDetail.contactDetails = assigncontDetails;
    }
    this.requestDetail.dealerId = event.detail.dealerId;
    this.requestDetail.dealerName = event.detail.dealerName;
    this.hasRequestDetails = true;
    
    if(!custAddrDetails.new && !this.isEmpty(addDetails.billingAddress.street) && !this.isEmpty(addDetails.billingAddress.city) 
    && !this.isEmpty(addDetails.billingAddress.state) && !this.isEmpty(addDetails.billingAddress.postalCode) && !this.isEmpty(addDetails.billingAddress.country)) {
      this.lockAddressFields = true;
    } else {
      this.lockAddressFields = false;
    }
    this.template.querySelector("c-gc-_-i-n-s-_-customer-address").uncheckBilling();
  }

  handleBOSelected(event) {
    this.isBOhasError = event.detail.isBOhasFormError;
  }

  handleCustomerUpdate(event) {
    this.requestDetail.dealerId = event.detail.dealerId;
    this.requestDetail.dealerName = event.detail.dealerName;
    if(!this.requestDetail.hasOwnProperty("accountInfo")) {
      this.requestDetail.accountInfo = {};
    }
    if(!this.requestDetail.hasOwnProperty("contactDetails")) {
      this.requestDetail.contactDetails = {};
    }
    this.requestDetail = {...this.requestDetail, ...event.detail};
    this.custInfoComplete = event.detail.isFormComplete;
  }

  handlePrevScreen() {
    this.dispatchEvent(
      new CustomEvent("previous", {
        detail: {
          requestData: this.request,
          step: "Back"
        }
      })
    );
  }

  saveFunction() {
    this.handleSave(false);
  }

  @api handleSave(nextPage) {
    this.isSaveFormError = false;
    this.isLoading = true;
    let custDetails = this.template
      .querySelector("c-gc-_-i-n-s-_-customer-details")
      .getRequestDetails();

    let custAddrDetails = this.template
      .querySelector("c-gc-_-i-n-s-_-customer-address")
      .getAddressDetails();

    let boDetails = this.template
      .querySelector("c-gc-_-i-n-s-_-customer-business-operation")
      .getBODetails();

      let lhDetailTemplate = this.template
      .querySelector("c-gc-_-i-n-s-_-loss-history")

    let lhDetails = lhDetailTemplate.getLOSSHISTORY();
    

    let contDetails = {
      firstName: this.isEmpty(custDetails.firstName) ? this.firstName : custDetails.firstName,
      lastName: this.isEmpty(custDetails.lastName) ? this.lastName : custDetails.lastName,
      email: custDetails.email,
      phone: custDetails.phone,
      contactId: custDetails.contactId
    };
    let accDetails = {
      accountId: custDetails.accountId,
      accountName: this.isEmpty(custDetails.policyholderName) ? this.policyholderName : custDetails.policyholderName,
      doingBusAs: custDetails.doingBusinessAs,
      policyholderType: custDetails.policyholderType,
      billingAddress: {
        street: custAddrDetails.baStAddr,
        city: custAddrDetails.baCity,
        state: custAddrDetails.baState,
        postalCode: custAddrDetails.baZipcode,
        country: custAddrDetails.baCountry
      },
      shipToAddress: {
        street: custAddrDetails.paStAddr,
        city: custAddrDetails.paCity,
        state: custAddrDetails.paState,
        postalCode: custAddrDetails.paZipcode,
        country: custAddrDetails.paCountry
      }
    };
    this.requestDetail.jobSites = boDetails.jobsite;
    this.requestDetail.jobSiteRadius = boDetails.jobsiteradius;
    this.requestDetail.demo = boDetails.Demolition;
    this.requestDetail.mulch = boDetails.MulchProcessing;
    this.requestDetail.forestry = boDetails.Forestry;
    this.requestDetail.noneListed = boDetails.NoneListed;
    this.requestDetail.sustainedDamage = boDetails.equipmentdamage;
    this.requestDetail.lendequipment = boDetails.lendequipment;
    this.requestDetail.safetyDirectorForeman = boDetails.safetydirector;
    this.requestDetail.siteForeman = boDetails.siteforeman;
    this.requestDetail.lossYear = boDetails.lossYear;
    this.requestDetail.lossAmount = boDetails.lossAmount;
    this.requestDetail.lossPrevention = boDetails.lossPrevention;

    this.requestDetail.contactDetails = contDetails;
    this.requestDetail.accountInfo = accDetails;
    this.requestDetail.dealerId = custDetails.selectedDealer;
    this.requestDetail.dealerName = custDetails.selectedDealerName;
    this.requestDetail.primaryOperations = custDetails.industry;
    this.requestDetail.industryDescription = custDetails.indDescription;
    this.requestDetail.businessStartYr = custDetails.businessStartYr;
    if(this.isCustomerRequest)
      this.requestDetail.requestSubmittedBy = 'Customer';
    else if(this.isDealerRequest)
      this.requestDetail.requestSubmittedBy = 'Dealer';
    else if(this.isInternalRequest)
      this.requestDetail.requestSubmittedBy = 'Internal';
    
    if(this.isEmpty(this.requestDetail.accountInfo.accountName) || this.isEmpty(this.requestDetail.contactDetails.firstName) || this.isEmpty(this.requestDetail.contactDetails.lastName)) {
      this.isLoading = false;
      this.show.policyholderName = this.isEmpty(this.requestDetail.accountInfo.accountName);
      this.show.firstName = this.isEmpty(this.requestDetail.contactDetails.firstName);
      this.show.lastName = this.isEmpty(this.requestDetail.contactDetails.lastName);
      this.showSaveExitModal = true;
    } else {
      createInsuranceProspect({ //handles creating or updating the prospect account and contact
        cont: this.requestDetail.contactDetails,
        acc: this.requestDetail.accountInfo
      })
        .then((result) => {
          if (result) {
            this.requestDetail.accountInfo.accountId = result.accountId;
            this.requestDetail.contactDetails.contactId = result.contactId;
          }
          this.request.requestDetail = this.requestDetail;
          let lossString = Object.assign({}, lhDetails);
          
          this.request.requestDetail.lossHistoryDetails = JSON.stringify(lossString);
          saveRequest({ requestData: this.request }) //creates or updates the Request object with all details
            .then((result) => {
              this.isLoading = false;
              this.request = JSON.parse(JSON.stringify(result));
              this.handleNextPage(nextPage);
            })
            .catch((error) => {
              this.isSaveFormError = true;
              this.showMessage("Error", error.body.message, "error");
              this.isLoading = false;
            });
        })
        .catch((error) => {
          this.isSaveFormError = true;
          this.showMessage("Error", error.message, "error");
          this.isLoading = false;
        });
    }
  }

  handleNextPage(nextPage) {
    if (!this.isSaveFormError && nextPage) {
      this.dispatchEvent(
        new CustomEvent("next", {
          detail: {
            requestData: this.request,
            step: this.nextStep
          }
        })
      );
    } else if (!this.isSaveFormError) {
      this.dispatchEvent(
        new CustomEvent("next", {
          detail: {
            requestData: this.request,
            step: "Home"
          }
        })
      );
    }
  }
  showMessage(titleText, messageText, variant) {
    const evt = new ShowToastEvent({
      title: titleText,
      message: messageText,
      variant: variant
    });
    this.dispatchEvent(evt);
  }

  goNext() {
    this.dispatchEvent(
      new CustomEvent("next", {
        detail: {
          requestData: this.request,
          step: this.nextStep
        }
      })
    );
  }

  handleNext() {
    let hasLostHistory = this.template.querySelector("c-gc-_-i-n-s-_-loss-history").checkRequiedFields();
    if(this.isAddresshasError || !this.custInfoComplete || this.isBOhasError || !hasLostHistory) {
      this.hasError = true;
       let custDetails = this.template
      .querySelector("c-gc-_-i-n-s-_-customer-details")
      .checkRequiedFields();

      let custAddrDetails = this.template
      .querySelector("c-gc-_-i-n-s-_-customer-address")
      .checkRequiedFields();
      let boDetails = this.template
      .querySelector("c-gc-_-i-n-s-_-customer-business-operation")
      .checkRequiedFields();
      
    } else {
      this.handleSave(true);
    }
  }

  // handles inputs from the contact modal
  handleModalInput(event) {
    const value = event.target.value;
    const fieldName = event.target.name;
    this[fieldName] = value;

    if (this.isEmpty(value)) {
      event.target.classList.add("addressInfo");
      event.target.classList.add("required-data");
    } else {
      event.target.classList.remove("addressInfo");
      event.target.classList.remove("required-data");
    }

    this.updateButtonStatus();
  }

  // enables the modal button if all fields have been completed
  updateButtonStatus() {
    this.disableModalSave = false;
    for(const key in this.show) {
      if(this.show[key] && !this.disableModalSave) {
        this.disableModalSave = this.isEmpty(this[key]);
      }
    }
  }

  closeModal() {
    this.showSaveExitModal = false;
  }

  isEmpty(value) {
    return (value == null || value == "" || value == "undefined");
  }

  handleInsProspectAccSelection(event) {
    this.isInsProspectAccSelected = event.detail;
  }
}