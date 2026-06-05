import { LightningElement,track,api } from 'lwc';
import imgURL from '@salesforce/resourceUrl/catCard';
import CatCardInformation from '@salesforce/label/c.GC_OCA_Cat_Card_Information';
import CardNumber from '@salesforce/label/c.GC_OCA_Card_Number';
import Expiration from '@salesforce/label/c.GC_OCA_Expiration';
import PostalCode from '@salesforce/label/c.GC_OCA_Zip_Postal_Code';
import Copy from '@salesforce/label/c.GC_OCA_Copy';
import Close from '@salesforce/label/c.GC_OCA_Close';

export default class CardModal extends LightningElement {
    imgResource = imgURL;

    //Boolean tracked variable to indicate if modal is open or not default value is false as modal is closed when page is loaded 
   
    @api cardName; 

    @api cardExpDate; 

    @api postalCode; 

    @api applicantName; 

    @api localeName; 

    CatCardInfo = CatCardInformation;
    CardNum = CardNumber;
    CardExpiration = Expiration;
    CardPostalCode = PostalCode;
    CardCopy = Copy;
    CardClose = Close;

    @track isModalOpen = false;
    @track isauLocale = false;
    @api openModal() {
        // to open modal set isModalOpen tarck value as true
        //console.log('is au locale first:' + this.localeName);
         if(this.localeName == 'en_AU')
        {
            this.isauLocale = true;
            //console.log('is au locale:' +  this.isauLocale);
        }
        this.isModalOpen = true;

       
    }
// Fixed by Harshdeep to copy card number to clipboard
  copyNumber() {
    const el = document.createElement('textarea');
    el.value = this.cardName;
    document.body.appendChild(el);
    el.select();
    try {
        document.execCommand('copy');
       // console.log("successfully copied to clipboard (fallback)");
    } catch (err) {
       // console.error("failed to copy", err);
    }
    document.body.removeChild(el);
}

    closeModal() {
        // to close modal set isModalOpen tarck value as false
        this.isModalOpen = false;
    }
    submitDetails() {
        // to close modal set isModalOpen tarck value as false
        //Add your code to call apex method or do some processing
        this.isModalOpen = false;
    }
     get divClass() {
        return this.isauLocale 
            ? 'slds-col slds-size_1-of-1' 
            : 'slds-col slds-size_1-of-2';
    }
}