import { LightningElement, api} from 'lwc';
import getBannerActivationInfo from '@salesforce/apex/GC_CA_NotificationBannerController.getBannerActivationInfo';

export default class Gc_CA_NotificationBannerWrapper extends LightningElement {
    @api pageReference
    @api pageName = 'default';
    isBannerActive = false;
    bodyText;
    headerText;
    bottomLine;
    userDetails;
    connectedCallback() {
            console.log('Result:');
        getBannerActivationInfo({bannerName : this.pageName}).then (result => {
            if (result) {
            console.log('Result: ' + JSON.stringify(result));
                this.isBannerActive = result.active ? true : false;
                this.headerText = result.headerText;
                this.bodyText = result.bodyText;
                this.bodyText2 = result.bodyText2;
                this.bottomLine = result.headerBottomLine;
                this.userDetails = result.userLocale;
            }
        }).catch(error => {
            console.log('Error: ' + JSON.stringify(error));
        });
    }
}