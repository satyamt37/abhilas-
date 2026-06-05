import { LightningElement, api} from 'lwc';

export default class Gc_HtmlSelect extends LightningElement {
    @api sldsIconUrl;
    @api selectOptions;
    //54145 removed as default selection is dynamically handled in datatable generic js
    //@api defaultValue;

    //Set the two values below to true if you need to handle the event in a component higher than the component that contains it
    @api bubbles = false; 
    @api composed = false;
    
    updateSelectOption(event) {
        // console.log('select value:' + event.target.value);
        const selectedValue = event.target.value;

        const selectEvent = new CustomEvent('htmlselect', {
            detail: selectedValue,
            bubbles: this.bubbles,
            composed: this.composed
        });
        this.dispatchEvent(selectEvent);
    }
}