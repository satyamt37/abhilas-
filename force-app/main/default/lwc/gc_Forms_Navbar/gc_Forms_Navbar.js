import { LightningElement, track, wire, api } from "lwc";
import menu_header from "@salesforce/label/c.GC_CA_MenuHeader";
import getSideBarMenu from "@salesforce/apex/GC_CA_SideMenuBarController.getSideBarMenu";

import CatCard from "@salesforce/label/c.GC_CA_Invoice";
import Contract from "@salesforce/label/c.GC_CA_Rewards";
import { CurrentPageReference } from "lightning/navigation";
import getAvailableTabName from '@salesforce/apex/GC_FormsLWC_Controller.getTabNames';
import { NavigationMixin } from "lightning/navigation";
import hidestdspinner from "@salesforce/resourceUrl/GC_CA_CSS";
import { loadStyle } from "lightning/platformResourceLoader";
import catCommericalAccount from "@salesforce/label/c.GC_CA_CatCardSummaryHeader";
export default class Gc_Forms_Navbar extends NavigationMixin(
  LightningElement
) {
  labels = { menu_header, catCommericalAccount};
  @track isLoaded = false;
  @track menuBar;
  @api selectedMenuValue = "";
  @track menuList;
  @track accountId;
  @track accNumber;
  parameters = {};
  connectedCallback() {
    loadStyle(this, hidestdspinner + "/hidestandardloader.css");

    const currentURL = window.location.href;
    const urlParams = new URL(currentURL).searchParams;
    const navbar = urlParams.get('navbar');
    //console.log('Navbar called ==========');
    //console.log(navbar);
    
   
    
    getAvailableTabName({}).then(res => {
        //console.log('---------------TabName-----------------');
        //console.log(res);
        // this.menuBar = res;  
        this.menuBar = res.map(item => item === 'CCA' ? this.labels.catCommericalAccount : item);  
        if(this.menuBar.length > 0)
        {
            if(navbar)
                this.selectedMenuValue = navbar === 'CCA' ? this.labels.catCommericalAccount : navbar;
            else
            {
                this.selectedMenuValue = this.menuBar[0];
                this.redirectToURL();
            }
        }
           

        //console.log('---------------menuBar-----------------');
        //console.log(this.menuBar);
        this.isLoaded = true;
    });

  }

  redirectToURL()
  {
    const currentURL = window.location.href;
    const urlParams = new URL(currentURL).searchParams;
    // console.log(this.selectedMenuValue);
    urlParams.set('navbar',this.selectedMenuValue == this.labels.catCommericalAccount ? 'CCA' : this.selectedMenuValue);
    // if(urlParams.get('language') != undefined && urlParams.get('language') != null)
      // urlParams.set('language',urlParams.get('language'));
    const newUrl = window.location.origin + window.location.pathname + '?' + urlParams.toString();
    // console.log(newUrl);
    this[NavigationMixin.Navigate]({
        type: "standard__webPage",
        attributes: {
          url: newUrl
        }
      });
    this.isLoaded = true;
  }
 

  renderedCallback() {

    if (this.selectedMenuValue) {
      if (this.template.querySelector('[data-item="' + this.selectedMenuValue + '"]')) {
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
    var navbar = event.currentTarget.dataset.item;
    //  = event.currentTarget.dataset.item;
    //console.log("Tab Menu>> " + event.currentTarget.dataset.item);
    
    var pageRedirect = event.currentTarget.dataset.redirect;
    //console.log("Tab redirect>> " + pageRedirect);
    this.selectedMenuValue = navbar;
    this.redirectToURL();
    
  }

  //Get selected Menu for CatCard Summary
  selectMenu(event) {
    var selectedValue = event.target.value;

    const selectedIndex = event.target.options.selectedIndex;
    //console.log(event.target.options[selectedIndex].getAttribute("data-key"));

    var pageRedirect = event.target.options[selectedIndex].getAttribute(
      "data-key"
    );

    //console.log("Tab redirect>> " + pageRedirect);
    //console.log("selectedValue>> " + selectedValue);

     // console.log("this.selectedMenuValue>> " + this.selectedMenuValue);
     this.selectedMenuValue = selectedValue;
     this.redirectToURL();
    
  }
  keySelectMenu(event) {
    if (event.keyCode == 13) {
      this.onSelectedMenu(event);
    }
  }
}