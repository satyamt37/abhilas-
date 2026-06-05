import { LightningElement, api } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';
import GC_CVA_CSS from '@salesforce/resourceUrl/GC_CVA_CSS';

export default class Gc_CVA_PopupBlocked extends LightningElement {
	@api showPopupBlocked = false;
	@api bodyText;
	@api linkHref;
	@api linkText;

	connectedCallback() {
        loadStyle(this, GC_CVA_CSS + '/gcCvaPopupBlocked.css');
	}

	hidePopupBlocked(){
		this.showPopupBlocked = false;
		const hideModal = new CustomEvent("hide", {
			detail: {}
		});
		this.dispatchEvent(hideModal);
	}
}