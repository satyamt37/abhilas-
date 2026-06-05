import { LightningElement } from 'lwc';

export default class Gc_INS_Home extends LightningElement {
    isscrolled = false;
    
    renderedCallback() {
		if(!this.isscrolled) {
			this.isscrolled = true;
			window.scroll(0,0); //scroll to top of page when rendered
		};
	}
}