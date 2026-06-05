/*
**CAT Prepaid Credit North America Project**
**September, 2022 Daniel Berrio/Dan Mallerdino/Robert Zuniga**
**Generic Side Menu Component**
**Called From Main LWC on Page**
**Menu_header as defined below will store the String values of the Labels, URL, and current page after being brought in from the parent component*
*/
import { LightningElement, wire, api, track } from 'lwc';
import {CurrentPageReference} from 'lightning/navigation';
import { NavigationMixin } from "lightning/navigation";

// labels
import menu_header from "@salesforce/label/c.GC_CA_MenuHeader";

export default class Gc_CPC_SideMenu extends NavigationMixin(LightningElement) {

  labels = {
    menu_header
  }

  @api menudata;
  @api recordId;
  @track labelsToShow = [];
  @track urlPage;


  /**
   * Get the Record's Id from the URL
  */
  @wire(CurrentPageReference)
  getPageReferenceParameters(currentPageReference) {
    if (currentPageReference) {
      this.urlStateParameters = currentPageReference.state;
      this.recordId = this.urlStateParameters.id || null;
      this.urlPage = currentPageReference.attributes.name || null;
      this.urlPage = this.urlPage.replace('__c','').replace(/_/g,'-').toLowerCase();
    }
  }
 
  /**
   * Make the labels that the menu it's going to show up 
  */
  connectedCallback(){
    if(this.menudata !== null && this.menudata !== undefined){
      this.menudata.forEach(menuItem =>{
        var data = {
          'label': menuItem.menuTileLabel,
          'redirectTo':menuItem.pageToRedirect,
          'selected': false
        }
        this.labelsToShow.push(data);
      });
      this.getAcutalPage();
    }
  }

  /**
   * Get which of the available options of the menu is selected for highlight it
   */
  getAcutalPage(){
    this.labelsToShow.forEach(element =>{
      if(window.location.href.includes(element.redirectTo)){
        element.selected = true;
      }
    });
  }

  /**
   * Redirect to a page when a label of the a menu is clicked
  */
  redirectToAnotherPage(event){
    var indexToRedirect = event.currentTarget.dataset.id;
    if(this.recordId !== null && this.recordId !== undefined){
      var NewPageURL = this.labelsToShow[indexToRedirect]['redirectTo'];
      var progID = this.recordId;
      try{
        this[NavigationMixin.Navigate]({
          type: "comm__namedPage",
          attributes: {
            pageName: NewPageURL
          },
          state: {
            id: progID
          }
        });
      } catch(e){
        //console.log('Navigation error: ' + e.message);
      }
    } else {
      var NewPageURL = this.labelsToShow[indexToRedirect]['redirectTo'];
      try{
        this[NavigationMixin.Navigate]({
          type: "comm__namedPage",
          attributes: {
            pageName: NewPageURL
          }
        });
      } catch(e){
       // console.log('Navigation error: ' + e.message);
      }
    }
  }

}