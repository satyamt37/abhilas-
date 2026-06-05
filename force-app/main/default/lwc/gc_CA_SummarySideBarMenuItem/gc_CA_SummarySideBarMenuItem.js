import {LightningElement, api} from 'lwc';
import {NavigationMixin} from "lightning/navigation";

export default class Gc_CA_SummarySideBarMenuItem extends NavigationMixin(LightningElement) {
    @api menuItem;
    @api isDesktop;

    selectedMenuItem;
    showNewFeatureModal = false;
    menuItemContainerClasses = 'menuContainerItem';
    labelContainerClasses = '';
    labelClasses = 'label-side-menu';

    @api
    setSelectedItem(selectedMenuItem){
        this.selectedMenuItem = selectedMenuItem;
        this.template.querySelector("div")?.classList.add("is-active"); //safe operator so it doesn't error out if it doesn't find it
    }

    connectedCallback(){
        if(this.menuItem.menuApiName === 'GC_CA_CCASummaryList'){
            this.showNewFeatureModal = true;
        }
    }

    handleModalRendered(event){
        const modalRendered = event.detail;
        if(modalRendered === true){
            this.menuItemContainerClasses = 'menuContainerItem relative';
            this.labelContainerClasses = 'bringToFront';
            this.labelClasses = 'label-side-menu absoluteLabel';
        } else{
            this.menuItemContainerClasses = 'menuContainerItem';
            this.labelContainerClasses = '';
            this.labelClasses = 'label-side-menu';

            // While the modal rendering is controlled in the modal component itself, it's a good idea to remove the modal container
            // in this component from the DOM as well so we don't have an empty DIV tag
            this.showNewFeatureModal = false;
        }
    }

    //Navigate to selected page from menu
    navigateToMenuPage() {
        const menuApiName = this.menuItem.menuApiName;
        const pageRedirect = this.menuItem.pageRedirect;
        
        if(this.selectedMenuItem != menuApiName){
            const navigationEvent = new CustomEvent('navigatetomenuitem', {
                detail: {
                    menuApiName,
                    pageRedirect
                }
            });
            this.dispatchEvent(navigationEvent);
        }
    }
}