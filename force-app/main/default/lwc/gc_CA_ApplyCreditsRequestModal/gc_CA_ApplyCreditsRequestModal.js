import { api } from 'lwc';
import LightningModal from 'lightning/modal';
import GC_CA_CancelBtn from '@salesforce/label/c.GC_CA_CancelBtn';
import GC_CA_SubmitBtn from '@salesforce/label/c.GC_CA_Submit';
import GC_CA_CloseBtn from '@salesforce/label/c.GC_CA_Close';
import confirmModal from './confirmModalTemplate.html';
import successModal from './successfulModalTemplate.html';


export default class Gc_CA_ApplyCreditsRequestModal extends LightningModal {
    @api configs;
    GC_CA_CancelBtnLbl = GC_CA_CancelBtn;
    GC_CA_SubmitBtnLbl = GC_CA_SubmitBtn;
    GC_CA_CloseBtnLbl = GC_CA_CloseBtn;

    render() {
        return this.configs.screen == 'Confirm' ? confirmModal : successModal;
    }
    handleSubmit(){
        this.close('Confirmed');
    }
    handleCloseClick() {
        this.close('Cancelled');
    }
}