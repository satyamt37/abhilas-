import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import GC_CatCardNameChangeFAQFR from '@salesforce/label/c.GC_CatCardNameChangeFAQFR';
import GC_CatCardNameChangeFAQEnglish from '@salesforce/label/c.GC_CatCardNameChangeFAQEnglish';
import GC_CatCardNameChangeFAQSpanish from '@salesforce/label/c.GC_CatCardNameChangeFAQSpanish';
import GC_CatCardNameChangeFAQMXSpanish from '@salesforce/label/c.GC_CatCardNameChangeFAQMXSpanish';

export default class Gc_CA_NotificationBanner extends NavigationMixin(LightningElement) {
    @api bodyText;
    @api bodyText2;
    @api headerText;
    @api bottomLine
    @api userLocale
    @api bannerName;

    handleClick() {
        if(this.userLocale && this.userLocale.includes('fr_CA')) {
            window.open(GC_CatCardNameChangeFAQFR, '_self'); 
        } 
        else if(this.userLocale && this.userLocale.includes('es_MX')) {
            window.open(GC_CatCardNameChangeFAQMXSpanish, '_self'); 
        } 
        else if (this.userLocale && this.userLocale.includes('es_US')) {
             window.open(GC_CatCardNameChangeFAQSpanish, '_self');
        }
        else {
            window.open(GC_CatCardNameChangeFAQEnglish, '_self'); 
        }
    }

    renderedCallback() {
        const divElement = this.template.querySelector('.bottom-line');
        if(divElement && this.bottomLine) {
            divElement.style.cssText = this.bottomLine;
        }
        
    }

}