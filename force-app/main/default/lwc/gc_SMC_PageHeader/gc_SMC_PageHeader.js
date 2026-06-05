import { LightningElement,api,track } from 'lwc'; 
import { NavigationMixin  } from 'lightning/navigation'; 
import FORM_FACTOR from "@salesforce/client/formFactor";
export default class Gc_SMC_PageHeader extends NavigationMixin(LightningElement) { 

    @api title; 
    @api linkTitle; 
    @api linkLabel; 
    @api redirectUrl; 
    @api haveQuestionsVisible; 
    @track redirectLinkVisible=false; 
    @track isMobile = false;

connectedCallback() { 
  window.addEventListener('resize', this.resizeWindow.bind(this));
  this.resizeWindow();
  if(this.haveQuestionsVisible=="false"){ 

    this.redirectLinkVisible=false; 

  }else{ 

    this.redirectLinkVisible=true; 

  } 

} 
  resizeWindow(){
    if(FORM_FACTOR === 'Small')
        this.isMobile = true;
    else
      this.isMoibile = false;
  }

  redirectToFormsPage(){ 

    this[NavigationMixin.Navigate]({ 

    type: 'comm__namedPage', 

    attributes: { 

    pageName: this.redirectUrl 

  } 

  }); 
 }}