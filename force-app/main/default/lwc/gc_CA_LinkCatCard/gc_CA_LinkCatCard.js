import { LightningElement, track, api } from "lwc";

import link_cat_card from "@salesforce/label/c.GC_CA_LinkCatCard";
import digit_cat_card_number from "@salesforce/label/c.GC_CA_DigitCatCardNumber";
import account_name_cat_card from "@salesforce/label/c.GC_CA_AccountNameCatCard";
import link_cat_card_checkbox from "@salesforce/label/c.GC_CA_LinkCatCardCheckbox";
import register_your_info from "@salesforce/label/c.GC_Register_YourInfo";
import submitButtonLabel from "@salesforce/label/c.GC_CA_SubmitLabel";

import success_cat_card from "@salesforce/label/c.GC_CA_CatCardLinkedSuccess";
import success_cat_card_copy from "@salesforce/label/c.GC_CA_CatCardLinkedSuccessCopy";
import showCatCardButtonLabel from "@salesforce/label/c.GC_CA_ShowCatCard";
import accountAuthorized from "@salesforce/label/c.GC_CA_IsAccountAuthorized";



import contractLinkCss from "@salesforce/resourceUrl/GC_CA_LinkContract";

import { loadStyle, loadScript } from "lightning/platformResourceLoader";



import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";



import linkCatCard from "@salesforce/apex/GC_CA_LinkCatCardController.isEligible";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { NavigationMixin  } from 'lightning/navigation';

export default class Gc_CA_LinkCatCard extends NavigationMixin(LightningElement) {
  @track digit_cat_card_number_label_placeholder = "* ".concat(
    digit_cat_card_number
  );
  @track account_name_cat_card_label_placeholder = "* ".concat(
    account_name_cat_card
  );

  encryptedData;
  decryptedData;

  linkCatCardLables = {
    link_cat_card,
    digit_cat_card_number,
    account_name_cat_card,
    link_cat_card_checkbox,
    submitButtonLabel,
    register_your_info,
    showCatCardButtonLabel,
    success_cat_card_copy,
    success_cat_card
  };
  @track digitCardvalue = "";
  @api digitCardHelpText = "";
  @api accountNameCatCardHelpText = "";
  @track digitCardVariant = "label-hidden";
  @track accountCatCardVariant = "label-hidden";
  @track accountCatCardValue = "";
  @track isCheckboxChecked = false;
  @track isSpinnerLoad = false;
  @track isLinkCatCardSuccess = false;
  @track linkCatCardHeading = link_cat_card.toUpperCase();
  //sensitivity = 'low';




  connectedCallback() {
    //Used to Import external css
    loadStyle(this, contractLinkCss + "/linkcontract.css");

  }

  handleSubmit() {
    
if (!this.isDataMissing() && this.isCheckboxChecked) {

    this.showSpinner();
    const linkCatCardData = {
      cardNumber: this.digitCardvalue,
      cardName: this.accountCatCardValue,
      authorized: this.isCheckboxChecked
    };

    this.linkCatCardData = btoa(JSON.stringify(linkCatCardData));
  


    this.showSpinner();

    // Call Apex controller method to link contract
    getsignedEncryption({
      token: this.linkCatCardData
     // sensitivity: this.sensitivity
    })
    .then((result) => {
      this.encryptedData = result; // Store the result in a variable
      this.showSpinner();
      linkCatCard({
        token: this.encryptedData
      }) 
      .then((result) => {

        if (!result.isSuccess) {
          this.showErrorToast(result.message);
        } else {
          this.isLinkCatCardSuccess = true;
          this.showSuccessToast(this.linkCatCardLables.success_cat_card);
        }
        this.hideSpinner();
      })
      .catch((error) => {
        this.showErrorToast(error.message);
        this.hideSpinner();
      });
    })
    .catch((error) => {
      this.showErrorToast(error.message);
      this.hideSpinner();
    });

} else {
this.hideSpinner();
if (!this.isCheckboxChecked) {
this.showErrorToast(accountAuthorized);
}
}
}

  //to enableing and disabling input text label for contract and serial number
  itemsValueChange(event) {
    var itemName = event.target.name;
    var itemvalue = event.target.value;

    if (itemvalue != null && itemvalue != "" && itemvalue != "undefined") {
      if (itemName == digit_cat_card_number) {
        
        this.digitCardVariant = "";
        /////////////
        let cardNum = event.target.value;
        let lastChar = cardNum.slice(-1);
        //if (lastChar != "-") {
          if (!isFinite(lastChar)) {
            this.template.querySelector("[data-entry]").value = cardNum.slice(0,-1);

          } else {
            this.digitCardvalue = cardNum;

            if(this.digitCardvalue.length!=19){
              this.digitCardvalue = this.cardNumberformat(cardNum);
              if(this.digitCardvalue.length==20){
                this.digitCardvalue=this.digitCardvalue.slice(0,-1);
              }
            }  
            
          }
      
       
      } else if (itemName == account_name_cat_card) {
        this.accountCatCardVariant = "";
        this.accountCatCardValue = itemvalue;
       
      }
    } else {
      if (itemName == digit_cat_card_number) {
        this.digitCardVariant = "label-hidden";
      } else if (itemName == account_name_cat_card) {
        this.accountCatCardVariant = "label-hidden";
      }
    }
  }

  //to show spinner
  showSpinner() {
    this.isSpinnerLoad = true;
  }

  //to hide spinner
  hideSpinner() {
    this.isSpinnerLoad = false;
  }
  isCheckBoxClicked(event) {
    this.isCheckboxChecked = event.target.checked;
  }

  //check required data on form is missing or not
  isDataMissing() {
    var missingDataCheck = false;
    var digitNumCheck = this.template.querySelector(".checkDigitCardValue");
    var accountNameCheck = this.template.querySelector(
      ".checkAccountCatCardValue"
    );
    var authorizedCheck = this.template.querySelector(".checkAuthorizedValue");
    // Check for Card Number
    if (
      this.digitCardvalue === "" ||
      this.digitCardvalue == null ||
      this.digitCardvalue == undefined
    ) {
      missingDataCheck = true;
      digitNumCheck.showHelpMessageIfInvalid();
    }
    // Check for Account Name
    if (
      this.accountCatCardValue === "" ||
      this.accountCatCardValue == null ||
      this.accountCatCardValue == undefined
    ) {
      missingDataCheck = true;
      accountNameCheck.showHelpMessageIfInvalid();
    }
    return missingDataCheck;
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

  //to validate card number with 16 digit only
  cardNumberformat(text) {
    return text.replace(/[^a-z0-9]+/gi, '').replace(/(.{4})/g, '$1-');
  }

  showCatCard(event) {
      this[NavigationMixin.Navigate]({
          type: 'comm__namedPage',
          attributes: {
              pageName: 'gc-ca-list-cca'
          }
      });

  }
}