import { LightningElement, track, wire, api } from 'lwc';
import getPopularActions from '@salesforce/apex/GC_PopularActionsController.getPopularActions';
import GC_PopularActions  from '@salesforce/label/c.GC_PopularActions';
export default class Gc_PopularActions extends LightningElement {

   /**
     * Country code (optional, defaults to 'US' if not provided)
     */
    @api country = 'US';
    
    /**
     * Language code (optional, defaults to 'en' if not provided)
     */
    @api language = 'en';
    @track allRecords = [];
    label = {
        GC_PopularActions,
    }

   get hasCards() {
        return this.allRecords && this.allRecords.length > 0;
    }
    get cardCount() {
        return this.allRecords ? this.allRecords.length : 0;
    }
    @wire(getPopularActions, { 
        country: '$country', 
        language: '$language'
    }) 
    wiredPopularActions({ data, error }) {
            if (data) {
                this.allRecords = data.map(card => ({
                ...card,
                hasImage: card && card.iconUrl && card.iconUrl.trim().length > 0
                }));
                this.error = undefined;
            } else if (error) {
                this.allRecords = [];
                this.error = error;
                // eslint-disable-next-line no-console
                console.error('Error loading Popular Actions', error);
            }
        }

    get gridContainerClass() {
        let variant = 'actions-grid--desktop';

        if (this.cardCount <= 2) {
            variant = 'actions-grid--compact';
        }

        return `actions-grid ${variant}`;
    }
}