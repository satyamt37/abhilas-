import { LightningElement, api, wire, track } from 'lwc';
import getUserInfo from '@salesforce/apex/GC_CVA_Utilities.getUserInfo';
//labels
import GC_CVA_Accepted from '@salesforce/label/c.GC_CVA_Accepted';
import GC_CVA_Costs from '@salesforce/label/c.GC_CVA_Costs';
import GC_CVA_Select_Offer from '@salesforce/label/c.GC_CVA_Select_Offer';
import GC_CVA_Description from '@salesforce/label/c.GC_CVA_Description';
import GC_CVA_CVA from '@salesforce/label/c.GC_CVA_CVA';
import GC_CVA_Net from '@salesforce/label/c.GC_CVA_Net';
import GC_CVA_FilterDiscount from '@salesforce/label/c.GC_CVA_FilterDiscount';

export default class Gc_CVA_OffersTable extends LightningElement {
	_offers = [];
    sortBy = '';
    sortDirection = 'desc';
    @api isApiActive = false;
    @api offersReady = false;
    @track isInternalUser = false;

    labels = {
		GC_CVA_Accepted,
        GC_CVA_Costs,
        GC_CVA_Select_Offer,
        GC_CVA_Description,
        GC_CVA_CVA,
        GC_CVA_Net,
        GC_CVA_FilterDiscount
    }
    @wire(getUserInfo)
    wiredUserInfo({ error, data }) {
        if (data) {
            this.isInternalUser = data.isInternal;
            console.log('@@@internal'+this.isInternalUser);
        } else if (error) {
            console.error('Error fetching user info:', error);
        }
    }
    get isNotInternalUser(){
        return !this.isInternalUser;
    }
    
	@api
	get offers(){
		return this._offers;
	}
	set offers(value){
		this._offers = JSON.parse(JSON.stringify(value));
		// console.log(this._offers);
	}
    handleSort(event) {
        if(this.sortBy == event.target.value) {
            if(this.sortDirection == 'desc') {
                this.sortDirection = 'asc';
                event.target.iconName='utility:chevronup';
            } else {
                this.sortDirection = 'desc';
                event.target.iconName='utility:chevrondown';
            }
        } else {
            this.sortBy = event.target.value;
            this.sortDirection = 'desc';
        }

        // calling sortdata function to sort the data based on direction and selected field
        this.sortData(this.sortBy, this.sortDirection);
    }

    sortData(fieldname, direction) {
        // serialize the data before calling sort function
        let parseData = JSON.parse(JSON.stringify(this._offers));

        // Return the value stored in the field
        let keyValue = (a) => {
            return a[fieldname];
        };

        // cheking reverse direction 
        let isReverse = direction === 'asc' ? 1 : -1;

        // sorting data 
        parseData.sort((x, y) => {
            x = keyValue(x) ? keyValue(x) : ''; // handling null values
            y = keyValue(y) ? keyValue(y) : '';

            // sorting values based on direction
            return isReverse * ((x > y) - (y > x));
        });

        // set the sorted data to data table data
        this._offers = parseData;
    }

    handleCheckbox(event) {
        let parseData = JSON.parse(JSON.stringify(this._offers));
        let hasOffers = false;
        parseData.forEach((offer) => {
            if(offer.id && offer.id == event.target.name) {
                offer.selected = event.target.checked;
                if(offer.selected){
                    hasOffers = true;
                } else {
                    offer.accepted = false;
                }
            } else if(offer.refId && offer.refId == event.target.name) {
				offer.selected = event.target.checked;
				if(offer.selected){
					hasOffers = true;
				} else {
                    offer.accepted = false;
                }
			} else if(offer.priceId && offer.priceId == event.target.name) {
                offer.selected = event.target.checked;
                if(offer.selected){
                    hasOffers = true;
                } else {
                    offer.accepted = false;
                }
            }
        });
        this._offers = parseData;
        this.dispatchEvent(new CustomEvent('apply', {
            detail: {
                offers: parseData,
                hasOffers: hasOffers
            }
        }));
    }

    handleRadio(event) {
        let parseData = JSON.parse(JSON.stringify(this.offers));
        let hasOffers = false;
        parseData.forEach((offer) => {
            if(((offer.id && offer.id == event.target.name) || (offer.refId && offer.refId == event.target.name) || (offer.priceId && offer.priceId == event.target.name)) && offer.accepted) {
                offer.accepted = false;
                hasOffers = false;
                event.target.checked = false;
            } else if(offer.id && offer.id == event.target.name) {
                offer.accepted = true;
                offer.selected = true;
                hasOffers = true;
			} else if(offer.refId && offer.refId == event.target.name){
				offer.accepted = true;
                offer.selected = true;
				hasOffers = true;
            } else if(offer.priceId && offer.priceId == event.target.name){
                offer.accepted = true;
                offer.selected = true;
                hasOffers = true;
            } else {
                offer.accepted = false;
            }
        });
        this._offers = parseData;
        this.dispatchEvent(new CustomEvent('apply', {
            detail: {
                offers: parseData,
                hasOffers: hasOffers
            }
        }));
    }
}