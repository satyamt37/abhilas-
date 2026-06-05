import { LightningElement, track, wire, api } from "lwc";
import menu_header from "@salesforce/label/c.GC_CA_MenuHeader";
import getSideBarMenu from "@salesforce/apex/GC_CA_SideMenuBarController.getSideBarMenu";

import authorization_declines from "@salesforce/label/c.GC_CA_Authorizations";
import card_summary from "@salesforce/label/c.GC_CA_CCASummary";
import catcard_TaxInfo from "@salesforce/label/c.GC_CA_TaxInformation";
import make_payment from "@salesforce/label/c.GC_CA_MakePayment";
import payment_history from "@salesforce/label/c.GC_CA_PaymentHistory";
import transactions from "@salesforce/label/c.GC_CA_Transactions";
import statement from "@salesforce/label/c.GC_CA_Statement";
import invoice from "@salesforce/label/c.GC_CA_Invoice";
import rewards from "@salesforce/label/c.GC_CA_Rewards";
import GC_CA_PaymentOptions from "@salesforce/label/c.GC_CA_PaymentOptions"; 
import { CurrentPageReference } from "lightning/navigation";
import { NavigationMixin } from "lightning/navigation";
import hidestdspinner from "@salesforce/resourceUrl/GC_CA_CSS";
import { loadStyle } from "lightning/platformResourceLoader";
export default class Gc_CA_SideMenuBar extends NavigationMixin(
  LightningElement
) {
  labels = { menu_header };
  @track isLoaded = false;
  @track menuBar;
  @api selectedMenuValue = "";
  @track menuList;
  @track accountId;
  @track accNumber;
  parameters = {};
  connectedCallback() {
    loadStyle(this, hidestdspinner + "/hidestandardloader.css");

  
    this.parameters = this.getQueryParameters();
        //console.log('check param--'+JSON.stringify(this.parameters));
    if(this.parameters) {
      if(this.parameters.id) {
        this.accountId = this.parameters.id;
        //console.log('check param 22--'+this.parameters.id);
      }
      if(this.parameters.show) {
        this.selectedMenuValue = this.parameters.show;
      }
      if (this.parameters.accNo) {
        this.accNumber = this.parameters.accNo;
      }
    }

    if (this.accountId != undefined) {
      this.getSideMenu();
    }

  }

  getQueryParameters() {

    var params = {};
    var search = location.search.substring(1);

    if (search) {
        params = JSON.parse('{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}', (key, value) => {
            return key === "" ? value : decodeURIComponent(value)
        });
    }

    return params;
}


  //get side bar menu
  getSideMenu() {
    getSideBarMenu({
      accId: this.accountId
    })
      .then((result) => {
        // console.log("Calling Get Side Bar Menu Controller");
        //console.log(result);

        let menuItemList = new Map();
        menuItemList.set("GC_CA_PaymentHistory", payment_history);
        menuItemList.set("GC_CA_CCASummary", card_summary);
        menuItemList.set("GC_CA_MakePayment", make_payment);
        menuItemList.set("GC_CA_Transactions", transactions);
        menuItemList.set("GC_CA_Authorizations", authorization_declines);
        menuItemList.set("GC_CA_Statements", statement);
        menuItemList.set("GC_CA_Invoice", invoice);
        menuItemList.set("GC_CA_Rewards", rewards);
        menuItemList.set("GC_CA_TaxInformation", catcard_TaxInfo);
        menuItemList.set("GC_CA_PaymentOptions", GC_CA_PaymentOptions);
        this.menuList = menuItemList;
        for (var i = 0; i < result.length; i++) {
        //  console.log('menuApiName', result[i].menuApiName);
         // console.log("..........");
          result[i].menuLabel = menuItemList.get(result[i].menuApiName);
          //console.log("**** " + result[i].menuLabel);
          //console.log(result[i]);
        }
        this.menuBar = result;
        // console.log('menuBar', JSON.stringify(result));
        this.isLoaded = true;
      })
      .catch((error) => {
       // console.log("Error in Get Side Bar Menu Cntroller");
       // console.log(error);
        this.isLoaded = true;
      });
  }
  renderedCallback() {
    /*console.log(
      "check this.selectedMenuValue234567--" + this.selectedMenuValue
    );
    console.log("Data Query "+this.template.querySelector('[data-item="' + this.selectedMenuValue + '"]'));
    */
    if (this.selectedMenuValue) {
      if (this.template.querySelector('[data-item="' + this.selectedMenuValue + '"]')) {
        //console.log('inside statement--');
      this.template
        .querySelector('[data-item="' + this.selectedMenuValue + '"]')
        .classList.add("is-active");

      }
    }
    //for drop down
    if (this.selectedMenuValue) {
      if (this.template.querySelectorAll('[data-item="dropMenuTab"]')) {
        this.template
          .querySelectorAll('[data-item="dropMenuTab"]')
          .forEach((ele) => {
            if (ele.value) {
              ele.value = this.selectedMenuValue;
            }
          });
      }
    }
  }
  //Get selected Menu for Cat Card Summary
  onSelectedMenu(event) {
    var menuLable;
    //  = event.currentTarget.dataset.item;
   // console.log("Tab Menu>> " + event.currentTarget.dataset.item);
    if(event.currentTarget.dataset.item =='GC_CA_Rewards')
    {
         menuLable='GC_RR_RewardsReimaginedSummary';
    }
    else{
      menuLable = event.currentTarget.dataset.item;
    }
    var pageRedirect = event.currentTarget.dataset.redirect;
    //console.log("Tab redirect>> " + pageRedirect);
    if (this.selectedMenuValue != menuLable) {
      this[NavigationMixin.Navigate]({
        type: "comm__namedPage",
        attributes: {
          pageName: pageRedirect
        },
        state: { show: menuLable, id: this.accountId, accNo: this.accNumber }
      });
    }
  }

  //Get selected Menu for Cat Card Summary
  selectMenu(event) {
    var selectedValue = event.target.value;

    const selectedIndex = event.target.options.selectedIndex;
    //console.log(event.target.options[selectedIndex].getAttribute("data-key"));

    var pageRedirect = event.target.options[selectedIndex].getAttribute(
      "data-key"
    );

    //console.log("Tab redirect>> " + pageRedirect);
    //console.log("selectedValue>> " + selectedValue);

    if (this.selectedMenuValue != selectedValue) {
      this[NavigationMixin.Navigate]({
        type: "comm__namedPage",
        attributes: {
          pageName: pageRedirect
        },
        state: { show: selectedValue, id: this.accountId, accNo: this.accNumber }
      });
    }
  }
  keySelectMenu(event) {
    if (event.keyCode == 13) {
      this.onSelectedMenu(event);
    }
  }
}