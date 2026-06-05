import { LightningElement, api, wire, track } from 'lwc';
import menu_header from "@salesforce/label/c.Contract_Menu";
import { CurrentPageReference } from "lightning/navigation";
import { loadScript } from 'lightning/platformResourceLoader';
import {NavigationMixin} from 'lightning/navigation';
import GCUTILITY from '@salesforce/resourceUrl/GC_UtilityJs';
import getContractDocMenu from '@salesforce/apex/GC_MenuController.getContractDocMenu';
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import { getRecord } from 'lightning/uiRecordApi';

export default class GC_ContractDocumentMenu extends NavigationMixin(LightningElement) {
    labels = { menu_header };
    menuOptions = [];
    @api recordId;
    @track isLoaded = false;
    isMenuAvailable = false;
    @track menuBar;
    @track menuList;
    @track title;
    @track currentMenu = 'gc-ds-documents';
    @track selectedValue = '';
    @track options = [];
    @wire(CurrentPageReference)
    getPageReferenceParameters(currentPageReference) {
        var urlStateParameters = currentPageReference;
        this.recordId = urlStateParameters.attributes.recordId || null;
        console.log('Current Page Reference: ' + JSON.stringify(currentPageReference));
        console.log('Record Id from URL: ' + this.recordId);
    }
    connectedCallback() {
        this.getContractDocMenu();
    }
    renderedCallback() {
        if(this.template.querySelector('[data-menu-item-id="gc-ds-documents"]') != null){
            this.template.querySelector('[data-menu-item-id="gc-ds-documents"]').classList.add("is-active");
        }
        //if (this.selectedValue) {
            if (this.template.querySelectorAll('[data-item="dropMenuTab"]')) {
            this.template.querySelectorAll('[data-item="dropMenuTab"]').forEach((ele) => {
                if (ele.value) {
                    ele.value = this.selectedValue;
                }
            });
        }
        setTimeout(function() {
        const element = document.querySelector('[data-id="dsClmFolderHeaderUpload"]');
        console.log('DS element = ', element);
        }, 20000);
        //}
    }
    getContractDocMenu(){
        console.log('Fetching Menu for Contract Document Id: ' + this.recordId);
        getContractDocMenu({contractDocId: this.recordId, 
                            page: 'contractDoc'})
        .then((result) => {
            console.log('result ', result);
            this.menuBar = result.subMenu;
            console.log('menu bar ', this.menuBar);
            this.title = result.label;
            if (this.menuBar.length > 0) {
                this.isMenuAvailable = true;
            }
            this.menuBar.forEach(menuItem => {
                this.options.push({ label: menuItem.label, value: menuItem.link });
                if(menuItem.pageValue == 'gc-ds-documents'){
                    this.selectedValue = menuItem.link;
                }
            });
            console.log('options ' + this.options);
            console.log('selected value ' + this.selectedValue);
            this.isLoaded = true;
        })
        .catch((error) => {
            console.log('error ', error);
            this.isLoaded = true;
        });
    }
    navigateToPage(event) {
        const pageLink = event.currentTarget.getAttribute("data-menu-item-link");
        console.log('Navigating to: ' + pageLink);
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: pageLink
            }
        });
    }
    selectMenu(event) {
    var currentSelectedValue = event.target.value;

    if (this.selectedValue != currentSelectedValue) {
      this[NavigationMixin.Navigate]({
        type: "standard__webPage",
        attributes: {
          url: currentSelectedValue
        }
      });
    }
  }
}