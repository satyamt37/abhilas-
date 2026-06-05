import { LightningElement, wire } from 'lwc';
import getCards from '@salesforce/apex/GC_LoginPageCardController.getCards';
export default class Gc_LoginPageCardMenu extends LightningElement {
    menuCards = [];
    error;

    @wire(getCards)
    wiredTiles({ data, error }) {
        if (data) {
            this.menuCards = data;
            this.error = undefined;
        } else if (error) {
            this.tiles = [];
            this.error = error;
            // eslint-disable-next-line no-console
            console.error('Error loading LoginPage menu cards', error);
        }
    }

    get hasMenucards() {
        return this.menuCards && this.menuCards.length > 0;
    }

    get tileCount() {
        return this.menuCards ? this.menuCards.length : 0;
    }

    get cardsGridClass() {
        let variant = 'menu-cards-grid--4';

        if (this.tileCount <= 2) {
            variant = 'menu-cards-grid--2';
        } else if (this.tileCount === 3) {
            variant = 'menu-cards-grid--3';
        }

        return `menu-cards-grid ${variant}`;
    }
}