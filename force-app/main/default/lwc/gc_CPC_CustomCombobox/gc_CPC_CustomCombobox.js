import { LightningElement, track, api } from 'lwc';
import GC_CPC_Order_Reporting_Aux_Title from '@salesforce/label/c.GC_CPC_Order_Reporting_Aux_Title';
import POS_All from "@salesforce/label/c.CPC_POS_All";

export default class Gc_CPC_CustomCombobox extends LightningElement {


  @api selected = false;
  @api label;
  @api value;
  @api comboboxoptions;
  @api idpreselectedprogram;
  @api inputWasSelected = false;
  // Customatizatiuon properties
  @api showadditionalinfo;
  @api labelinput;

  @track selectedOptions = [];
  @track showdropdown;
  @track selectedMessage;
  @track customComboboxOptions = [];
  /* START: Added for 32616 */
  @api isDisabled = false;
  /* START: Added for 32616 */

  @api comboBoxName; // Clay Phillips
  labels = {
    POS_All
  }
  @api connectedCallback() {
    this.selectedMessage = this.labelinput;
    // console.log('[#] customComboboxOptions >>> ' + JSON.stringify(this.customComboboxOptions));
    if (this.showadditionalinfo && this.comboboxoptions !== null && this.comboboxoptions !== undefined) {
      //this.comboboxoptions = this.comboboxoptions;
      this.comboboxoptions.forEach(option => {
          let isChecked = option.checked == true ? true : false;
          this.customComboboxOptions.push(JSON.parse(JSON.stringify({id: option.id, label: option.label, addInfo: option.addInfo, checked: isChecked})));
      });
    } else {
      this.comboboxoptions.forEach(option => {
          let isChecked = option.checked == true ? true : false;
          this.customComboboxOptions.push(JSON.parse(JSON.stringify({id: option.id, label: option.label, checked: isChecked})));
      });
    }
    if(this.idpreselectedprogram) {
      this.handleSelect();
    }
  }

    handleSelect(event) { // Clay Phillips
    var selectedOptionId = '';
    if(this.idpreselectedprogram && event === undefined) {
      selectedOptionId = this.idpreselectedprogram;
    }else {
      selectedOptionId = event.currentTarget.dataset.id;
    }

    let selectedOption;
    // grab selection option object and update it to true/false depending on selection
    for (const option of this.customComboboxOptions) {
      if (option.id === selectedOptionId) {
        if(option.checked){
          option.checked = false;
        } else{
          option.checked = true;
        }
        selectedOption = {...option};
        break;
      }
    }

    // set all options to true/false if All is selected/deselected
    if(selectedOption.id === this.labels.POS_All){
      this.updateAllOptions(selectedOption.checked);
    } else if(selectedOption.id !== this.labels.POS_All && !selectedOption.checked){ // deselect All option if another option is unchecked
      let option = {...this.customComboboxOptions.find((optionObj) => optionObj.id === this.labels.POS_All)};
      if(option.checked){
        option.checked = false;
        this.customComboboxOptions.splice(0, 1, option);
      }
    } else if(selectedOption.id !== this.labels.POS_All && selectedOption.checked){ // Select All option if all options are checked
      let allOptionsChosen = true;
      for (let i = 0; i < this.customComboboxOptions.length; i++) { 
        let option = {...this.customComboboxOptions[i]};
        if (option.id !== this.labels.POS_All && option.id !== selectedOption.id) {
          if(!option.checked){
            allOptionsChosen = false;
            break;
          }
        }
      }
      if(allOptionsChosen){
        let option = {...this.customComboboxOptions.find((optionObj) => optionObj.id === this.labels.POS_All)};
        if(option && option.id){
          option.checked = true;
          this.customComboboxOptions.splice(0, 1, option);
        }
      }
    }

    this.updateSelectedOptions(selectedOption);

    // console.log('selectedOptions', JSON.stringify(this.selectedOptions));

    const getselectedvalues = new CustomEvent('getselectedvalues',{
      detail: this.selectedOptions
    });
    this.dispatchEvent(getselectedvalues);
    this.getSelectedOptions();
  }

  // Sets all options to true or false
  updateAllOptions(trueOrFalse){ // Clay Phillips
    let updatedArray = [];
    this.customComboboxOptions.forEach((option) => {
      let updatedOption = {...option};
      updatedOption.checked = trueOrFalse;
      updatedArray.push(updatedOption);
    });
    this.customComboboxOptions = [...updatedArray];
  }

  // Sets selected options
  updateSelectedOptions(selectedOption){ // Clay Phillips
    if(selectedOption.id === this.labels.POS_All && !selectedOption.checked){
      this.selectedOptions = [];
    } else if(selectedOption.id === this.labels.POS_All && selectedOption.checked){
      let selectedOptions = [];
      this.customComboboxOptions.forEach((option) => {
        if(option.id !== this.labels.POS_All){
          selectedOptions.push(option.id);
        }
      });
      this.selectedOptions = [...selectedOptions];
    } else if(selectedOption.id !== this.labels.POS_All && selectedOption.checked){
        this.selectedOptions.push(selectedOption.id);
    } else{
      this.selectedOptions = this.selectedOptions.filter(id => id !== selectedOption.id);
    }
  }

  handleleave() {

    let sddcheck = this.showdropdown;

    if (sddcheck) {
      this.showdropdown = false;
    }
  }

  handleShowdropdown() {
    let sdd = this.showdropdown;
    if (sdd) {
      this.showdropdown = false;
    } else {
      this.showdropdown = true;
    }
    
    this.inputWasSelected = true;
    const inputwasselected = new CustomEvent('inputwasselected',{
      detail: this.inputWasSelected
    });
    this.dispatchEvent(inputwasselected);
  }

  getSelectedOptions(){
    var selectedMessage = this.labelinput + ' (' + this.selectedOptions.length + ' ' + GC_CPC_Order_Reporting_Aux_Title + ')';
    this.selectedMessage = (this.selectedOptions.length > 0) ? selectedMessage : this.labelinput;
  }

  @api resetCustomCombobox() {
    this.showdropdown = false;
    this.selectedOptions = [];
    this.idpreselectedprogram = '';
    this.selectedMessage = this.labelinput;
    for (const option of this.customComboboxOptions) {
      if (option.checked) {
        option.checked = false;
      }
    }
  }
  
  @api hideResults() {
    this.showdropdown = false;
  }

  /* START: Added for 32616 */

  /* This is to handle disable fields on quick filter selection */
  @api handleDisableFields(){
    this.isDisabled = false;
  }

  /* This is to set filter values for 'Custom Combobox' */
  @api setCustomCombobox() {
    this.showdropdown = false;
    this.selectedOptions = [];
    this.idpreselectedprogram = '';
    this.selectedMessage = this.labelinput;
    
    for (const option of this.customComboboxOptions) {
      if (!option.checked) {
        option.checked = true;
      }
      if(option.id !== this.labels.POS_All){
        this.selectedOptions.push(option.id);
      }
    }
  }

  @api reCountChild(){
    // console.log('[#] customComboboxOptions 2 >>> ' + JSON.stringify(this.customComboboxOptions));
    this.reCount(this.customComboboxOptions);
    
  }

  /* This is to handle slected count for 'Custom Combobox' */
  @api reCount(selectedDetails){
    this.selectedOptions = [];
    for (const option of selectedDetails) {
        if (option.checked == true) {
          if(option.id !== this.labels.POS_All){
            this.selectedOptions.push(option.id);
          }
        }
    }
    // console.log('[#] size selectedOptions >>> ' + this.selectedOptions);
    this.getSelectedOptions();
  }
  /* END: Added for 32616 */

}