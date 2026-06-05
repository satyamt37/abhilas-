import { LightningElement, wire, track, api } from 'lwc';
import menu_header from "@salesforce/label/c.GC_CA_MenuHeader";
import getSummarySideBarMenu from "@salesforce/apex/GC_ChangeAddressController.getSummarySideBarMenu";
import { NavigationMixin } from "lightning/navigation";
import hidestdspinner from "@salesforce/resourceUrl/GC_CA_CSS";
import catcard_summary_header from "@salesforce/label/c.GC_CatCard_Autopay";
import contract_summary from "@salesforce/label/c.GC_Contract_Autopay";
import { loadStyle } from "lightning/platformResourceLoader";

export default class Gc_ChangeAddressSideBarMenu extends NavigationMixin(LightningElement)
{
    labels = { menu_header };
    @track isLoaded = false;
    @track menuBar;
    @api selectedMenuValue = "";
    @track menuList;
    @track accountId;
    @track accNumber;
    isMenuAvailabel = false;
    parameters = {};
    connectedCallback() {
        loadStyle(this, hidestdspinner + "/hidestandardloader.css");


        this.parameters = this.getQueryParameters();
        // console.log('check param--'+JSON.stringify(this.parameters));
        if (this.parameters) {
            if (this.parameters.id) {
                this.accountId = this.parameters.id;
                //console.log('check param 22--'+this.parameters.id);
            }
            if (this.parameters.show) {
                this.selectedMenuValue = this.parameters.show;
            } else {
                this.selectedMenuValue = "GC_ChangeAddressContract";
            }
            if (this.parameters.accNo) {
                this.accNumber = this.parameters.accNo;
            }
        }

        if (this.accountId != undefined) {
            this.getSummarySideBarMenu();
        }
        this.getSummarySideBarMenu();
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


    //get to display side bar menu
    getSummarySideBarMenu() {
        getSummarySideBarMenu({
        })
            .then((result) => {
                // console.log("Calling Get Side Bar Menu Controller");
                // console.log('result value from controller '+JSON.stringify(result));

                let menuItemList = new Map();
                menuItemList.set("GC_ChangeAddressContract", contract_summary);
                menuItemList.set("GC_ChangeAddressCCA", catcard_summary_header);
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
                //console.log("Error in Get Side Bar Menu Cntroller");
                console.log(error);
                this.isLoaded = true;
            });
    }
    renderedCallback() {

        // console.log("Data Query "+this.template.querySelector('[data-item="' + this.selectedMenuValue + '"]'));
        if (this.selectedMenuValue) {
            if (this.template.querySelector('[data-item="' + this.selectedMenuValue + '"]')) {
                //console.log('inside statement--');
                this.template
                    .querySelector('[data-item="' + this.selectedMenuValue + '"]')
                    .classList.add("is-active");

            }
        }
        if (this.selectedMenuValue) {
            if (this.template.querySelectorAll('[data-item="dropMenuTab"]')) {
                this.template
                    .querySelectorAll('[data-item="dropMenuTab"]')
                    .forEach((ele) => {
                        if (ele.value) {
                            // console.log("DDD11123 " + ele.value);
                            ele.value = this.selectedMenuValue;
                        }
                    });
            }
        }
    }
    //Get selected Menu option for navigation
    onSelectedMenu(event) {
        var menuLable = event.currentTarget.dataset.item;
        //console.log("Tab Menu Name " + menuLable);
        var pageRedirect = event.currentTarget.dataset.redirect;
       // console.log("Tab redirect page " + pageRedirect);
        if (this.selectedMenuValue != menuLable) {
            this[NavigationMixin.Navigate]({
                type: "comm__namedPage",
                attributes: {
                    pageName: pageRedirect
                },
                state: { show: menuLable }
            });
        }
    }

    //Get selected Menu for side bar
    selectMenu(event) {
        var selectedValue = event.target.value;

        const selectedIndex = event.target.options.selectedIndex;
        var pageRedirect = event.target.options[selectedIndex].getAttribute(
            "data-key"
        );

        //console.log("Tab redirect>> " + pageRedirect);
        //console.log("selectedValue>> " + selectedValue);

        if (this.selectedMenuValue != selectedValue) {
            // console.log("this.selectedMenuValue>> " + this.selectedMenuValue);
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