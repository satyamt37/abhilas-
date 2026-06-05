import { LightningElement, track } from 'lwc';
import rerunScreeningModal from "c/gc_CPC_OrderRerunScreeningModal";
import rerunScreeningAllOrders from '@salesforce/apex/gc_CPC_OrderBridgerCallController.rerunScreening';
import GC_CPC_BridgerRerunScreeningBody from '@salesforce/label/c.GC_CPC_BridgerRerunScreeningBody';
import GC_CPC_BridgerRerunScreeningTitle from '@salesforce/label/c.GC_CPC_BridgerRerunScreeningTitle';
import GC_CPC_BridgerRerunScreeningSuccessMessage from '@salesforce/label/c.GC_CPC_BridgerRerunScreeningSuccessMessage';
import GC_CPC_BridgerRerunScreeningErrorMessage from '@salesforce/label/c.GC_CPC_BridgerRerunScreeningErrorMessage';


export default class Gc_CPC_OrderRerunScreening extends LightningElement {
    @track trackSpinner = false;
    @track showSuccessToast = false;
    @track showErrorToast = false;
    GC_CPC_BridgerRerunScreeningSuccessMessageLbl = GC_CPC_BridgerRerunScreeningSuccessMessage;
    GC_CPC_BridgerRerunScreeningErrorMessageLbl = GC_CPC_BridgerRerunScreeningErrorMessage;

    connectedCallback() {
        this.trackSpinner = true;
        rerunScreeningModal.open({
            // maps to `@api content`
            content: GC_CPC_BridgerRerunScreeningBody,
            size: 'small',
            label: GC_CPC_BridgerRerunScreeningTitle,
        }).then((modalResult) => {
            this.trackSpinner = false;
            switch (modalResult) {
                case 'rerunScreening':
                    this.handleRerunScreening();
                    break;
                default:
                    //return to list view when cancel/close button is clicked.
                    this.navigateToListView();
            }
        });
    }
    navigateToListView() {
        window.history.back();
    }

    handleRerunScreening() {
        this.trackSpinner = true;
        rerunScreeningAllOrders().then(() => {
            this.trackSpinner = false;
            this.showSuccessToast = true;
            this.showErrorToast = false;
            setTimeout(() => {
                this.navigateToListView();
            }, 2000);
        })
        .catch(error => {
            this.trackSpinner = false;
            this.showErrorToast = true;
            this.showSuccessToast = false;
            setTimeout(() => {
                this.navigateToListView();
            }, 2000);
        });
    }
}