import { LightningElement, track, api } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import { loadStyle } from "lightning/platformResourceLoader";
import hidestdspinner from "@salesforce/resourceUrl/GC_CA_CSS";
import getSideBarMenu from "@salesforce/apex/GC_CPC_POS_SideBarMenuController.getSideBarMenu";
/* START: Added under 28535 */
import menu_header from "@salesforce/label/c.GC_CA_MenuHeader";
/* END: Added under 28535 */
export default class Gc_CPC_POS_SideBarMenu extends NavigationMixin(LightningElement) {

    @api selectedMenuValue = "";
    @track isLoaded = false;
    @track menuBar = [];
    parameters = {};

    /* START: Added under 28535 */
    labels = { menu_header };
    /* END: Added under 28535 */
    
    connectedCallback() {
        loadStyle(this, hidestdspinner + "/hidestandardloader.css");
        this.getSideMenu();
        this.parameters = this.getQueryParameters();
        if (this.parameters) {
            if (this.parameters.show) {
                this.selectedMenuValue = this.parameters.show;
            }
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

    getSideMenu() {
        getSideBarMenu()
            .then((result) => {
                this.menuBar = result;
                if (this.menuBar.length && this.selectedMenuValue == "") {
                    this.selectedMenuValue = this.menuBar[0].menuApiName;
                }
                this.isLoaded = true;
            })
            .catch((error) => {
              //  console.log("[SB] Error in getSideBarMenu");
              //  console.log(error);
                this.isLoaded = true;
            });
    }


    renderedCallback() {
        if (this.selectedMenuValue) {
            if (this.template.querySelector('[data-item="' + this.selectedMenuValue + '"]')) {
                this.template.querySelector('[data-item="' + this.selectedMenuValue + '"]').classList.add("is-active");
            }
            if (this.template.querySelectorAll('[data-item="dropMenuTab"]')) {
                this.template.querySelectorAll('[data-item="dropMenuTab"]').forEach((item) => {
                    if (item.value) {
                        item.value = this.selectedMenuValue;
                    }
                });
            }
        }
    }

    onSelectedMenu(event) {
        const menuLabel = event.currentTarget.dataset.item;
       // console.log('**menuLabel**'+menuLabel);
        const pageRedirect = event.currentTarget.dataset.redirect;
        if (this.selectedMenuValue != menuLabel) {
            this[NavigationMixin.Navigate]({
                type: "comm__namedPage",
                attributes: { pageName: pageRedirect },
                state: { show: menuLabel }
            });
        }
    }

    selectMenu(event) {
        const selectedValue = event.target.value;
        const selectedIndex = event.target.options.selectedIndex;
        const pageRedirect = event.target.options[selectedIndex].getAttribute("data-key");
        if (this.selectedMenuValue != selectedValue) {
            this[NavigationMixin.Navigate]({
                type: "comm__namedPage",
                attributes: { pageName: pageRedirect },
                state: { show: selectedValue }
            });
        }
    }

    keySelectMenu(event) {
        if (event.keyCode == 13) {
            this.onSelectedMenu(event);
        }
    }

}