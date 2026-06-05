import { LightningElement,track } from 'lwc';
import bannerInfoHeadingText from "@salesforce/label/c.GC_OCABannerText";
import maybeLaterButtonText from "@salesforce/label/c.GC_OCAMayBeLaterButton";
import applyNowButtonText from "@salesforce/label/c.GC_OCAApplyNowButton";
import { NavigationMixin } from 'lightning/navigation';
import initialLoad from '@salesforce/apex/GC_OCABannerController.initialLoad';

var oldHref = document.location.href;

export default class Gc_OCA_Banner extends NavigationMixin(LightningElement) {
    bannerInfoHeadingText = bannerInfoHeadingText;
    maybeLaterButtonText = maybeLaterButtonText;
    applyNowButtonText = applyNowButtonText;

    @track mayBeLaterOrCloseClicked = false;

    @track isOCABannerVisible = false;

    @track enrolledCatCard = false;

    connectedCallback() {
        var bodyList = document.querySelector("body")

        var observer = new MutationObserver(this.handleMayBeLaterAsync.bind(this));
        
        var config = {
            childList: true,
            subtree: true
        };
        
        observer.observe(bodyList, config);
        initialLoad()
        .then(result => {
            this.enrolledCatCard = result;
            const url = new URL(window.location.href);
            const rel = url.toString().substring(url.origin.length);
            if(rel.endsWith('/s/')){
                //this.isOCABannerVisible = true;
                this.isOCABannerVisible = result;
            }
        })
        .catch(error => {
            console.error('Gc_OCA_Banner Error:', error);
        });
    }

    async handleMayBeLaterAsync(mutations){
        for(let mutation of mutations){
            if (oldHref != document.location.href) {
                oldHref = document.location.href;
                this.isOCABannerVisible = false;    
            }
            if(document.location.href.endsWith('/s/') && this.enrolledCatCard){
                this.isOCABannerVisible = true;
            }
        }
    }

    handleMayBeLater(){
        this.mayBeLaterOrCloseClicked = true;
    }

    get isBannerVisible(){
        return !this.mayBeLaterOrCloseClicked && this.isOCABannerVisible;
    }

    handleApplyNow(){
        const config = {
            type: 'comm__namedPage',
            attributes: {
                name: 'GC_Online_Credit_Application__c'
            },
            state: {
                catcard:true
            }
        };
        //console.log('NAVIGATION');
        this[NavigationMixin.Navigate](config);
    }

    handleClose(){
        this.mayBeLaterOrCloseClicked = true;
    }
}