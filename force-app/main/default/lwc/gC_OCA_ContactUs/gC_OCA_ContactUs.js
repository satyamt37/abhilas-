import { LightningElement } from 'lwc';
import GC_GetInTouch from '@salesforce/label/c.GC_GetInTouch';
import GC_SendUsAnEmail from '@salesforce/label/c.GC_SendUsAnEmail';
import Call_us from '@salesforce/label/c.Call_us';
import GC_LeaseLoanInquiries from '@salesforce/label/c.GC_LeaseLoanInquiries';
import GC_CatCardInquiries from '@salesforce/label/c.GC_CatCardInquiries';
import GC_UtilityJs from '@salesforce/resourceUrl/GC_UtilityJs';

import initData from '@salesforce/apex/GC_CC_ContactUsController.initializeData';

export default class GC_OCA_ContactUs extends LightningElement {
    labels= {
        GC_GetInTouch,
        GC_SendUsAnEmail,
        Call_us,
        GC_LeaseLoanInquiries,
        GC_CatCardInquiries
    };
    isGuestUser = false;
    showCatCardEnq = false;
    cardSupportPhone = '';
    cardSupportPhoneLink = '';
    retailSupportPhoneLink = '';
    retailSupportPhone = '';

    connectedCallback() {
        var urlLocale = _GCUtility.getURLParamValue('language');
		var cookieLocale = _GCUtility.getCookie('localeCookie');
		var currentLocale = _GCUtility.getLocale(urlLocale, null, cookieLocale);

        initData({locale: null})
        .then((result) => {
            console.log('result is this'+ JSON.stringify(result));
            if (result != null){
                this.isGuestUser = result.isGuestUser;
				this.retailSupportPhone = result.retailSupportPhone;
                this.cardSupportPhone = result.cardSupportPhone;
				let retailSupportPhoneLink = encodeURI(result.retailSupportPhone);
				let cardSupportPhoneLink = encodeURI(result.cardSupportPhone);
				this.retailSupportPhoneLink = 'tel:'+ retailSupportPhoneLink;
				this.cardSupportPhoneLink = 'tel:'+ cardSupportPhoneLink;
                this.showCatCardEnq = result.hasCatCard || result.isInternalUser;
            } 
        })
        .catch((error) => {
            console.log('Error is'); 
        });
    }
}