import { api, LightningElement} from 'lwc';

export default class Gc_CPC_CustomCellCheckbox extends LightningElement {
    @api labelValue;
    @api rowNumber;

    //36989 - Marked the properties as api to be able to accept openItem's isChecked and isDisabled values in form of typeAttributes from parent component for disabling and checking the checkbox.
    @api isChecked;
    @api isDisabled;

    handleCheck(event) {
        if(event.target.disabled){
            event.preventDefault();
        } else {
            const isChecked = event.target.checked;
            this.isChecked = isChecked;
            // console.log('[SB] handleCheck: ', isChecked);
            const evt = new CustomEvent('customcheck', {
                detail: {
                    isChecked: isChecked,
                    rowNumber: this.rowNumber,
                }
            });
            this.dispatchEvent(evt);
        }
    }
}