import { LightningElement, api, track} from 'lwc';

import GC_POS_Change_Location from "@salesforce/label/c.GC_POS_Change_Location";
import GC_POS_Select_Dealer from "@salesforce/label/c.GC_POS_Select_Dealer";
import GC_POS_SelectDealer from "@salesforce/label/c.GC_POS_SelectDealer";
import GC_POS_Filter_Locations from "@salesforce/label/c.GC_POS_Filter_Locations";
import GC_CA_Close from "@salesforce/label/c.GC_CA_Close";
import GC_CA_Cancel from "@salesforce/label/c.GC_CA_Cancel";
import GC_CVA_Save from "@salesforce/label/c.GC_CVA_Save";




export default class gc_CPC_DealerSelectionModal extends LightningElement {
  @api dealerList;
  @api selectedDealer;
  value;
  @track options;
  selectedValue;
  label = {
    GC_POS_Change_Location,
    GC_POS_Select_Dealer,
    GC_POS_SelectDealer,
    GC_POS_Filter_Locations,
    GC_CA_Close,
    GC_CA_Cancel,
    GC_CVA_Save
  }
  connectedCallback(){
      this.options = [...this.dealerList]; 
      this.selectedValue = this.selectedDealer;
      //console.log('test');
      //console.log(this.selectedValue);
      //console.log(this.dealerList);
      //console.log(this.options);
      this.options = this.makeSelectedValueAtTop(this.options);
  }

  filterOptions() {
      if(this.searchString && this.searchString.length > 0){
          let filterOption = this.dealerList.filter((item) =>{
               return item.upperCaseLabel.includes(this.searchString.toUpperCase());
          });
          return filterOption;
      }
      return this.dealerList;
  }
  makeSelectedValueAtTop(options){
    if(this.selectedValue){
        let selectedOption = options.filter((item) =>{
             return item.value == this.selectedValue;
        });
        //console.log(JSON.stringify(selectedOption));
        if(!selectedOption){
          //console.log('No option selected');
          return options;
        }
        let remainingOption = options.filter((item) =>{
          return item.value != this.selectedValue;
        });
        //console.log(JSON.stringify(remainingOption));
        let alloptions = selectedOption.concat(remainingOption);
        //console.log(alloptions)
        return alloptions;
      }
      return options;
  }
  handleKeyup(event){
      var value = event.target.value;
      if(this.timeout){
          clearTimeout(this.timeout);
      }
      //if we have text entered start searching records
      this.timeout = setTimeout( () => {
          this.searchString = value;
          this.options = this.makeSelectedValueAtTop(this.filterOptions());
      }, 500);
  }

  handleChange(event){
    this.selectedValue = event.detail.value;
    //console.log(this.selectedValue);
  }

  handleCancel(){
    //console.log('cancel');
    this.closeModal(false);
  }
  handelSave(){
    //console.log('save');
    this.closeModal(true);
  }
  closeModal(isSave){
    //this.isRentalModelOpen=false;
    let data;
    //console.log(isSave);
    if(isSave){
      data = {Id : this.selectedValue}
    }
    const selectedEvent = new CustomEvent("closemodelpopup", {detail:data});
    //console.log(selectedEvent);
    //console.log(data);
    this.dispatchEvent(selectedEvent);

  } 
    
}