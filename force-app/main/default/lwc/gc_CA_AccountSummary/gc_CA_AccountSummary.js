import { LightningElement, api} from 'lwc';
import pageTitle from '@salesforce/label/c.GC_CA_CCASummary';
import allCardBtnLabel from '@salesforce/label/c.GC_CA_AllCard';
// import bannerImage from '@salesforce/resourceUrl/AccountBannerUS';
export default class Gc_CA_AccountSummary extends LightningElement {
   // pageTitle='CARD SUMMARY';
   // btnLabel='ALL CARDS';
    label = { pageTitle, allCardBtnLabel}
    @api recordId;
    @api accNumber;
    @api catCardListUrl = 'gc-ca-list-cca';
    // displayBanner = true;
    // AccountBanner = bannerImage;
    connectedCallback(){
        var accId = ((new URL(window.location.href)).searchParams.get("id"));
        var accNo = ((new URL(window.location.href)).searchParams.get("accNo"));
        //console.log('id from url');
        //console.log(accId);
        this.recordId=accId;
        this.accNumber=accNo;
    }
}