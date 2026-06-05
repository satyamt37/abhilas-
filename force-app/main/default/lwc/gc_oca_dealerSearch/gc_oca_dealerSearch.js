import { LightningElement, track, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import searchDealers from '@salesforce/apex/GC_OCA_DealerSearchController.searchDealer';
import GC_OCA_Dealer_Salesperson_s_Name from '@salesforce/label/c.GC_OCA_Dealer_Salesperson_s_Name';
import GC_OCA_Dealer_Customer_Number from '@salesforce/label/c.GC_OCA_Dealer_Customer_Number';
import GC_OCA_Dealer_Info from '@salesforce/label/c.GC_OCA_Dealer_Info';
import requiredFieldMissing from "@salesforce/label/c.GC_OCA_Required_Field_Error_Message";
//import pilotprogramdealererror from "@salesforce/label/c.GC_OCA_pilotprogramdealererror";
import GC_OCA_Dealer_Branch_Loc from '@salesforce/label/c.GC_OCA_Dealer_Branch_Loc';
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";

export default class Gc_oca_dealerSearch extends LightningElement {
    @api searchTerm = '';
    @track dealerSuggestions = [];
    @track showSuggestions = false;
    @track dealerId;
    @track isSelected = false;
    @track selectedDealerId;
    @track selectedDealerName;
    @api dealerId;
    @api fieldlabel;
    @api dealer_variant = 'label-hidden';
    @api dealer_placeholder;
    @api dealer_required = false;
    selectedDealer = null;

    label = { 
        GC_OCA_Dealer_Salesperson_s_Name,
        GC_OCA_Dealer_Customer_Number,
        GC_OCA_Dealer_Branch_Loc
    };

    renderedCallback(){
        if(this.searchTerm){
            //this.template.querySelector('.margin_top_custom').classList.add('margin_top_custom_with_value'); US 60774 commented align the search button with dealer name box.
        }
   }
    handleSelectionChange(event) {
        const selectedDealerId = event.currentTarget.value;
        this.isSelected = selectedDealerId === this.selectedDealerId;
    }
    
    handleInputChange(event) {
        this.searchTerm = event.target.value;
        this.dealerId = event.target.value;
        event.value = this.searchTerm ;

        this.template.querySelector('.margin_top_custom').classList.remove('margin_top_custom_without_value');
        this.template.querySelector('.margin_top_custom').classList.add('margin_top_custom_with_value');

        if(this.searchTerm !=''||this.searchTerm !=null||this.searchTerm != undefined){
           // console.log('Dealer LWC Search Value' + this.searchTerm);
            if(event.target.value.length == 0){
                this.dealer_variant = 'label-hidden';
                //console.log('Dealer LWC dealer_variant if 1 ' + this.dealer_variant);
                this.template.querySelector('.margin_top_custom').classList.remove('margin_top_custom_with_value');
                this.template.querySelector('.margin_top_custom').classList.add('margin_top_custom_without_value');
            }
            else{
                this.dealer_variant = '';

            }
            //console.log('Dealer LWC dealer_variant' + this.dealer_variant);
        }else{
            this.dealer_variant = 'label-hidden';
            //console.log('Dealer LWC dealer_variant else' + this.dealer_variant);
            let searchCmp = this.template.querySelector(".check_Dealer_valid");
					if(searchCmp){
						searchCmp.setCustomValidity('Not Valid');
						searchCmp.reportValidity();
					}
            
        }
        
    }

    fetchSuggestions() {
    // Create and encode the dealer search data
    const dealerSearchData = {
        searchTerm: this.searchTerm
    };
    this.encodedSearchTerm = btoa(JSON.stringify(dealerSearchData));
    
    // Encrypt the encoded token
    getsignedEncryption({
        token: this.encodedSearchTerm
    })
    .then((result) => {
        this.encryptedSearchTerm = result; // Store the encrypted token
        searchDealers({ token: this.encryptedSearchTerm })
        .then(result => {
            //console.log('Search Result:', result);
            let resultTemp = JSON.parse(result);
            let dealerResult = resultTemp.dealers;
            //console.log('Search Result dealerResult:', dealerResult);
            if(dealerResult && dealerResult.length === 0){
                const event = new ShowToastEvent({
                    variant: 'error',
                    title: 'Dealer Search',
                    message: 'Dealer Not Found',
                });
                this.dispatchEvent(event); 
            }
 
            this.updateSuggestions(dealerResult);
        })
        .catch(error => {
            //console.error('Error occurred:', error);
        });
    })
    .catch((error) => {
        //console.error('Error occurred:', error);
    });
}


    updateSuggestions(dealers) {
        this.dealerSuggestions = dealers;
        //console.log('Search Result updateSuggestions dealers:', dealers);
        this.showSuggestions = true;
        //console.log('Search Result dealerSuggestions:', this.dealerSuggestions);
    }

    clearSuggestions() {
        this.dealerSuggestions = [];
        this.showSuggestions = true;      
    }
   
    selectSuggestion(event) {
        const selectedDealerName = event.currentTarget.dataset.dealername;
        const selectedDealerId = event.currentTarget.dataset.dealerid;

        console.log('Selected dealer name:', selectedDealerName);
        console.log('Selected dealer ID:', selectedDealerId);        
        this.searchTerm = event.currentTarget.dataset.dealername;

        const dealerById = this.dealerSuggestions.find(dealer => dealer.id === selectedDealerId);
        const dealerByName = this.dealerSuggestions.find(dealer => dealer.dealerName === selectedDealerName);

        // this.selectedDealer = this.dealerSuggestions.find(dealer => dealer.dealerName === selectedDealerName);
        this.selectedDealer = dealerById;
        console.log('Final selected dealer:', JSON.stringify(this.selectedDealer));
        
        this.isSelected = true;
        
        this.clearSuggestions();
            /*  if(event.currentTarget.classList.length > 0){
                  event.currentTarget.classList.remove('highlight');
              }
              else{
                  event.currentTarget.classList.add('highlight');
              } */
      
             //console.log('event.currentTarget.classList:', event.currentTarget.classList);
                  // Fire custom event to pass Dealer selected value to the parent component Business Information
        const dealerSelectionEvent = new CustomEvent('dealerselected', {
            detail: { selectedDealer: this.selectedDealer }
        });
      
        this.dispatchEvent(dealerSelectionEvent);
    }

    handleSearch() {
       // console.log('Searching for:', this.searchTerm);
        this.showSuggestions = true;
        this.fetchSuggestions();

    }

    highlightSuggestion(event) {
        event.currentTarget.classList.add('highlight');
    }

    removeHighlight(event) {
        event.currentTarget.classList.remove('highlight');
    }

    checkValidity(event) {

        var inputVal = event.target.value;
        var inputName = event.target.name;

        var searchCmp = this.template.querySelector(".check_Dealer_valid");
        if (searchCmp) {
           // console.log('check validatity dealer LWC--2'+ searchCmp);

            if(typeof inputVal == undefined ||typeof inputVal == '' ||typeof inputVal == null ){
            searchCmp.setCustomValidity(requiredFieldMissing);
            searchCmp.reportValidity();
        }
    }
    }

    //Updated by AK - US:56612
    @api
    reportValidity() {
        let isValid = true;
    
        // Validate all inputs in the template
        const allInputs = this.template.querySelectorAll('lightning-input');
        allInputs.forEach((input) => {
            const inputValid = input.reportValidity();
            if (!inputValid) {
                isValid = false; // Set to false if any input is invalid
            }
        });
    
        return isValid;
    }
    
}