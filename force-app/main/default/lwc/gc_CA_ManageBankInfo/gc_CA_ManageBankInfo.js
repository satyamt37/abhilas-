import { LightningElement, track } from "lwc";
import account_number from "@salesforce/label/c.GC_CA_AccountNumber";
import transit_routing_number from "@salesforce/label/c.GC_CA_Transit_Routing_Number";
import add_new_bank_account from "@salesforce/label/c.GC_CA_AddNewBankAccount";
import account_type from "@salesforce/label/c.GC_CA_Account_Type";

import bank_name from "@salesforce/label/c.GC_CA_BankName";
import name_on_account from "@salesforce/label/c.GC_CA_Name_On_Account";
import city from "@salesforce/label/c.GC_CA_City";
import address from "@salesforce/label/c.GC_CA_Address";

import state_province from "@salesforce/label/c.GC_CA_State_Province";
import zip_postal_code from "@salesforce/label/c.GC_CA_Zip_Postal_Code";
import go_back_to_payments_page from "@salesforce/label/c.GC_CA_GoBackToPaymentsPage";
import go_back_to_card_summary_page from "@salesforce/label/c.GC_CA_GoBackToCardSummaryPage";

import delete_btn from "@salesforce/label/c.GC_CA_DeleteBtn";
import edit_btn from "@salesforce/label/c.GC_CA_EditBtn";
import cancel_button from "@salesforce/label/c.GC_CA_CancelBtn";
import delete_bank_account from "@salesforce/label/c.GC_CA_Delete_Bank_Account";
import manage_bank_account from "@salesforce/label/c.GC_CA_ManageBankAccountHeader";
import you_have_not_set_any_bank_account from "@salesforce/label/c.GC_CA_YouHaveNotSetUpAnyBankAccount";
import { NavigationMixin } from "lightning/navigation";
import showAccounts from "@salesforce/apex/GC_CA_BankInfoController.showBankAccounts";
import { loadStyle } from "lightning/platformResourceLoader";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import deleteBankAccount from "@salesforce/apex/GC_CA_BankInfoController.deleteBankAccounts";
//import bank_account_delete_success_message from "@salesforce/label/c.GC_CA_BankAccountDeleteSuccessMessage";
//import bank_account_delete_failed_message from "@salesforce/label/c.GC_CA_BankAccountDeleteFailedMessage";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

export default class Gc_CA_TestManageBankInfo extends NavigationMixin(
  LightningElement
) {
  manageAccountLables = {
    account_number,
    transit_routing_number,
    add_new_bank_account,
    account_type,
    bank_name,
    name_on_account,
    city,
    address,
    state_province,
    zip_postal_code,
    go_back_to_payments_page,
    go_back_to_card_summary_page,
    delete_btn,
    edit_btn,
    cancel_button,
    delete_bank_account,
    manage_bank_account,
    you_have_not_set_any_bank_account
  };
  @track addBankAccountPage = "gc-ca-addnewbankaccount";
  @track makePaymentPage = "gc-ca-makepayment";
  @track cardSummaryPage = "gc-ca-ccasummary";
  @track editAccPage = "gc-ca-editbankaccounts";
  @track accNum;
  @track showMenu;
  @track accId;
  @track isLoaded = false;
  @track isDeleteClick = false;

  @track delete_model_account_num = "";
  @track delete_model_transit_routing_num = "";
  @track delete_model_name_on_account = "";

  @track manageAccoutsData = [];
  @track isManageAccountPresent = false;

  @track delete_model_account_num_Masked = "";
  @track delete_model_transit_routing_num_Masked = "";


  @track isSpinnerLoaded = true;
  connectedCallback() {
    loadStyle(this, gC_Ca_Css + "/managebankinfo.css");
    this.parameters = this.getQueryParameters();
   // console.log("check param--" + JSON.stringify(this.parameters));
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
      
    }

    //to get account from web service
 showAccounts({accid: this.accId})
  .then((result) => {
       // console.log("Calling GC_CA_BankInfoController Controller");

        var managAccResp = result.resp;
       // console.log("result managAccResp> " + JSON.stringify(result));
      //  console.log("managAccResp> " + JSON.stringify(managAccResp));

        if (managAccResp != null && managAccResp != undefined) {
          if (managAccResp.payors.length > 0) {
          //  console.log("this.showNoRecords>" + this.showNoRecords);
            ///////////////////////////
            var manageAccountRecords = managAccResp.payors;
            if (manageAccountRecords) {
              //this is the final array into which the flattened response will be pushed.
              let manageAccountResp = [];
              for (let row of manageAccountRecords) {
                const flattenedRow = {};
                let rowKeys = Object.keys(row);
                //iterate
                rowKeys.forEach((rowKey) => {
                  const singleNodeValue = row[rowKey];
                  if (singleNodeValue.constructor === Object) {
                    this._flatten(singleNodeValue, flattenedRow, rowKey);
                  } else {
                    flattenedRow[rowKey] = singleNodeValue;
                  }
                });
                manageAccountResp.push(flattenedRow);
              }

              this.manageAccoutsData = manageAccountResp;
            } else if (error) {
            //  console.log("error> " + error);
            }
            ///////////////////////////
            if(this.manageAccoutsData!=null && this.manageAccoutsData!=undefined){
            for (var j = 0; j < this.manageAccoutsData.length; j++) {
              var key = "MaskTransitNumber";
              this.manageAccoutsData[j][key] = this.manageAccoutsData[
                j
              ].routingNumber.replace(/\d(?=\d{4})/g, "X");

              var key_acc="MaskAccountNumber";
              this.manageAccoutsData[j][key_acc] = this.manageAccoutsData[
                j
              ].name+" - "+this.manageAccoutsData[
                j
              ].accountNumber.replace(/\d(?=\d{4})/g, "");
            }
          }
            
          } else {
            this.isManageAccountPresent = true;
          }
        } else {
          this.isManageAccountPresent = true;
        }
        this.isLoaded = true;
      })
      .catch((error) => {
      //  console.log("Error in GC_CA_BankInfoController Controller");
      //  console.log(error);
        this.isLoaded = true;
      });
  }
  get getManageAccountData() {
    //console.log(this.manageAccoutsData);

    return this.manageAccoutsData;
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

  addBankAccount(event) {
    event.preventDefault();
    this[NavigationMixin.Navigate]({
      type: "comm__namedPage",
      attributes: {
        pageName: this.addBankAccountPage
      },
      state: {
        show: "GC_CA_MakePayment",
        id: this.accId,
        accNo: this.accNum
      }
    });
  }
  backToMakePaymentPage(event) {
    event.preventDefault();
    this[NavigationMixin.Navigate]({
      type: "comm__namedPage",
      attributes: {
        pageName: this.makePaymentPage
      },
      state: {
        show: "GC_CA_MakePayment",
        id: this.accId,
        accNo: this.accNum
      }
    });
  }
  backToCardSummaryPage(event) {
    event.preventDefault();
    this[NavigationMixin.Navigate]({
      type: "comm__namedPage",
      attributes: {
        pageName: this.cardSummaryPage
      },
      state: {
        show: "GC_CA_CCASummary",
        id: this.accId,
        accNo: this.accNum
      }
    });
  }

  editAccountPage(event) {
    event.preventDefault();
    var acc_num = event.target.getAttribute("data-acc-num");
    var transit_routing_num = event.target.getAttribute("data-transit-num");
    var name_on_account = event.target.getAttribute("data-acc-name");

    var save_Or_Check = event.target.getAttribute("data-save-check");
    var account_type = event.target.getAttribute("data-account-type");
    var address_detail = event.target.getAttribute("data-address-detail");

    var city_name= event.target.getAttribute("data-city-name");
    var state_name = event.target.getAttribute("data-state-name");
    var zip_code = event.target.getAttribute("data-zip-code");

    this[NavigationMixin.Navigate]({
      type: "comm__namedPage",
      attributes: {
        pageName: this.editAccPage
      },
      state: {
        show: "GC_CA_MakePayment",
        id: this.accId,
        accNo: this.accNum,
        isAddBankInfo: "false",

        accountNumber: acc_num,
        transitNumber: transit_routing_num,
        nameOnAccount: name_on_account,
        saveOrCheck:save_Or_Check,
        accountType:account_type,
        address:address_detail,
        city:city_name,
        state:state_name,
        zip:zip_code
      }
    });
  }

  //Cancel Model Methods
  openDeleteModal(event) {
    // to open modal set isDeleteClick tarck value as true

    this.isDeleteClick = true;
    this.delete_model_account_num = event.target.getAttribute("data-acc-num");
    this.delete_model_transit_routing_num = event.target.getAttribute(
      "data-transit-num"
    );
    this.delete_model_name_on_account = event.target.getAttribute(
      "data-acc-name"
    );
    // Start Banking Information - Masked Account Number and Routing Number 
    var account_num_Masked= this.delete_model_account_num.replace(/\d(?=\d{4})/g, "X");
    var transit_routing_num_Masked= this.delete_model_transit_routing_num.replace(/\d(?=\d{4})/g, "X");
    this.delete_model_account_num_Masked = account_num_Masked;
    this.delete_model_transit_routing_num_Masked = transit_routing_num_Masked;
  
    // End Banking Information - Masked Account Number and Routing Number
    
  }
  closeDeleteModal() {
    // to close modal set isDeleteClick tarck value as false
    this.isDeleteClick = false;
  }
  submitDeleteDetails(event) {
    this.isloading = true;
    this.isSpinnerLoaded=false;
    // to close modal set isDeleteClick tarck value as false
    //Add your code to call apex method or do some processing
     
    var mapDetails = {
      accountNumber: this.delete_model_account_num,
      routingNumber: this.delete_model_transit_routing_num
    };
    var accid = this.accId;  //san USER locale to account source db switch
     //san switch locale to account source db

    var paramStr = JSON.stringify(mapDetails);
    deleteBankAccount({ params: paramStr, accid: this.accId })
    .then((result) => {
      if (result != undefined && result != null) {
        var accountInfoResp = result.resp;
        //console.log("in method calling 33" + JSON.stringify(result));
       

        if (!result.isSuccess) {
          this.showErrorToast(result.message);
          this.isloading = false;
          this.isSpinnerLoaded=true;
        } else if (result.isSuccess) {
          this.showSuccessToast(result.message);
          this.isDeleteClick = false;
          this.isSpinnerLoaded=true;
          this.connectedCallback();
        }
      }
    })
    .catch((error) => {
     // console.log("In submitDeleteDetails ");
     // console.log(error);
      this.isloading = false;
      this.isSpinnerLoaded=true;
    });


    
    
  }

  _flatten = (nodeValue, flattenedRow, nodeName) => {
    let rowKeys = Object.keys(nodeValue);
    rowKeys.forEach((key) => {
      let finalKey = nodeName + "_" + key;
      flattenedRow[finalKey] = nodeValue[key];
    });
  };

  //to show error message
  showErrorToast(message) {
    //console.log("Error Message");
    //console.log(message);
    const evt = new ShowToastEvent({
      message: message,
      variant: "error",
      mode: "pester"
    });
    this.dispatchEvent(evt);
  }
   //to show success message
   showSuccessToast(message) {
    //console.log("success Message");
   // console.log(message);
    const evt = new ShowToastEvent({
      message: message,
      variant: "success",
      mode: "pester"
    });
    this.dispatchEvent(evt);
  }
}