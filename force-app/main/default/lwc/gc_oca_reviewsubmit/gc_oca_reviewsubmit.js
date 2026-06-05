import { LightningElement,api,wire,track } from 'lwc';
// Calling Apex Methods start here
import getScreenSettings from '@salesforce/apex/GC_OCA_ApplicantInformationController.getApplicantScreenDetails';
import getSaveSettings from '@salesforce/apex/GC_OCA_ApplicantInformationController.saveInformation';
import getSubmitApplication from '@salesforce/apex/GC_OCA_ApplicantInformationController.submitApplication';
import getTermsAndConditions from '@salesforce/apex/GC_OCA_TermsAndConditionsController.getInitializationDataDual';
import getFiles from '@salesforce/apex/GC_OCA_Global_FileUploadController.getFiles'; 
import queryOwnerList from '@salesforce/apex/GC_OnlineCreditAppController.queryOwnerList'; 
import getRetailRecordType from '@salesforce/apex/GC_OCA_ApplicantInformationController.isThisOCAOfRetailType'; 
import generatePdfFromSignAndSubmit from '@salesforce/apex/GC_OCA_TermsAndConditionsController.generatePdfFromSignAndSubmit';
import getSignedDisclosureDoc from '@salesforce/apex/GC_OCA_TermsAndConditionsController.getSignedDisclosureDoc';
import getSignDisclosurePdf from '@salesforce/apex/GC_OCA_TermsAndConditionsController.getSignDisclosurePdf';
import createAttachmentOnOCA from '@salesforce/apex/GC_OCA_TermsAndConditionsController.CreateAttachmentOnOCA';
import getSignAgreementRecord from '@salesforce/apex/GC_OCA_TermsAndConditionsController.getSignAgreementRecord';
import getCatCardCustomerAgreement from '@salesforce/apex/GC_OCA_TermsAndConditionsController.getCatCardCustomerAgreement';
import { ShowToastEvent } from 'lightning/platformShowToastEvent'; // US:49554 added by harshdeep
import getCountryData from '@salesforce/apex/GC_OCA_ApplicantInformationController.getCurrentUserCountryData';
// Calling Custom Labels start here
import save_exit from '@salesforce/label/c.GC_OCA_Button_Label_Save_And_Exit';
import save from '@salesforce/label/c.GC_OCA_Button_Label_Save_And_Exit';
import GC_OCA_Review_and_Sign from '@salesforce/label/c.GC_OCA_Review_and_Sign';
import GC_OCA_Review_Summary from '@salesforce/label/c.GC_OCA_Review_Summary';
import GC_OCA_Required_Fields from '@salesforce/label/c.GC_OCA_Required_Fields';
import GC_OCA_Business_Information_Title from '@salesforce/label/c.GC_OCA_Business_Information_Title';
import GC_OCA_Gross_Annual_Revenue from '@salesforce/label/c.GC_OCA_Gross_Annual_Revenue';
import GC_OCA_Field_Label_Federal_Tax_ID_Number from '@salesforce/label/c.GC_OCA_Field_Label_Federal_Tax_ID_Number';
import GC_OCA_Business_Type from '@salesforce/label/c.GC_OCA_Business_Type';
import GC_OCA_Field_Label_Industry from '@salesforce/label/c.GC_OCA_Field_Label_Industry';
import GC_OCA_Business_Name from '@salesforce/label/c.GC_OCA_Business_Name';
import GC_OCA_Field_Label_Doing_Business_As from '@salesforce/label/c.GC_OCA_Field_Label_Doing_Business_As';
import GC_OCA_Number_Of_Workers from '@salesforce/label/c.GC_OCA_Number_Of_Workers';
import GC_OCA_Business_Contact_Section_2_title from '@salesforce/label/c.GC_OCA_Business_Contact_Section_2_title';
import GC_OCA_Main_Office_or_Headquarters from '@salesforce/label/c.GC_OCA_Main_Office_or_Headquarters';
import GC_OCA_Primary_Applicant_Summary_Title from '@salesforce/label/c.GC_OCA_Primary_Applicant_Summary_Title';
import GC_OCA_Dual_CoAppInfo_Heading from '@salesforce/label/c.GC_OCA_Dual_CoAppInfo_Heading';
import GC_OCA_Financing_Requirements_Title from '@salesforce/label/c.GC_OCA_Financing_Requirements_Title';
import GC_OCA_Business_Contact_Section_3_title from '@salesforce/label/c.GC_OCA_Business_Contact_Section_3_title';
import GC_OCA_Applicant_Information_Title from '@salesforce/label/c.GC_OCA_Applicant_Information_Title';
import GC_OCA_Name from '@salesforce/label/c.GC_OCA_Name';
import GC_OCA_Primary_Applicant_Address from '@salesforce/label/c.GC_OCA_Primary_Applicant_Address';
import GC_OCA_Sign_and_Submit_CA_Disclosure from '@salesforce/label/c.GC_OCA_Sign_and_Submit_CA_Disclosure';
import GC_OCA_Label_Submit from '@salesforce/label/c.GC_OCA_Label_Submit';
import GC_OCA_SubmitApplication from '@salesforce/label/c.GC_OCA_SubmitApplication';
import GC_OCA_Primary_Applicant_PreAddress from '@salesforce/label/c.GC_OCA_Primary_Applicant_PreAddress';
import GC_OCA_Open_End_Commercial_Financing_Disclosure_Newyork from '@salesforce/label/c.GC_OCA_Open_End_Commercial_Financing_Disclosure_NewYork';
import GC_OCA_Open_End_Commercial_Financing_Disclosure_California from '@salesforce/label/c.GC_OCA_Open_End_Commercial_Financing_Disclosure';
import GC_OCA_Itemization_of_Amount_Financed from '@salesforce/label/c.GC_OCA_Itemization_of_Amount_Financed';
import GC_OCA_Financial_Disclosure_Document from '@salesforce/label/c.GC_OCA_Financial_Disclosure_Document';
import GC_OCA_Field_Label_CoApplicant from '@salesforce/label/c.GC_OCA_Field_Label_CoApplicant';
import GC_OCA_Field_Label_CoSigner from '@salesforce/label/c.GC_OCA_Field_Label_CoSigner';
import GC_OCA_Field_Label_FirstName from '@salesforce/label/c.GC_OCA_Field_Label_CoApplicant_First_Name';
import GC_OCA_Field_Label_SecondLastName from '@salesforce/label/c.GC_OCA_Field_Label_Second_Last_Name';
import GC_OCA_Field_Label_LastName from '@salesforce/label/c.GC_OCA_Field_Label_CoApplicant_Last_Name';
import GC_OCA_Field_Label_BusinessName from '@salesforce/label/c.GC_OCA_Field_Label_CoApplicant_Business_Name';
import GC_OCA_Field_Label_Email from '@salesforce/label/c.GC_OCA_Field_Label_CoApplicant_Email';
import GC_OCA_Field_Label_OwnershipPct from '@salesforce/label/c.GC_OCA_Field_Label_CoApplicant_Ownership_Pct';
import GC_OCA_Add_CoApplicant from '@salesforce/label/c.GC_OCA_Add_CoApplicant';
import GC_OCA_Add_CoApplicant_Rv from '@salesforce/label/c.GC_OCA_Add_CoApplicant_Rv';// AU:70440
import GC_OCA_Dual_Coapplicant1 from '@salesforce/label/c.GC_OCA_Dual_Coapplicant1';
import GC_OCA_Label_Signature from '@salesforce/label/c.GC_OCA_Label_Signature';
import GC_OCA_SignDocument from '@salesforce/label/c.GC_OCA_SignDocument';
import GC_OCA_Dual_Yes from '@salesforce/label/c.GC_OCA_Dual_Yes';
import requiredFieldMissing from "@salesforce/label/c.GC_OCA_Required_Field_Error_Message";
import IndicateInPerson from '@salesforce/label/c.GC_OCA_IndicateInPerson';// US:49554 
import IndicateOnline from '@salesforce/label/c.GC_OCA_IndicateOnline';
import GC_OCA_IDVUnsupportedbusinesstypes from "@salesforce/label/c.GC_OCA_IDVUnsupportedbusinesstypes"; //US - 69855
import GC_OCA_Business_Purpose_Declaration_Hyperlink from '@salesforce/label/c.GC_OCA_Business_Purpose_Declaration_Hyperlink';



export default class Gc_oca_reviewsubmit extends LightningElement { 
	@api sectionDetail;
    @api ocaDataObj;
    @api accountObj;
    @api primaryOwner;
    @api tcs;
    @track catCardTcs;
    sectionDetailUpdated ;
	@api index;
    @api currentIndex;
    @api ocaRegistration;
    @api nextsectionLabel;
	@track screenData;
    @track ocaWrapper;
	@api displayScreen = false;
    @api screenName ;
    @api componentName = 'ReviewSubmit' ; 
    @track fieldLabel;
    @track fieldValue;
    @track GrossAnnualRevenue = false;
    @track FederalTaxIDNumber =false;
    currentData = {};
    @track containsCAandNY;
    @track containsCalifornia = false;
    @track fileNames = [];
    @track fileNamesFin = [];
    @track ocaCoApplicants = [];
    @api ocaCoApplicantIndividual = [];
    @api ocaCoApplicantBusiness = [];
    @track displayCoApplicantIndividual = false;
    @track displayCoApplicantBusiness = false;
    @track displayCoApplicantSection = false;
    @track recordTypeName;
    @track isRetail = false;
    @track isLoading = false; // Property to control spinner visibility
    @track methodName;
    @track CADisclosureLink1Clicked = false;
    @track CADisclosureLink2Clicked = false;
    @track financialDisclosureSignature = '';
    @track CADisclosureSignAdded = false;
    @track signButtonClicked = false;
    @track signedName;
    @track checked;
    @track sectionNameFin;
    @track sectionNameApp;
    @track displayPreviousAddress =false;
    @track isJointAppValue;
    @track indicateOCAValue;
    catCardCustomerAgreement;
    ocaOwner;
    ocaBusinessPurposeDeclarationAgreement = false; // Added under 65175
    isDocVerfStatus = false;
    isAULocale = false; // Added for AU 83996
    label = {
        save_exit,
        save,
        GC_OCA_Review_and_Sign,
        GC_OCA_Review_Summary,
        GC_OCA_Required_Fields,
        GC_OCA_Business_Information_Title,
        GC_OCA_Primary_Applicant_Summary_Title,
        GC_OCA_Dual_CoAppInfo_Heading,
        GC_OCA_Financing_Requirements_Title,
        GC_OCA_Label_Submit,
        GC_OCA_Gross_Annual_Revenue,
        GC_OCA_Field_Label_Federal_Tax_ID_Number,
        GC_OCA_Business_Type,
        GC_OCA_Field_Label_Industry,
        GC_OCA_Business_Name,
        GC_OCA_Field_Label_Doing_Business_As,
        GC_OCA_Number_Of_Workers,
        GC_OCA_Business_Contact_Section_2_title,
        GC_OCA_Business_Contact_Section_3_title,
        GC_OCA_Main_Office_or_Headquarters,
        GC_OCA_Applicant_Information_Title,
        GC_OCA_Name,
        GC_OCA_Primary_Applicant_Address,
        GC_OCA_Sign_and_Submit_CA_Disclosure,
        GC_OCA_Primary_Applicant_PreAddress,
        GC_OCA_Open_End_Commercial_Financing_Disclosure_Newyork,
        GC_OCA_Open_End_Commercial_Financing_Disclosure_California,
        GC_OCA_Itemization_of_Amount_Financed,
        GC_OCA_Financial_Disclosure_Document,
        GC_OCA_Field_Label_CoApplicant,
        GC_OCA_Field_Label_CoSigner,
        GC_OCA_Field_Label_FirstName,
        GC_OCA_Field_Label_SecondLastName,
        GC_OCA_Field_Label_LastName,
        GC_OCA_Field_Label_BusinessName,
        GC_OCA_Field_Label_Email,
        GC_OCA_Field_Label_OwnershipPct,
        GC_OCA_Add_CoApplicant,
        GC_OCA_Add_CoApplicant_Rv, //AU:70440
        GC_OCA_Dual_Coapplicant1,
        GC_OCA_Label_Signature,
        GC_OCA_SignDocument,
        GC_OCA_Dual_Yes,
        IndicateInPerson,
        GC_OCA_Business_Purpose_Declaration_Hyperlink,
        IndicateOnline,
        GC_OCA_SubmitApplication,
        //GC_OCA_CatCard_Terms_And_Conditions
};
    isInputField(field){
        return true;
    }

    isPickList(){
        return true;
    }

    isMutiPickList(){
        return true;
    }

	connectedCallback() {
        if(this.index === this.currentIndex){
            this.initializeScreen();
           // this.checkIDVerificationEnabled();

        }
    }
    renderedCallback() {
       // console.log('section detail '+JSON.stringify(this.sectionDetail));

    }

    handleChange(event) {
        let targetId = event.target.dataset.targetId;
        // console.log('check field name3--'+event.target.name);
        // console.log('check field name3 val--'+event.detail.value);
        // console.log('check targetId--'+targetId);
        var fieldName = event.target.name;
        var fieldValue = event.detail.value;
          if(fieldName == 'isJointApp__c'){
            this.isJointAppValue = event.target.checked
        }
           

        //  Check if the element is a checkbox
        if (event.target.type === 'checkbox') {
            if(fieldName == 'Cat_Card_Customer_Agreement_Acceptance__c'){
                this.catCardCustomerAgreement = event.target.checked
            }else{
                this.sectionDetail.fieldDisplayList[targetId].fieldValue = event.target.checked;
                this.sectionDetail.fieldDisplayList[targetId].booleanValue = event.target.checked;
                // this.checked = event.target.checked;
            }
            /* START 65175: Added this condition to check Business Purpose Agreement */
            if(fieldName == 'Business_Purpose_Declaration_Agreement__c'){
                this.ocaBusinessPurposeDeclarationAgreement = event.target.checked
            }else{
                this.sectionDetail.fieldDisplayList[targetId].fieldValue = event.target.checked;
                this.sectionDetail.fieldDisplayList[targetId].booleanValue = event.target.checked;
                // this.checked = event.target.checked;
            }
            /* END 65175: Added this condition to check Business Purpose Agreement */

        }else {
            // console.log('Field Value --', event.detail.value);
            if(fieldName == 'signedName'){
                this.signedName = fieldValue;
            }
            // US:49544 added by harshdeep
            else if(fieldName == 'Application_Method__c')
            {
            if(fieldValue ==  IndicateInPerson){
                this.indicateOCAValue = 'In person';
            }
            else if(fieldValue ==  IndicateOnline)
            {
                this.indicateOCAValue = 'Online';
            }
            else{
                this.indicateOCAValue = '';
            }
            }
            else{
                this.sectionDetail.fieldDisplayList[targetId].fieldValue = event.detail.value;
            }
        }     
        
         //console.log('check old param--'+JSON.stringify(this.sectionDetail.fieldDisplayList));

    }


    @api
    handleCheckRequireFields() {
        // console.log('In handleCheckRequireFields --');

        try {
            const allValid = [...this.template.querySelectorAll('lightning-input, lightning-combobox,lightning-radio-group')]
                .reduce((validSoFar, inputCmp) => {
                    let isValid = false; // Initialize isValid

                    let value = inputCmp.type === 'checkbox' ? inputCmp.checked : inputCmp.value; // Correctly handle checkboxes
                    let fieldName = inputCmp.name; // Ensure the field name is accessed
                    // console.log('fieldname is=' + fieldName);
                    this.currentData[fieldName] = value; // Store field value in currentData

                    // Determine validity based on the input component and its type
                    if (inputCmp.required) {
                        if (inputCmp.type === 'checkbox') {
                            isValid = value; // Checkboxes are valid if they are checked (true)
                        } 
                        else {
                            isValid = !!value; // Others are valid if they have a value
                            //console.log('contain the value:' + value);
                        }
                    } 
                    else if(fieldName == 'Application_Method__c')
                    {
                        isValid = !!value;
                    }
                    else {
                        isValid = true; // If not required, it's always valid
                    }

                     //console.log(`Component: ${inputCmp.name}, Is Valid: ${isValid}`);

                    // Handle custom validity and report validity issues
                    if (!isValid) {
                        inputCmp.setCustomValidity('This field is required');
                        inputCmp.reportValidity();
                    } else {
                        inputCmp.setCustomValidity('');
                        inputCmp.reportValidity();
                    }

                    return validSoFar && isValid && inputCmp.checkValidity(); // Return combined validity
                }, true);

            return allValid; // Returns if all fields are valid
        } catch (error) {
            //console.error('Error during handleCheckRequireFields:', error); // Log the error
            return false; // Default behavior on error
        }
    }

    @api getSectionData(){
        // console.log({'objectApiName':this.sectionDetail.objectApiName , 'data':this.currentData, 'sectionApiName' : this.sectionDetail.sectionApiName});
        return {'objectApiName':this.sectionDetail.objectApiName , 'data':this.currentData, 'sectionApiName' : this.sectionDetail.sectionApiName};
    }

    get sectionTitle(){
        if(this.sectionDetail){
            let customLabel = getLabel(this.sectionDetail.sectionApiName);
            if(customLabel !== ""){
                return customLabel;
            }else{
                return this.sectionDetail.sectionTitle;
            }
        }
        return "";
    }

	submitApplication(event) {
        let allValid  =  this.handleCheckRequireFields();
        console.log('check validation1--'+allValid );		 
		if(!allValid ) {
			  const event = new ShowToastEvent({
				variant: 'error',
				title: 'Online Application',
				message: requiredFieldMissing,
			});
			this.dispatchEvent(event); 
		} else {
            //  console.log('OCA ID --- '+this.ocaDataObj.Id);
            //  console.log('OCA ID --- '+JSON.stringify(this.ocaDataObj));

            const titleTCS = 'Cat TCS';
            const tcsInfo = this.tcs;
            const daid = '';
            const signedName = this.signedName;
            this.isLoading = true; 
            
            getSubmitApplication({
                isJointApp :this.isJointAppValue,
                indicateOCA :this.indicateOCAValue, // US:49554 added by harshdeep
                catCardCustomerAgreement : this.catCardCustomerAgreement,
                ocaBusinessPurposeDeclarationAgreement : this.ocaBusinessPurposeDeclarationAgreement,  // Added under 65175
                ocaId : this.ocaDataObj.Id,
                title : titleTCS, // US:62606 Added by harshdeep 
                tcs : tcsInfo,
                signName : this.signedName,
                doDocVerfStatusCall : this.isDocVerfStatus
            }).then(result => {
                console.log('check result' + JSON.stringify(result));
                console.log('check signedName' + JSON.stringify(signedName));
              // this.createAttachment(title, tcs, daid, signedName);
               this.isLoading = false; 
               this.handleNextScreen();
           //  this.hideSpinner = true;
       }).catch(error=>{
           this.isLoading = false; 
            console.log('error11--'+JSON.stringify(error));
        });
        }
    }

    initializeScreen() {

        getScreenSettings({
			screenName : this.componentName,
            ocaType : 'catcard'

		}).then(result => {
                if(this.index === this.currentIndex){
                    this.displayScreen = true;
                    //console.log('inside221--'+this.displayScreen );
                   // console.log('372####--', JSON.stringify(result ));
                }

         //   this.displayScreen = true;

            this.sectionDetail = result;
            this.sectionDetailUpdated = result;
            this.ocaWrapper = result.ocaWrapper;
            this.ocaDataObj = result.ocaDataObj;
            this.accountObj = result.accountSobj;
            this.primaryOwner =result.primaryOwner;
            /* START: captured AU Locale, Added for 83996 */
            const auLocale = this.ocaDataObj.OCA_Locale__c;
            this.isAULocale = auLocale.includes('en_AU');
            //console.log('check isAULocale--'+this.isAULocale);
            /* END: captured AU Locale, Added for 83996 */

                if(this.ocaDataObj.Account__r.BillingState === 'CA' ||this.ocaDataObj.Account__r.BillingState === 'NY'){
                    this.containsCAandNY = true;
                    if(this.ocaDataObj.Account__r.BillingState === 'CA'){
                        this.containsCalifornia = true;
                    }
                }else{
                    this.containsCAandNY = false;
                }
                //added by ankita for 60416 user story
                if (this.primaryOwner != '' && this.primaryOwner != null && this.primaryOwner != undefined){

                if (this.primaryOwner.Previous_Home_Country__c== ''|| this.primaryOwner.Previous_Home_Country__c== null || this.primaryOwner.Previous_Home_Country__c== undefined){
                    this.displayPreviousAddress = false;
                }else{
                    this.displayPreviousAddress = true;
                }
            }
            this.displayTermsAndConditions();
            this.displayCatCardCustomerAgreement();
            this.callGetFileMethod();
            this.callGetFileMethodFin();
            this.getQueryOwnerList();
            this.callGetRetailRecordType();
            this.checkCADisclosureLinks();
           this.checkIDVerificationEnabled();

        });
    }

    checkIDVerificationEnabled() {
       // console.log('Inside getcountrydata******-');
        getCountryData()
            .then(result => {            
                //var invalidBusinessTypes = GC_OCA_IDVUnsupportedbusinesstypes.split(';');//US 69855
                const locale = this.primaryOwner?.Online_Credit_Application__r?.OCA_Locale__c;
    
                const isIDVEnabled = result.Enable_IDV_ID_Verification__c === true;
                const isUSLocale = locale && locale.toLowerCase().includes('us');     

    // if (isIDVEnabled && isUSLocale  && !invalidBusinessTypes.includes(this.ocaOwner.Online_Credit_Application__r.Business_Type__c)) { //added AND condition US:69855
       
      // console.log('this.primaryOwner.Document_Verification_Trust_Status__c******-',this.primaryOwner.Document_Verification_Trust_Status__c);
       //    console.log('Inside if idv enabled******-');
       //    console.log('Inside this.ocaDataObj.Are_you_oca_owner__c******-',this.ocaDataObj.Are_you_oca_owner__c);
                
           if (
            isIDVEnabled && this.ocaDataObj.Are_you_oca_owner__c === true &&
            (this.primaryOwner.Document_Verification_Trust_Status__c === null || this.primaryOwner.Document_Verification_Trust_Status__c === undefined)
             ){
                this.isDocVerfStatus = true;
            }
            //console.log('Inside this.isDocVerfStatus******-',this.isDocVerfStatus);
         //}
     })
            .catch(error => {
             //  console.error('Error in getCountryData:', error);
            });
    }

    handleNextScreen() {
        // console.log('In handleNextScreen-');
        const ocaInfo = this.ocaWrapper;
        this.dispatchEvent(new CustomEvent('nextclicked', {
            detail: ocaInfo
        }));
    } 

    handlePrevScreen() {
        const ocaInfo = this.ocaWrapper;
        // console.log('Pre ocaInfo--'+JSON.stringify(ocaInfo));
        // console.log('Pre currentIndex--'+this.currentIndex);

        const previousSection = this.currentIndex - 1;

        this.dispatchEvent(new CustomEvent('prevclicked', {
            // detail: ocaInfo
            detail: { currentStep: previousSection }
        }));
    } 

    @api
    handleEdit(event) {
        // Handle the edit action
        // console.log('Edit button clicked');
        let index;
        const ocaInfo = this.ocaWrapper;
        // console.log('ocaInfo--'+JSON.stringify(ocaInfo));
        const source = event.target.dataset.source;
        // console.log('Edit action called from:', source);
        if (source == 'Business Information'){
            index = 0;
        }else if(source == 'Applicant Information'){
            index = 1;
        }else if(source == 'CoApplicant'){
            index = 1;
        }else if(source == 'Financing Requirement'){
            index = 2;
        }

        // console.log('index--'+index);

        if (index !== '' && index !== undefined) {
            this.dispatchEvent(new CustomEvent('editClicked', {
                detail:{ currentStep: index }
            })); 
            
        }
    }


    callGetFileMethodFin() {
        getFiles({ recordId: this.ocaDataObj.Id, uploadSection: 'OCA Fin Doc'})
            .then(result => {
                // console.log('check result fin-- '+JSON.stringify(result));
                    this.fileNamesFin = result.map(file => `${file.name}.${file.type}`);
            })
            .catch(error => {
                // console.log('Error fetching files:', error);
            });
    }

    callGetFileMethod() {
        getFiles({ recordId: this.ocaDataObj.Id, uploadSection: 'OCA ID' })
            .then(result => {
                // console.log('check result-- '+JSON.stringify(result));
                    this.fileNames = result.map(file => `${file.name}.${file.type}`);
            })
            .catch(error => {
                // console.log('Error fetching files:', error);
            });
    }

    displayTermsAndConditions() {
        getTermsAndConditions({
            dealerId: null,
            locale: this.ocaDataObj.OCA_Locale__c,
            OcAId:this.ocaDataObj.Id
            

		}).then(result => {
            //console.log('getTermsAndConditions result:', JSON.stringify(result, null, 2));
            this.tcs = result.tcs;
        }).catch(error=>{
            // console.log('error--'+error);

        });
    }

    displayCatCardCustomerAgreement() {
        getCatCardCustomerAgreement({
            langLocale: this.ocaDataObj.OCA_Locale__c,
		}).then(result => {
            this.catCardTcs = result.tcs;
			//console.log('check returned tcs' + JSON.stringify(result));
        }).catch(error=>{
            // console.log('error--'+error);
            // console.log('error11--'+JSON.stringify(error));
        });
    }

    getQueryOwnerList(){
        var primeOwnerList =[];
        let coApplicantsIndividual = [];
        let coApplicantsBusiness = [];

        queryOwnerList({
            ocaId :this.ocaDataObj.Id,
            isPrimary:false
        }).then(result => {
			// console.log('check returned owner list' + JSON.stringify(result));
            if (result.length>0){


                result.forEach(item => { 
                if (item.Co_Applicant_Type__c !='' && item.Co_Applicant_Type__c !=undefined && item.Is_Primary__c == false){

                    if(item.Co_Applicant_Type__c =='Individual'){
                        coApplicantsIndividual.push(item);
                        this.displayCoApplicantIndividual = true;
                        this.displayCoApplicantSection =true;
                        this.ocaCoApplicantIndividual = coApplicantsIndividual;
                    }else if(item.Co_Applicant_Type__c =='Business'){
                        coApplicantsBusiness.push(item);
                        this.displayCoApplicantBusiness = true;
                        this.displayCoApplicantSection =true;
                        this.ocaCoApplicantBusiness = coApplicantsBusiness;
                    }
                }
            });

            }
            
        }).catch(error=>{
            // console.log('error--'+error);
            // console.log('error55--'+JSON.stringify(error));


        });

    }

      // Combine and prepare co-applicants for rendering
    get combinedCoApplicants() {
        const combined = [...this.ocaCoApplicantIndividual.map(item => ({ ...item, isIndividual: true })), 
                            ...this.ocaCoApplicantBusiness.map(item => ({ ...item, isIndividual: false }))];

       // Add a displayIndex property starting from 1
        return combined.map((item, index) => ({ ...item, displayIndex: index + 1 }));
    }

    get signaturePlaceholder() {
        return "*" + this.label.GC_OCA_Label_Signature;
    }



    callGetRetailRecordType() {
        // console.log('check recordTypeId' + this.ocaDataObj.RecordTypeId);
        getRetailRecordType({
            ocaRecordTypeID: this.ocaDataObj.RecordTypeId
		}).then(result => {
            // console.log('check returned recordTypeName' + JSON.stringify(result));
            if(result == true){
                this.isRetail = true;
            }
        }).catch(error=>{
            // console.log('error--'+error);
            // console.log('error11--'+JSON.stringify(error));


        });
    }

    openFirstModel() {
        this.methodName = 'First';
        this.CADisclosureLink1Clicked = true;
        this.openPDF(this.methodName);
    }

    openSecondModel(){
        this.methodName = 'Second';
        this.CADisclosureLink2Clicked = true;
        this.openPDF(this.methodName);
    }

     // Helper method to open a PDF document
     async openPDF(methodName) {
        try {
            // console.log('methodName::::', methodName);
            // console.log('BillingState val::::', this.ocaDataObj.Account__r.BillingState);

            this.isLoading = true; 
            const result = await generatePdfFromSignAndSubmit({ ocaID: this.ocaDataObj.Id, methodName: methodName });
            if (result.docPublicUrl) {
                window.open(result.docPublicUrl, '_blank');
                // Using a unique window name to ensure a new window is opened
                // const windowName = `pdfWindow_${Date.now()}`;
                // window.open(result.docPublicUrl, windowName, '_blank');
                this.isLoading = false; 
            }
            this.isLoading = false; 
        } catch (error) {
            // console.error('Error opening PDF:', error);
            // console.error('Error opening PDF:', JSON.stringify(error));
            this.isLoading = false; 
        }
    }

    handleSign(event){
        const signDisclosureVal = event.target.value;

        // Update financialDisclosureSignature property
        this.financialDisclosureSignature = signDisclosureVal;

        // Check if the signature value is not null or an empty string
        if (signDisclosureVal && signDisclosureVal != '') {
            this.CADisclosureSignAdded = true;
        } else {
            this.CADisclosureSignAdded = false;
        }
    }

     // Method to update sign disclosure value
    async updateSignDisclosureVal() {
        // console.log('in updateSignDisclosureVal::::');

        try {
            const ocaId = this.ocaDataObj.Id;
            const signedValue = this.financialDisclosureSignature;
            const result = await getSignedDisclosureDoc({ ocaId, signedValue });
            // console.log(' result 525::::', JSON.stringify(result));
            this.callSignDisclosurePdf();

            // if (result) {
            //     this.callSignDisclosurePdf();
            // }
        } catch (error) {
            //console.error('Error updating sign disclosure value:', error);
        }
    }

    // Method to call sign disclosure PDF
    async callSignDisclosurePdf() {
        // console.log('in callSignDisclosurePdf::::');

        try {
            const ocaId = this.ocaDataObj.Id;
            this.isLoading = true; 
            const result = await getSignDisclosurePdf({ ocaId });
            // console.log('result::::', JSON.stringify(result));

            if (result && result.docPublicUrl) {
                this.isLoading = false; 
                this.signButtonClicked = true;
                window.open(result.docPublicUrl, '_blank');
            }
        } catch (error) {
            this.isLoading = false; 
            // console.error('Error calling sign disclosure PDF:', error);
        }
    }

    // Computed property that calculates whether the button should be enabled or disable
    get isButtonDisable() {
        const condition = this.CADisclosureLink1Clicked && this.CADisclosureLink2Clicked && this.CADisclosureSignAdded;
        // console.log('condition ==='+condition);
        return !condition;
    }

    
    // Computed property that calculates whether the button should be enabled or disable 
    get isSubmitButtonDisable() {
        const condition = this.CADisclosureLink1Clicked && this.CADisclosureLink2Clicked && this.CADisclosureSignAdded && this.signButtonClicked;
        // console.log('condition ==='+condition);
        return !condition;
    }

    async createAttachment(title, tcs, daid, signedName) {
        try {
            const result = await createAttachmentOnOCA({
                OcAId: this.ocaDataObj.Id,
                TCSInformation: tcs,
                title: title,
                daId: daid,
                signedName: signedName,
                blnSharebasicInfo: '',
            });
            // console.log('Response:::::',  JSON.stringify(result));
            
            
        } catch (error) {
            // Handle any errors
            // console.log('Error::::::', JSON.stringify(error));
        }
    }

    checkCADisclosureLinks() {
        getSignAgreementRecord({ ocaId: this.ocaDataObj.Id })
            .then((result) => {
                if (result === true) {
                    this.CADisclosureLink1Clicked = true;
                    this.CADisclosureLink2Clicked = true;
                }
            })
            .catch((error) => {
                // console.log('Error in checkCADisclosureLinks:', JSON.stringify(error));
            });
    }

}