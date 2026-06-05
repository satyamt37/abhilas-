import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

export default class NameColumn extends NavigationMixin(LightningElement) {
    @api typeAttributes;

    handleLinkClick(event) {
        // Only handle click if user has access
        if (!this.typeAttributes.hasAccess) {
            return;
        }

        event.preventDefault();
        
        const recordId = this.typeAttributes.recordLink.replace('/', '');
        
        // Check if we're in a console app using the global sforce object
        this.checkConsoleAndNavigate(recordId);
    }

    checkConsoleAndNavigate(recordId) {
        // Check if we're in a console app using the traditional method
        if (typeof sforce !== 'undefined' && sforce.console && sforce.console.isInConsole) {
            sforce.console.isInConsole((result) => {
                if (result) {
                    // We're in a console app - open in subtab
                    this.openInSubtab(recordId);
                } else {
                    // Not in console - use normal navigation
                    this.openNormally(recordId);
                }
            });
        } else {
            // Console API not available - assume non-console and use normal navigation
            this.openNormally(recordId);
        }
    }

    openInSubtab(recordId) {
        if (typeof sforce !== 'undefined' && sforce.console && sforce.console.openSubtab) {
            sforce.console.openSubtab({
                recordId: recordId,
                focus: true
            }, null, (result) => {
                if (!result.success) {
                    console.error('Error opening subtab:', result.error);
                    // Fallback to normal navigation if subtab fails
                    this.openNormally(recordId);
                }
            });
        } else {
            // Fallback to normal navigation if console API not available
            this.openNormally(recordId);
        }
    }

    openNormally(recordId) {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: recordId,
                actionName: 'view'
            }
        });
    }
}