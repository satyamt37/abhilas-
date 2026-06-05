import { LightningElement, api, wire } from 'lwc';
import getTiles from '@salesforce/apex/GC_TileMenuController.getTiles';

export default class GC_TileMenu extends LightningElement {
    /**
     * Country code (optional, defaults to 'US' if not provided)
     */
    @api country = 'US';
    
    /**
     * Language code (optional, defaults to 'en' if not provided)
     */
    @api language = 'en';

    /**
     * Card section (optional, defaults to 'Section1' if not provided)
     */
    @api cardSection = 'Section1';

    tiles = [];
    error;

    @wire(getTiles, { 
        country: '$country', 
        language: '$language',
        cardSection: '$cardSection'
    })
    wiredTiles({ data, error }) {
        if (data) {
            this.tiles = data.map(tile => ({
                ...tile,
                hasImage: tile && tile.imageUrl && tile.imageUrl.trim().length > 0
            }));
            this.error = undefined;
        } else if (error) {
            this.tiles = [];
            this.error = error;
            // eslint-disable-next-line no-console
            console.error('Error loading GC tile menu tiles', error);
        }
    }

    get hasTiles() {
        return this.tiles && this.tiles.length > 0;
    }

    get tileCount() {
        return this.tiles ? this.tiles.length : 0;
    }
    get isSection2() {
        return this.cardSection === 'Section2';
    }

    get isSection1() {
        return this.cardSection === 'Section1';
    }

    get isSingleImageTileSection() {
        return this.tileCount === 1 && !this.isSection2;
    }

    get gridContainerClass() {
        const count = this.tileCount;
        let variant = 'tile-grid--3';

        if (count === 1) {
            variant = 'tile-grid--1';
        } else if (count === 2) {
            variant = 'tile-grid--2';
        } else if (count >= 4) {
            variant = 'tile-grid--4';
        }

        return `main-menu-container tile-grid slds-p-horizontal_x-small slds-p-bottom_x-small ${variant} ${this.isSection2 ? 'tile-grid--compact' : 'tile-grid--feature'} ${this.isSingleImageTileSection ? 'tile-grid--single-image' : ''}`;
    }

    get tileColumnClass() {
        return 'tile-column';
    }

    get tileCardClass() {
        return `slds-card tile-card ${this.isSection2 ? 'tile-card--compact' : 'tile-card--feature'} ${this.isSection1 ? 'tile-card--primary' : ''}`;
    }

    get tileImageContainerClass() {
        return `tile-image-container ${this.isSection2 ? 'tile-image-container--compact' : 'tile-image-container--feature'}`;
    }

    get tileBodyClass() {
        return `slds-card__body slds-card__body_inner slds-p-around_medium tile-body ${this.isSection2 ? 'tile-body--compact' : 'tile-body--feature'}`;
    }

    get tileTitleClass() {
        return this.isSection2 ? 'tile-title tile-title--compact' : 'tile-title tile-title--feature';
    }

    get tileDescriptionClass() {
        return `slds-text-body_small ${this.isSection2 ? 'tile-description tile-description--compact' : 'tile-description tile-description--feature'}`;
    }

    get tileActionClass() {
        return this.isSection2 ? 'tile-action tile-action--link' : 'tile-action tile-action--button';
    }

}