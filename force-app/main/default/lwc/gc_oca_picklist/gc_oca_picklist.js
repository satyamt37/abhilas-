import { LightningElement,api } from 'lwc';

export default class Gc_oca_picklist extends LightningElement {
 @api options;
 value;
 @api typename;
 @api context;
 @api placeholder;
 handleChange(event) {
        
        this.value = event.detail.value;
        //console.log(`~~~ ${this.value} ~~~ ${this.context} ~~~ ${this.typename}`)
        this.dispatchEvent(new CustomEvent('picklistchanged', { composed: true,bubbles: true,cancelable: true, detail: {
                data: { context: this.context, value: this.value, typeName: this.typename}
            }
        }));
    }
}