import { LightningElement, track} from "lwc";
import getSummarySideBarMenu from "@salesforce/apex/GC_CA_SummarySideBarMenuController.getSummarySideBarMenu";
import { NavigationMixin } from "lightning/navigation";
import hidestdspinner from "@salesforce/resourceUrl/GC_CA_CSS";
import menu_header from "@salesforce/label/c.GC_CA_MenuHeader";
import catcard_summary_header from "@salesforce/label/c.GC_CA_CatCardSummaryHeader";
import contract_summary from "@salesforce/label/c.GC_CA_ContractSummaryHeader";
import cva_header from "@salesforce/label/c.GC_CVA_Account_Summary_Main";
import insurance from "@salesforce/label/c.GC_Insurance";
import RewardsReimagined_summary from "@salesforce/label/c.GC_RR_RewardsReimaginedSummary";
import catCreditsSummary from "@salesforce/label/c.GC_CP_CatCreditsSummary";
import { loadStyle } from "lightning/platformResourceLoader";
export default class Gc_CA_SideMenuBar extends NavigationMixin(
    LightningElement
) {
    labels = {
        menu_header,
        catcard_summary_header,
        contract_summary,
        cva_header,
        insurance,
        RewardsReimagined_summary,
        catCreditsSummary
    };
    isLoaded = false;
    @track menuItems;
    accountId;
    accNumber;
    isMenuAvailable = false;
    urlParams = {};
    showNewFeatureModal = true;
    menuContainerClasses = 'slds-container--fluid';

    connectedCallback() {
        loadStyle(this, hidestdspinner + "/hidestandardloader.css");

        this.urlParams = this.getURLParameters();
        if (this.urlParams) {
            if (this.urlParams.id) {
                this.accountId = this.urlParams.id;
            }

            if (!this.urlParams.show) {
                this.urlParams.show = 'GC_CA_ContractSummary';
            }

            if (this.urlParams.accNo) {
                this.accNumber = this.urlParams.accNo;
            }
        }

        this.getSummarySideBarMenu();
    }

    renderedCallback() {
        this.template.querySelector('[data-id="' + this.urlParams.show + '"]')?.setSelectedItem(this.urlParams.show);

        // console.log('this.urlParams.show', this.urlParams.show);
        //for drop down
        if (this.urlParams.show) {
            if (this.template.querySelectorAll('[data-item="dropMenuTab"]')) {
                this.template.querySelectorAll('[data-item="dropMenuTab"]').forEach((ele) => {
                    if (ele.value) {
                        ele.value = this.urlParams.show;
                    }
                });
            }
        }
    }

    handleModalRendered(event){
        const modalRendered = event.detail;
        if(modalRendered === true){
            this.menuContainerClasses = 'slds-container--fluid relative';
        } else{
            this.menuContainerClasses = 'slds-container--fluid';

            // While the modal rendering is controlled in the modal component itself, it's a good idea to remove the modal container
            // in this component from the DOM as well so we don't have an empty DIV tag
            this.showNewFeatureModal = false;
        }
    }

    getURLParameters() {
        let urlParams = {};
        let search = location.search.substring(1);

        if (search) {
            urlParams = JSON.parse('{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}', (key, value) => {
                return key === "" ? value : decodeURIComponent(value)
            });
        }

        return urlParams;
    }


    //get side bar menu
    getSummarySideBarMenu() {
        getSummarySideBarMenu({}).then((result) => {
            // console.log('side bar items', result);
            let menuItemList = new Map();
            menuItemList.set("GC_CA_ContractSummary", this.labels.contract_summary);
            menuItemList.set("GC_CA_CCASummaryList", this.labels.catcard_summary_header);
            menuItemList.set("GC_RR_RewardsReimaginedSummary", this.labels.RewardsReimagined_summary); //important for showing the label inside the Side bar menu 
            menuItemList.set("GC_CVA_Account_Summary_Main", this.labels.cva_header); //PL
            menuItemList.set("GC_Insurance", this.labels.insurance); //PL
            menuItemList.set("GC_CP_CatCreditsSummary", this.labels.catCreditsSummary);
            let catCardInList = false;
            for (let i = 0; i < result.length; i++) {
                result[i].menuLabel = menuItemList.get(result[i].menuApiName);

                if (result[i].menuApiName === 'GC_CA_CCASummaryList') {
                    catCardInList = true;
                }
            }

            this.menuItems = result;
            if (this.menuItems.length > 0) {
                this.isMenuAvailable = true;
            }
            this.isLoaded = true;

        }).catch((error) => {
            this.isLoaded = true;
        });
    }

    //Get selected Menu for Cat Card Summary
    selectMenu(event) {
        // console.log('selectMenu');
        let selectedValue = event.target.value;

        const selectedIndex = event.target.options.selectedIndex;

        let pageRedirect = event.target.options[selectedIndex].getAttribute(
            "data-key"
        );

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

    //Navigate to selected page from menu
    navigateToMenuPage(event) {
        this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: {
                pageName: event.detail.pageRedirect
            },
            state: { show: event.detail.menuApiName, id: this.accountId, accNo: this.accNumber }
        });
    }
}