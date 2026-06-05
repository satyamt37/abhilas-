import { LightningElement,track, api } from 'lwc';
import bannerInfoHeadingText from "@salesforce/label/c.GC_DealerBannerText";
import bannerInfoHeadingText2 from "@salesforce/label/c.GC_DealerBannerTextLink";

import { NavigationMixin } from 'lightning/navigation';
import initialLoad from '@salesforce/apex/GC_Dealer_Banner_Controller.initialLoad';
/* START: Added for US 56445 */
import bannerInfoHeadingTextP1 from "@salesforce/label/c.GC_DealerBannerTextP1";
import bannerInfoHeadingText2P2 from "@salesforce/label/c.GC_DealerBannerTextLinkP2";
/* END: Added for US 56445 */
var oldHref = document.location.href;

export default class Gc_Dealer_Banner extends NavigationMixin(LightningElement) {
    

    @track isDealerBannerVisible = false;
    @track mayBeLaterOrCloseClicked = false;
    @track bannerUrl = '';

    /* START: Added for US 56445 */
    headCls = ''; // head-cls-red OR head-cls-grey
    bannerLabelPartOne = ''; // label.bannerInfoHeadingText
    bannerLabelPartTwo = ''; // label.bannerInfoHeadingText2
    /* END: Added for US 56445 */

    label = {
        bannerInfoHeadingText,
        bannerInfoHeadingText2,
        /* START: Added for US 56445 */
        bannerInfoHeadingTextP1,
        bannerInfoHeadingText2P2
        /* END: Added for US 56445 */
    };
    testOne = this.label.bannerInfoHeadingTextP1;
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
           
            const url = new URL(window.location.href);
            const rel = url.toString().substring(url.origin.length);
            
            if(rel.endsWith('/s/')){
                // console.log('[#] result >>> ' + JSON.stringify(result));
                this.isDealerBannerVisible = result.Active__c;
                this.bannerUrl = result.Dealer_Banner_sURL__c;
                /* START: Added for US 56445 */
                this.headCls = result.headCss__c;
                this.bannerLabelPartOne = result.Dealer_Banner_Text_p1__c == 'bannerRed' ? this.label.bannerInfoHeadingText : this.label.bannerInfoHeadingTextP1;
                this.bannerLabelPartTwo = result.Dealer_Banner_Text_p2__c == 'bannerRed' ? this.label.bannerInfoHeadingText2 : this.label.bannerInfoHeadingText2P2;
                /* END: Added for US 56445 */
            }
        })
        .catch(error => {
            // console.error('Gc_Dealer_Banner Error:', error);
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
        return !this.mayBeLaterOrCloseClicked && this.isDealerBannerVisible;
    }

    handleClose(){
        this.mayBeLaterOrCloseClicked = true;
    }
}