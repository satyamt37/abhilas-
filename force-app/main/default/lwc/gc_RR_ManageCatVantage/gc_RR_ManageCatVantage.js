import { LightningElement, track, api } from "lwc";

import manage_catvanatage from "@salesforce/label/c.GC_RR_Managae_Cat_Vanatage";
import digit_cat_vanatge_number from "@salesforce/label/c.GC_RR_DIGIT_CAT_VANATAGE";
import manage_cat_vantage_checkbox from "@salesforce/label/c.GC_RR_Cat_Vanatage_Checkbox";
import register_your_info from "@salesforce/label/c.GC_Register_YourInfo";
import submitButtonLabel from "@salesforce/label/c.GC_CA_SubmitLabel";
import success_cat_vanatage from "@salesforce/label/c.GC_RR_Cat_Vnatage_Success";
import success_cat_vanatage_copy from "@salesforce/label/c.GC_RR_Cat_Vantage_Success_copy";
import showCatvanatageButtonLabel from "@salesforce/label/c.GC_RR_SHOW_CAT_VANTAGE";
import vanatageaccountAuthorized from "@salesforce/label/c.GC_RR_IsAccountAuthorized";
import enteryourcatvantagenumber from "@salesforce/label/c.GC_RR_Enter_Cat_Vantage_number";



import contractLinkCss from "@salesforce/resourceUrl/GC_CA_LinkContract";

import { loadStyle } from "lightning/platformResourceLoader";

import manage_cat_vanatage from "@salesforce/apex/GC_RR_LinkVantageController.isEligible";
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";




import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { NavigationMixin  } from 'lightning/navigation';

export default class Gc_RR_ManageCatVantage extends NavigationMixin(LightningElement) {
  @track digit_cat_vantage_number_label_placeholder = "* ".concat(
    digit_cat_vanatge_number
  );
  
  Managecatvantagelabels = {
    manage_catvanatage,
    digit_cat_vanatge_number,
    manage_cat_vantage_checkbox,
    submitButtonLabel,
    register_your_info,
    showCatvanatageButtonLabel,
    success_cat_vanatage,
    enteryourcatvantagenumber,
    success_cat_vanatage_copy
  };

  @track digitCardvalue = "";
  @api digitCardHelpText = "";
  @api accountNameCatCardHelpText = "";
  @track digitCardVariant = "label-hidden";
  @track accountCatCardVariant = "label-hidden";
  @track accountCatCardValue = "";
  @track isCheckboxChecked = false;
  @track isSpinnerLoad = false;
  @track ismanagecatvantage = false;
  @track linkCatCardHeading = manage_catvanatage.toUpperCase();

  encryptedData;

  connectedCallback() {
    //Used to Import external css
    loadStyle(this, contractLinkCss + "/linkcontract.css");
  }




  handleSubmit() {

    this.showSpinner();
    if (!this.isDataMissing() && this.isCheckboxChecked) {

      const managecatvantage = {
        cardNumber: this.digitCardvalue,
        authorized: this.isCheckboxChecked
      }

      this.managecatvantage = btoa(JSON.stringify(managecatvantage));
      
      getsignedEncryption({
        token: this.managecatvantage
      })
      .then((result) => {
        this.encryptedData = result; // Store the result in a variable
        
         manage_cat_vanatage({
          token: this.encryptedData
        })
           .then((result) => {
        if (!result.isSuccess) {
          this.showErrorToast(result.message);
        } else {
          this.ismanagecatvantage = true;
          this.showSuccessToast(this.Managecatvantagelabels.success_cat_vanatage);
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
      this.showErrorToast(vanatageaccountAuthorized);
      }
      }
      }

  //to enableing and disabling input text label for contract and serial number
  itemsValueChange(event) {
    var itemName = event.target.name;
    var itemvalue = event.target.value;

    if (itemvalue != null && itemvalue != "" && itemvalue != "undefined") {
      if (itemName == digit_cat_vanatge_number) {
        
        this.digitCardVariant = "";
        /////////////
        let cardNum = event.target.value;
        let lastChar = cardNum.slice(-1);
        //if (lastChar != "-") {
          if (!isFinite(lastChar)) {
            this.template.querySelector("[data-entry]").value = cardNum.slice(0,-1);

          } else {
            this.digitCardvalue = cardNum;          
            
          }
        
      } else if (itemName == account_name_cat_card) {
        this.accountCatCardVariant = "";
        this.accountCatCardValue = itemvalue;
       }
    } else {
      if (itemName == digit_cat_vanatge_number) {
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

  showCatVantage(event) {
      this[NavigationMixin.Navigate]({
          type: 'comm__namedPage',
          attributes: {
              pageName: 'gc-RR-Summary'
          }
      });

  }
  
}