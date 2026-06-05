import { LightningElement, api } from 'lwc';
import availableCredits from '@salesforce/label/c.GC_CA_AvailableCredit';
import textYouHaveAvailableCredits from '@salesforce/label/c.GC_CA_YouHaveAvailableCreditsText';
import applyCreditsRequestPendingTitle from '@salesforce/label/c.GC_CA_ApplyCreditsRequestPendingTitle';
import applyCreditsRequestPendingBody from '@salesforce/label/c.GC_CA_ApplyCreditsRequestPendingBody';
import applyCredits from '@salesforce/label/c.GC_CA_ApplyCredits';

/* START: Added for 26350 */
import { NavigationMixin } from "lightning/navigation";
/* END: Added for 26350 */

export default class Gc_CA_AvailableDealerCredits extends NavigationMixin(LightningElement) {
    labels={
        availableCredits,
        textYouHaveAvailableCredits,
        applyCredits,
        applyCreditsRequestPendingTitle,
        applyCreditsRequestPendingBody
    }

    /* START: Added for 26350 */
    @api accountId;
    @api accountNumber;
    @api openInvoicesAndCreditsPaymentsExist;
    @api processingApplyCreditsRequestOpenCase;

    get divClass() {
        return this.processingApplyCreditsRequestOpenCase ? 'slds-col slds-size_5-of-5' : 'slds-col slds-size_4-of-5';
    }

    handleClick(event) {
        //console.log('[SB] handleClick');
        try {
            this[NavigationMixin.Navigate]({
                type: "comm__namedPage",
                attributes: {
                    pageName: "gc-ca-apply-credits-request"
                },
                state: {
                    id: this.accountId,
                    accNo: this.accountNumber
                }
            });
        } catch(e) {
           // console.log('[SB] Navigation error: ' + e.message);
        }
    }
    /* END: Added for 26350 */
}