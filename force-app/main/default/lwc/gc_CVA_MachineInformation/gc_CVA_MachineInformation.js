import { LightningElement, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { loadStyle } from "lightning/platformResourceLoader";
import getAsset from "@salesforce/apex/Gc_CVA_MachineInformationController.getAsset";
import createCaseForAddressChangeRequest from "@salesforce/apex/GC_CVA_ContractDetailsController.createCaseForAddressChangeRequest";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import gC_Cva_Css from "@salesforce/resourceUrl/GC_CVA_CSS";


import GC_PreventativeMaint from "@salesforce/label/c.GC_CVA_Preventative_Maint";
import CVA_Label from "@salesforce/label/c.GC_CVA_Customer_Value_Agreement";
import ShipToAdress from "@salesforce/label/c.GC_CVA_ShipToAddress";
import MachineLocation from "@salesforce/label/c.GC_CVA_MachineLocation";
import change_address from "@salesforce/label/c.GC_CVA_Change_Address";
import current_address from "@salesforce/label/c.GC_CVA_Current_Address";
import address_line_1 from "@salesforce/label/c.GC_CVA_Address_Line_1";
import address_line_2 from "@salesforce/label/c.GC_CVA_Address_Line_2_optional";
import change_address_request from "@salesforce/label/c.GC_CVA_Change_Address_Request";
import city from "@salesforce/label/c.GC_CVA_City";
import state from "@salesforce/label/c.GC_CVA_State";
import postal_code from "@salesforce/label/c.GC_CVA_Zip_Postal_Code";
import submit from "@salesforce/label/c.GC_CVA_Submit";
import cancel from "@salesforce/label/c.GC_CVA_Cancel";
import AddressChangeSuccess  from "@salesforce/label/c.GC_CVA_Address_Change_Submitted";
import AddressChangeError  from "@salesforce/label/c.GC_CVA_Address_Change_Error";
import RelevantNotesLabel from "@salesforce/label/c.GC_CVA_Relevant_Notes";

import MachineInfoHeadding from '@salesforce/label/c.GC_CVA_MachineInformation_Headding';
import cva_Model from "@salesforce/label/c.GC_CVA_Model";
import cva_SerialNumber from "@salesforce/label/c.GC_CVA_Serial_Number";
import cva_Status from "@salesforce/label/c.GC_CVA_Status_Label";

export default class Gc_CVA_MachineInformation extends LightningElement {
    MachineInfoHeadding = MachineInfoHeadding;
    @track recordId;
    @track assestData;
    @track accMapMarker = [];
    @track assestMapMarker = [];
    isActive = false;
   
    
    // Modal and change address info related variables
    showChangeContactInfoModal = false;
    isLoading = false;
    requiredFieldsMissing = true;
    contractId;
    

    headerlables = {
        GC_PreventativeMaint,
        CVA_Label,
        ShipToAdress,
        MachineLocation
    }   

    labels = {
        change_address,
        current_address,
        address_line_1,
        address_line_2,
        city,
        state,
        postal_code,
        submit,
        cancel,
        change_address_request,
        cva_Model,
        cva_SerialNumber,
        cva_Status,
        AddressChangeSuccess,
        AddressChangeError,
        RelevantNotesLabel
    }


    @wire(CurrentPageReference)
    WiredgetStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.state.Id;
        }
    }

    @wire(getAsset,{ recordId: '$recordId'})
    wiredgetAsset({error,data}){
        if(data) {
            this.assestData = data;
            if(data[0].contractId != null){
                this.contractId = data[0].contractId;
            }

            if(data[0].status == 'ACTIVE'){
                this.isActive = true;
            }
            this.accMapMarker = [...this.accMapMarker,
                {
                    location: {
                        City: data[0].shipCity,
                        Country: data[0].shipCou,
                        PostalCode: data[0].shipZip,
                        State: data[0].shipState,
                        Street: data[0].shipAdd1
                    },
                    title: data[0].shipAdd1,
                }
            ];
            this.assestMapMarker = [...this.assestMapMarker,
                {
                    location: {
                        City: data[0].assestCity,
                        Country: data[0].assestCou,
                        PostalCode: data[0].assestZip,
                        State: data[0].assestState,
                        Street: data[0].assestAdd1
                    },
                    title: data[0].assestAdd1,
                }
            ];
        }
        if(error) {
            //console.log('error--->',error);
        }
    }

	connectedCallback() {
        loadStyle(this, gC_Cva_Css + "/GC_CVA_Accordion.css");
	}

    inputsAreValid() {
        let isValid = true;
        
        let inputFields = this.template.querySelectorAll('.inputfield');
        inputFields.forEach(inputField => {
            if(!inputField.checkValidity()) {
                inputField.reportValidity();
                isValid = false;
            }
        });
        if(isValid){
            this.requiredFieldsMissing = false;
        } else {
            this.requiredFieldsMissing = true;
        }

        return isValid;
    }

    validatePostalCode(event){
		/* TODO :: expand this functionality to accept/validate international values using custom metadata */
		let validUS = new RegExp("^[0-9]{5}(-[0-9]{4})?$");
		let value = event.target.value;
		let isValid = true;
		if(value!=""){
			isValid = validUS.test(value);
		}
		if(isValid){
			event.target.setCustomValidity(''); // clear errors
		} else {
			event.target.setCustomValidity('Please enter a valid postal code.');
		}
		event.target.reportValidity();
	}

    getCurrentShipToAddressInfo() {
        if(this.assestData.length > 0) {        
            let shipToAddress = this.assestData[0];
            let address = '';
            address += shipToAddress.shipAdd1 + ', \n';
            if(String(shipToAddress.shipAdd2) != "undefined"){
                address += shipToAddress.shipAdd2 + ', \n';
            }
            address += shipToAddress.shipCity + ', \n';
            address += shipToAddress.shipState + ', \n';
            address += 'US ' + shipToAddress.shipZip + '\n';
            return address;
        }
    }

    buildDescriptionForCase(newShipToAddress1, newShipToAddress2, newShipToCity, newShipToState, newShipToZip, releventNotes) {
        let description = 'Current Ship to address information: \n';
        description += this.getCurrentShipToAddressInfo();
        description += '\n\n';
        description += 'New Ship to address information: \n';
        description += newShipToAddress1 + ', \n';
        if(newShipToAddress2){
            description += newShipToAddress2 + ', \n';
        }
        
        description += newShipToCity + ', \n';
        description += newShipToState + ', \n';
        description += newShipToZip + '\n';
        if(String(releventNotes) != "undefined"){
            description += releventNotes + '\n';
        }
        
        return description;
    }

    saveChangeAddress(){
		let Description = "";
        this.hideChangeAddressModal();
        this.isLoading = true;
        let addressLine1Change, addressLine2Change, cityChange, stateChange, zipCodeChange, releventNotes;
        const fieldArray = this.template.querySelectorAll(".change-address-form");
        fieldArray.forEach(getFieldValues);
        
        function getFieldValues(item , index){
            if(item.name == "addressLine1Change") {
                addressLine1Change = String(item.value);
            }else if(item.name == "addressLine2Change") {
                addressLine2Change = String(item.value) != "undefined" ? String(item.value) : "";
            } else if(item.name == "cityChange") {
                cityChange = String(item.value);
            } else if(item.name == "stateChange") {
                stateChange = String(item.value);
            } else if(item.name == "zipCodeChange") {
                zipCodeChange = String(item.value);
            }
            else if(item.name == "releventNotes") {
                if(String(item.value) != "undefined"){
                    releventNotes = String(item.value);
                }
            }
        }
      
        Description = this.buildDescriptionForCase(addressLine1Change, addressLine2Change, cityChange, stateChange, zipCodeChange,releventNotes);
        createCaseForAddressChangeRequest({ caseRecord : Description,
                                        id :  this.contractId})
        .then(result => {
            //console.log('error------:' + result);
            this.isLoading = false;	
            let response = result;
            if(response == "Success") {
                this.showAddressChangeSubmitToast();
            }
            else {
                this.showAddressChangeErrorToast();
            }
        }).catch( error => {
            //console.log('error : ',error);
        }).finally(()=>{
            this.hideChangeAddressModal();
            this.isLoading = false;
        }) 
	}

    showChangeAddressModal(event){
        this.showChangeContactInfoModal = true;
    }

    hideChangeAddressModal() {  
        this.showChangeContactInfoModal = false;
        this.requiredFieldsMissing = true;
    }

    showAddressChangeSubmitToast() {
        const event = new ShowToastEvent({
            title: this.labels.AddressChangeSuccess,
            variant: 'success',
        });
        this.dispatchEvent(event);
    }

    showAddressChangeErrorToast(){
        const event = new ShowToastEvent({
            title : this.labels.AddressChangeError,
            variant: 'error',
        });
        this.dispatchEvent(event);
    }

    

 

}