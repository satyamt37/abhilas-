import { LightningElement,api,track,wire } from 'lwc';
import save_exit from '@salesforce/label/c.GC_OCA_Button_Label_Save_And_Exit';
import page_Title from '@salesforce/label/c.GC_OCA_Primary_Applicant_Summary_Title';
//import FIRST_NAME_FIELD from '@salesforce/schema/Contact.FirstName';
import firstName from '@salesforce/label/c.GC_OCA_Field_Label_First_Name'; 
import middleName from '@salesforce/label/c.GC_OCA_Field_Label_Second_Last_Name'; 
import lastName from '@salesforce/label/c.GC_OCA_Field_Label_Last_Name'; 
import secondLastName from '@salesforce/label/c.GC_OCA_Second_Last_Name'; 
import rfc from '@salesforce/label/c.GC_OCA_Field_Label_Federal_Tax_ID_Number';
import ofOwernship from '@salesforce/label/c.GC_OCA_Field_Label_Percentage_Of_Ownership';
import subtitle from '@salesforce/label/c.GC_OCA_Additional_Applicant_SubHeader'; 
import politicalyExpose from '@salesforce/label/c.GC_OCA_Polliticaly_Exposed'; 
import nationality from '@salesforce/label/c.GC_OCA_Nationality'; 
import countryOfBirth from '@salesforce/label/c.GC_Owner_Country_Of_birth';
import stateOfBirth from '@salesforce/label/c.Gc_Owner_State_Of_birth'; 
import phoneNum from '@salesforce/label/c.GC_OCA_Field_Label_Phone'; 
import country from '@salesforce/label/c.GC_OCA_Field_Label_Contact_Mailing_Country'; 
import street from '@salesforce/label/c.GC_OCA_Field_Label_Contact_Mailing_Street'; 
import city from '@salesforce/label/c.GC_OCA_Field_Label_Contact_Mailing_City';
import state from '@salesforce/label/c.GC_OCA_Primary_Applicant_State'; 
import zipCode from '@salesforce/label/c.GC_OCA_Primary_Applicant_ZipCode'; 
import houseNumberExternal from '@salesforce/label/c.GC_OCA_House_Number_External';
import houseNumberInternal from '@salesforce/label/c.GC_OCA_House_Number_Internal'; 
import neighborhood from '@salesforce/label/c.GC_OCA_Neighborhood'; 
import nationalId from '@salesforce/label/c.GC_OCA_National_ID'; 
import gender from '@salesforce/label/c.GC_OCA_Gender'; 
import occupation from '@salesforce/label/c.GC_OCA_Occupation'; 
import email from '@salesforce/label/c.GC_OCA_Field_Label_Email'; 
import dateOfBirth from '@salesforce/label/c.GC_OCA_Field_Label_Date_Of_Birth'; 
import addowner from '@salesforce/label/c.GC_Add_Owner';
import owner from '@salesforce/label/c.GC_OCA_Field_Label_Owner';
import ownersection from '@salesforce/label/c.GC_OCA_OwnerSection';
import realProptext from '@salesforce/label/c.GC_OCA_realProptext';
import resourceprovtext from '@salesforce/label/c.GC_OCA_ResourceProvider';
import next from '@salesforce/label/c.GC_OCA_Button_Label_Next';
import back from '@salesforce/label/c.GC_OCA_Back_With_Carot';
import addsign from '@salesforce/label/c.GC_OCA_Add_Sign';
import maxowners from '@salesforce/label/c.GC_OCA_Maxium_Owners';
import thirteenDigitError from '@salesforce/label/c.GC_OCA_CA_ThirteenDigit_Error';
import eighteenDigitError from '@salesforce/label/c.GC_OCA_CA_EighteenDigit_Error';
import twelveDigitError from '@salesforce/label/c.GC_OCA_CA_TwelveDigit_Error';
import resourceProviderVerbiage from '@salesforce/label/c.GC_OCA_Resource_provider_verbiage';
import errorMessage from '@salesforce/label/c.GC_OCA_Required_Field_Error_Message';
import Phone_Invalid_Error from '@salesforce/label/c.GC_Phone_Invalid_Error';
import toastErrorMessage from '@salesforce/label/c.GC_OCA_Invalid_Form_Error_Message';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
import phoneCodeLabel from '@salesforce/label/c.GC_Code';
import phoneHelpText from '@salesforce/label/c.GC_OCA_Phone_HelpText';
import masculine from '@salesforce/label/c.GC_OCA_Masculine';
import femenine from '@salesforce/label/c.GC_OCA_Femenino';
import applicationTitle from '@salesforce/label/c.GC_OCA_Application_Title';
import code from '@salesforce/label/c.GC_Code';
import serialNumberFirma from '@salesforce/label/c.GC_OCA_Serial_Number_of_Firma';
import serialNumber from '@salesforce/label/c.GC_OCA_Serial_Number';
import GC_OCA_ErrorMessage_Age from '@salesforce/label/c.GC_OCA_ErrorMessage_Age';
import GC_OCA_InvalidEmailAddress from '@salesforce/label/c.GC_OCA_InvalidEmailAddress';
import  insertOwner from '@salesforce/apex/GC_OnlineCreditAppController.additionalOwnerData';
import  getOwnerList from '@salesforce/apex/GC_OnlineCreditAppController.getAdditionalOwners';
import  getCountryList from '@salesforce/apex/GC_OnlineCreditAppController.getCountryList';
import  getStateList from '@salesforce/apex/GC_OnlineCreditAppController.getCountrySettings';
import  deleteOwnerRec from '@salesforce/apex/GC_OnlineCreditAppController.deleteOwnerRecord';

const MAX_OWNERS = 3;
const DEFAULT_VARIANT = 'label-hidden'; // Default variant when the field is not empty

export default class Gc_oca_additionalCoapplicationSection extends LightningElement {
   
    @api recordId;
    @api ocaRegistration;
    @track disableNextButton =true;
    @track countryPicklistOptions;
    @track picklistOptions = [];
    @track showResourceProviderFields=false;
    @track showSerialNumberField=false;
    @track hideFields=false;
    
    @track isLoading = false;

    // @track getValue= [{ label: 'Si', value: 'Yes' },
    // { label: 'No', value: 'No' }];
    @track getValue ='';
    @track firmaValue = '';
    @track genderPicklistVal=[{ label: '', value: '' }];
    @track stateList;
    @track statelistForResource=[{ label: '', value: '' }];
    @track statelistForReal=[{ label: '', value: '' }];
    @track stateCountryOfBirthPicklistResource=[{ label: '', value: '' }];
    @track stateCountryOfBirthListReal=[{ label: '', value: '' }];
    //@track hasValidationError = false;
    @track statelistForRealtest ='';
    @track stateValForResource ='';
    @track stateOfBirthValForResource ='';
    @track stateOfBirthValForReal ='';
    // @track stateForRealtest={ state: 'Antwerpen' };
    @track variantFirstName;
    @track variantLastName;
    @track variantMiddleName;
    @track variantSecondLastName;
    @track variantRFC;
    @track variantOfOwernship;
    @track variantRealFirstName;
    @track variantRealMiddleName;
    @track variantRealLastName;
    @track variantRealSecondLastName;
    @track variantRealNationality;
    @track variantRealCountryOfBirth;
    @track variantRealStateOfBirth;
    @track variantRealNationalId;
    @track variantRealGender;
    @track variantRealPhoneNum;
    @track variantRealCountry;
    @track variantRealState;
    @track variantRealCity;
    @track variantRealZipCode;
    @track variantRealStreet;
    @track variantRealneighborhood;
    @track variantRealhouseNumberInternal;
    @track variantRealhouseNumberExternal;
    @track variantResourceFirstName;
    @track variantResourceMiddleName;
    @track variantResourceLastName;
    @track variantResourceSecondLastName;
    @track variantResourceNationality;
    @track variantResourceCountryOfBirth;
    @track variantResourceStateOfBirth;
    @track variantResourceNationalId;
    @track variantResourceGender;
    @track variantResourceOccupation;
    @track variantResourceEmail;
    @track variantResourceDateOfBirth;
    @track variantResourcePhoneNum;
    @track variantResourceCountry;
    @track variantResourceState;
    @track variantResourceCity;
    @track variantResourceneighborhood;
    @track variantResourcehouseNumberInternal;
    @track variantResourcehouseNumberExternal;
    @track variantResourceZipCode;
    @track variantResourceSerialNumber;
    @track variantResourceStreet;
    @track variantResourceRFC;
    @api objectApiName = "Online_Credit_Application_Owner__c";
    @track textInputValue = '';
    @track lastName = '';
    @track secondLastName = '';
    @track rfc = '';
    @track percentOfOwernship = '';
    @track rfcMaxLength;
    @track rfcMinLength;
    @track curpMinLength;
    @track curpMaxLength;
    @track ownerData={};
    @track fields = {
        owner:{},
        ownersec:{},
        realPropreitator:{},
        resourcesProvider:{}
    };
    @track owners=[];
    @track maxOwners = MAX_OWNERS;
    @track checkOwnerlength = true;
    @track ownerNumber = 1;
    @track ownerCounter = 1; 
    @track ownerfields = {
            firstName: '',
            middleName:'',
            lastName: '',
            secondLastName: '',
            rfc: '',
            ofOwnership: '',
            politicalyExpose: false,
            ownerNumber: '',
            ownerFirstNameVariant: DEFAULT_VARIANT,
            ownerMiddleNameVariant: DEFAULT_VARIANT,
            ownerLastNameVariant: DEFAULT_VARIANT,
            ownerSecondLastNameVariant: DEFAULT_VARIANT,
            ownerRFCVariant: DEFAULT_VARIANT,
            owenerPercentageVariant: DEFAULT_VARIANT                                                                                                                                                       
        // Add other fields as needed
    };
    @track realPropreiotorfields = {
        firstName: '',
        middleName: '',
        lastName: '',
        secondLastName: '',
        nationality: '',
        countryOfBirth:'',
        stateOfBirth:'',
        nationalID:'',
        gender:'',
        phoneNum:'',
        country:'',
        city:'',
        street:'',
        state:'',
        zipCode:'',
        houseNumberExternal:'',
        houseNumberInternal:'',
        neighborhood:'',
        phoneCountry:'',
        politicalyExpose:false
    };
    @track resourceProviderfields = {
        firstName: '',
        middleName: '',
        lastName: '',
        secondLastName: '',
        nationality: '',
        countryOfBirth:'',
        stateOfBirth:'',
        nationalID:'',
        gender:'',
        occupation:'',
        email:'',
        dateOfBirth:'',
        phoneNum:'',
        country:'',
        city:'',
        street:'',
        state:'',
        zipCode:'',
        serialNumber:'',
        houseNumberExternal:'',
        houseNumberInternal:'',
        neighborhood:'',
        phoneCountry:'',
        politicalyExpose:false,
        resourceRFC:''
    };
    @api portalLocale;
    @api phoneCountryCodeReal;
    @api phoneCountryCodeResource;
    @api countryCodeResource;
    @api countriesList;
    @track isPhoneValidReal;
    @track isCurfValid;
    @track isRFCValid;


    @track isPhoneValidResource;
    @track countryOptions = [];  
  
    label = {
        femenine,masculine,serialNumberFirma,serialNumber,save_exit,houseNumberExternal,houseNumberInternal,neighborhood,page_Title,firstName,lastName,secondLastName,rfc,ofOwernship,subtitle,politicalyExpose,resourceProviderVerbiage,Phone_Invalid_Error,code,ownersection,realProptext,next,back,resourceprovtext,
        toastErrorMessage,applicationTitle,twelveDigitError,middleName,nationality,countryOfBirth,stateOfBirth,phoneNum,nationalId,gender,country,state,zipCode,city,street,addowner,owner,addsign,maxowners,errorMessage,thirteenDigitError,phoneCodeLabel,phoneHelpText,eighteenDigitError,
        occupation,email,dateOfBirth,GC_OCA_ErrorMessage_Age,GC_OCA_InvalidEmailAddress
    }
    get labeledFields() {
        const labeledFields = {};
        const excludedLabels = ['middleName','serialNumber'];
        for (const key in this.label) {
            if (Object.hasOwnProperty.call(this.label, key)) {
              //  console.log('OcaRegistartion:' + !excludedLabels.includes(key));
                if (!excludedLabels.includes(key)) {
                //    console.log('OcaRegistartion:2 ' + !excludedLabels.includes(key));
                labeledFields[key] = '* ' + this.label[key];
                }
            }
        }
        return labeledFields;
    }
    connectedCallback() {
   // loadStyle(this, gc_additionalApplicant + "/additionalApplicant.css"); 
 //  console.log('disableNextButton Locale 237:' );
    this.getOwnerData();
     this.getCountryList();
     this.picklistOptions = [
        { label: 'Sí', value: 'Yes' },
        { label: 'No', value: 'No' },
      ]
    //   console.log('disableNextButton Locale 237:' + this.disableNextButton);
      this.handledisableNextButton();
      this.genderPicklistVal = [ { label: this.label.masculine, value: this.label.masculine},
        { label: this.label.femenine, value: this.label.femenine}];
    }
     get options() {
        return [
            { label: 'Sí', value: 'Yes' },
            { label: 'No', value: 'No'}
        ];
     }
     
    
    callPhoneHandleReal() {
        try {
     // console.log('OcaRegistartion:' + this.ocaRegistration);
      let businessContact =this.ocaRegistration.Business_Contact__r;
      this.portalLocale = businessContact.Portal_Locale__c;
      //console.log('Portal Locale 237:' + this.portalLocale);
      //console.log(' this.realPropreiotorfields.phoneCountry 237:' +  this.realPropreiotorfields.phoneCountry);
      if(  this.realPropreiotorfields.phoneCountry == undefined ||   this.realPropreiotorfields.phoneCountry == '' ||   this.realPropreiotorfields.phoneCountry == null)
      {
          if (businessContact.Portal_Locale__c !== 'fr') {
              this.phoneCountryCodeReal = businessContact.Portal_Locale__c.split('_')[1];
              //console.log('phonecountrycode 249:' + this.phoneCountryCodeReal);
          } else {
              this.phoneCountryCodeReal = businessContact.Portal_Locale__c.toUpperCase();
              //console.log('phonecountrycode 252:' + this.phoneCountryCodeReal);
          }
        }
        else
        {
            this.phoneCountryCodeReal = this.realPropreiotorfields.phoneCountry;
            //console.log('im in else:' + this.phoneCountryCodeReal);   
        }
          let defaultCountry = this.phoneCountryCodeReal;
          //let countryCodeDefault= libphonenumber.getCountryCallingCode(defaultCountry);
          //let countryAndCodeDefault = defaultCountry + ' (+' + countryCodeDefault + ')';
          let countryAndCodeDefault = defaultCountry;
         //console.log('countryCodeDefault ' + countryAndCodeDefault);
          this.realPropreiotorfields.phoneCountry = countryAndCodeDefault;
          //console.log('phoneCountry ' + this.realPropreiotorfields.phoneCountry);
       
          let countriesList = libphonenumber.getCountries();
          //console.log('country list:' + JSON.stringify(countriesList));
          this.countryOptions = countriesList.map(country => ({
              label: `${country} (+${libphonenumber.getCountryCallingCode(country)})`,
              value: country
          }));          
      
    }
      catch (error) {
                  // Handle errors
            //   console.error('Error message:', error.message);
            //   console.error('Error name:', error.name);
            //   console.error('Error stack:', error.stack);
          }          
  }

  callPhoneHandleResource() {
    try {
 // console.log('OcaRegistartion 1:' + this.ocaRegistration);
  let businessContact =this.ocaRegistration.Business_Contact__r;
  this.portalLocale = businessContact.Portal_Locale__c;
  //console.log('Portal Locale 237:' + this.portalLocale);
  if(this.resourceProviderfields.phoneCountry == undefined || this.resourceProviderfields.phoneCountry == '' || this.resourceProviderfields.phoneCountry == null)
    {
      if (businessContact.Portal_Locale__c !== 'fr') {
          this.phoneCountryCodeResource = businessContact.Portal_Locale__c.split('_')[1];
          //console.log('phonecountrycode 249:' + this.phoneCountryCodeResource);
      } else {
          this.phoneCountryCodeResource = businessContact.Portal_Locale__c.toUpperCase();
          //console.log('phonecountrycode 252:' + this.phoneCountryCodeResource);
      }
    }
    else{
        this.phoneCountryCodeResource =  this.resourceProviderfields.phoneCountry;
    }
      let defaultCountry = this.phoneCountryCodeResource;
      let countryAndCodeDefault = defaultCountry;
      this.resourceProviderfields.phoneCountry = countryAndCodeDefault;
      //console.log('phoneCountry ' + this.resourceProviderfields.phoneCountry);
   
      let countriesList = libphonenumber.getCountries();
      //console.log('country list:' + JSON.stringify(countriesList));
      this.countryOptions = countriesList.map(country => ({
          label: `${country} (+${libphonenumber.getCountryCallingCode(country)})`,
          value: country
      }));          
  
}
  catch (error) {
              
      }          
}


  updateCountryCodeReal(event) {       
      const selectedValue = event.detail.value;
      this.phoneCountryCodeReal = selectedValue;
      //console.log('selectedValue 307 ' +selectedValue);
  }

  updateCountryCodeResource(event) {       
    const selectedValue = event.detail.value;
    this.phoneCountryCodeResource = selectedValue;
   // console.log('selectedValue ' +selectedValue);
}

  validatePhoneReal(event) {
      //console.log('selectedValue ' +this.phoneCountryCodeReal);
      let phoneCountry = this.phoneCountryCodeReal.slice(0, 2);
      //console.log('phoneCountry:' + phoneCountry);
      let phoneInput = event.target;
      let phonefieldName = event.target.name;
      let value = phoneInput.value;
      //console.log('phonevalue:' + value);
      var regex = /[a-zA-Z]/;
      var containsAlphaNum = value.match(regex);
      //console.log('containsAlphaNum:' + containsAlphaNum);
      if(containsAlphaNum!== null)
      {
        //console.log('im here in conatins alpha');
          this.isPhoneValidReal = false;
        phoneInput.setCustomValidity(this.label.Phone_Invalid_Error);
        phoneInput.reportValidity();  
        //console.log('this.isPhoneValid 333' + this.isPhoneValid);
        return false;
      }
      let isValidPhone = new libphonenumber.parsePhoneNumberFromString(value, phoneCountry);
      //console.log('isvalidphone:' + JSON.stringify(isValidPhone));
      let phoneNum = isValidPhone.isValid();

      if (!phoneNum) {
          //console.log('phoneNum:' + phoneNum);
          this.isPhoneValidReal = false;
          phoneInput.setCustomValidity(this.label.Phone_Invalid_Error);
          phoneInput.reportValidity();
          //console.log('this.isPhoneValid 345' + this.isPhoneValidReal);
          return false;
      } 
      else {
          this.isPhoneValidReal = true;
          this.errors = [];
          phoneInput.setCustomValidity("");
          phoneInput.reportValidity();
          return true;
      }

    }

    validatePhoneResource(event) {
        //console.log('selectedValueresource ' +this.phoneCountryCodeResource);
        let phoneCountry = this.phoneCountryCodeResource.slice(0, 2);
        //console.log('phoneCountry Resource:' + phoneCountry);
        let phoneInput = event.target;
        let phonefieldName = event.target.name;
        let value = phoneInput.value;
        //console.log('phonevalue Resource:' + value);
        var regex = /[a-zA-Z]/;
        var containsAlphaNum = value.match(regex);
        //console.log('containsAlphaNum:' + containsAlphaNum);
        if(containsAlphaNum!== null)
        {
          //console.log('im here in conatins alpha');
          this.isPhoneValidResource = false;
          phoneInput.setCustomValidity(this.label.Phone_Invalid_Error);
          phoneInput.reportValidity();  
          //console.log('this.isPhoneValid 333' + this.isPhoneValid);
          return false;
        }
        let isValidPhone = new libphonenumber.parsePhoneNumberFromString(value, phoneCountry);
        //console.log('isvalidphone:' + JSON.stringify(isValidPhone));
        let phoneNum = isValidPhone.isValid();
  
        if (!phoneNum) {
            //console.log('phoneNum:' + phoneNum);
            this.isPhoneValidResource = false;
            phoneInput.setCustomValidity(this.label.Phone_Invalid_Error);
            phoneInput.reportValidity();
            //console.log('this.isPhoneValid 345' + this.isPhoneValidReal);
            return false;
        } 
        else {
            this.isPhoneValidResource = true;
            this.errors = [];
            phoneInput.setCustomValidity("");
            phoneInput.reportValidity();
            return true;
        }
  
      }
      displaySerialNumberField(event){
        // console.log('in displaySerialNUmber');
        var value = event.target.value;
        var target = event.target;
        if(value == 'Yes'){
         this.showSerialNumberField= true;
         console.log('in displaySerialNUmber'+this.resourceProviderfields.serialNumber);
         if(this.resourceProviderfields.serialNumber ==''||this.resourceProviderfields.serialNumber == undefined ){
               this.variantResourceSerialNumber ='label-hidden';
         }else{
            this.variantResourceSerialNumber ='';
         }
        }
        else{
            this.showSerialNumberField= false;
        }
        this.handledisableNextButton();
      }
    displayFieldResourceProvider(event) { 
        
      var value = event.target.value;
      var target = event.target;
     // console.log('value 192'+value);
     if(value !== null || value !== undefined || value !=='' ){
      //  console.log("in variant owner 357 ");
        target.setCustomValidity('');
        target.reportValidity();
    }else{
        target.setCustomValidity(this.label.errorMessage);
        target.reportValidity();
    }
     
      if(value == 'Yes'){
       // console.log('value 220'+this.resourceProviderfields.firstName);
      
       // console.log('value 213'+value);
        this.showResourceProviderFields= true;
       this.hideLabelForResource();
       this.handleFieldChange(event);
       this.disableNextButton == true;
       //this.handledisableNextButton();
       // console.log('value 196'+this.showResourceProviderFields);
      }else{
       // console.log('value 220'+this.resourceProviderfields.firstName);
        this.hideLabelForResource();
        this.showResourceProviderFields= false;
        this.disableNextButton == false;
      }
    // this.hidelabel();
    }
    // get errorStyleClass() {
    //     console.log('in geterrorStyle');
    //     return this.hasValidationError ? 'error-style' : '';
    // }
    handleAddOwner(event) { 
       // console.log('call event');
        this.disableNextButton = true;
        var itemid = event.currentTarget.dataset.id;
        const index = parseInt(event.currentTarget.dataset.index);
        const fieldName = event.target.name;
      
        const value = event.target.value;
       // console.log('im in handle add owner' + itemid);
        if(itemid.includes('owners')){  
        if (this.owners.length < MAX_OWNERS) {
           // console.log('im in if');
            const newOwner = { ...this.ownerfields };
            newOwner.ownerNumber = this.ownerCounter + 1; 
            this.owners = [...this.owners, newOwner];
            this.ownerCounter++;
            if(this.owners.length == 3)
            {
                this.checkOwnerlength = false;
            } 
            const updatedOwners = [...this.owners];
            const updatedOwner = { ...updatedOwners[index] };
            updatedOwner[fieldName] = value;
            updatedOwner[`${fieldName}Variant`] = value ? '' : DEFAULT_VARIANT;
            updatedOwners[index] = updatedOwner;
        
       // console.log("in variant update add owner "+ JSON.stringify(updatedOwner));
        this.owners = updatedOwners;
       // console.log("in variant add owner "+ JSON.stringify(updatedOwners));       
           
        }
    }

    }

    handleRemoveOwner(event) {
        this.checkOwnerlength = true;
        const index = parseInt(event.currentTarget.dataset.index);
         var ownerindex = index +1;
       
        // console.log('index' +  index);
       // console.log('this.owners before removal' +  JSON.stringify(this.owners));
       
       
        var ownerToRemove = this.owners[index];
        var relatedParty = 'Owner';
        var ownernum =  this.owners[index].ownerNumber;
        // console.log('ownerToRemove' +  JSON.stringify(ownerToRemove));
        // console.log('ownerToRemove owner num:' + ownernum +'recordId:' + this.recordId); 
       
        deleteOwnerRec({ 
            relatedPartyType: relatedParty,
            ownerNumber: ownernum,
            recordId: this.recordId})
            .then(result => {
                this.handledisableNextButton();
                
                // Handle the result if needed
            })
            .catch(error => {
               // console.error('Error deleting owner record:', error.body.message);
            });
            this.owners[index].owenerPoliticalyExpose == false;
            //console.log('ownerpoliticalexpose:'+  this.owners[index].owenerPoliticalyExpose );
            this.owners.splice(index, 1);
            //console.log('im inside the own num for' +  JSON.stringify(this.owners[index]));
            for (let i = index; i < this.owners.length; i++) {
                // Decrement ownerNumber for the owner at the current index
                this.owners[i].ownerNumber = i + 2;
                //this.owners[i].owenerPoliticalyExpose = false;
                //console.log('this.owners[' + i + '].ownerNumber: ' + this.owners[i].ownerNumber);
               // console.log('ownerpoliticalexpose:'+  this.owners[i].owenerPoliticalyExpose );
            }
        
            //console.log('this.ownersownerNumber' +  JSON.stringify(this.owners[index].ownerNumber));
           // console.log('im inside the own num for after' +  JSON.stringify(this.owners[index]));
    
        this.ownerCounter--; // Decrement owner counter
        //console.log('this.owners after removal and update' +  JSON.stringify(this.owners));
      //  this.handledisableNextButton();
    //  this.disableNextButton = false;
    }

    handleVariantOwner(event) {
        const index = parseInt(event.currentTarget.dataset.index);
        var target = event.target;
        const fieldName = event.target.name;
        const value = event.target.value;
        const updatedOwners = [...this.owners];
        const updatedOwner = { ...updatedOwners[index] };
        if(value !== null || value !== undefined || value !=='' ){
            target.setCustomValidity('');
            target.reportValidity();
        }else{
            target.setCustomValidity(this.label.errorMessage);
            target.reportValidity();
        }
       
         this.rfcMinLength = '1';
         this.rfcMaxLength = '13';
         this.curpMinLength = '18';
         this.curpMaxLength = '18';
        updatedOwner[fieldName] = value;
        updatedOwner[`${fieldName}Variant`] = value ? '' : DEFAULT_VARIANT;
       
        updatedOwners[index] = updatedOwner;
        //console.log("value "+ value);
        //console.log("in variant update owner "+ JSON.stringify(updatedOwner));
        this.owners = updatedOwners;
        //console.log("in variant owner "+ JSON.stringify(updatedOwners));
    }

    handleFieldChange(event) {
        var target = event.target;
        var itemName = event.target.name;
        var itemvalue = event.target.value;
      //  var index = parseInt(event.currentTarget.dataset.index);
      //var itemfield = event.target.label;
        // console.log("in variant owner 355 "+target);
        // console.log("in variant owner 35 "+itemvalue);
      //  const regex = /^[a-zA-Z0-9]+$/;
        const regex = /^[a-zA-Z0-9]+$/;
        var containsAlphaNum = itemvalue.match(regex);
        if(itemvalue !== null || itemvalue !== undefined || itemvalue !=='' ){
            // console.log("in variant owner 357 ");
            target.setCustomValidity('');
            target.reportValidity();
        }else{
            target.setCustomValidity(this.label.errorMessage);
            target.reportValidity();
        }

         if(itemName === 'resourcesRFC'){
            if(containsAlphaNum == null){
                this.isCurfValid = true;
                event.target.checkValidity();
                event.target.setCustomValidity(this.label.thirteenDigitError);
                event.target.reportValidity();
                 
              }
              else{
                  this.isCurfValid = false;
   
              }
            this.rfcMinLength = '1';
            this.rfcMaxLength = '13';
           
         }
         if(itemName == 'resourcesNationalId')
         {
          
         //   this.curpMinLength = '18';
            this.curpMaxLength = '18';
           if(containsAlphaNum == null){
              this.isCurfValid = true;
                event.target.checkValidity();
                event.target.setCustomValidity(this.label.eighteenDigitError);
                event.target.reportValidity();
            }
            else{
                this.isCurfValid = false;
 
            }
         }

         if (itemName=== 'realPhoneNum' && itemvalue.length > 4 && itemvalue.length != 6) { 
            //console.log('itemName 516'+itemName);
            let cmpTarget = this.phoneCountryCodeReal.slice(0, 2);
            // console.log('this.countryCodeReal 516'+cmpTarget);
            // console.log('cmpTarget 516'+itemName);
            let phonenum = new libphonenumber.AsYouType(cmpTarget).input(itemvalue);
            itemvalue = phonenum;
            this.realPropreiotorfields.phoneNum = phonenum;
            //console.log('value of real phone:' + itemvalue);
         }

         if (itemName=== 'resourcesphoneNum' && itemvalue.length > 4 && itemvalue.length != 6) { 
            //console.log('itemName 528'+itemName);
            let cmpTarget = this.phoneCountryCodeResource.slice(0, 2);
            // console.log('cmpTarget 531'+cmpTarget);
            // console.log('itemName 532'+itemName);
            let phonenum = new libphonenumber.AsYouType(cmpTarget).input(itemvalue);
            itemvalue = phonenum;
            this.resourceProviderfields.phoneNum = phonenum;
            //console.log('value of resource phone:' + itemvalue);
        }

        //OOB Validation 
            if (itemName === 'resourcesDateOfBirth') {
                if (itemvalue) {
                    const isUnder18YearsOld = this.isUnder18YearsOld(new Date(itemvalue));
    
                    if (isUnder18YearsOld) {
                        this.setFieldError('resourcesDateOfBirth', this.label.GC_OCA_ErrorMessage_Age);
                        this.disableNextButton = true;
                    } else {
                        this.clearFieldError('resourcesDateOfBirth');
                        this.disableNextButton = false;
                    }
                } else {
                    this.clearFieldError('resourcesDateOfBirth');
                    this.disableNextButton = false;
                }
            }
		

        if (itemvalue != null && itemvalue != "" && itemvalue != "undefined") {
            //console.log('itemName 130'+itemName);
            if(itemName =='ownerFirstName'){
                this.variantFirstName = "";
            }
           else if(itemName =='ownerLastName'){
                this.variantLastName = "";
            } else if(itemName =='ownerMiddleName'){
                this.variantMiddleName = "";
            } else if(itemName =='ownerSecondLastName'){
                this.variantSecondLastName = "";
            } else if(itemName =='ownerRFC'){
            //console.log('itemName 139');
                this.variantRFC = "";
            }  else if(itemName =='owenerPercentage'){
                this.variantOfOwernship = "";
            }else if(itemName =='realFirstName'){
                this.variantRealFirstName = "";
            }else if(itemName =='realMiddleName'){
                this.variantRealMiddleName = "";
            } else if(itemName =='realLastName'){
                this.variantRealLastName = "";
            } else if(itemName =='realSecondLastName'){
                this.variantRealSecondLastName = "";
            } else if(itemName =='realNationality'){
                this.variantRealNationality = "";
            } else if(itemName =='realcountryOfBirth'){
                this.variantRealCountryOfBirth = "";
            } else if(itemName =='realstateOfBirth'){
                this.variantRealStateOfBirth = "";
            }else if(itemName =='realnationalId'){
                this.variantRealNationalId = "";
            }else if(itemName =='realGender'){
                this.variantRealGender = "";
            }else if(itemName =='realPhoneNum'){
                this.variantRealPhoneNum = "";
            }else if(itemName =='realCountry'){
                this.variantRealCountry = "";
            }else if(itemName =='realCity'){
                this.variantRealCity = "";
            }else if(itemName =='realStreet'){
                this.variantRealStreet = "";
            }else if(itemName =='realState'){
                this.variantRealState = "";
            }else if(itemName =='realZipcode'){
                this.variantRealZipCode = "";
            }else if(itemName =='resourcesFirstName'){
                this.variantResourceFirstName = "";
            }else if(itemName =='resourcesMiddleName'){
                this.variantResourceMiddleName = "";
            } else if(itemName =='resourcesLastName'){
                this.variantResourceLastName = "";
            } else if(itemName =='resourcesSecondLastName'){
                this.variantResourceSecondLastName = "";
            } else if(itemName =='resourcesNationality'){
                this.variantResourceNationality = "";
            } else if(itemName =='resourcescountryOfBirth'){
                this.variantResourceCountryOfBirth = "";
            } else if(itemName =='resourcesStateOfBirth'){
                this.variantResourceStateOfBirth = "";
            }else if(itemName =='resourcesNationalId'){
                this.variantResourceNationalId = "";
            }else if(itemName =='resourcesGender'){
                this.variantResourceGender = "";
            }else if(itemName =='resourcesOccupation'){
                this.variantResourceOccupation = "";
            }else if(itemName =='resourcesEmail'){
                this.variantResourceEmail = "";
            }else if(itemName =='resourcesDateOfBirth'){
                this.variantResourceDateOfBirth = "";
            }else if(itemName =='resourcesphoneNum'){
                this.variantResourcePhoneNum = "";
            }else if(itemName =='resourcesCountry'){
                this.variantResourceCountry = "";
            }else if(itemName =='resourcesCity'){
                this.variantResourceCity = "";
            }else if(itemName =='resourcesStreet'){
                this.variantResourceStreet = "";
            }else if(itemName =='resourcesState'){
                this.variantResourceState = "";
            }else if(itemName =='resourcesZipcode'){
                this.variantResourceZipCode = "";
            } else if(itemName =='resourceshouseNumberInternal'){
                this.variantResourcehouseNumberInternal = "";
            }else if(itemName =='resourceshouseNumberExternal'){
                this.variantResourcehouseNumberExternal = "";
            }else if(itemName =='resourcesNeighbourhood'){
                this.variantResourceneighborhood = "";
            }  else if(itemName =='realNeighbourhood'){
                this.variantRealneighborhood = "";
            }else if(itemName =='realhouseNumberInternal'){
                this.variantRealhouseNumberInternal = "";
            }else if(itemName =='realhouseNumberExternal'){
                this.variantRealhouseNumberExternal = "";
            }else if(itemName =='resourcesSerialNumber'){
                this.variantResourceSerialNumber = "";
            }else if(itemName =='resourcesRFC'){
                this.variantResourceRFC = "";
            }
            
        }
        else{
            if(itemName =='ownerFirstName'){
                this.variantFirstName ="label-hidden";
            }else if(itemName =='ownerLastName'){
                this.variantLastName = "label-hidden";
            }else if(itemName =='ownerMiddleName'){
                this.variantMiddleName = "label-hidden";
            }else if(itemName =='ownerRFC'){
                //console.log('itemName 151');
                this.variantRFC = "label-hidden";
            }else if(itemName =='owenerPercentage'){
                this.variantOfOwernship = "label-hidden";
            }else if(itemName =='ownerSecondLastName'){
                this.variantSecondLastName = "label-hidden";
            }else if(itemName =='realFirstName'){
                this.variantRealFirstName = "label-hidden";
            }else if(itemName =='realMiddleName'){
                this.variantRealMiddleName = "label-hidden";
            } else if(itemName =='realLastName'){
                this.variantRealLastName = "label-hidden";
            } else if(itemName =='realSecondLastName'){
                this.variantRealSecondLastName = "label-hidden";
            } else if(itemName =='realNationality'){
                this.variantRealNationality = "label-hidden";
            } else if(itemName =='realcountryOfBirth'){
                this.variantRealCountryOfBirth = "label-hidden";
            } else if(itemName =='realstateOfBirth'){
                this.variantRealStateOfBirth = "label-hidden";
            }else if(itemName =='realnationalId'){
                this.variantRealNationalId = "label-hidden";
            }else if(itemName =='realGender'){
                this.variantRealGender = "label-hidden";
            }else if(itemName =='realPhoneNum'){
                this.variantRealPhoneNum = "label-hidden";
            }else if(itemName =='realCountry'){
                this.variantRealCountry = "label-hidden";
            }else if(itemName =='realCity'){
                this.variantRealCity = "label-hidden";
            }else if(itemName =='realStreet'){
                this.variantRealStreet = "label-hidden";
            }else if(itemName =='realState'){
                this.variantRealState = "label-hidden";
            }else if(itemName =='realZipcode'){
                this.variantRealZipCode = "label-hidden";
            }else if(itemName =='resourcesFirstName'){
                this.variantResourceFirstName = "label-hidden";
            }else if(itemName =='resourcesMiddleName'){
                this.variantResourceMiddleName = "label-hidden";
            } else if(itemName =='resourcesLastName'){
                this.variantResourceLastName = "label-hidden";
            } else if(itemName =='resourcesSecondLastName'){
                this.variantResourceSecondLastName = "label-hidden";
            } else if(itemName =='resourcesNationality'){
                this.variantResourceNationality = "label-hidden";
            } else if(itemName =='resourcescountryOfBirth'){
                this.variantResourceCountryOfBirth = "label-hidden";
            } else if(itemName =='resourcesStateOfBirth'){
                this.variantResourceStateOfBirth = "label-hidden";
            }else if(itemName =='resourcesNationalId'){
                this.variantResourceNationalId = "label-hidden";
            }else if(itemName =='resourcesGender'){
                this.variantResourceGender = "label-hidden";
            }else if(itemName =='resourcesOccupation'){
                this.variantResourceOccupation = "label-hidden";
            }else if(itemName =='resourcesEmail'){
                this.variantResourceEmail = "label-hidden";
            }else if(itemName =='resourcesDateOfBirth'){
                this.variantResourceDateOfBirth = "label-hidden";
            }else if(itemName =='resourcesphoneNum'){
                this.variantResourcePhoneNum = "label-hidden";
            }else if(itemName =='resourcesCountry'){
                this.variantResourceCountry = "label-hidden";
            }else if(itemName =='resourcesCity'){
                this.variantResourceCity = "label-hidden";
            }else if(itemName =='resourcesStreet'){
                this.variantResourceStreet = "label-hidden";
            }else if(itemName =='resourcesState'){
                this.variantResourceState = "label-hidden";
            }else if(itemName =='resourcesZipcode'){
             this.variantResourceZipCode = "label-hidden";
            }else if(itemName =='resourceshouseNumberInternal'){
                this.variantResourcehouseNumberInternal = "label-hidden";
            }else if(itemName =='resourceshouseNumberExternal'){
                this.variantResourcehouseNumberExternal = "label-hidden";
            }else if(itemName =='resourcesNeighbourhood'){
                this.variantResourceneighborhood = "label-hidden";
            }  else if(itemName =='realNeighbourhood'){
                this.variantRealneighborhood = "label-hidden";
            }else if(itemName =='realhouseNumberInternal'){
                this.variantRealhouseNumberInternal = "label-hidden";
            }else if(itemName =='realhouseNumberExternal'){
                this.variantRealhouseNumberExternal = "label-hidden";
            }else if(itemName =='resourcesSerialNumber'){
                this.variantResourceSerialNumber = "label-hidden";
            }else if(itemName =='resourcesRFC'){
                this.variantResourceRFC = "label-hidden";
            }
            
           // this.variant = "label-hidden";
           // this.allValue = itemvalue;
        } 
     
        this.handledisableNextButton();
   }

            setFieldError(fieldName, errorMessage) {
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if (element.name === fieldName) {
                        element.setCustomValidity(errorMessage);
                        element.reportValidity();
                    }
                });
            }

            clearFieldError(fieldName) {
                this.template.querySelectorAll('lightning-input').forEach(element => {
                    if (element.name === fieldName) {
                        element.setCustomValidity('');
                        element.reportValidity();
                    }
                });
            }

        isUnder18YearsOld(selectedDOB) {
            const today = new Date();
            const eighteenYearsAgo = new Date(today.setFullYear(today.getFullYear() - 18));
            return selectedDOB > eighteenYearsAgo;
        }

        isValidEmail(email) {
            const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
            return emailRegex.test(email);
        }

 getOwnerData() {
    //console.log('in 68 render callback' + this.recordId);
   // console.log('in 864'+this.disableNextButton);
    this.disableNextButton = true;
    return new Promise(async (resolve, reject) => {
        try {
          //  console.log('in 78'+this.disableNextButton);
            const result = await getOwnerList({
                recordId: this.recordId
            });
            this.disableNextButton = true;
         //   console.log('in 864 1'+this.disableNextButton);
        //    console.log('in 312 render callback' + JSON.stringify(result));
            if (result.owner === undefined || result.realPropreitorOwner === undefined || result.resourcesProviderOwner === undefined && (Object.keys(result.ownersecOwners).length === 0)){
            //    console.log('in 864 2'+this.disableNextButton);
                this.disableNextButton = true;
              //  console.log('in 864 3'+this.disableNextButton);
                if (result.owner !== undefined || result.realPropreitorOwner !== undefined || result.resourcesProviderOwner !== undefined) {
               
               // console.log('in 312 2 render callback');
                this.setFieldValues(result);
                

               
            } else {
          //  console.log('in 314 render callback');
            this.hidelabel();
            this.handledisableNextButton();
             }
         } else {
          //  console.log('in 873');
             this.setFieldValues(result);
             
           }
            resolve(result); // Resolve the Promise with the result
            this.callPhoneHandleReal();
            this.callPhoneHandleResource();
        } catch (error) {
            reject(error); // Reject the Promise with the error
        }
    });
   
}
    
      hidelabel(){
     
        const fieldsWithBlankValues = Object.entries(this.ownerfields)
            .filter(([fieldName, fieldValue]) => fieldValue === '' || fieldValue === undefined || fieldValue === null)
            .map(([fieldName]) => fieldName);
            for (const [fieldName, fieldValue] of Object.entries(this.ownerfields)) {
                //console.log(`Field Name: ${fieldName}, Field Value: ${fieldValue}`);
              //  console.log(`Field Name: ${fieldValue}, Field Value: ${fieldValue}`);
                // Your logic here...
            }
         //   console.log('in hidelabel fieldName'+fieldName);
         
           console.log('in 322'+fieldsWithBlankValues);
            this.setOwnerVariant(fieldsWithBlankValues);
            
             //for real properiator hide label if blank value
            const fieldsWithBlankValuesForRealprop = Object.entries(this.realPropreiotorfields)
            .filter(([fieldName, fieldValue]) => fieldValue === '' || fieldValue === undefined || fieldValue === null)
            .map(([fieldName]) => fieldName);  
            //console.log('Im fieldsWithBlankValuesForRealprop :'+ fieldsWithBlankValuesForRealprop);
            this.setRealProperiatorVariant(fieldsWithBlankValuesForRealprop);

               //for resources provider hide label if blank value
            const fieldsWithBlankValuesForResources = Object.entries(this.resourceProviderfields)
            .filter(([fieldName, fieldValue]) => fieldValue === '' || fieldValue === undefined || fieldValue === null)
            .map(([fieldName]) => fieldName);
            console.log('in fieldsWithBlankValues'+fieldsWithBlankValuesForResources);
             this.setResourceProviderVariant(fieldsWithBlankValuesForResources);
     }

      
     setOwnerVariant(fieldsWithBlankValues){
        this.variantFirstName = fieldsWithBlankValues.includes('firstName') ? 'label-hidden' : '';
        this.variantMiddleName = fieldsWithBlankValues.includes('middleName') ?'label-hidden' : '';
        this.variantLastName = fieldsWithBlankValues.includes('lastName') ? 'label-hidden' : '';
        this.variantSecondLastName = fieldsWithBlankValues.includes('secondLastName') ? 'label-hidden' : '';
        this.variantRFC = fieldsWithBlankValues.includes('rfc') ? 'label-hidden' : '';
        this.variantOfOwernship = fieldsWithBlankValues.includes('ofOwnership') ? 'label-hidden' : '';
    }
        setRealProperiatorVariant(fieldsWithBlankValuesForRealprop){
            //console.log('setRealProperiatorVariant');
            this.variantRealFirstName = fieldsWithBlankValuesForRealprop.includes('firstName') ?'label-hidden' : '';
            this.variantRealMiddleName = fieldsWithBlankValuesForRealprop.includes('middleName') ?'label-hidden' : '';
            this.variantRealLastName =  fieldsWithBlankValuesForRealprop.includes('lastName') ? 'label-hidden' :'';
            this.variantRealSecondLastName =  fieldsWithBlankValuesForRealprop.includes('secondLastName') ? 'label-hidden' :'';
            this.variantRealNationality =  fieldsWithBlankValuesForRealprop.includes('nationality') ? 'label-hidden' :'';
            this.variantRealCountryOfBirth = fieldsWithBlankValuesForRealprop.includes('countryOfBirth') ? 'label-hidden' :'';
            this.variantRealStateOfBirth = fieldsWithBlankValuesForRealprop.includes('stateOfBirth') ? 'label-hidden' :'';
            this.variantRealNationalId =  fieldsWithBlankValuesForRealprop.includes('nationalID') ? 'label-hidden' :'';
            this.variantRealGender = fieldsWithBlankValuesForRealprop.includes('gender') ? 'label-hidden' :'';
            this.variantRealPhoneNum = fieldsWithBlankValuesForRealprop.includes('phoneNum') ? 'label-hidden' :'';
            this.variantRealCountry =  fieldsWithBlankValuesForRealprop.includes('country') ? 'label-hidden' :'';
            this.variantRealState = fieldsWithBlankValuesForRealprop.includes('state') ? 'label-hidden' :'';
            this.variantRealCity = fieldsWithBlankValuesForRealprop.includes('city') ? 'label-hidden' :'';
            this.variantRealZipCode =  fieldsWithBlankValuesForRealprop.includes('zipCode') ? 'label-hidden' :'';
            this.variantRealStreet =  fieldsWithBlankValuesForRealprop.includes('street') ? 'label-hidden' :'';
            this.variantRealhouseNumberExternal = fieldsWithBlankValuesForRealprop.includes('houseNumberExternal') ? 'label-hidden' :'';
            this.variantRealhouseNumberInternal = fieldsWithBlankValuesForRealprop.includes('houseNumberInternal') ? 'label-hidden' :'';
            this.variantRealneighborhood = fieldsWithBlankValuesForRealprop.includes('neighborhood') ? 'label-hidden' :'';
            //console.log('in 372'+this.variantRealState);
        }
        setResourceProviderVariant(fieldsWithBlankValuesForResources){
            // console.log('in 375 resources'+fieldsWithBlankValuesForResources);
            this.variantResourceFirstName = fieldsWithBlankValuesForResources.includes('firstName') ?'label-hidden' : '';
            this.variantResourceMiddleName = fieldsWithBlankValuesForResources.includes('middleName') ?'label-hidden' : '';
            this.variantResourceLastName =  fieldsWithBlankValuesForResources.includes('lastName') ? 'label-hidden' :'';
            this.variantResourceSecondLastName =  fieldsWithBlankValuesForResources.includes('secondLastName') ? 'label-hidden' :'';
            this.variantResourceNationality =  fieldsWithBlankValuesForResources.includes('nationality') ? 'label-hidden' :'';
            this.variantResourceCountryOfBirth = fieldsWithBlankValuesForResources.includes('countryOfBirth') ? 'label-hidden' :'';
            this.variantResourceStateOfBirth = fieldsWithBlankValuesForResources.includes('stateOfBirth') ? 'label-hidden' :'';
            this.variantResourceNationalId =  fieldsWithBlankValuesForResources.includes('nationalID') ? 'label-hidden' :'';
            this.variantResourceGender = fieldsWithBlankValuesForResources.includes('gender') ? 'label-hidden' :'';
            this.variantResourceOccupation = fieldsWithBlankValuesForResources.includes('occupation') ? 'label-hidden' :'';
            this.variantResourceEmail = fieldsWithBlankValuesForResources.includes('email') ? 'label-hidden' :'';
            this.variantResourceDateOfBirth = fieldsWithBlankValuesForResources.includes('dateOfBirth') ? 'label-hidden' :'';
            this.variantResourcePhoneNum = fieldsWithBlankValuesForResources.includes('phoneNum') ? 'label-hidden' :'';
            this.variantResourceCountry =  fieldsWithBlankValuesForResources.includes('country') ? 'label-hidden' :'';
            this.variantResourceState = fieldsWithBlankValuesForResources.includes('state') ? 'label-hidden' :'';
            this.variantResourceCity = fieldsWithBlankValuesForResources.includes('city') ? 'label-hidden' :'';
            this.variantResourceZipCode =  fieldsWithBlankValuesForResources.includes('zipCode') ? 'label-hidden' :'';
            this.variantResourceStreet =  fieldsWithBlankValuesForResources.includes('street') ? 'label-hidden' :'';
            this.variantResourcehouseNumberExternal = fieldsWithBlankValuesForResources.includes('houseNumberExternal') ? 'label-hidden' :'';
            this.variantResourcehouseNumberInternal = fieldsWithBlankValuesForResources.includes('houseNumberInternal') ? 'label-hidden' :'';
            this.variantResourceneighborhood = fieldsWithBlankValuesForResources.includes('neighborhood') ? 'label-hidden' :'';
            this.variantResourceSerialNumber = fieldsWithBlankValuesForResources.includes('serialNumber') ? 'label-hidden' :'';
            this.variantResourceRFC = fieldsWithBlankValuesForResources.includes('resourceRFC') ? 'label-hidden' :'';

            //console.log('in 389 resources'+this.variantRealZipCode);
        }
    
    callApexMethod() {
       //    console.log('fields 48 ');
       const inputElements = this.template.querySelectorAll('.input-group');
       // console.log('this fields 77'+JSON.stringify(inputElements));
       inputElements.forEach(inputCmp => {
       const allValid = [ ...this.template.querySelectorAll('lightning-input,lightning-combobox')]
       .reduce((validSoFar, inputCmp) => {
        
          // const dataTargetId = allValid.getAttribute('data-target-id');
           let isVaild = false;
          // let value = inputCmp.value;
          let value;
          if (inputCmp.type === 'checkbox') {
            //console.log('this fields 530'+inputCmp.checked);
            value = inputCmp.checked;
           } else {
               value = inputCmp.value;
           }
          // console.log('check value data target id--'+dataTargetIdValue);
           let isReuqired = inputCmp.required;
           let fieldName = inputCmp.name;
           let group = inputCmp.closest('.input-group').dataset.group;
           let ownerNumber = inputCmp.closest('.input-group').dataset.ownerNumber;
           //console.log('check value id--'+inputCmp.fieldName);
          
        if(group == 'ownersec')
        {
           // console.log('im in ownersec grp');
        if (!this.fields[group][ownerNumber]) {
            this.fields[group][ownerNumber] = {};
        }

        this.fields[group][ownerNumber][fieldName] = value;
    }
    else{
        if (!this.fields[group]) {
            this.fields[group] = {};
        }
        this.fields[group][fieldName] = value;
        if(fieldName == 'realphoneCountry' &&  group == 'realPropreitator')
        {
            let countryCodeDefault= libphonenumber.getCountryCallingCode(value);
            let countryAndCodeDefault = value + ' (+' + countryCodeDefault + ')';
            this.fields[group][fieldName] = countryAndCodeDefault;
         //console.log('this fields 67'+JSON.stringify(this.fields[group][fieldName]));
        }
         if(fieldName == 'resourcephoneCountry' &&  group == 'resourcesProvider')
        {
            let countryCodeDefault= libphonenumber.getCountryCallingCode(value);
            let countryAndCodeDefault = value + ' (+' + countryCodeDefault + ')';
            this.fields[group][fieldName] = countryAndCodeDefault;
            //console.log('this fields 67'+JSON.stringify(this.fields[group][fieldName]));
        }
    }
       },true);
       
       //console.log('this fields 67'+JSON.stringify(this.fields));
    });
    const ownerGroup = this.fields.owner;
    // console.log('this fields 67'+JSON.stringify(this.fields.owner));
    // console.log('this fields 67'+JSON.stringify(ownerGroup));
        insertOwner({ 
            recordId:this.recordId,
            fields: JSON.stringify(this.fields)})
            .then(result => {
                const customEvent = new CustomEvent("senddata", {
                    detail: { owner: ownerGroup }
                });
                this.dispatchEvent(customEvent);
                this.isLoading = false;
                // Handle the result if needed
            })
            .catch(error => {
                // Handle errors
            });
       
    }
    // method to get country list 
    getCountryList(){
    // console.log('in 68 render callback'+this.disableNextButton);
        this.disableNextButton = true;
        getCountryList().then(result => {
          //  console.log('country picklist'+result);
            this.countryPicklistOptions = result;
        })
    }
    getCountryVal(event){
        var itemName = event.target.name;
          var itemvalue = event.target.value;
        this.getStateList(itemvalue,itemName);
        this.handleFieldChange(event);

    }    
    getStateList(itemvalue,itemName){
        //console.log('in render callback 2');
        getStateList({
            countryName: (country === 'United States'? 'US' : itemvalue).toUpperCase()
        }).then(result => {
          
            if(itemName ==='resourcesCountry'){
                
            this.statelistForResource = result.states.map(item => ({ label: item.Name, value:item.Abbreviation__c }));    
            this.variantResourceState = "label-hidden";
            }else if(itemName ==='realCountry'){
            this.statelistForReal = result.states.map(item => ({ label: item.Name, value: item.Abbreviation__c }));
            this.variantRealState = "label-hidden";
            }
            else if(itemName ==='resourcescountryOfBirth'){
             this.stateCountryOfBirthPicklistResource = result.states.map(item => ({ label: item.Name, value: item.Abbreviation__c }));
             this.variantResourceStateOfBirth = "label-hidden";
           
            }
            else if(itemName ==='realcountryOfBirth'){
            this.stateCountryOfBirthListReal = result.states.map(item => ({ label: item.Name, value: item.Abbreviation__c }));
            this.variantRealStateOfBirth = 'label-hidden';
               
            
               }
        })
       
    }
    getStateListfromOwner(countryVal) {
       
        return getStateList({
            countryName: (country === 'United States' ? 'US' :  countryVal).toUpperCase()
        }).then(result => {
          //  console.log('Received state');
            return result.states.map(item => ({ label: item.Name, value: item.Abbreviation__c }));
        })
    }
     getStateListForReal() {
        //console.log('Received state 1');
        this.getStateListfromOwner(this.realPropreiotorfields.country).then(stateList => {
            //console.log('Received state list:',JSON.stringify(stateList));
            this.statelistForReal = stateList.map(item => ({ label: item.label, value: item.value }));
            const selectedState = stateList.find(state => state.value === this.realPropreiotorfields.state);
            this.statelistForRealtest = selectedState.value;
            //console.log('Received state list:',this.statelistForReal);
        }).catch(error => {
            //console.error('Error fetching state list:', error);
        });
  
  }
  getStateListForResources() {
 //   console.log('Received state 583'+this.resourceProviderfields.state);
    this.getStateListfromOwner(this.resourceProviderfields.country).then(stateList => {
       // console.log('Received state list:',JSON.stringify(stateList));
        this.statelistForResource = stateList.map(item => ({ label: item.label, value: item.value }));
        const selectedState = stateList.find(state => state.value === this.resourceProviderfields.state);
       // console.log('Received state list 588:',selectedState);
        this.stateValForResource = selectedState.value;
      //  console.log('Received state list 589:',this.stateValForResource);
    }).catch(error => {
        //console.error('Error fetching state list:', error);
    });

}
getStateofBirthListForResources() {
   // console.log('Received state 611'+this.resourceProviderfields.stateOfBirth);
    this.getStateListfromOwner(this.resourceProviderfields.countryOfBirth).then(stateList => {
       // console.log('Received state list:',JSON.stringify(stateList));
        this.stateCountryOfBirthPicklistResource = stateList.map(item => ({ label: item.label, value: item.value }));
        const selectedState = stateList.find(state => state.value === this.resourceProviderfields.stateOfBirth);
        //console.log('Received state list 616:',selectedState);
        this.stateOfBirthValForResource = selectedState.value;
       // console.log('Received state list 618:',this.stateOfBirthValForResource);
    }).catch(error => {
        //console.error('Error fetching state list:', error);
    });

}
getStateofBirthListForReal() {
    //console.log('Received state 625'+this.realPropreiotorfields.stateOfBirth);
    this.getStateListfromOwner(this.realPropreiotorfields.countryOfBirth).then(stateList => {
       // console.log('Received state list:',JSON.stringify(stateList));
        this.stateCountryOfBirthListReal = stateList.map(item => ({ label: item.label, value: item.value }));
        const selectedState = stateList.find(state => state.value === this.realPropreiotorfields.stateOfBirth);
      //  console.log('Received state list 630:',selectedState);
        this.stateOfBirthValForReal = selectedState.value;
       // console.log('Received state list 632:',this.stateOfBirthValForReal);
    }).catch(error => {
        //console.error('Error fetching state list:', error);
    });

}
   
    setFieldValues(result){
       
        //owner
     
      //real propreiotor owner
      if(result.realPropreitorOwner !== undefined){
        //console.log('im in realprop fields 982');
      this.realPropreiotorfields.firstName = result.realPropreitorOwner.Contact__r.FirstName;
      this.realPropreiotorfields.middleName = result.realPropreitorOwner.Contact__r.Middle_Name__c;
      this.realPropreiotorfields.lastName = result.realPropreitorOwner.Contact__r.LastName;
      this.realPropreiotorfields.secondLastName = result.realPropreitorOwner.Second_Last_Name__c;
      this.realPropreiotorfields.nationality = result.realPropreitorOwner.Nationality__c;
      this.realPropreiotorfields.countryOfBirth = result.realPropreitorOwner.Country_of_Birth__c;
      this.realPropreiotorfields.stateOfBirth =result.realPropreitorOwner.State_of_Birth__c;
      this.realPropreiotorfields.nationalID = result.realPropreitorOwner.National_ID_Passport__c;
      this.realPropreiotorfields.phoneNum = result.realPropreitorOwner.Contact__r.Phone;
      this.realPropreiotorfields.gender = result.realPropreitorOwner.Gender__c;
      this.realPropreiotorfields.country = result.realPropreitorOwner.Contact__r.MailingCountry;
      // this.realPropreiotorfields.street = result.realPropreitorOwner.Contact__r.MailingStreet;
      this.realPropreiotorfields.city = result.realPropreitorOwner.Contact__r.MailingCity;
      this.realPropreiotorfields.state = result.realPropreitorOwner.Contact__r.MailingState;
      this.realPropreiotorfields.zipCode = result.realPropreitorOwner.Contact__r.MailingPostalCode;
      this.realPropreiotorfields.politicalyExpose = result.realPropreitorOwner.Politically_Exposed__c;
  
      const mailingStreetValue = result.realPropreitorOwner.Contact__r.MailingStreet;
      const values = mailingStreetValue.split(';');
      //console.log('at 733 apex'+values.length);
      this.realPropreiotorfields.street = values.length > 0 ? values[0] : '';
      //console.log('at 735 apex'+ this.realPropreiotorfields.street);
      this.realPropreiotorfields.houseNumberExternal = values.length > 1 ? values[1] : '';
      this.realPropreiotorfields.houseNumberInternal = values.length > 2 ? values[2] : '';
      this.realPropreiotorfields.neighborhood = values.length > 3 ? values[3] : '';
      
      this.getStateListForReal();
      this.getStateofBirthListForReal();
      this.realPropreiotorfields.phoneCountry = result.realPropreitorOwner.Contact__r.Mobile_Country_Code__c.slice(0, 2);;
      //console.log('in 981 phone country:'+this.realPropreiotorfields.phoneCountry );
      this.disableNextButton = false;
      }
    //   }else{
    //     this.disableNextButton = true;
    //     this.hidelabel();
    //   }
      //resource provider owner
     // console.log('resource provider'+JSON.stringify(result.resourcesProviderOwner));
      if(result.resourcesProviderOwner !== undefined){
        this.showResourceProviderFields = true;
       // this.getValue = this.getValue[0].value;
       this.getValue='Yes';
      this.resourceProviderfields.firstName = result.resourcesProviderOwner.Contact__r.FirstName;
      this.resourceProviderfields.middleName = result.resourcesProviderOwner.Contact__r.Middle_Name__c;
      this.resourceProviderfields.lastName = result.resourcesProviderOwner.Contact__r.LastName;
      this.resourceProviderfields.secondLastName = result.resourcesProviderOwner.Second_Last_Name__c;
      this.resourceProviderfields.nationality = result.resourcesProviderOwner.Nationality__c;
      this.resourceProviderfields.countryOfBirth = result.resourcesProviderOwner.Country_of_Birth__c;
      this.resourceProviderfields.stateOfBirth =result.resourcesProviderOwner.State_of_Birth__c;
      this.resourceProviderfields.nationalID = result.resourcesProviderOwner.National_ID_Passport__c;
      this.resourceProviderfields.phoneNum = result.resourcesProviderOwner.Contact__r.Phone;
      this.resourceProviderfields.gender = result.resourcesProviderOwner.Gender__c;
      this.resourceProviderfields.occupation = result.resourcesProviderOwner.Occupation__c;
      this.resourceProviderfields.email = result.resourcesProviderOwner.Contact__r.Email;
      this.resourceProviderfields.dateOfBirth = result.resourcesProviderOwner.Date_of_Birth__c;
      this.resourceProviderfields.country = result.resourcesProviderOwner.Contact__r.MailingCountry;
      //this.resourceProviderfields.street = result.resourcesProviderOwner.Contact__r.MailingStreet;
      this.resourceProviderfields.city = result.resourcesProviderOwner.Contact__r.MailingCity;
      this.resourceProviderfields.state = result.resourcesProviderOwner.Contact__r.MailingState;
      this.resourceProviderfields.zipCode = result.resourcesProviderOwner.Contact__r.MailingPostalCode;
      this.resourceProviderfields.politicalyExpose = result.resourcesProviderOwner.Politically_Exposed__c; 
      this.resourceProviderfields.resourceRFC = result.resourcesProviderOwner.Individual_Tax_Id__c;
      this.resourceProviderfields.serialNumber = result.resourcesProviderOwner.Applicant_Serial_Number__c;
      const mailingStreetValue = result.resourcesProviderOwner.Contact__r.MailingStreet;
      const values = mailingStreetValue.split(';');
      //console.log('at 733 apex'+values.length);
      this.resourceProviderfields.street = values.length > 0 ? values[0] : '';
      this.resourceProviderfields.houseNumberExternal = values.length > 1 ? values[1] : '';
      this.resourceProviderfields.houseNumberInternal = (values.length > 2 && values[2] !== '#NA') ? values[2] : '';
      this.resourceProviderfields.neighborhood = values.length > 3 ? values[3] : '';

   //   component.set("v.neighborhoodVal", splitValues[3] !== undefined ? splitValues[3] : splitValues[2]);
      if( this.resourceProviderfields.houseNumberInternal == ''|| this.resourceProviderfields.houseNumberInternal == undefined){
        this.variantResourcehouseNumberInternal = 'label-hidden';
      }else{
        this.variantResourcehouseNumberInternal = '';
       } 

      
      this.getStateListForResources();
     // this.getStateofBirthListForResources();
     // this.resourceProviderfields.phoneCountry = result.resourcesProviderOwner.Contact__r.Mobile_Country_Code__c.slice(0, 2);;
     console.log('in 1367'+this.resourceProviderfields.serialNumber);
      if(this.resourceProviderfields.serialNumber !== undefined){
        this.showSerialNumberField = true;
        this.firmaValue = 'Yes';
      console.log('at firmaValue' + this.firmaValue);

        this.disableNextButton = false;
      }else{
        console.log('at firmaValue 1375');

        this.firmaValue = 'No';
        this.showSerialNumberField = false;
        this.disableNextButton = false;
      }
      //this.handledisableNextButton();
      this.disableNextButton = false;
      //console.log('disble next sectio '+this.disableNextButton);
      }
      else if(result.realPropreitorOwner === undefined && result.resourcesProviderOwner == undefined){
       // console.log('disble next sectio 1'+this.disableNextButton);
        this.getValue = '';
        this.disableNextButton = true;
      }else{
        this.getValue = 'No';
      
       this.disableNextButton = false;
      // this.getValue='No'
      }
      if(result.owner !== undefined){
        this.ownerData = result.owner;
        this.ownerfields.firstName = result.owner.Contact__r.FirstName;
        this.ownerfields.middleName = result.owner.Contact__r.Middle_Name__c;
        this.ownerfields.lastName = result.owner.Contact__r.LastName;
        this.ownerfields.secondLastName = result.owner.Second_Last_Name__c
        this.ownerfields.ofOwnership =result.owner.of_Ownership__c;
        this.ownerfields.politicalyExpose =result.owner.Politically_Exposed__c;
        this.ownerfields.rfc = result.owner.Individual_Tax_Id__c;
        this.ownerfields.politicalyExpose = result.owner.Politically_Exposed__c;
        for (let key in this.ownerfields) {
            
        //   console.log(' fetching state list:' + !this.ownerfields[key]);
        //   console.log(' fetching NAME:' + key);
          if (key !== 'politicalyExpose' && !this.ownerfields[key] && key !== 'ownerNumber' && key !== 'middleName') {
              this.disableNextButton = true;
             // console.log('Fetching value:1249' );

              break; // No need to continue checking if one field is blank
          }
      }
    }
    //need to uncomment once we are back with owner section commented for now as it was disabling button
    //   }else {  
    //       this.disableNextButton = true;
    //   }
      // Ownersec
     for (const ownerNumber in result.ownersecOwners) {
       // console.log('Im inside the ownersec for loop' + JSON.stringify(JSON.stringify(result.ownersecOwners)));
      if (result.ownersecOwners.hasOwnProperty(ownerNumber)) {
       // console.log('owner num in get ownersecdata: '+ JSON.stringify(result.ownersecOwners[ownerNumber]));
        const ownersecOwner = result.ownersecOwners[ownerNumber];
        // Set the field values for ownersec
        const ownersecData = {
            ownerFirstName: ownersecOwner.Contact__r.FirstName,
            ownerLastName: ownersecOwner.Contact__r.LastName,
            ownerMiddleName: ownersecOwner.Contact__r.Middle_Name__c,
            ownerSecondLastName: ownersecOwner.Second_Last_Name__c,
            ownerRFC: ownersecOwner.Individual_Tax_Id__c,
            owenerPercentage: ownersecOwner.of_Ownership__c,
            owenerPoliticalyExpose: ownersecOwner.Politically_Exposed__c,
            ownerNumber: ownerNumber,
            ownerFirstNameVariant: ownersecOwner.Contact__r.FirstName ? '' : 'label-hidden',
            ownerLastNameVariant: ownersecOwner.Contact__r.LastName ? '' : 'label-hidden',
            ownerMiddleNameVariant: ownersecOwner.Contact__r.Middle_Name__c ? '' : 'label-hidden',
            ownerSecondLastNameVariant: ownersecOwner.Second_Last_Name__c ? '' : 'label-hidden',
            ownerRFCVariant: ownersecOwner.Individual_Tax_Id__c ? '' : 'label-hidden',
            owenerPercentageVariant: ownersecOwner.of_Ownership__c ? '' : 'label-hidden'
        };
        this.ownerCounter++;
        if(ownerNumber == 4)
        {
           // console.log('on load owners length:'+ ownerNumber);
            this.checkOwnerlength = false;
        } 
        this.owners.push(ownersecData);
        //console.log('ownersecData:'+ JSON.stringify(ownersecData));
     }
        // Push the ownersecData to this.owners
        
     }
      this.hidelabel();
     // this.handledisableNextButton();
     
 
     // this.disableNextButton = false;
    }
        @api //method to enable and disable nextbutton 
        handledisableNextButton(){
            this.currentData = {};
            let isVaild = false;
            const allValid = [...this.template.querySelectorAll('lightning-input,lightning-combobox,lightning-radio-group')]
                    .reduce((validSoFar, inputCmp) => {
                        let isReuqired = inputCmp.required;
                        let fieldName = inputCmp.name;
                        let value = inputCmp.type === 'checkbox' ? inputCmp.checked : inputCmp.value;
                        this.currentData[fieldName] = value;
                        isVaild = isReuqired ? !!value : true;
                    return validSoFar && isVaild;
                },true);
                    this.disableNextButton = !allValid; 
                
                // this.hideLabelForResource();
                }
    @api
    handleCheckRequireFields(){
        //console.log('in handle required field value 664--');
        this.currentData = {};
        const allValid = [...this.template.querySelectorAll('lightning-input,lightning-combobox')]
                .reduce((validSoFar, inputCmp) => {
                    let isVaild = false;
                    let value = inputCmp.type === 'checkbox' ? inputCmp.checked : inputCmp.value;
                    let isReuqired = inputCmp.required;
                    let fieldName = inputCmp.name;
                    this.currentData[fieldName] = value;
                    isVaild = isReuqired ? !!value : true;
                    //console.log('in handle required field value 665--' + isVaild);
                    //console.log('fieldName 665--' + fieldName);
                    if(!isVaild){
                        //console.log('im in if of required fields');
                        this.disableNextButton = true;
                        inputCmp.checkValidity();
                        inputCmp.setCustomValidity(this.label.errorMessage);
                        inputCmp.reportValidity();
                    } else {
                        //console.log('im in else of required fields');
                        this.disableNextButton = false;
                        inputCmp.setCustomValidity('');
                        inputCmp.reportValidity();
                    }

                    if(inputCmp.name == 'resourcesDateOfBirth') {
                        if(value != null) {
                            var isUnder18YearsOld = this.isUnder18YearsOld(new Date(value));
            
                            if(isUnder18YearsOld){
                                inputCmp.setCustomValidity(GC_OCA_ErrorMessage_Age);
                                inputCmp.reportValidity();
                                inputCmp.value = null;
                                isVaild = false;
                            } else {
                                inputCmp.setCustomValidity('');
                                inputCmp.reportValidity();
                            }
                        }
                    }

                    if(inputCmp.name == 'resourcesEmail') {
                        if(value != null) {
                            const isValidEmail = this.isValidEmail(value);            
                            if(!isValidEmail){
                                inputCmp.setCustomValidity(GC_OCA_InvalidEmailAddress);
                                inputCmp.reportValidity();
                                inputCmp.value = null;
                                isVaild = false;
                            } else {
                                inputCmp.setCustomValidity('');
                                inputCmp.reportValidity();
                            }
                        }
                    }

                    return validSoFar && isVaild && inputCmp.checkValidity();
                }, true);
        return allValid;
       
    }
    handleNextButton() {
        let allvalid = this.handleCheckRequireFields(); 
		if((!allvalid)) {
           // console.log('allvalid on next button'+allvalid); 
			const event = new ShowToastEvent({
				variant: 'error',
				title: this.label.applicationTitle,
				message:this.label.toastErrorMessage,
			});
           
                this.dispatchEvent(event);
                this.disableNextButton = true;
         } 
        else if(this.isPhoneValidReal === false || this.isPhoneValidResource === false){
            this.template.querySelectorAll('lightning-input').forEach(element => { 
                if(element.name == 'realPhoneNum' && this.isPhoneValidReal === false ) {
                    //console.log('phoneInput on next button 1251'); 
                    element.setCustomValidity(this.label.Phone_Invalid_Error);
                    element.reportValidity();
                } 
                else if(element.name == 'resourcesphoneNum' && this.isPhoneValidResource === false)
                {
                    //console.log('phoneInput on next button 1257'); 
                    element.setCustomValidity(this.label.Phone_Invalid_Error);
                    element.reportValidity();
                }  
            });
            const event = new ShowToastEvent({
				variant: 'error',
				title: this.label.applicationTitle,
				message: this.label.Phone_Invalid_Error,
			});
			this.dispatchEvent(event); 
        }      
        else if(this.isCurfValid === true ){
            this.template.querySelectorAll('lightning-input').forEach(element => { 
                if(element.name == 'resourcesNationalId' && this.isCurfValid === true ) {
                    //console.log('phoneInput on next button 1251'); 
                    element.setCustomValidity(this.label.eighteenDigitError);
                    element.reportValidity();
                } 
        });
        const event = new ShowToastEvent({
            variant: 'error',
            title: this.label.applicationTitle,
            message: this.label.eighteenDigitError,
        });
        this.dispatchEvent(event); 
      }  else if(this.isRFCValid === true ){
        this.template.querySelectorAll('lightning-input').forEach(element => { 
            if(element.name == 'resourcesRFC' && this.isRFCValid === true ) {
                //console.log('phoneInput on next button 1251'); 
                element.setCustomValidity(this.label.thirteenDigitError);
                element.reportValidity();
            } 
    });
    const event = new ShowToastEvent({
        variant: 'error',
        title: this.label.applicationTitle,
        message: this.label.thirteenDigitError,
    });
    this.dispatchEvent(event); 
  }
        else {
        this.isLoading = true;
        this.callApexMethod();  
        this.disableNextButton = false;  
        //console.log('check field name4--'+customEvent);
       
    }
   }
    handlePrevScreen(){
        const customEvent = new CustomEvent("goBack", {
            detail: { message:'false' }
        });
        this.dispatchEvent(customEvent);
    }
    //added to hide label when select yes 
    hideLabelForResource(){
        const fieldsWithBlankValuesForResources = Object.entries(this.resourceProviderfields)
        .filter(([fieldName, fieldValue]) => fieldValue === '' || fieldValue === undefined || fieldValue === null)
        .map(([fieldName]) => fieldName);
         this.setResourceProviderVariant(fieldsWithBlankValuesForResources);
    }

    checkFieldValidation(event){
        //console.log('in 1007');
        const regex = /^[a-zA-Z0-9]+$/;
        var value = event.target.value;
        var name =  event.target.name;
        var containsAlphaNum = value.match(regex);
        // console.log('containsAlphaNum' + containsAlphaNum);
        if(name ==='resourcesRFC'){
           if(value === null || value === ''){
            this.isRFCValid = true;
            event.target.checkValidity();
            event.target.setCustomValidity(this.label.errorMessage);
            event.target.reportValidity();
            }else if(containsAlphaNum == null){
            this.isRFCValid = true;
            event.target.checkValidity();
            event.target.setCustomValidity(this.label.thirteenDigitError);
            event.target.reportValidity();
           }else{
            this.isRFCValid = false;
            event.target.checkValidity();
            event.target.setCustomValidity('');
            event.target.reportValidity();
            }
        }
        if(name ==='resourcesNationalId'){
            // console.log('im here 1453');
            this.curpMinLength = '18';
            if(value === null || value === ''){
                this.isCurfValid = true;
             event.target.checkValidity();
             event.target.setCustomValidity(this.label.errorMessage);
             event.target.reportValidity();
             }else if(containsAlphaNum == null){
                this.isCurfValid = true;
             event.target.checkValidity();
             event.target.setCustomValidity(this.label.eighteenDigitError);
             event.target.reportValidity();
            }else if(containsAlphaNum[0].length < 18){
                this.isCurfValid = true;
                event.target.checkValidity();
                event.target.setCustomValidity(this.label.eighteenDigitError);
                event.target.reportValidity();
            }
            else{
                this.isCurfValid = false;

             event.target.checkValidity();
             event.target.setCustomValidity('');
             event.target.reportValidity();
             }
         }
        if (name === 'resourcesEmail') {
            if (value) {
                const isValidEmail = this.isValidEmail(value);

                if (!isValidEmail) {
                    this.setFieldError('resourcesEmail', this.label.GC_OCA_InvalidEmailAddress);
                    this.disableNextButton = true;
                } else {
                    this.clearFieldError('resourcesEmail');
                    this.disableNextButton = false;
                }
            } else {
                this.clearFieldError('resourcesEmail');
                this.disableNextButton = false;
            }
        }
		
    }
    
}