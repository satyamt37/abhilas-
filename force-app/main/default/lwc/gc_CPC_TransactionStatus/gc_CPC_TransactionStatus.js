import { LightningElement,api } from 'lwc';

export default class Gc_CPC_TransactionStatus extends LightningElement {
    @api value;
    status;
    batchStatus;
    backgroundStyle = 'pill ';

    get styleClasses(){
        return this.backgroundStyle;
    }
    connectedCallback(){
        if(!this.value){
            return;
        }
        this.status = this.value.status;
        this.trxStatus = this.value.trxStatus; //US 50716 Added Translated Value of TrxStatus 
        //this.batchStatus = this.value; Kevin Removed
        this.batchStatus = this.value.batchStatus;
        if(this.status == 'Open Auth'){
            this.backgroundStyle += 'openAuth';
        } else if (this.status == 'Approved' && ( this.batchStatus == 'Pending Capture' || this.batchStatus == 'Capturing' )){
            this.backgroundStyle += 'approvedYellow';
        } else if (this.status == 'Approved'  && this.batchStatus == 'Captured'){
            this.backgroundStyle += 'approvedGreen';
        } else if (this.status == 'Expired Auth'){
            this.backgroundStyle += 'expiredAuth';
        } else if (this.status == 'Declined'){
            this.backgroundStyle += 'expiredAuth';
        } else if (this.status == 'Voided'){
            this.backgroundStyle += 'expiredAuth';
        } else if (this.status == 'Returned'){
            this.backgroundStyle += 'returned';
        }
    }
}