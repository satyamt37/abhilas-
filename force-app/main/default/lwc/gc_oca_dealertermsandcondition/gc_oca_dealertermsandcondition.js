import { LightningElement,api } from 'lwc';

export default class gc_oca_dealertermsandcondition extends LightningElement {
    @api ocarec
   
    connectedCallback(){
        console.log('this.ocarec '+JSON.stringify(this.ocarec));
    }

    // closeModal() {
    //      this.openModel = false;
    //      window.open("gc-oca-tab", "_self");
    //      this.displayDealerTNCModel = false; 
        
    // }
  
    

}