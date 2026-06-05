import { LightningElement, track } from 'lwc';
import isLoyaltyCloudEnabled from '@salesforce/apex/GACCA_POS_LoyaltyCloudToggleService.isLoyaltyCloudEnabled';

/**
 * Router component that determines which POS UI to display based on Loyalty Cloud toggle
 * - If toggle enabled: Shows new Loyalty Cloud UI (gacca_POS_ProcessSale) - full width
 * - If toggle disabled: Shows legacy Cat Prepaid Credits UI (gc_CPC_POS_TransactionsTab) - with sidebar
 */
export default class Gacca_POS_PageRouter extends LightningElement {
    @track isLoyaltyCloudEnabled = false;
    @track isLoading = true;

    connectedCallback() {
        this.checkLoyaltyCloudToggle();
    }

    /**
     * Check if Loyalty Cloud is enabled for current user's country
     * Defaults to false (legacy) on error to ensure no disruption
     */
    checkLoyaltyCloudToggle() {
        isLoyaltyCloudEnabled()
            .then(result => {
                this.isLoyaltyCloudEnabled = result;
                this.isLoading = false;
                console.log('Loyalty Cloud Enabled:', result);
            })
            .catch(error => {
                console.error('Toggle check failed:', error);
                this.isLoyaltyCloudEnabled = false; // Default to legacy on error
                this.isLoading = false;
            });
    }

    /**
     * Dynamic CSS class for main content area
     * - Loyalty Cloud: Full width (12/12)
     * - Legacy: 9/12 width (leaves space for sidebar)
     */
    get mainContentClass() {
        return this.isLoyaltyCloudEnabled 
            ? 'slds-col slds-size_12-of-12' 
            : 'slds-col slds-size_12-of-12 slds-large-size_9-of-12';
    }
}