import { LightningElement,api,track } from 'lwc';
import { NavigationMixin  } from 'lightning/navigation';
export default class Gc_CA_PageHeader extends NavigationMixin(LightningElement) {
    @api title;
    @api buttonLink;
    @api buttonTitle;
    @api buttonVariantBrand=false;
    @api catCardUrl;
    @api showButton; //pass value in string formate
    @track isButtonVisible=true;
    get btnClass() {
        return this.buttonVariantBrand ? 'slds-button slds-button_brand btnClass' : 'slds-button slds-button_outline-brand btnClass';
     }
     connectedCallback() {
         if(this.showButton=="false"){
            this.isButtonVisible=false;
         }else{
            this.isButtonVisible=true;
         }
     }
      redirectpage(event) {
        //  console.log('event: '+JSON.stringify(event));
           this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                pageName: this.catCardUrl
            }
            // , state: {'para': ''}
        });
    
        //    this[NavigationMixin.Navigate]({
        //        type: 'standard__webPage',
        //        attributes: {
        //            url: this.catCardUrl,
        //        }
        //    });
}

handleAllCardsOnTab(event){
    if (event.keyCode == 13) {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                pageName: this.catCardUrl
            }
            // , state: {'para': ''}
        });
    
    }
}
}