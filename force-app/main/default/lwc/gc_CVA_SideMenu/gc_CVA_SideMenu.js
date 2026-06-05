import { LightningElement, track, wire, api } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import { loadStyle } from "lightning/platformResourceLoader";
import { CurrentPageReference } from 'lightning/navigation';

import menu_header from "@salesforce/label/c.GC_CVA_MenuHeader";
import getcvasidemenu from "@salesforce/apex/GC_CVA_SideMenubarController.getcvasidemenu";

import hidestdspinner from "@salesforce/resourceUrl/GC_CA_CSS";
import GC_CVA_CSS from '@salesforce/resourceUrl/GC_CVA_CSS';
import summaryHeader from "@salesforce/label/c.GC_CVA_SummarySideMenu";
import fulfilmentHeader from "@salesforce/label/c.GC_CVA_FulfilmentsSideMenu";
import machineinfoHeader from "@salesforce/label/c.GC_CVA_MachineInformationSideMenu";
import managecontactsHeader from "@salesforce/label/c.GC_CVA_ManageContactsSideMenu";
import paymentdueHeader from "@salesforce/label/c.GC_CVA_PaymentDue";
import paymenthistoryHeader from "@salesforce/label/c.GC_CVA_PaymentHistory";

export default class Gc_CA_SideMenuBar extends NavigationMixin(LightningElement) {

    labels = { menu_header };
    @track isLoaded = false;
    @track menuBar;
    @api selectedMenuValue = "";
    @track menuList;
    @track accountId;
    @track accNumber;
     @track assetId;
    isMenuAvailabel = false;

    connectedCallback() {
        loadStyle(this, hidestdspinner + "/hidestandardloader.css");
        loadStyle(this, GC_CVA_CSS + "/GC_CVA_SideMenu.css");      
        this.getcvasidemenu();
    }

    // Get Record Id from Parameter
    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            var urlStateParameters = currentPageReference.state;
            this.selectedMenuValue = urlStateParameters.show;
            this.assetId = urlStateParameters.Id;
        }
    }
//get side bar menu
    getcvasidemenu() {
        getcvasidemenu({
        })
            .then((result) => {
                let menuItemList = new Map();
                menuItemList.set("gc-cva-summary", summaryHeader);
                menuItemList.set("gc-cva-fulfillment", fulfilmentHeader);
                menuItemList.set("gc-cva-machine-information", machineinfoHeader);
                menuItemList.set("gc-cva-manage-contacts", managecontactsHeader);
                menuItemList.set("gc-cva-payment-due", paymentdueHeader);
                menuItemList.set("gc-cva-payment-history", paymenthistoryHeader); 
                this.menuList = menuItemList;
                for (var i = 0; i < result.length; i++) {
                    result[i].menuLabel = menuItemList.get(result[i].menuApiName);
                }
                this.menuBar = result;
                if (this.menuBar.length > 0) {
                    this.isMenuAvailabel = true;
                }
                this.isLoaded = true;
            })
            .catch((error) => {
                this.isLoaded = true;
            });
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

    onSelectedMenu(event) {
        var menuLable = event.currentTarget.dataset.item;
        var pageRedirect = event.currentTarget.dataset.redirect;
        if (this.selectedMenuValue != menuLable) {
            this[NavigationMixin.Navigate]({
                type: "comm__namedPage",
                attributes: {
                    pageName: pageRedirect
                },
                state: { show: menuLable , Id : this.assetId}
            });
        }
    }

    //Get selected Menu for Cat Card Summary
    selectMenu(event) {
        var selectedValue = event.target.value;
        const selectedIndex = event.target.options.selectedIndex;

        var pageRedirect = event.target.options[selectedIndex].getAttribute(
            "data-key"
        );
        if (this.selectedMenuValue != selectedValue) {
            this[NavigationMixin.Navigate]({
                type: "comm__namedPage",
                attributes: {
                    pageName: pageRedirect
                },
                //state: { show: selectedValue, id: this.accountId, accNo: this.accNumber }
                state: { show: selectedValue, Id: this.assetId }
            });
        }
    }
    keySelectMenu(event) {
        if (event.keyCode == 13) {
            this.onSelectedMenu(event);
        }
    }
}