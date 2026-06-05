import LightningDatatable from 'lightning/datatable';
import customCheckbox from './gc_CPC_CustomCheckboxType.html';
import customClickable from './gc_CPC_CustomClickableType.html';
import customSearchResult from './gc_CPC_CustomSearchResult.html';
import customTransactionStatus from './gc_CPC_CustomTransactionStatus.html';

export default class Gc_CPC_CustomDataTypes extends LightningDatatable {
    static customTypes = {
        customSearchResultType: {
            template: customSearchResult,
            standardCellLayout: true,
            typeAttributes: [
                'handleClick',
                'searchResult',
                'displayVariant'
            ]
        },
        customClickableType: {
            template: customClickable,
            standardCellLayout: true,
            typeAttributes: [
                'handleClick',
                'value'
            ]
        },
        customCheckboxType: {
            template: customCheckbox,
            standardCellLayout: true,
            typeAttributes: [
                'handleCheck',
                'classValue',
                'labelValue',
                'rowNumber',
                //36989 - Added new typeAttributes to be able to accept openItem's isChecked and isDisabled values from parent component for disabling and checking the checkbox.
                'isChecked',
                'isDisabled'
            ]
        },
        customTransactionStatus: {
            template: customTransactionStatus,
            standardCellLayout: true
        }
        // Other Custom Types
    };
   /* connectedCallback() {
        //code

        console.log('typeAttributestypeAttributes>>',this.typeAttributes);

    }*/
}