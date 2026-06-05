//CPC System Import
import { LightningElement, wire, api, track } from 'lwc';
import {CurrentPageReference} from 'lightning/navigation';
import { NavigationMixin } from "lightning/navigation";

// labels
import menu_header from "@salesforce/label/c.GC_CA_MenuHeader";
import GC_CPC_ProgramSummaryTitle from '@salesforce/label/c.GC_CPC_ProgramSummaryTitle';
import GC_CPC_ProgramSummarySideMenuTerms from '@salesforce/label/c.GC_CPC_ProgramSummarySideMenuTerms';
import gc_CPC_ProgramSummaryURL from '@salesforce/label/c.gc_CPC_ProgramSummaryURL';
import gc_CPC_AttachmentListURL from '@salesforce/label/c.gc_CPC_AttachmentListURL';

export default class Gc_CPC_ProgramSummarySideMenu extends NavigationMixin(LightningElement){

  
  labels = {
    menu_header,
    GC_CPC_ProgramSummaryTitle,
    GC_CPC_ProgramSummarySideMenuTerms
  }

  @api labelsForMenu;
  @api accountId;
  @api menuData = this.menuData || null;

  @track labelsToShow = [];
  @track pagesToRedirect = [];
  @track showAnotherMenu;
  @track iterator;
  @track selectedTab = false;
  @track summarySelected = false;
  @track docsSelected = false;

  /**
   * Get the Record's Id from the URL
  */
  @wire(CurrentPageReference)
  getPageReferenceParameters(currentPageReference) {
    if (currentPageReference) {
      this.urlStateParameters = currentPageReference.state;
      this.setParametersBasedOnUrl();
    }
  }

  setParametersBasedOnUrl() {
    this.accountId = this.urlStateParameters.id || null;
    //console.log('recordId (Menu Side Bar) -------> ', this.accountId);
  }

  /**
   * Dterminate if the component is gonna show the info of program Summary page 
   * Or if is used like a generic component
  */
  connectedCallback(){
   // console.log(`Window Location Origin: ${window.location.origin}`);
    if(this.menuData != null || this.menuData != undefined){
    //  console.log('Im in');
      this.showAnotherMenu = true;
      for(const label in this.menuData){
        data = {
          'label': label,
          'selected': false
        }
        this.labelsToShow.push(data);
        this.pagesToRedirect.push(this.menuData[label]);
      }
    }else{
      this.showAnotherMenu = false;
      if(window.location.href.includes(gc_CPC_ProgramSummaryURL)){
        this.summarySelected = true;
      }
      if(window.location.href.includes(gc_CPC_AttachmentListURL)){
        this.docsSelected = true;
      }
    }
    this.menuData = [
      {menuTileLabel: GC_CPC_ProgramSummaryTitle, pageToRedirect: gc_CPC_ProgramSummaryURL},
      {menuTileLabel: GC_CPC_ProgramSummarySideMenuTerms, pageToRedirect: gc_CPC_AttachmentListURL},
    ];
    this.getAcutalPage();
  }

  getAcutalPage(){
    for(const index = 0; index<this.labelsToShow; index++){
      if(window.location.href.includes(this.pagesToRedirect[index])){
        this.labelsToShow[index]['selected'] = true;
      }
    }
  }

  /**
   * Redirect to Program Summary's page when the New Order's button is clicked
  */
  redirectToProgramSummary(event){
    var NewPageURL = gc_CPC_ProgramSummaryURL;
    var progID = this.accountId;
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
       // console.log('Navigation error: ' + e.message);
      }
  }

  /**
   * Redirect to Program Terms & Documents's page when the New Order's button is clicked
  */
  redirectToProgramTerms(event){
    var NewPageURL = gc_CPC_AttachmentListURL;
    var progID = this.accountId;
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
  }

  /**
   * Redirect to a page when the a menu option is clicked (Only apply if this component
   * is reused)
  */
  redirectToAnotherPage(event){
    var indexToRedirect = event.currentTarget.dataset.id;
    this[NavigationMixin.Navigate]({
      type: 'standard__webPage',
      attributes: {
        recordId: this.accountId,
        url: window.location.origin + this.pagesToRedirect[indexToRedirect] + this.accountId
      }
    });
  }
}