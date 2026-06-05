import { api } from 'lwc';
import LightningModal from 'lightning/modal';
import GC_CPC_BridgerRerunScreeningTitle from '@salesforce/label/c.GC_CPC_BridgerRerunScreeningTitle';
import GC_CPC_BridgerRerunScreeningButton from '@salesforce/label/c.GC_CPC_BridgerRerunScreeningButton';
import GC_CA_CancelBtn from '@salesforce/label/c.GC_CA_CancelBtn';

export default class Gc_CPC_OrderRerunScreeningModal extends LightningModal {
    @api content;
    GC_CPC_BridgerRerunScreeningTitleLbl = GC_CPC_BridgerRerunScreeningTitle;
    GC_CPC_BridgerRerunScreeningButtonLbl = GC_CPC_BridgerRerunScreeningButton;
    GC_CA_CancelBtnLbl = GC_CA_CancelBtn;

    handleRerunScreening(){
        this.close('rerunScreening');
    }
    handleCloseClick() {
        this.close('canceled');
    }
}