import { api, LightningElement} from 'lwc';

export default class Gc_CPC_CustomClickable extends LightningElement {
    @api value;

    handleClick() {
        const event = new CustomEvent('customclick', { detail: this.value });
        this.dispatchEvent(event);
    }
}