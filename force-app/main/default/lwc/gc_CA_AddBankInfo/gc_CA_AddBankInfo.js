import { LightningElement, track } from "lwc";
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

import transit_Routing_Number from "@salesforce/label/c.GC_CA_Transit_Routing_Number";
import account_Number from "@salesforce/label/c.GC_CA_AccountNumber";
import name_On_Account from "@salesforce/label/c.GC_CA_Name_On_Account";
import saving_Or_Checking from "@salesforce/label/c.GC_CA_Saving_Or_Checking";
import account_Type from "@salesforce/label/c.GC_CA_Account_Type";
import address from "@salesforce/label/c.GC_CA_Address";
import city from "@salesforce/label/c.GC_CA_City";
import state_Province from "@salesforce/label/c.GC_CA_State_Province";
import zip_Postal_Code from "@salesforce/label/c.GC_CA_Zip_Postal_Code";
import add_New_Bank_Account from "@salesforce/label/c.GC_CA_AddNewBankAccount";
import submitButtonLabel from "@salesforce/label/c.GC_CA_SubmitLabel";
import backButtonLabel from "@salesforce/label/c.GC_CA_BackLabel";
import resetButtonLabel from "@salesforce/label/c.GC_CA_ResetLabel";
import transit_Routing_Required from "@salesforce/label/c.GC_CA_Transit_Routing_Required";
import account_Number_Required from "@salesforce/label/c.GC_CA_Account_Number_Required";
import name_Required from "@salesforce/label/c.GC_CA_Name_Required";
import address_is_required from "@salesforce/label/c.GC_CA_Address_is_required";
import city_Required from "@salesforce/label/c.GC_CA_City_Required";
import state_is_required from "@salesforce/label/c.GC_CA_State_is_required";
import zip_Code_Required from "@salesforce/label/c.GC_CA_Zip_Code_Required";
import checkingLabel from "@salesforce/label/c.GC_CA_Checking";
import savingsLabel from "@salesforce/label/c.GC_CA_Savings";
import businessLabel from "@salesforce/label/c.GC_CA_Business";
import personalLabel from "@salesforce/label/c.GC_CA_Personal";
import edit_Bank_Account from "@salesforce/label/c.GC_CA_Edit_Bank_Account";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { NavigationMixin } from "lightning/navigation";
import submitBankAccount from "@salesforce/apex/GC_CA_BankInfoController.submitAddBankInfoData";

//import add_bank_success_message from "@salesforce/label/c.GC_CA_BankAccountCreatedSuccessMessage";
//import update_bank_success_message from "@salesforce/label/c.GC_CA_BankAccountUpdatedSuccessMessage";
import field_required_message from "@salesforce/label/c.GC_CA_BankAccountRequiredFieldMessage";
import confirmAccountNumber from "@salesforce/label/c.GC_CA_ConfirmAccountNumber";
import pleaseConfirmAccountNumberMessage from "@salesforce/label/c.GC_CA_PleaseConfirmAccountNumberMessage";
import doesNotMatchMessage from "@salesforce/label/c.GC_CA_DoesNotMatchMessage"; 
import matchMessage from "@salesforce/label/c.GC_CA_MatchMessage"; 
export default class Gc_CA_AddBankInfo extends NavigationMixin(
  LightningElement
) {
  @track accountNameVariant;
  @track accountNameValue;
  @track transitRoutingNumberVariant;
  @track transitRoutingNumberValue;
  @track accountNumberVariant;
  @track accountNumberValue;
  @track confirmAccountNumberVariant;
  @track confirmAccountNumberValue;
  @track savingOrCheckingVariant;
  @track savingOrCheckingValue;
  @track accountTypeVariant;
  @track accountTypeValue;
  @track addressVariant;
  @track addressValue;
  @track cityVariant;
  @track cityValue;
  @track stateProvinceVariant;
  @track stateProvinceValue;
  @track zipPostalCodeVariant;
  @track zipPostalCodeValue;
  @track manageBankAccountPage = "gc-ca-managebankaccounts";
  @track isAddBankInfoPage = true;
  @track isEdit=true;
  @track isloading = true;

  @track transitRoutingNumberValueTemp;
  @track accountNumberValueTemp;
  @track accountNameValueTemp;
  @track savingOrCheckingValueTemp;
  @track accountTypeValueTemp;
  @track addressValueTemp;
  @track cityValueTemp;
  @track stateProvinceValueTemp;
  @track zipPostalCodeValueTemp;

  @track accNum;
  @track showMenu;
  @track accId;
  @track accountName;
  @track accNumConfirmMessage;

  @track transitRoutingNumberValueMasked;
  @track accountNumberValueMasked;
  @track confirmAccountNumberValueMasked;

  @track label = {
    transit_Routing_Number,
    account_Number,
    name_On_Account,
    saving_Or_Checking,
    account_Type,
    address,
    city,
    state_Province,
    zip_Postal_Code,
    add_New_Bank_Account,
    submitButtonLabel,
    backButtonLabel,
    resetButtonLabel,
    transit_Routing_Required,
    account_Number_Required,
    name_Required,
    address_is_required,
    city_Required,
    state_is_required,
    zip_Code_Required,
    checkingLabel,
    savingsLabel,
    businessLabel,
    personalLabel,
    edit_Bank_Account,
    confirmAccountNumber
  };
  connectedCallback() {
    loadStyle(this, gC_Ca_Css + "/addbankinfo.css");
    this.parameters = this.getQueryParameters();
    //console.log("check param--" + JSON.stringify(this.parameters));
    if (this.parameters) {
      if (this.parameters.show) {
        this.showMenu = this.parameters.show;
      }
      if (this.parameters.id) {
        this.accId = this.parameters.id;
      }
      if (this.parameters.accNo) {
        this.accNum = this.parameters.accNo;
      }

      if (this.parameters.isAddBankInfo) {
        var temp = this.parameters.isAddBankInfo;
        if (temp.toLowerCase() == "true") {
          this.isAddBankInfoPage = true;
        } else if (temp.toLowerCase() == "false") {
          this.isAddBankInfoPage = false;
        }
      }
      // Start this parameters help to get the data for edit
      if (this.parameters.accountNumber) {
        this.accountNumberValueTemp = this.parameters.accountNumber;
      }
      if (this.parameters.transitNumber) {
        this.transitRoutingNumberValueTemp = this.parameters.transitNumber;
      }
      if (this.parameters.nameOnAccount) {
        this.accountNameValueTemp = this.parameters.nameOnAccount;
      }

      if (this.parameters.saveOrCheck) {
        this.savingOrCheckingValueTemp = this.parameters.saveOrCheck;
      }
      if (this.parameters.accountType) {
        var temp = this.parameters.accountType;
        if (temp.toLowerCase() == "true") {
          this.accountTypeValueTemp = "True";
        } else if (temp.toLowerCase() == "false") {
          this.accountTypeValueTemp = "False";
        }
      }
      if (this.parameters.address) {
        this.addressValueTemp = this.parameters.address;
      }

      if (this.parameters.city) {
        this.cityValueTemp = this.parameters.city;
      }
      if (this.parameters.state) {
        this.stateProvinceValueTemp = this.parameters.state;
      }
      if (this.parameters.zip) {
        this.zipPostalCodeValueTemp = this.parameters.zip;
      }

      // End this parameters help to get the data for edit
    }

    if (this.isAddBankInfoPage) {
      this.addBankInfoValueAndVariantData();
      this.isloading = false;
    } else {
      // need to do apex call here to get the data for edit
      this.editBankInfoValueAndVariantData();
      this.isloading = false;
    }
    this.isEdit=!this.isAddBankInfoPage;
  }
  //to enableing and disabling input text label
  itemsValueChange(event) {
    var itemName = event.target.name;
    var itemvalue = event.target.value;
    if (itemvalue != null && itemvalue != "" && itemvalue != "undefined") {
      if (itemName == name_On_Account) {
        this.accountNameVariant = "";
        this.accountNameValue = itemvalue;
      } else if (itemName == transit_Routing_Number) {

        this.transitRoutingNumberVariant = "";
        let transitNum=event.target.value;
        let lastChar = transitNum.slice(-1);
          if (!isFinite(lastChar)) {
            this.template.querySelector("[data-entry]").value = transitNum.slice(0,-1);
          } else {
            this.transitRoutingNumberValue = transitNum;
            if(this.transitRoutingNumberValue.length!=9){
              this.transitRoutingNumberValue = transitNum;
            }
            
          }

        //this.transitRoutingNumberValue = itemvalue;

      } else if (itemName == account_Number) {
        this.accountNumberVariant = "";
        let accNum=event.target.value;
        let lastChar = accNum.slice(-1);
          if (!isFinite(lastChar)) {
            this.template.querySelector("[data-accentry]").value = accNum.slice(0,-1);
          } else {
            this.accountNumberValue = accNum;
            if(this.accountNumberValue.length!=9){
              this.accountNumberValue = accNum;
            }
            
          }
            // Start to chaeck confirm account number
          if(this.confirmAccountNumberValue !=null && this.confirmAccountNumberValue !=undefined && this.confirmAccountNumberValue !=''){

           if(this.accountNumberValue != this.confirmAccountNumberValue){
            this.accNumConfirmMessage= doesNotMatchMessage;
            this.template.querySelector('.dynamic-color-cls').classList.remove('addGreenColorOnMessage');
            this.template.querySelector('.dynamic-color-cls').classList.add('addRedColorOnMessage');
             
           }else{
             this.accNumConfirmMessage= matchMessage;
             this.template.querySelector('.dynamic-color-cls').classList.remove('addRedColorOnMessage');
             this.template.querySelector('.dynamic-color-cls').classList.add('addGreenColorOnMessage');
            
           }

          }
          // End to chaeck confirm account number
        //this.accountNumberValue = itemvalue;
      } else if (itemName == confirmAccountNumber) {
        this.confirmAccountNumberVariant = "";
        let confirmAccNum=event.target.value;
        let lastChar = confirmAccNum.slice(-1);
        
          if (!isFinite(lastChar)) {
            this.template.querySelector("[data-confirmaccentry]").value = confirmAccNum.slice(0,-1);
          } else {
            this.confirmAccountNumberValue = confirmAccNum;
            if(this.confirmAccountNumberValue.length!=9){
              this.confirmAccountNumberValue = confirmAccNum;
            }
          }
          // Start to chaeck confirm account number
       if(this.accountNumberValue != this.confirmAccountNumberValue){
           this.accNumConfirmMessage= doesNotMatchMessage;
           this.template.querySelector('.dynamic-color-cls').classList.remove('addGreenColorOnMessage');
           this.template.querySelector('.dynamic-color-cls').classList.add('addRedColorOnMessage');
            
          }else{
            this.accNumConfirmMessage= matchMessage;
            this.template.querySelector('.dynamic-color-cls').classList.remove('addRedColorOnMessage');
            this.template.querySelector('.dynamic-color-cls').classList.add('addGreenColorOnMessage');
           
          }
       // End to chaeck confirm account number
      } 
      else if (itemName == address) {
        this.addressVariant = "";
        this.addressValue = itemvalue;
      } else if (itemName == city) {
        this.cityVariant = "";
        this.cityValue = itemvalue;
      } else if (itemName == state_Province) {
        this.stateProvinceVariant = "";
        this.stateProvinceValue = itemvalue;
      } else if (itemName == zip_Postal_Code) {
        this.zipPostalCodeVariant = "";
        this.zipPostalCodeValue = itemvalue;
      } else if (itemName == saving_Or_Checking) {
        this.savingOrCheckingVariant = "";
        this.savingOrCheckingValue = itemvalue;
      } else if (itemName == account_Type) {
        this.accountTypeVariant = "";
        this.accountTypeValue = itemvalue;
      }
    } else {
      if (itemName == name_On_Account) {
        this.accountNameVariant = "label-hidden";
      } else if (itemName == transit_Routing_Number) {
        this.transitRoutingNumberVariant = "label-hidden";
      } else if (itemName == account_Number) {
        this.accountNumberVariant = "label-hidden";
      } else if (itemName == confirmAccountNumber) {
        this.confirmAccountNumberVariant = "label-hidden";
      } else if (itemName == address) {
        this.addressVariant = "label-hidden";
      } else if (itemName == city) {
        this.cityVariant = "label-hidden";
      } else if (itemName == state_Province) {
        this.stateProvinceVariant = "label-hidden";
      } else if (itemName == zip_Postal_Code) {
        this.zipPostalCodeVariant = "label-hidden";
      } else if (itemName == saving_Or_Checking) {
        this.savingOrCheckingVariant = "label-hidden";
      } else if (itemName == account_Type) {
        this.accountTypeVariant = "label-hidden";
      }
    }
  }

  get checkingOrSavingsOptions() {
    return [
      { label: checkingLabel, value: "CHECKING" },
      { label: savingsLabel, value: "SAVINGS" }
    ];
  }
  get accountTypeOptions() {
    return [
      { label: businessLabel, value: "True" },
      { label: personalLabel, value: "False" }
    ];
  }
  get nameOnAccount_placeholder() {
    return "* ".concat(name_On_Account);
  }
  get transitRoutingNumber_placeholder() {
    return "* ".concat(transit_Routing_Number);
  }
  get accountNumber_placeholder() {
    return "* ".concat(account_Number);
  }
  get confirmAccountNumber_placeholder() {
    return "* ".concat(confirmAccountNumber);
  }
  get savingOrChecking_placeholder() {
    return "* ".concat(saving_Or_Checking);
  }
  get accountType_placeholder() {
    return "* ".concat(account_Type);
  }
  get address_placeholder() {
    return "* ".concat(address);
  }
  get city_placeholder() {
    return "* ".concat(city);
  }
  get stateProvince_placeholder() {
    return "* ".concat(state_Province);
  }
  get zip_Postal_Code_placeholder() {
    return "* ".concat(zip_Postal_Code);
  }

  addBankAccResetRequestHandle(event) {
    this.transitRoutingNumberVariant = "label-hidden";
    this.transitRoutingNumberValue = "";
    this.accountNumberVariant = "label-hidden";
    this.accountNumberValue = "";
    this.confirmAccountNumberVariant = "label-hidden";
    this.confirmAccountNumberValue = "";
    this.accountNameVariant = "label-hidden";
    this.accountNameValue = "";
    this.savingOrCheckingVariant = "label-hidden";
    this.savingOrCheckingValue = "";
    this.accountTypeVariant = "label-hidden";
    this.accountTypeValue = "";
    this.addressVariant = "label-hidden";
    this.addressValue = "";
    this.cityVariant = "label-hidden";
    this.cityValue = "";
    this.stateProvinceVariant = "label-hidden";
    this.stateProvinceValue = "";
    this.zipPostalCodeVariant = "label-hidden";
    this.zipPostalCodeValue = "";
    this.accNumConfirmMessage="";
 // Start Banking Information - Masked Account Number and Routing Number for edit page
    this.transitRoutingNumberValueMasked="";
    this.accountNumberValueMasked="";
    this.confirmAccountNumberValueMasked="";
 // End Banking Information - Masked Account Number and Routing Number for edit page
  }
  backRequestHandle(event) {
    event.preventDefault();
    this[NavigationMixin.Navigate]({
      type: "comm__namedPage",
      attributes: {
        pageName: this.manageBankAccountPage
      },
      state: {
        show: "GC_CA_MakePayment",
        id: this.accId,
        accNo: this.accNum,
        isAddBankInfo: true
      }
    });
  }
  submitRequestHandle(event) {
    this.isloading = true;
    const allInputValid = [
      ...this.template.querySelectorAll("lightning-input")
    ].reduce((validSoFar, inputCmp) => {
      inputCmp.reportValidity();
      return validSoFar && inputCmp.checkValidity();
    }, true);

    const allComboboxValid = [
      ...this.template.querySelectorAll("lightning-combobox")
    ].reduce((validSoFar, inputCmp) => {
      inputCmp.reportValidity();
      return validSoFar && inputCmp.checkValidity();
    }, true);
    //to check all fields contains value or not
    if(this.accNumConfirmMessage == doesNotMatchMessage){
      this.isloading = false;
      this.showErrorToast(pleaseConfirmAccountNumberMessage);
    }
    else if (allInputValid && allComboboxValid) {
      var mapDetails = {
        routingNumber: this.transitRoutingNumberValue,
        accountNumber: this.accountNumberValue,
        name: this.accountNameValue,
        accountTitle: "",
        accountType: this.savingOrCheckingValue,
        isBusinessAccount: this.accountTypeValue,
        line1: this.addressValue,
        city: this.cityValue,
        stateProvince: this.stateProvinceValue,
        postalCode: this.zipPostalCodeValue,
        paymentSource: "p"
      };

      var paramStr = JSON.stringify(mapDetails);

      var accid = this.accId; 

      submitBankAccount({ params: paramStr, accid: this.accId })
        .then((result) => {
          if (result != undefined && result != null) {
            var accountInfoResp = result.resp;
            // this.isLoaded = false;

            if (!result.isSuccess) {
              this.showErrorToast(result.message);
              this.isloading = false;
            } else if (result.isSuccess) {
                this.showSuccessToast(result.message);
              this.isloading = false;
              this.backRequestHandle(event);
            }
          }
        })
        .catch((error) => {
          //console.log("In submitRequestHandle11 ");
          console.log(error);
          this.isloading = false;
        });
    } else {
      this.isloading = false;
      this.showErrorToast(field_required_message);
    }
  }
  addBankInfoValueAndVariantData() {
    this.accountNameVariant = "label-hidden";
    this.accountNameValue = "";
    this.transitRoutingNumberVariant = "label-hidden";
    this.transitRoutingNumberValue = "";
    this.accountNumberVariant = "label-hidden";
    this.accountNumberValue = "";
    this.confirmAccountNumberVariant = "label-hidden";
    this.confirmAccountNumberValue = "";
    this.savingOrCheckingVariant = "label-hidden";
    this.savingOrCheckingValue = "";
    this.accountTypeVariant = "label-hidden";
    this.accountTypeValue = "";
    this.addressVariant = "label-hidden";
    this.addressValue = "";
    this.cityVariant = "label-hidden";
    this.cityValue = "";
    this.stateProvinceVariant = "label-hidden";
    this.stateProvinceValue = "";
    this.zipPostalCodeVariant = "label-hidden";
    this.zipPostalCodeValue = "";
  }
  editBankInfoValueAndVariantData() {
    this.accountNameVariant = "";
    this.transitRoutingNumberVariant = "";
    this.accountNumberVariant = "";
    this.savingOrCheckingVariant = "";
    this.accountTypeVariant = "";
    this.addressVariant = "";
    this.cityVariant = "";
    this.stateProvinceVariant = "";
    this.zipPostalCodeVariant = "";

    this.transitRoutingNumberValue = this.transitRoutingNumberValueTemp;
    this.accountNumberValue = this.accountNumberValueTemp;
    this.accountNameValue = this.accountNameValueTemp;
    this.savingOrCheckingValue = this.savingOrCheckingValueTemp;
    this.accountTypeValue = this.accountTypeValueTemp;
    this.addressValue = this.addressValueTemp;
    this.cityValue = this.cityValueTemp;
    this.stateProvinceValue = this.stateProvinceValueTemp;
    this.zipPostalCodeValue = this.zipPostalCodeValueTemp;

     // Start Banking Information - Masked Account Number and Routing Number for edit page
     var tempTransitRoutingNumberValueMasked= this.transitRoutingNumberValue;
     var tempAccountNumberValueMasked= this.accountNumberValue;
     this.transitRoutingNumberValueMasked=tempTransitRoutingNumberValueMasked.replace(/\d(?=\d{4})/g, "X");
     this.accountNumberValueMasked=tempAccountNumberValueMasked.replace(/\d(?=\d{4})/g, "X");
     //End Banking Information - Masked Account Number and Routing Number for edit page

  }
  editBankAccResetRequestHandle(event) {
    this.transitRoutingNumberVariant = "";
    this.transitRoutingNumberValue = this.transitRoutingNumberValueTemp;
    this.accountNumberVariant = "";
    this.accountNumberValue = this.accountNumberValueTemp;
    this.accountNameVariant = "";
    this.accountNameValue = this.accountNameValueTemp;
    this.savingOrCheckingVariant = "";
    this.savingOrCheckingValue = this.savingOrCheckingValueTemp;
    this.accountTypeVariant = "";
    this.accountTypeValue = this.accountTypeValueTemp;
    this.addressVariant = "";
    this.addressValue = this.addressValueTemp;
    this.cityVariant = "";
    this.cityValue = this.cityValueTemp;
    this.stateProvinceVariant = "";
    this.stateProvinceValue = this.stateProvinceValueTemp;
    this.zipPostalCodeVariant = "";
    this.zipPostalCodeValue = this.zipPostalCodeValueTemp;
  }
  getQueryParameters() {
    var params = {};
    var search = location.search.substring(1);

    if (search) {
      params = JSON.parse(
        '{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}',
        (key, value) => {
          return key === "" ? value : decodeURIComponent(value);
        }
      );
    }

    return params;
  }

  //to show error message
  showErrorToast(message) {
    const evt = new ShowToastEvent({
      message: message,
      variant: "error",
      mode: "pester"
    });
    this.dispatchEvent(evt);
  }
  //to show success message
  showSuccessToast(message) {
    const evt = new ShowToastEvent({
      message: message,
      variant: "success",
      mode: "pester"
    });
    this.dispatchEvent(evt);
  }
   // Start Banking Information - Masked Account Number and Routing Number for edit page
  handleOnfocus(event){
    var inputName=event.target.name;
    if(inputName == transit_Routing_Number){
      this.transitRoutingNumberValueMasked=this.transitRoutingNumberValue;
    }else if(inputName == account_Number){
      this.accountNumberValueMasked=this.accountNumberValue;
    }else if(inputName == confirmAccountNumber){
      this.confirmAccountNumberValueMasked=this.confirmAccountNumberValue;
    }
   
  }
  handleOnFcusOut(event){
    var inputName=event.target.name;
    if(inputName == transit_Routing_Number){
      var tempTransitRoutingNumberValueMasked=event.target.value;
      this.transitRoutingNumberValueMasked=tempTransitRoutingNumberValueMasked.replace(/\d(?=\d{4})/g, "X");
    }else if(inputName == account_Number){
      var tempAccountNumberValueMasked=event.target.value;
      this.accountNumberValueMasked=tempAccountNumberValueMasked.replace(/\d(?=\d{4})/g, "X");
    }else if(inputName == confirmAccountNumber){
      var tempConfirmAccountNumberValueMasked=event.target.value;
      this.confirmAccountNumberValueMasked=tempConfirmAccountNumberValueMasked.replace(/\d(?=\d{4})/g, "X");
    }
  }
   // End Banking Information - Masked Account Number and Routing Number for edit page
}