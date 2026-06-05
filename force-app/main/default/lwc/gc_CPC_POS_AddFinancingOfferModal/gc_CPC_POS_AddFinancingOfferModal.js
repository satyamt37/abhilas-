import { LightningElement, track,api } from 'lwc';
import getFinancingOffer from '@salesforce/apex/GC_CPC_POS_AuthInputController.getFinancingOffer';
import POS_AddFinancingOffer from "@salesforce/label/c.GC_POS_AddFinancingOffer";
import POS_TransactionQualifies from "@salesforce/label/c.GC_POS_TransactionQualifies";
import POS_SelectOffer from "@salesforce/label/c.GC_POS_SelectOffer";
import POS_TransactionNotQualifies from "@salesforce/label/c.GC_POS_TransactionNotQualifies";
import POS_Cancel from "@salesforce/label/c.GC_POS_Cancel";
import POS_Save from "@salesforce/label/c.GC_POS_Save";
import GC_POS_Filter_Offers from "@salesforce/label/c.GC_POS_Filter_Offers";
import GC_POS_Filter_Offer_Names from "@salesforce/label/c.GC_POS_Filter_Offer_Names";
import GC_CA_Close from "@salesforce/label/c.GC_CA_Close";

export default class Gc_CPC_POS_AddFinancingOfferModal extends LightningElement {
    @track isOfferAvailable = false;
    @track isSaveVisible = false;
    @track financingOfferOptions = [];
    @track offerValue = '';
    @track offerLabel = '';
    @track noSpecialOffers = '';
    /* START: Added for 44843 */
    @api txnamount;
    @api invoicetypeval;
    @api selecteddealer;
    @track isSpinner = true;
    /* END: Added for 44843 */

    labels = {
        POS_AddFinancingOffer,
        POS_TransactionQualifies,
        POS_SelectOffer,
        POS_TransactionNotQualifies,
        POS_Cancel,
        POS_Save,
        GC_POS_Filter_Offers,
        GC_CA_Close,
        GC_POS_Filter_Offer_Names
    }

    @track options = [];
    searchString = '';
    timeout;

    noSpecialOffersLabel = this.labels.POS_TransactionNotQualifies;

    connectedCallback(){
        this.getFinancingOffers();
        // console.log('from parent values '+this.invoicetypeval+' tx amnt '+this.txnamount);
        // console.log('selected dealer '+this.selecteddealer);
    };

    /* This is in use to dispath event to parent to handle close modal on click of close button */
    closeFinancingOfferModal(){
        this.dispatchEvent(new CustomEvent('financingoffermodal', {
            detail: {
                message: false
            }
        }));
    }

    /* This in in use to call apex to get Financing Offer records from TA_MerchandiseProgram__c */
    getFinancingOffers(){
         /*  Added for us- 44843 */
        this.isSpinner=true;
        getFinancingOffer({
            tenderamount: this.txnamount,
            invoicetype: this.invoicetypeval,
            posaccessid: this.selecteddealer
        }).then((result) => {
            // console.log('[#] Financing Offer >>> ' + JSON.stringify(result));
            if(result != null){
                this.isOfferAvailable = true;
                for(let i = 0; i < result.length; i++){
                    this.financingOfferOptions.push({label:result[i].Name, value:result[i].Id});
                }
                this.options = [...this.financingOfferOptions];
            }else{
                this.isOfferAvailable = false;
                this.noSpecialOffers = this.labels.POS_TransactionNotQualifies;
            }
            this.isSpinner=false;
            // console.log('[#] financingOfferOptions >>> ' + JSON.stringify(this.financingOfferOptions));
        }).catch((error) => {
           // console.log("Error in getFinancingOffer: ", error);
        });
    }

    handleKeyup(event){
        var value = event.target.value;
        if(this.timeout){
            clearTimeout(this.timeout);
        }
        this.timeout = setTimeout(() => {
            this.searchString = value;
            this.options = this.makeSelectedValueAtTop(this.filterOptions());
        }, 500);
    }

    filterOptions(){
        if(this.searchString && this.searchString.length > 0){
            return this.financingOfferOptions.filter((item) => {
                return item.label.toUpperCase().includes(this.searchString.toUpperCase());
            });
        }
        return this.financingOfferOptions;
    }

    makeSelectedValueAtTop(opts){
        if(this.offerValue){
            let selected = opts.filter((item) => item.value === this.offerValue);
            let remaining = opts.filter((item) => item.value !== this.offerValue);
            return selected.concat(remaining);
        }
        return opts;
    }

    /* This is in use to handle the selection of Financing Offer */
    handleSelectedOffer(event){
        this.offerValue = event.detail.value;
        for(let i = 0; i < this.financingOfferOptions.length; i++){
            if(this.offerValue == this.financingOfferOptions[i].value){
                this.offerLabel = this.financingOfferOptions[i].label;
            }
        }
        // console.log('[#] offerLabel >>> ' + this.offerLabel);
        // console.log('[#] offerValue >>> ' + this.offerValue);
        if(this.offerValue != ''){
            this.isSaveVisible = true;
        }
    }

    /* This is in use to pass selected Financing Offer to specific card */
    handleSaveOffer(){
        this.dispatchEvent(new CustomEvent('selectedfinancingoffermodal', {
            detail: {
                offer: this.offerLabel,
                offerId: this.offerValue,
                offerSelected: true
            }
        }));

        this.closeFinancingOfferModal();
    }
}