import { LightningElement,api,wire,track } from 'lwc';
import getScreenSettings from '@salesforce/apex/GC_OCA_ApplicantInformationController.getApplicantScreenDetails';
import getSaveSettings from '@salesforce/apex/GC_OCA_ApplicantInformationController.saveInformation';
import save_exit from '@salesforce/label/c.GC_OCA_Button_Label_Save_And_Exit';
import save from '@salesforce/label/c.GC_OCA_Button_Label_Save_And_Exit';
import GC_OCA_Primary_Applicant_Summary_Title from '@salesforce/label/c.GC_OCA_Primary_Applicant_Summary_Title';
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";

export default class Gc_oca_applicantinformation_demographics extends LightningElement { 
	@api sectionDetail;
    sectionDetailUpdated ;
    encryptedData;
	@api index;
    @api currentIndex;
    @api nextsectionLabel;
	@track screenData;
    @track ocaWrapper;
	@api displayScreen = false;
    @api screenName ;
    @api componentName = 'Applicant Information - Demographics' ;
    currentData = {};

    label = {
        save_exit,
        save,
        GC_OCA_Primary_Applicant_Summary_Title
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

    isRadio(){
        return true;
    }

	connectedCallback() {
        this.initialiseScreen();
        // this.variantVal = "label-hidden";                          

    }


    get fileds(){
        let fields = [];
        let isInputField = true;
        let isPickList = false;
        let isMutiPickList = false;
        let isRadio = false;
        for(let fieldData of this.sectionDetail.fields){
            isPickList = fieldData.type === "PICKLIST";
            isMutiPickList = fieldData.type === "MULTIPICKLIST";
            isRadio = fieldData.type === "RADIO";
            isInputField = !(isPickList || isMutiPickList);
            fields.push({isInputField, isPickList, isMutiPickList, isRadio, fieldData});
        }
        return fields;
    }
    // method for form without edit form
    // handleChange(event){
    //     this.currentData[event.target.name] = event.target.value;
    // }
    // @api
    // handleCheckRequireFields() {

    //     const allValid = [...this.template.querySelectorAll('lightning-input, lightning-dual-listbox,lightning-combobox')]
    //         .reduce((validSoFar, inputCmp) => {
    //                     inputCmp.reportValidity();
    //                     return validSoFar && inputCmp.checkValidity();
    //         }, true);
    //     console.log(this.sectionDetail);
    //     return allValid;
    // }


    handleChange(event) {
        let targetId = event.target.dataset.targetId;
        const fieldName = this.sectionDetail.fieldDisplayList[targetId];

        //console.log('check field name3--'+event.target.name);
        //console.log('check field name3 val--'+event.detail.value);
        //console.log('check targetId--'+targetId);

    // Check if the element is a checkbox
    if (event.target.type === 'checkbox') {
        //console.log('Is Checked ---', event.target.checked);
        this.sectionDetail.fieldDisplayList[targetId].fieldValue = event.target.checked;
    } else {
        //console.log('Field Value --', event.detail.value);
        this.sectionDetail.fieldDisplayList[targetId].fieldValue = event.detail.value;

    }

    // if (event.detail.value == null || event.detail.value == ''|| event.detail.value == undefined){
    //     // console.log('variantVal Value if--',fieldName.variant);
    //     fieldName.variant = "label-hidden"; 
    //     this.sectionDetail.fieldDisplayList[targetId].variant = fieldName.variant;
    // }else {
    //     fieldName.variant = ""; 
    //     this.sectionDetail.fieldDisplayList[targetId].variant = fieldName.variant;
    // }

    //this.sectionDetail.fieldDisplayList[targetId].fieldValue = event.detail.value;
    //console.log('check old param--'+JSON.stringify(this.sectionDetail.fieldDisplayList));

    }


 

    @api
    handleCheckRequireFields(){
        this.currentData = {};
        const allValid = [...this.template.querySelectorAll('lightning-input,lightning-combobox')]
                .reduce((validSoFar, inputCmp) => {
                    let isVaild = false;
                    let value = inputCmp.value;
                    let isReuqired = inputCmp.required;
                    let fieldName = inputCmp.fieldName;
                    this.currentData[fieldName] = value;
                    isVaild = isReuqired ? !!value : true;
                    if(!isVaild){
                        inputCmp.checkValidity();
                        inputCmp.setCustomValidity('Required fields are missing');
                        inputCmp.reportValidity();
                    } else {
                        inputCmp.setCustomValidity('');
                        inputCmp.reportValidity();
                    }
                    
                    return validSoFar && isVaild && inputCmp.checkValidity();
                }, true);
        if(this.sectionDetail.contactRole){
            this.currentData['Contact_Role_Multi__c'] = this.sectionDetail.contactRole;
        }
        return allValid;
    }

    @api getSectionData(){
        //console.log({'objectApiName':this.sectionDetail.objectApiName , 'data':this.currentData, 'sectionApiName' : this.sectionDetail.sectionApiName});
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

	updateText(event) {
        if(this.showDemographics){
            // Save logic for demographic data
            return;
        }

        // application info save logic
        let allvalid =  this.handleCheckRequireFields();
        //console.log('check validation1--'+allvalid);		 
		if(!allvalid) {
			const event = new ShowToastEvent({
				variant: 'error',
				title: 'Online Application',
				message:
					'Required fields are missing',
			});
			this.dispatchEvent(event); 
		} else {
            //console.log('sectionDetail'+ this.sectionDetail);
            let saveSetting = {
                        screenDetailsData : JSON.stringify(this.sectionDetail)
                    };

                    saveSetting = btoa(JSON.stringify(saveSetting));

            getsignedEncryption({ token: saveSetting })
            .then((result) => {
            this.encryptedData = result;
                getSaveSettings({
                    token: this.encryptedData
                }).then(result => {

                
                    //let updatedResult = JSON.parse(JSON.stringify(result)).map(page => {
                    //  return page;
                    // });
                    //  this.currentIndex = this.currentIndex+1;
                    //console.log('check saved data' + JSON.stringify(this.sectionDetail));
                    if(Country.DD){
                        this.showDemographics = true;
                    } else {
                        this.handleNextScreen();
                    }

                    //console.log('currindex--'+this.currentIndex);
                //  this.hideSpinner = true;
                }).catch(error=>{
                    //console.log('error--'+error);
                    //console.log('error11--'+JSON.stringify(error));


                });
            })
            .catch(error => {
                // console.error('Error verificationStatusComplete token:', error);
            });
        }
    }
    initialiseScreen() {
        getScreenSettings({
			screenName : this.componentName,
			ocaType : 'catcard'

		}).then(result => {

        
			//let updatedResult = JSON.parse(JSON.stringify(result)).map(page => {
            //  return page;
          // });
          //console.log('result.Sequence' + result.Sequence);
		  //console.log('this.index' + this.index);
          //console.log('this.index11' + this.currentIndex);
			 if(this.index === this.currentIndex){
			 	this.displayScreen = true;
                 //console.log('inside221--'+this.displayScreen );
			 }
         //   this.displayScreen = true;
            this.sectionDetail = result;
            this.sectionDetailUpdated = result;
            this.ocaWrapper = result.ocaWrapper;
			//console.log('check returned data' + JSON.stringify(result));
            //console.log('check returned oca' + JSON.stringify(this.ocaWrapper));
          //  this.hideSpinner = true;
        });
      }

    handleNextScreen() {
        const ocaInfo = this.ocaWrapper;
        this.dispatchEvent(new CustomEvent('nextclicked', {
            detail: ocaInfo
          }));
      } 

      handlePrevScreen() {
        const ocaInfo = this.ocaWrapper;
        this.dispatchEvent(new CustomEvent('prevclicked', {
            detail: ocaInfo
          }));
      } 
}