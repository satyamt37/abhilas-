import { LightningElement, wire, api, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { loadStyle } from 'lightning/platformResourceLoader';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import Id from '@salesforce/user/Id';
import { CurrentPageReference } from 'lightning/navigation';
import GC_CVA_CSS from '@salesforce/resourceUrl/GC_CVA_CSS';
import GC_PreventativeMaint from "@salesforce/label/c.GC_CVA_Preventative_Maint";
import getAsset from "@salesforce/apex/GC_CVA_ManageContact_Controller.getAsset";
import ManageContacts from '@salesforce/label/c.GC_CVA_ManageContacts_Headding';
import GC_CVA_Name from '@salesforce/label/c.GC_CVA_Name';
import GC_CVA_Email from '@salesforce/label/c.GC_CVA_Email';
import GC_CVA_Phone from '@salesforce/label/c.GC_CVA_Phone';
import GC_CVA_Mobile from '@salesforce/label/c.GC_CVA_Mobile';
import GC_CVA_Type from '@salesforce/label/c.GC_CVA_Type';
import GC_CVA_Edit from '@salesforce/label/c.GC_CVA_Edit';
import cva_label from "@salesforce/label/c.GC_CVA_Customer_Value_Agreement";
import GC_CVA_Request_to_add_a_contact from "@salesforce/label/c.GC_CVA_Request_to_add_a_contact";
import GC_CVA_Maintenance from "@salesforce/label/c.GC_CVA_Maintenance";
import GC_CVA_Main from "@salesforce/label/c.GC_CVA_Main";
import GC_CVA_Add_Contact_Request from "@salesforce/label/c.GC_CVA_Add_Contact_Request";
import GC_CVA_Role from "@salesforce/label/c.GC_CVA_Role"
import relevant_notes from "@salesforce/label/c.GC_CVA_Relevant_Notes";
import submit from "@salesforce/label/c.GC_CVA_Submit";
import cancel from "@salesforce/label/c.GC_CVA_Cancel";
import GC_CVA_Valid_Email_Alert from "@salesforce/label/c.GC_CVA_Valid_Email_Alert";
import GC_CVA_Phone_Number from "@salesforce/label/c.GC_CVA_Phone_Number";
import GC_CVA_Contact_Change_Submitted from "@salesforce/label/c.GC_CVA_Contact_Change_Submitted";
import GC_CVA_Contact_Change_Error from "@salesforce/label/c.GC_CVA_Contact_Change_Error";
import createCaseForAddContact from "@salesforce/apex/GC_CVA_ManageContact_Controller.createCaseForAddContact"

import GC_CVA_Change_Contact_Request from "@salesforce/label/c.GC_CVA_Change_Contact_Request";
import GC_CVA_Current_Contact from "@salesforce/label/c.GC_CVA_Current_Contact";
import GC_CVA_Delete_Contact from "@salesforce/label/c.GC_CVA_Delete_Contact";
import GC_CVA_CVA_Contact from "@salesforce/label/c.GC_CVA_CVA_Contact";
import GC_Delete_My_Account_Title from "@salesforce/label/c.GC_Delete_My_Account_Title";
import GC_CVA_Yes_Request_to_Delete_Contact from "@salesforce/label/c.GC_CVA_Yes_Request_to_Delete_Contact";
import GC_CVA_No_Cancel from "@salesforce/label/c.GC_CVA_No_Cancel";
import GC_Code from "@salesforce/label/c.GC_Code";
import cva_Model from "@salesforce/label/c.GC_CVA_Model";
import cva_SerialNumber from "@salesforce/label/c.GC_CVA_Serial_Number";
import cva_Status from "@salesforce/label/c.GC_CVA_Status_Label";


const COLUMNS = [
	{label: GC_CVA_Name, fieldName: 'Name', type: 'text', sortable: true},
	{label: GC_CVA_Email, fieldName: 'Email', type: 'text', sortable: true},
	{label: GC_CVA_Phone, fieldName: 'Phone', type: 'text', sortable: true, initialWidth: 100,},
    {label: GC_CVA_Mobile, fieldName: 'MobilePhone', type: 'text', sortable: true, initialWidth: 100,},
    {label: GC_CVA_Type, fieldName: 'Contact_Type__c', type: 'text', sortable: true, initialWidth: 100, cellAttributes: { class: { fieldName: 'typeClass' } }},
    {label: GC_CVA_Edit, fieldName : 'id', type: 'button-icon', initialWidth: 50, typeAttributes: {
            iconName: 'utility:edit',
            name: 'edit',
		    value: 'edit',
            title: 'Edit Record',
            variant: 'bare',
            alternativeText: GC_CVA_Edit
        }
    }
 ];

const editColumn = {
    label: GC_CVA_Edit, fieldName : 'id', type: 'button-icon', initialWidth: 50, 
    typeAttributes: {
        iconName: 'utility:edit',
        name: 'edit',
        value: 'edit',
        title: 'Edit Record',
        variant: 'bare',
        alternativeText: GC_CVA_Edit
    },
    cellAttributes: { alignment: "right" }
}

 const baseColumns = [
  {label: GC_CVA_Name, fieldName: 'Name', type: 'text', sortable: true},
	{label: GC_CVA_Email, fieldName: 'Email', type: 'text', sortable: true},
	{label: GC_CVA_Phone, fieldName: 'Phone', type: 'text', sortable: true, initialWidth: 100,},
    {label: GC_CVA_Mobile, fieldName: 'MobilePhone', type: 'text', sortable: true, initialWidth: 100,},
    {label: GC_CVA_Type, fieldName: 'Contact_Type__c', type: 'text', sortable: true, initialWidth: 100, cellAttributes: { class: { fieldName: 'typeClass' } }}
];

export default class Gc_CVA_ManageContacts extends NavigationMixin(LightningElement) {
    @track assetData; 
    loadSpinners = true;
    @api isBlankDataFound;
    isLoading = true;
    urlId = null;
    urlStateParameters = null;
    accountName = null;
    model = null;
    status = null;
    pm = null;
    contractId = null;
    description = null;
    conListSize = 0;
    isContactAdd = false;
    isContactUpdate = false;
    error = [];
    @track contactData = [];
    serial;
    interval;
    equipmentConfiguration;
    generation;
    preventativeMaintenance;
    productFamily;    
    @api columns = [];
    hidePagination = true;
    hidePageSize = true;
    isActive = false;
    @track addContactModel = false;
    isContactNumDisabled = false;
    isContactCodeDisabled = false;
    codeRequired = false;
	phoneRequired = false;
    mobileCodeRequired = false;
    mobileRequired = false;
    roleRequired = true;
    mobileNumber;
    mobileCode;
    phoneNumber;
    phoneCode;
    tempmobile;
    @track checkSubmit = true;
    @track changeContactModal = false;
    @track deleteContactModel = false;
    isContactDelete = false;
    @track cvaName;
	@track cvaPhone;
	@track cvaEmail;
	@track cvaMobilePhone;
	@track cvaRole;
    @track userId = Id;
    currentUserName;
    currentUserEmail;
    currentUserMobileNumber;
    currentUserPhone;
    currentRole;
    headerlables = {
        GC_PreventativeMaint,
        ManageContacts,
        cva_label,
        GC_CVA_Request_to_add_a_contact,
        GC_CVA_Maintenance,
        GC_CVA_Main,
        GC_CVA_Add_Contact_Request,
        GC_CVA_Role,
        relevant_notes,
        submit,
        cancel,
        GC_CVA_Valid_Email_Alert,
        GC_CVA_Name,
        GC_CVA_Email,
        GC_CVA_Phone,
        GC_CVA_Phone_Number,
        GC_CVA_Mobile,
        GC_CVA_Contact_Change_Submitted,
        GC_CVA_Contact_Change_Error,

        GC_CVA_Change_Contact_Request,
        GC_CVA_Current_Contact,
        GC_CVA_Delete_Contact,
        GC_CVA_CVA_Contact,
        GC_Delete_My_Account_Title,
        GC_CVA_Yes_Request_to_Delete_Contact,
        GC_CVA_No_Cancel,
        GC_Code

      }

      labels = {
        cva_Model,
        cva_SerialNumber,
        cva_Status
    };
    
      getMobileFlag(event){
        this.mobileNumber = event.detail.mobileNumber;
        this.mobileCode = event.detail.mobileCode;
        this.tempmobile = event.target.value;
    }


      getPhoneFlag(event){
        this.phoneNumber = event.detail.mobileNumber;
        this.phoneCode = event.detail.mobileCode;
    }
    
    checkScreenSize() {
        this.columns = [];
        this.isMobile = window.matchMedia('(max-width: 768px)').matches;
        console.log('I am called:: ' + this.isMobile);
        if (this.isMobile) {
            const columnsCopy = [...baseColumns];
            editColumn.label = '';
            columnsCopy.splice(1, 0, editColumn); // insert at position 1
            this.columns = [...columnsCopy];
        } else {
            editColumn.label = GC_CVA_Edit;
            this.columns = [...baseColumns, editColumn];
        }
    }

    disconnectedCallback() {
    window.removeEventListener('resize', this.checkScreenSize.bind(this));
  }

      connectedCallback() {
        loadStyle(this, GC_CVA_CSS + '/gcCvaFormFieldStyles.css');
        this.columns = [];

        this.checkScreenSize();
        window.addEventListener('resize', this.checkScreenSize.bind(this));
        getAsset({assetId: this.urlId})
            .then((result) => {
                this.contractId = result.contractId;
                this.isLoading = false;
                this.accountName = result.accountName;
                this.pm = result.preventativeMaintenance;
                this.model = result.model;
                this.serial = result.serialNumber;
                this.status = result.cvaStatus;
                this.description = result.description;
                this.interval = result.currentInterval;
                this.equipmentconfiguration = result.config;
                this.productFamily = result.productFamily;
                if(result.cvaStatus == 'ACTIVE'){
                    this.isActive = true;
                }
                if(result && result.conList.length > 0){
                    let condata = [];
                    result.conList.forEach((row) => {
                        let dataline = {};
                        dataline.Name = row.Name;
                        dataline.Email = row.Email;
                        dataline.Phone = row.Phone;
                        dataline.MobilePhone = row.MobilePhone;
                        if(row.Contact_Type__c == 'CVA Contact'){
                            dataline.Contact_Type__c = this.headerlables.GC_CVA_Main;
                        }else if(row.Contact_Type__c == 'CVA Maintenance'){
                            dataline.Contact_Type__c = this.headerlables.GC_CVA_Maintenance;
                        } 
                        
                        condata.push(dataline);
                    });
                    this.contactData = condata;
                    this.conListSize = this.contactData.length; 
                    this.isBlankDataFound = false;
                }else{
                    this.contactData = undefined;
                    this.isBlankDataFound = true;
                }
                this.template.querySelector('[data-id="contactTable"]').initDataLoad(this.contactData,this.loadSpinners);
            }) 
            .catch(error => {
                this.error = error;
				this.contactData = undefined;
				this.isLoading = false;
                this.loadPartsSpinners = false;
				this.isBlankDataFound = true;
            });
    }
    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
        this.urlStateParameters = currentPageReference.state;
        this.setParametersBasedOnUrl();
        }
    }
    
    setParametersBasedOnUrl() {
        this.urlId = this.urlStateParameters.Id || null;
    }
    showAddContactModel(){
        this.addContactModel = true;
		this.isContactAdd = true;
        this.isSubmitDisabled();
	}
	hideAddContactModal(){
		this.addContactModel = false;
	}
    get contactOptions(){
		return [
			{label: this.headerlables.GC_CVA_Main, value: 'Main'},
			{label: this.headerlables.GC_CVA_Maintenance, value: 'Maintenance'}
		];
	}
    updateValue(event){
        this.isSubmitDisabled();
		let name = event.target.name;
		let value = event.target.value;
		if(value === "" || value === 'all') value = null;
		this.searchParams[name] = value;
        }
    handleInputChange(event) {
        this.isSubmitDisabled();
    }
    
     isSubmitDisabled() {
        let nameChange, emailChange, roleChange;
        const fieldArray = this.template.querySelectorAll(".change-address-form");
				fieldArray.forEach(getFieldValues);
				function getFieldValues(item , index){
					if(item.name == "nameChange") {
						nameChange = String(item.value);
					} else if(item.name == "emailChange") {
						emailChange = String(item.value);
					}else if(item.name == "roleChange") {
						roleChange = String(item.value);
					}
                    }           
          if(nameChange && emailChange && roleChange && roleChange != "undefined"){
              this.checkSubmit= false;
          }
          else{this.checkSubmit= true;}
    }
    isInputValid() {
        let isValid = true;
        let inputFields = this.template.querySelectorAll('.inputfield');
        inputFields.forEach(inputField => {
            if(!inputField.checkValidity()) {
                inputField.reportValidity();
                isValid = false;
            }
        });
        return isValid;
    }
    contactChangeRequest(){
		if(this.isInputValid()) {
			let Description = "",Description1 = "",Description2 = "" ,desLine1="Contact: ", desLine2="Name: ", desLine3="Mobile Number: ", desLine4="Phone Number: ",desLine5="Email: ", desLine6="Role: ", desLine7="Relevant Notes: ";
			let sendUpdate = true;
			this.template.querySelectorAll('lightning-input.change-address-form, c-gc-_-c-v-a-_-generic-phone-field').forEach((child)=>{
				if(sendUpdate){
					sendUpdate = child.reportValidity();
				}
			});

			if(sendUpdate){
				this.isLoading = true;
				let nameChange, phoneChange, emailChange, roleChange, releventNotes;
				const fieldArray = this.template.querySelectorAll(".change-address-form");
				fieldArray.forEach(getFieldValues);
				function getFieldValues(item , index){
					if(item.name == "nameChange") {
						nameChange = String(item.value);
					} else if(item.name == "emailChange") {
						emailChange = String(item.value);
					} else if(item.name == "roleChange") {
						roleChange = String(item.value);
					} else if(item.name == "releventNotes") {
						releventNotes = String(item.value);
					}
				}
				if(this.isContactAdd == true){
                        Description = desLine1 + "Addition" + "\n" +
									desLine2 + nameChange + "\n" ;

                        if(this.mobileNumber){
                            Description = Description +             
									desLine3 + this.mobileCode + "-" + this.mobileNumber + "\n";
                        }
                        if(this.phoneNumber){
                            Description = Description +             
									desLine4 + this.phoneCode + "-" + this.phoneNumber + "\n" ;
                        }

                            Description = Description + desLine5 + emailChange + "\n";

                        if(roleChange && roleChange != "undefined"){
                              Description = Description + desLine6 + roleChange + "\n";
                        }
                            if(releventNotes && releventNotes != "undefined"){
                            Description = Description +             
									desLine7 + releventNotes + "\n" ;
                        }       
				} else if(this.isContactUpdate == true){
                        Description1 = "Current Contact Information :" + "\n" +
                        desLine2 + this.currentUserName + "\n" ;
                         if(this.currentUserMobileNumber){
                            Description1 = Description1 +             
									desLine3 + this.currentUserMobileNumber + "\n" ;
                        }
                        if(this.currentUserPhone){
                            Description1 = Description1 +             
									desLine4 + this.currentUserPhone + "\n" ;
                        }
                        if(this.currentUserEmail){
                            Description1 = Description1 +             
									desLine5 + this.currentUserEmail + "\n" ;
                        }
                        if(this.currentRole && this.currentRole != "undefined"){
                            Description1 = Description1 +             
									desLine6 + this.currentRole + "\n" ;
                        }
                        
                        Description2 = "New Contact Information : " + "\n" +
									desLine2 + nameChange + "\n" ;

                        if(this.mobileNumber){
                            Description2 = Description2 +             
									desLine3 + this.mobileCode + "-" + this.mobileNumber + "\n";
                        }
                        if(this.phoneNumber){
                            Description2 = Description2 +             
									desLine4 + this.phoneCode + "-" + this.phoneNumber + "\n" ;
                        }

                            Description2 = Description2 + desLine5 + emailChange + "\n";
                            if(roleChange && roleChange != "undefined"){
                              Description2 = Description2 + desLine6 + roleChange + "\n";
                        }
                            if(releventNotes && releventNotes != "undefined"){
                            Description2 = Description2 +             
									desLine7 + releventNotes + "\n" ;
                        }
                         Description = Description1 + "\n" +
                                        Description2

                    
				}

				createCaseForAddContact({ caseRecord : Description,
												id :  this.contractId})
				.then(result => {
					let response = result;
					if(response == "Success") {
						this.showContactChangeSubmitToast();
					}
					else {
						this.showContactChangeErrorToast();
					}
					this.isContactAdd = false;
					this.isContactUpdate = false;
				}).catch( error => {
					// console.log("Error in Add Contact Case Creation");
                    // console.log(error);
                    this.showErrorToast("Error in Add Contact Case Creation");

				}).finally(()=>{
					this.addContactModel = false;
					this.changeContactModal = false;
					this.isLoading = false;
                    this.isSubmitDisabled();
				}) 
			}
		}

	}
    handleRowClick(event){
		let action = event.detail.action;
		let rowData = event.detail.rowData;
        //console.log('rowData>>',rowData);
        this.isSubmitDisabled();
		if(action==='edit'){ // edit functionality
            this.changeContactModal = true;
            this.cvaName = rowData.Name;
            this.cvaPhone = rowData.Phone;
            this.cvaMobilePhone = rowData.MobilePhone;
            this.cvaEmail = rowData.Email;
            this.currentUserName = rowData.Name;
            this.currentUserEmail = rowData.Email;
            this.cvaRole = rowData.Contact_Type__c;
            this.currentRole = rowData.Contact_Type__c;
            this.currentUserMobileNumber = rowData.MobilePhone;
            this.currentUserPhone = rowData.Phone;
        }
        this.isContactUpdate = true;
    }
    showContactChangeSubmitToast(){
        const event = new ShowToastEvent({
            title : this.headerlables.GC_CVA_Contact_Change_Submitted,
            variant: 'success',
        });
        this.dispatchEvent(event);
    }
    showContactChangeErrorToast(){
        const event = new ShowToastEvent({
            title : this.headerlables.GC_CVA_Contact_Change_Error,
            variant: 'error',
        });
        this.dispatchEvent(event);
    }
    showErrorToast(message) {
        const evt = new ShowToastEvent({
        title: message,
        variant: "error",
        mode: "sticky"
        });
        this.dispatchEvent(evt);
    }
    showDeleteContactModel() {
		this.deleteContactModel = true;	
        this.isContactDelete = true;
	}
    hideChangeContactModal() {  
        this.changeContactModal = false;
    }
    hideDeleteContactModal(){
		this.deleteContactModel = false;
	}

    contactDeleteRequest(){
		let Description = "", desLine1="Contact: ",desLine2="Name: ",desLine3="Mobile Number: ",desLine4="Phone Number: ",desLine5="Email: ",desLine6="Role: ",desLine7="Relevant Notes: ";
		if(this.isContactDelete == true){
			this.isLoading = true;

			let releventNotes;
			const fieldArray = this.template.querySelectorAll(".change-address-form");
			fieldArray.forEach(getFieldValues);

			function getFieldValues(item , index){
				if(item.name == "releventNotes") {
					releventNotes = String(item.value);
				}
			}
            Description = desLine1 + "Removal" + "\n" +
						 desLine2 + this.currentUserName + "\n" ;
                         if(this.currentUserMobileNumber){
                            Description = Description +             
									desLine3 + this.currentUserMobileNumber + "\n" ;
                        }
                        if(this.currentUserPhone){
                            Description = Description +             
									desLine4 + this.currentUserPhone + "\n" ;
                        }
                        if(this.currentUserEmail){
                            Description = Description +             
									desLine5 + this.currentUserEmail + "\n" ;
                        }
                        if(this.currentRole && this.currentRole != "undefined"){
                            Description = Description +             
									desLine6 + this.currentRole + "\n" ;
                        }
                        if(releventNotes && releventNotes != "undefined"){
                            Description = Description +             
									desLine7 + releventNotes + "\n" ;
                                    
                        }
			}				
			createCaseForAddContact({ caseRecord : Description,
												id :  this.contractId})
				.then(result => {
					let response = result;
					if(response == "Success") {
						this.showContactChangeSubmitToast();
					}
					else {
						this.showContactChangeErrorToast();
					}
					this.isContactDelete = false;
				}).catch( error => {
					//console.log(error);
				}).finally(()=>{
					this.deleteContactModel = false;
					this.changeContactModal = false;
					this.isLoading = false;
				}) 
	}
}