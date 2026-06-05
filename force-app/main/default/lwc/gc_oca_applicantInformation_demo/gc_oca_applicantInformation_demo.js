import { LightningElement, wire, track, api } from 'lwc';
import { getObjectInfo, getPicklistValues } from "lightning/uiObjectInfoApi";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import DF_OBJECT from "@salesforce/schema/Dodd_Frank__c";
import E_FIELD from "@salesforce/schema/Dodd_Frank__c.Ethnicity__c";
import Sub_Ethnicity_FIELD from '@salesforce/schema/Dodd_Frank__c.Sub_Ethnicity__c';
import save_exit from '@salesforce/label/c.GC_OCA_Button_Label_Save_And_Exit';
import save from '@salesforce/label/c.GC_OCA_Button_Label_Save_And_Exit';
import GC_OCA_Primary_Applicant_Summary_Title from '@salesforce/label/c.GC_OCA_Primary_Applicant_Summary_Title';
// import DoddFrank from '@salesforce/apex/GC_OCA_ApplicantInformationController.DoddFrank';
import saveDoddFrank from '@salesforce/apex/GC_OCA_ApplicantInformationController.saveDoddFrank';
import GC_NewCreditApplication_Exit from "@salesforce/label/c.GC_NewCreditApplication_Exit";
import GC_OCA_Additional_Owner_Save_Exit_Modal_Message from "@salesforce/label/c.GC_OCA_Additional_Owner_Save_Exit_Modal_Message";
import GC_NewCreditApplication_Cancel from "@salesforce/label/c.GC_NewCreditApplication_Cancel";
import GC_NewCreditApplication_Save from "@salesforce/label/c.GC_NewCreditApplication_Save";
import Dodd_Frank_Demographic_SubHeading from "@salesforce/label/c.Dodd_Frank_Demographic_SubHeading";
import Dodd_Frank_Demographic_SubHeading2 from "@salesforce/label/c.Dodd_Frank_Demographic_SubHeading2";
import Dodd_Frank_Demographic_SubHeading3 from "@salesforce/label/c.Dodd_Frank_Demographic_SubHeading3";
import Dodd_Frank_Demo_Business_Owner_Status from "@salesforce/label/c.Dodd_Frank_Demo_Business_Owner_Status";
import Dodd_Frank_Demo_Principal_Owner from "@salesforce/label/c.Dodd_Frank_Demo_Principal_Owner";
import Dodd_Frank_Demo_Business_Owner_Status1 from "@salesforce/label/c.Dodd_Frank_Demo_Business_Owner_Status1";
import Dodd_Frank_Demo_Principal_Owner_Info from "@salesforce/label/c.Dodd_Frank_Demo_Principal_Owner_Info";
import GC_OCA_Ethnicity_Title from "@salesforce/label/c.GC_OCA_Ethnicity_Title";
import GC_OCA_Multiselect_Option from "@salesforce/label/c.GC_OCA_Multiselect_Option";
import GC_OCA_Race_Title from "@salesforce/label/c.GC_OCA_Race_Title";
import GC_OCA_Sex_Gender_Title from "@salesforce/label/c.GC_OCA_Sex_Gender_Title";
import GC_OCA_Specific_Answer from "@salesforce/label/c.GC_OCA_Specific_Answer";
import Dodd_Frank_Demographic_SubContinue from "@salesforce/label/c.Dodd_Frank_Demographic_SubContinue";
import GC_OCA_Required_Fields from '@salesforce/label/c.GC_OCA_Required_Fields';
import Dodd_Frank_Answer_Questions from '@salesforce/label/c.Dodd_Frank_Answer_Questions';
import Dodd_Frank_Demo_Heading from '@salesforce/label/c.Dodd_Frank_Demo_Heading';
import Demographic_Information from '@salesforce/label/c.Demographic_Information';
import GC_OCA_DemoOptions from '@salesforce/label/c.GC_OCA_DemoOptions';
import GC_OCA_Principal_Owner from '@salesforce/label/c.GC_OCA_Principal_Owner';
import GC_OCA_Hispanic_or_Latino from '@salesforce/label/c.GC_OCA_Hispanic_or_Latino';
import GC_OCA_Cuban from '@salesforce/label/c.GC_OCA_Cuban';
import GC_OCA_Mexican from '@salesforce/label/c.GC_OCA_Mexican';
import GC_OCA_Puerto_Rican from '@salesforce/label/c.GC_OCA_Puerto_Rican';
import GC_OCA_Other_Hispanic_or_Latino from '@salesforce/label/c.GC_OCA_Other_Hispanic_or_Latino';
import GC_OCA_Not_Hispanic_or_Latino from '@salesforce/label/c.GC_OCA_Not_Hispanic_or_Latino';
import GC_OCA_Prefer_not_to_answer from '@salesforce/label/c.GC_OCA_Prefer_not_to_answer';
import GC_OCA_American_Indian_or_Alaska_Native from '@salesforce/label/c.GC_OCA_American_Indian_or_Alaska_Native';
import GC_OCA_Asian from '@salesforce/label/c.GC_OCA_Asian';
import GC_OCA_Asian_Indian from '@salesforce/label/c.GC_OCA_Asian_Indian';
import GC_OCA_Chinese from '@salesforce/label/c.GC_OCA_Chinese';
import GC_OCA_Filipino from '@salesforce/label/c.GC_OCA_Filipino';
import GC_OCA_Japanese from '@salesforce/label/c.GC_OCA_Japanese';
import GC_OCA_Korean from '@salesforce/label/c.GC_OCA_Korean';
import GC_OCA_Vietnamese from '@salesforce/label/c.GC_OCA_Vietnamese';
import GC_OCA_Other_Asian from '@salesforce/label/c.GC_OCA_Other_Asian';
import GC_OCA_Black_or_African_American from '@salesforce/label/c.GC_OCA_Black_or_African_American';
import GC_OCA_African_American from '@salesforce/label/c.GC_OCA_African_American';
import GC_OCA_Ethiopian from '@salesforce/label/c.GC_OCA_Ethiopian';
import GC_OCA_Haitian from '@salesforce/label/c.GC_OCA_Haitian';
import GC_OCA_Jamaican from '@salesforce/label/c.GC_OCA_Jamaican';
import GC_OCA_Nigerian from '@salesforce/label/c.GC_OCA_Nigerian';
import GC_OCA_Somali from '@salesforce/label/c.GC_OCA_Somali';
import GC_OCA_Other_Black_or_African_American from '@salesforce/label/c.GC_OCA_Other_Black_or_African_American';
import GC_OCA_Native_Hawaiian_or_Pacific_Islander from '@salesforce/label/c.GC_OCA_Native_Hawaiian_or_Pacific_Islander';
import GC_OCA_Guamanian_or_Chamorro from '@salesforce/label/c.GC_OCA_Guamanian_or_Chamorro';
import GC_OCA_Native_Hawaiian from '@salesforce/label/c.GC_OCA_Native_Hawaiian';
import GC_OCA_Samoan from '@salesforce/label/c.GC_OCA_Samoan';
import GC_OCA_Other_Pacific_Islander from '@salesforce/label/c.GC_OCA_Other_Pacific_Islander';
import GC_OCA_White from '@salesforce/label/c.GC_OCA_White';
import GC_OCA_Button_Label_Next from '@salesforce/label/c.GC_OCA_Button_Label_Next';
import GC_OCA_Button_Label_Back from '@salesforce/label/c.GC_OCA_Button_Label_Back';
import GC_OCA_Business_Ownership_Label from '@salesforce/label/c.GC_OCA_Business_Ownership_Label';
import GC_OCA_How_Many_Principal_Label from '@salesforce/label/c.GC_OCA_How_Many_Principal_Label';

export default class Gc_oca_applicantInformation_demo extends LightningElement {

    ethinicitySelected;
    @track raceSelected;
    @api ocaid;
    dfRecord = {};
    isLoading = false;
    @track dfBusinessOwners = [];
    showConfirmPopup = false;
    principalOwnerValue;
    @track principalOwnerList =[];
    @track principalOwnerData = [];
    displayDemographics = false;
    @track ethnicity = [];
    @track subEthnicity = [];
    @track race = [];
    @track subRace = [];

    @api isRelatedPartyOwner = false;

    label = {
        save_exit,
        save,
        GC_OCA_Primary_Applicant_Summary_Title,
        GC_NewCreditApplication_Exit,
        GC_OCA_Additional_Owner_Save_Exit_Modal_Message,
        GC_NewCreditApplication_Cancel,
        GC_NewCreditApplication_Save,
        Dodd_Frank_Demographic_SubHeading,
        Dodd_Frank_Demographic_SubContinue,
        GC_OCA_Required_Fields,
        Dodd_Frank_Answer_Questions,
        Dodd_Frank_Demo_Heading,
        Demographic_Information,
        GC_OCA_DemoOptions,
        Dodd_Frank_Demo_Principal_Owner,
        Dodd_Frank_Demo_Business_Owner_Status1,
        Dodd_Frank_Demo_Principal_Owner_Info,
        Dodd_Frank_Demo_Business_Owner_Status,
        Dodd_Frank_Demographic_SubHeading3,
        Dodd_Frank_Demographic_SubHeading2,
        GC_OCA_Ethnicity_Title,
        GC_OCA_Multiselect_Option,
        GC_OCA_Race_Title,
        GC_OCA_Sex_Gender_Title,
        GC_OCA_Specific_Answer,
        GC_OCA_Principal_Owner,
        GC_OCA_Hispanic_or_Latino,
        GC_OCA_Cuban,
        GC_OCA_Mexican,
        GC_OCA_Puerto_Rican,
        GC_OCA_Other_Hispanic_or_Latino,
        GC_OCA_Not_Hispanic_or_Latino,
        GC_OCA_Prefer_not_to_answer,
        GC_OCA_American_Indian_or_Alaska_Native,
        GC_OCA_Asian,
        GC_OCA_Asian_Indian,
        GC_OCA_Chinese,
        GC_OCA_Filipino,
        GC_OCA_Japanese,
        GC_OCA_Korean,
        GC_OCA_Vietnamese,
        GC_OCA_Other_Asian,
        GC_OCA_Black_or_African_American,
        GC_OCA_African_American,
        GC_OCA_Ethiopian,
        GC_OCA_Haitian,
        GC_OCA_Jamaican,
        GC_OCA_Nigerian,
        GC_OCA_Somali,
        GC_OCA_Other_Black_or_African_American,
        GC_OCA_Native_Hawaiian_or_Pacific_Islander,
        GC_OCA_Guamanian_or_Chamorro,
        GC_OCA_Native_Hawaiian,
        GC_OCA_Samoan,
        GC_OCA_Other_Pacific_Islander,
        GC_OCA_White,
        GC_OCA_Button_Label_Next,
        GC_OCA_Button_Label_Back,
        GC_OCA_Business_Ownership_Label,
        GC_OCA_How_Many_Principal_Label
    };

    @wire(getObjectInfo, { objectApiName: DF_OBJECT })
    objectInfo;

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: E_FIELD
    })
    picklistValues;
    
    //Commenting this method - this was needed for old flow. Now with new principle owner logic we no longer need this method.
    // initializeScreen(){
    //     DoddFrank({ ocaId : this.ocaid})
    //     .then((result) =>{
    //         // console.log(`~~~ dodd Frank ${JSON.stringify(result)}`);
    //         this.dfRecord = result;
    //         this.assignValues(result);
    //     })
    //     .catch((error) => {
    //         console.error(`~~~ dodd Frank ${JSON.stringify(error)}`);
    //     });
    // }

    assignEthinicity(result){
        if(result.Ethnicity__c){
            /*this.ethnicityOptions.forEach((ethinicity) =>{
                if(result.Ethnicity__c.contains(ethinicity.value)){{
                    ethinicity.checked = true;
                }}
            })*/
        }
    }

    assignRace(result){
        if(result.Race__c){
            this.raceOptions.forEach((race) =>{
                if(result.Race__c == race.value){{
                    race.checked = true;
                    if(race.hasDependent){
                        race.displayDependent = true;
                        if(race.textDependentOption == result.Sub_Race__c){
                            race.displaySubDependent = true;
                        }
                    }
                }}
            })
        }
    }

    assignGender(result){
        if(result.Sex_Gender__c){
            this.genderOptions.forEach((gender) =>{
                if(result.Sex_Gender__c == gender.value){{
                    gender.checked = true;
                    if(gender.hasDependent && gender.textDependentOption == result.Sex_Gender__c){
                        gender.displayDependent = true;
                    }
                }}
            })
        }
    }

    assignBusinessOwner(result){
        this.businessOptions.forEach((option) => {
            if(result[option.value]){
                this.dfBusinessOwners.push(option.value);
            }
        })
    }

    scrollTop(){
        window.scroll({
            top: 0,
            left: 0,
            behavior: "smooth"
        });
    }
    assignValues(result){
        this.assignEthinicity(result);
        this.assignRace(result);
        this.assignGender(result);
        this.assignBusinessOwner(result);
        
        this.isLoading = false;

        /* if(result.DF_Owner_Prefer_not_to_answer__c)
            this.dfBusinessOwners.push("Prefer not to answer"); */
         
    }
    connectedCallback() {
        this.scrollTop();
        //Commenting this method - this was needed for old flow. Now with new principle owner logic we no longer need this method.
        // this.initializeScreen();

    }

    @track ethnicityOptions = [
        {label: "Hispanic or Latino", value: "Hispanic or Latino", label: "Not Hispanic or Latino", value: "Not Hispanic or Latino", label: "Cuban", value: "Cuban",label: "Mexican", value: "Mexican",label: "Puerto Rican", value: "Puerto Rican",label: "Other Hispanic or Latino Ethnicity", value: "Other Hispanic or Latino Ethnicity",
        label: "Prefer not to answer", value: "Prefer not to answer"}
    ];

    @track raceOptions = [
        {label: "American Indian or Alaska Native", value: "American Indian or Alaska Native", displayDependent: false, displaySubDependent: false, dependent: null, radioKey:"raceAIAN", comboboxKey: "cAIAN", textKey: "tAIAN"},


        {label: "Asian", value: "Asian", comboboxKey: "cA", textKey: "tA", hasDependent: true, radioKey:"raceAsian",
            dependent: [{label: "Asian Indian", value: "Asian Indian"},{label: "Chinese", value: "Chinese"},{label: "Filipino", value: "Filipino"},
                    {label: "Japanese", value: "Japanese"}, {label: "Korean", value: "Korean"},{label: "Vietnamese", value: "Vietnamese"},
                    {label: "Other Asian Race", value: "Other Asian Race"}],
            displayDependent: false, displaySubDependent: false, textDependentOption: "Other Asian Race" },


        {label: "Black or African American", value: "Black or African American",radioKey:"raceBAA",  comboboxKey: "cBAA", textKey: "tBAA", hasDependent: true,
            dependent: [{label: "African American", value: "African American"},{label: "Ethiopian", value: "Ethiopian"},{label: "Haitian", value: "Haitian"},
                    {label: "Jamaican", value: "Jamaican"}, {label: "Nigerian", value: "Nigerian"},{label: "Somali", value: "Somali"},
                    {label: "Other Black or African American Race", value: "Other Black or African American Race"}],
            displayDependent: false, displaySubDependent: false, textDependentOption: "Other Black or African American Race"
            },

        
        {label: "Native Hawaiian or Pacific Islander", value: "Native Hawaiian or Pacific Islander", radioKey:"raceNative", comboboxKey: "cNHOPI", textKey: "tNHOPI", hasDependent: true,
            dependent: [{label: "Guamanian", value: "Guamanian"},{label: "Chamorro", value: "Chamorro"},{label: "Native Hawaiian", value: "Native Hawaiian"},
                {label: "Samoan", value: "Samoan"}, {label: "Other Pacific Islander Race", value: "Other Pacific Islander Race"},
                ],
            displayDependent: false, displaySubDependent: false, textDependentOption: "Other Pacific Islander Race"},

        {label: "White", value: "White", displayDependent: false, displaySubDependent: false, dependent: null, radioKey:"raceWhite", comboboxKey: "cW", textKey: "tW"},
        {label: "Prefer not to answer", value: "Prefer not to answer", displayDependent: false, displaySubDependent: false, dependent: null, radioKey:"racePNA", comboboxKey: "cPNA", textKey: "tPNA"}
    ];
    
    @track genderOptions = [
        {label: "Will Provide", value: "Will Provide", textKey: "tWP", hasDependent: true,
        displayDependent: false, displaySubDependent: false, textDependentOption: "Will Provide", rId: "gWP"},
        {label: "Prefer not to answer", value: "Prefer not to answer", displayDependent: false, displaySubDependent: false, textKey: "gtpna", rId: "gPNA"}
    ];

    
    @track businessOptions = [
        {label:"Minority-Owned", value:"Minority_Owned_Business__c"},
        {label:"Women-Owned", value:"Women_Owned_Business__c"},
        {label:"LGBTQI+-Owned", value:"LGBTQI_Owned_Business__c"},
        {label:"None of these apply", value:"DF_Owner_None_of_these_apply__c"},
        {label:"Prefer not to answer", value:"DF_Owner_Prefer_not_to_answer__c"},
    ];

    @track 
    principalOwnerOptions = [{label: "0", value: "0"}, {label: "1", value: "1"},{label: "2", value: "2"}, {label: "3", value: "3"},{label: "4", value: "4"}];
    
    handleOwnerSelect(event) {
        const selectedIndex = event.currentTarget.getAttribute('data-index');
        this.selectedOwnerIndex = selectedIndex; 
        // console.log(`~~~ selected Index ${this.selectedOwnerIndex}`);
    }

    handleEthnicityChange(event) {
        const { value, checked } = event.target;
        const index = this.selectedOwnerIndex;
        var currPrincipal = this.selectedOwnerIndex;
        currPrincipal++;
        // console.log('Principal==> ' + currPrincipal);
        const naCheckbox = this.template.querySelector(`[data-id="${currPrincipal}"][class="naEthnicityCB"]`);
        //const naCheckbox = this.template.querySelector('[data-id="naEthnicity"]');
        if (!this.principalOwnerList[index].ethnicity) {
            this.principalOwnerList[index].ethnicity = [];
        }
        if (!this.principalOwnerList[index].subEthnicity) {
            this.principalOwnerList[index].subEthnicity = [];
        }
    
        if (value === this.label.GC_OCA_Prefer_not_to_answer) {
            if (checked) {
                this.principalOwnerList[index].ethnicity = [this.label.GC_OCA_Prefer_not_to_answer];
                this.principalOwnerList[index].subEthnicity = [];
                this.principalOwnerList[index].Other_Hispanic_or_Latino_Ethnicity__c = '';
                this.clearOtherEthnicityCheckboxes();
            } else {
                this.principalOwnerList[index].ethnicity = this.principalOwnerList[index].ethnicity.filter(item => item !== value);
            }    
        } else if (value === this.label.GC_OCA_Hispanic_or_Latino || value === this.label.GC_OCA_Not_Hispanic_or_Latino) {
            if (checked) {
                this.principalOwnerList[index].ethnicity.push(value);
                naCheckbox.checked = false;
                this.principalOwnerList[index].ethnicity = this.principalOwnerList[index].ethnicity.filter(item => item != this.label.GC_OCA_Prefer_not_to_answer);
            } else {
                this.principalOwnerList[index].ethnicity = this.principalOwnerList[index].ethnicity.filter(item => item !== value);
            }
        } else {
            if (checked) {
                this.principalOwnerList[index].subEthnicity.push(value);
                naCheckbox.checked = false;
                this.principalOwnerList[index].ethnicity = this.principalOwnerList[index].ethnicity.filter(item => item != this.label.GC_OCA_Prefer_not_to_answer);
            } else {
                this.principalOwnerList[index].subEthnicity = this.principalOwnerList[index].subEthnicity.filter(item => item !== value);
            }
        }
        // console.log('ethnicity==> ' + index + ' - ' + this.principalOwnerList[index].ethnicity);
        // console.log('subEthnicity==> ' + index + ' - ' + this.principalOwnerList[index].subEthnicity);
    }

    handleOtherHispanicOrLatinoChange(event) {
        const index = this.selectedOwnerIndex;
        var currPrincipal = this.selectedOwnerIndex;
        currPrincipal++;
        if (index !== undefined && this.principalOwnerList[index]) {
            const naEthnicityCB = this.template.querySelector(`[data-id="${currPrincipal}"][class="naEthnicityCB"]`);
            this.principalOwnerList[index].Other_Hispanic_or_Latino_Ethnicity__c = event.target.value;
            if (naEthnicityCB.checked) {
                naEthnicityCB.checked = false;
                this.principalOwnerList[index].ethnicity = this.principalOwnerList[index].ethnicity.filter(item => item != this.label.GC_OCA_Prefer_not_to_answer);
            }
        }
    }

    handleRaceChange(event) {
        const { value, checked } = event.target;
        const index = this.selectedOwnerIndex;
        var currPrincipal = this.selectedOwnerIndex;
        currPrincipal++;
        const naCheckbox = this.template.querySelector(`[data-id="${currPrincipal}"][class="naRaceCB"]`);
        //const naCheckbox = this.template.querySelector('[data-id="naRace"]');
        if (!this.principalOwnerList[index].race) {
            this.principalOwnerList[index].race = [];
        }
        if (!this.principalOwnerList[index].subRace) {
            this.principalOwnerList[index].subRace = [];
        }

        if (value === this.label.GC_OCA_Prefer_not_to_answer) {
            if (checked) {
                this.principalOwnerList[index].race = [this.label.GC_OCA_Prefer_not_to_answer];
                this.principalOwnerList[index].subRace = [];
                this.principalOwnerList[index].Other_Asian_Race__c = '';
                this.principalOwnerList[index].Other_American_Indian_or_Alaska_Native__c = '';
                this.principalOwnerList[index].Other_Black_or_African_American_Race__c = '';
                this.principalOwnerList[index].Other_Pacific_Islander_Race__c = '';
                this.principalOwnerList[index].Other_Race__c = '';
                this.clearOtherRaceCheckboxes();
            } else {
                this.principalOwnerList[index].race = this.principalOwnerList[index].race.filter(item => item !== value);
            }    
        } else if (value === this.label.GC_OCA_American_Indian_or_Alaska_Native || value === this.label.GC_OCA_Asian || value === this.label.GC_OCA_Black_or_African_American || value === this.label.GC_OCA_Native_Hawaiian_or_Pacific_Islander || value === this.label.GC_OCA_White) {
            if (checked) {
                this.principalOwnerList[index].race.push(value);
                naCheckbox.checked = false;
                this.principalOwnerList[index].race = this.principalOwnerList[index].race.filter(item => item != this.label.GC_OCA_Prefer_not_to_answer);
            } else {
                this.principalOwnerList[index].race = this.principalOwnerList[index].race.filter(item => item !== value);
            }
        } else {
            if (checked) {
                this.principalOwnerList[index].subRace.push(value);
                naCheckbox.checked = false;
                this.principalOwnerList[index].race = this.principalOwnerList[index].race.filter(item => item != this.label.GC_OCA_Prefer_not_to_answer);
            } else {
                this.principalOwnerList[index].subRace = this.principalOwnerList[index].subRace.filter(item => item !== value);
            }
        }
        // console.log('race==> ' + index + ' - ' + this.principalOwnerList[index].race);
        // console.log('subRace==> ' + index + ' - ' + this.principalOwnerList[index].subRace);
    }

    handleAmericanIndeanOrAlaskaNativeChange(event) {
        const index = this.selectedOwnerIndex;
        var currPrincipal = this.selectedOwnerIndex;
        currPrincipal++;
        if (index !== undefined && this.principalOwnerList[index]) {
            const naRaceCB = this.template.querySelector(`[data-id="${currPrincipal}"][class="naRaceCB"]`);
            this.principalOwnerList[index].Other_American_Indian_or_Alaska_Native__c = event.target.value;
            if (naRaceCB.checked) {
                naRaceCB.checked = false;
                this.principalOwnerList[index].race = this.principalOwnerList[index].race.filter(item => item != this.label.GC_OCA_Prefer_not_to_answer);
            }
        }
    }

    handleOtherAsianChange(event) {
        const index = this.selectedOwnerIndex;
        var currPrincipal = this.selectedOwnerIndex;
        currPrincipal++;
        if (index !== undefined && this.principalOwnerList[index]) {
            const naRaceCB = this.template.querySelector(`[data-id="${currPrincipal}"][class="naRaceCB"]`);
            this.principalOwnerList[index].Other_Asian_Race__c = event.target.value;
            if (naRaceCB.checked) {
                naRaceCB.checked = false;
                this.principalOwnerList[index].race = this.principalOwnerList[index].race.filter(item => item != this.label.GC_OCA_Prefer_not_to_answer);
            }
        }
    }

    handleOtherBlackOrAfricanAmericanChange(event) {
        const index = this.selectedOwnerIndex;
        var currPrincipal = this.selectedOwnerIndex;
        currPrincipal++;
        if (index !== undefined && this.principalOwnerList[index]) {
            const naRaceCB = this.template.querySelector(`[data-id="${currPrincipal}"][class="naRaceCB"]`);
            this.principalOwnerList[index].Other_Black_or_African_American_Race__c = event.target.value;
            if (naRaceCB.checked) {
                naRaceCB.checked = false;
                this.principalOwnerList[index].race = this.principalOwnerList[index].race.filter(item => item != this.label.GC_OCA_Prefer_not_to_answer);
            }
        }
    }

    handleOtherPacificIslanderChange(event) {
        const index = this.selectedOwnerIndex;
        var currPrincipal = this.selectedOwnerIndex;
        currPrincipal++;
        if (index !== undefined && this.principalOwnerList[index]) {
            const naRaceCB = this.template.querySelector(`[data-id="${currPrincipal}"][class="naRaceCB"]`);
            this.principalOwnerList[index].Other_Pacific_Islander_Race__c = event.target.value;
            if (naRaceCB.checked) {
                naRaceCB.checked = false;
                this.principalOwnerList[index].race = this.principalOwnerList[index].race.filter(item => item != this.label.GC_OCA_Prefer_not_to_answer);
            }
        }
    }

    clearOtherEthnicityCheckboxes() {
        var index = this.selectedOwnerIndex;
        index++;
        // console.log("IndexE ==> " + index);
        const checkboxes = this.template.querySelectorAll(`[data-id="${index}"][class="ethnicityCB"]`);
        this.template.querySelector(`lightning-input[data-id="${index}"]`).value = '';
        checkboxes.forEach(checkbox => {
            if (checkbox.value !== this.label.GC_OCA_Prefer_not_to_answer) {
                checkbox.checked = false;
            }
        });
    }

    clearOtherRaceCheckboxes() {
        var index = this.selectedOwnerIndex;
        index++;
        // console.log("IndexR ==> " + index);
        const checkboxes = this.template.querySelectorAll(`[data-id="${index}"][class="raceCB"]`);
        this.template.querySelectorAll(`lightning-input[data-id="${index}"]`).value = '';
        
        this.template.querySelectorAll(`lightning-input[data-id="${index}"]`).forEach(input => {
            if(input.classList.contains("raceCB")){
                input.value = '';
            }
            //console.log(`~~~ Name: ${input.name} ele value ${input.value} -- classList ~~~ ${input.classList} -- type: ~~~ ${input.type} tagName: ${input.tagName}`);
        });
        checkboxes.forEach(checkbox => {
            if (checkbox.value !== this.label.GC_OCA_Prefer_not_to_answer) {
                checkbox.checked = false;
            }
        });
    }

    handleGenderCHange(event) {
        const index = this.selectedOwnerIndex;
        var currPrincipal = this.selectedOwnerIndex;
        currPrincipal++;
        if (index !== undefined && this.principalOwnerList[index]) {
            const naGenderCB = this.template.querySelector(`[data-id="${currPrincipal}"][class="naGenderCB"]`);
            this.principalOwnerList[index].Provided_Sex_Gender__c = event.target.value;
            if (naGenderCB.checked) {
                naGenderCB.checked = false;
                this.principalOwnerList[index].Sex_Gender__c = 'Will Provide';
            } 
        }
    }

    handleGenderCBCHange(event) {
        const { value, checked } = event.target;
        const index = this.selectedOwnerIndex;
        let dataId = parseInt(index) + 1;
        //console.log(`Gender ~~~ ${value} checked ${checked} index ${dataId} ${JSON.stringify(this.principalOwnerList[index])}`);
        if (value === this.label.GC_OCA_Prefer_not_to_answer) {
            if (checked && index !== undefined && this.principalOwnerList[index]) {
                this.principalOwnerList[index].Sex_Gender__c = this.label.GC_OCA_Prefer_not_to_answer;
                this.principalOwnerList[index].Provided_Sex_Gender__c = '';
                
                this.template.querySelectorAll(`lightning-input[data-id="${dataId}"]`).forEach(input => {
                    if(input.classList.contains("genderCB")){
                        input.value = '';
                    }
                });
            } else if (index !== undefined && this.principalOwnerList[index]) {
                this.principalOwnerList[index].Sex_Gender__c = 'Will Provide';
            }    
        }
    }

    handleBusinessOwnerChange(e) {
        const selected = e.detail.value;
        this.dfRecord.DF_Business_Owner__c = '';
        if (!this.dfBusinessOwners.includes("DF_Owner_Prefer_not_to_answer__c") && selected.includes("DF_Owner_Prefer_not_to_answer__c")) {
            this.dfBusinessOwners = selected.filter(value => value === "DF_Owner_Prefer_not_to_answer__c");
            this.dfRecord.DF_Business_Owner__c = selected.filter(value => value === "DF_Owner_Prefer_not_to_answer__c");
        } else if (!this.dfBusinessOwners.includes("DF_Owner_None_of_these_apply__c") && selected.includes("DF_Owner_None_of_these_apply__c")) {
            this.dfBusinessOwners = selected.filter(value => value === "DF_Owner_None_of_these_apply__c");
            this.dfRecord.DF_Business_Owner__c = selected.filter(value => value === "DF_Owner_None_of_these_apply__c");
        } else {
            this.dfBusinessOwners = selected.filter(value => value !== "DF_Owner_Prefer_not_to_answer__c" && value !== "DF_Owner_None_of_these_apply__c");
            this.dfRecord.DF_Business_Owner__c = selected.filter(value => value !== "DF_Owner_Prefer_not_to_answer__c" && value !== "DF_Owner_None_of_these_apply__c");
        }
    }

    refreshUI() {
        // This method forces a re-render of the component
        let raceOptionsTemp = this.raceOptions;
        this.raceOptions = null;
        this.raceOptions = raceOptionsTemp;
        //this.raceOptions = [{...this.raceOptions}];
    }

    renderedCallback(){
        
    }
    
    handleNext(){
        try{
            this.isLoading = true;
            //const allValid = [...this.template.querySelectorAll('input,lightning-combobox,lightning-input,lightning-checkbox-group')];
            // console.log(`all valid ~~~: ${JSON.stringify(allValid)}`);
            let ethnicityValid = true;
            let raceValid = true;
            let genderValid = true;
            // console.log(`~~~ principal owner list : ${JSON.stringify(this.principalOwnerList)}`);
            /* let valid = allValid.reduce((validSoFar, inputCmp) => {
                let isValid = true;
                console.log(`~~~ Name: ${inputCmp.name} ele value ${inputCmp.value} -- Checked ~~~ ${inputCmp.checked} -- type: ~~~ ${inputCmp.type} tagName: ${inputCmp.tagName}`);
                if((inputCmp.tagName == 'LIGHTNING-CHECKBOX-GROUP' || inputCmp.tagName == 'LIGHTNING-COMBOBOX' || inputCmp.tagName =='LIGHTNING-INPUT')){
                    if(inputCmp.value == '' || inputCmp.value == undefined){
                        isValid = false;
                        inputCmp.checkValidity();
                        inputCmp.setCustomValidity('Required fields are missing');
                        inputCmp.reportValidity();
                    } else {
                        isValid = true;
                        inputCmp.setCustomValidity('');
                        inputCmp.reportValidity();
                    }
                }
                if(inputCmp.tagName == 'INPUT' && inputCmp.name == 'Ethinicity'){
                    if(inputCmp.checked){
                        ethnicityValid = true;
                    }
                }
                if(inputCmp.tagName == 'INPUT' && inputCmp.name == 'Race'){
                    if(inputCmp.checked){
                        raceValid = true;
                    }
                }
                if(inputCmp.tagName == 'INPUT' && inputCmp.name == 'Gender'){
                    if(inputCmp.checked){
                        genderValid = true;
                    }
                }
                return validSoFar && isValid
            }, true);
    

             if(!ethnicityValid){
                 this.template.querySelector('[data-id="ethinicity"]').classList.add('slds-has-error');
             }
             else if(this.template.querySelector('[data-id="ethinicity"]').classList.contains('slds-has-error')){
                 this.template.querySelector('[data-id="ethinicity"]').classList.remove('slds-has-error');
             }
    
             if(!raceValid){
                 this.template.querySelector('[data-id="race"]').classList.add('slds-has-error');
             }
             else if(this.template.querySelector('[data-id="race"]').classList.contains('slds-has-error')){
                 this.template.querySelector('[data-id="race"]').classList.remove('slds-has-error');
             }
    
             if(!genderValid){
                 this.template.querySelector('[data-id="gender"]').classList.add('slds-has-error');
                }
             else if(this.template.querySelector('[data-id="gender"]').classList.contains('slds-has-error')){
                 this.template.querySelector('[data-id="gender"]').classList.remove('slds-has-error');
             } */
    
            /* allValid.forEach((ele) => {
                console.log(`~~~ ele value ${ele.value} -- Checked ~~~ ${ele.checked} -- type: ~~~ ${ele.type}`);
                //console.log(`~~~ ele checked ${ele.checked}`);
                //console.log(`~~~ ele type ${ele.type}`);
            }); */
            /**console.log('is valid --'+ valid );
            console.log('is ethnicityValid --'+ ethnicityValid );
            console.log('is raceValid --'+ raceValid );
            console.log('is genderValid --'+ genderValid )**/

            //if(valid && ethnicityValid && raceValid && genderValid){
                //console.log(`~~~ is valid ${valid}`);
                const allValid = [...this.template.querySelectorAll('lightning-combobox,lightning-checkbox-group')];
                let valid = allValid.reduce((validSoFar, inputCmp) => {
                    let isValid = true;
                    // console.log(`~~~ Name: ${inputCmp.name} ele value ${inputCmp.value} -- Checked ~~~ ${inputCmp.checked} -- type: ~~~ ${inputCmp.type} tagName: ${inputCmp.tagName}`);
                    if((inputCmp.tagName == 'LIGHTNING-CHECKBOX-GROUP' || inputCmp.tagName == 'LIGHTNING-COMBOBOX' || inputCmp.tagName =='LIGHTNING-INPUT')){
                        if(inputCmp.value == '' || inputCmp.value == undefined){
                            isValid = false;
                            inputCmp.checkValidity();
                            inputCmp.setCustomValidity('Required fields are missing');
                            inputCmp.reportValidity();
                        } else {
                            isValid = true;
                            inputCmp.setCustomValidity('');
                            inputCmp.reportValidity();
                        }
                    }
                    return validSoFar && isValid
                }, true);


                if(valid){
                this.saveDoddFrankInfo();
                
                }
                else{
                    // console.log(`~~~principalOwnerData`);
                this.isLoading = false;
                const event = new ShowToastEvent({
                    variant: 'error',
                    title: 'Online Application',
                    message:
                        'Required fields are missing',
                });
                this.dispatchEvent(event);
                




                /* const prinOwner = this.template.querySelector('[data-id="PrincipalOwner"]');
                console.log("~~ prinOwner: "+prinOwner);
                prinOwner.checkValidity();
                prinOwner.setCustomValidity('Required fields are missing');
                prinOwner.reportValidity(); */
                }
            /* }
            else{
                const event = new ShowToastEvent({
                    variant: 'error',
                    title: 'Online Application',
                    message:
                        'Required fields are missing',
                });
                this.dispatchEvent(event);
            } */
        } catch (error) {
            this.isLoading = false;
            // console.error('check error - '+error);
            // console.error('check error - '+JSON.stringify(error));

        } 
    }

        saveDoddFrankInfo() {
            // console.log('principalsList==> ' + this.principalOwnerList.length);
            // console.log('principal owner list.' + JSON.stringify(this.principalOwnerList));
            // Initialize an array to hold multiple dfRecord objects
            let dfRecordArray = [];
        
            // Populating the array with separate dfRecord objects for each principal owner
            this.principalOwnerList.forEach((owner, index) => {
                let dfrecord ={} ;

                    // Set fields for the current principal owner
                    dfrecord.Ethnicity__c = owner.ethnicity;
                    dfrecord.Sub_Ethnicity__c = owner.subEthnicity;
                    dfrecord.Race__c = owner.race;
                    dfrecord.Sub_Race__c = owner.subRace;
                    dfrecord.Principal_Owner__c = owner.principalOwner;
                    dfrecord.Online_Credit_Application__c = this.ocaid;
                    dfrecord.DF_Business_Owner__c = this.dfRecord.DF_Business_Owner__c;
                    dfrecord.Other_American_Indian_or_Alaska_Native__c = owner.Other_American_Indian_or_Alaska_Native__c;
                    dfrecord.Other_Asian_Race__c = owner.Other_Asian_Race__c;
                    dfrecord.Other_Black_or_African_American_Race__c = owner.Other_Black_or_African_American_Race__c;
                    dfrecord.Other_Hispanic_or_Latino_Ethnicity__c = owner.Other_Hispanic_or_Latino_Ethnicity__c;
                    dfrecord.Other_Pacific_Islander_Race__c = owner.Other_Pacific_Islander_Race__c;
                    dfrecord.Sex_Gender__c = owner.Sex_Gender__c;
                    dfrecord.Provided_Sex_Gender__c = owner.Provided_Sex_Gender__c;
                    // console.log('dfrecord==.' + JSON.stringify(dfrecord));

                dfRecordArray.push(dfrecord);
            });
            //if no principal is selected save only the ownership
            if (this.principalOwnerList.length == 0) {
                // console.log('Saving only the Ownership');
                let dfrecord ={};
                dfrecord.DF_Business_Owner__c = this.dfRecord.DF_Business_Owner__c;
                dfrecord.Online_Credit_Application__c = this.ocaid;
                dfRecordArray.push(dfrecord);
            }
        // console.log('DFRecords==> ' + dfRecordArray.length);
        // console.log('pOwnerValue==> ' + this.principalOwnerValue);
        // Saving each record individually
        saveDoddFrank({ dfRecords: dfRecordArray,
                    ocaId : this.ocaid,
                    totalPrincipleOwner: this.principalOwnerValue
        })
        .then((result) => {
            // console.log(`~~~ Dodd Frank Record  Saved Successfully: ${JSON.stringify(result)}`);
            this.dispatchEvent(new CustomEvent('handlenextscreen', {
                detail: null
            }));
        })
        .catch((error) => {
                const event = new ShowToastEvent({
                    variant: 'error',
                    title: 'Online Application',
                    message:error.body.message,
                });
                this.dispatchEvent(event);
                this.isLoading = false;
            // console.error(`~~~ Dodd Frank Record  Error: ${JSON.stringify(error)}`);
        });
        }
    
    

    handlePrev(){
        this.dispatchEvent(new CustomEvent('prevscreen', {
            detail: null
        }));
    }

    openConfirmBox() {
        this.showConfirmPopup = true;
    }

    closemodalpopup() {
        this.showConfirmPopup = false;
    }

    saveandexit(){
        this.saveDoddFrankInfo();
        this.dispatchEvent(new CustomEvent('handlesaveexit', {
            detail: null
        }));
    }

    handlePrincipalOwnerChange(event){
        this.isRelatedPartyOwner = false;
        this.principalOwnerValue = event.target.value;
        this.generatePrincipalOwnerList();
        if(this.principalOwnerValue != 0){
            this.displayDemographics = true;
        }else{
            this.displayDemographics = false;
        }
        // this.displayDemographics = this.principalOwnerValue == 1 ? true : false;
        // console.log('Demographics==> ' + this.displayDemographics + ' pOwnerValueSelected==> ' + this.principalOwnerValue + ' isRelatedPartyOwner==> ' + this.isRelatedPartyOwner);
    }

      // Added by AK - Method to generate the principalOwner list
    generatePrincipalOwnerList() {
        // console.log('POValue==> ' + this.principalOwnerValue);
        // console.log('POList==> ' + this.principalOwnerList.length);
        if(this.principalOwnerValue > this.principalOwnerList.length) {
            for (let i = this.principalOwnerList.length; i < this.principalOwnerValue; i++) {
                this.principalOwnerList.push({ id: i ,principalOwner: i + 1, ethnicity: [], race: [], gender: '', ethnicityId: 'ethnicity'+i});
            }
        } else if (this.principalOwnerValue < this.principalOwnerList.length) {
            for (let i = this.principalOwnerList.length; i > this.principalOwnerValue; i--) {
                this.principalOwnerList.pop();
            }
        }
        /*this.principalOwnerList = [];
        for (let i = 0; i < this.principalOwnerValue; i++) {
            this.principalOwnerList.push({ id: i ,principalOwner: i + 1, ethnicity: [], race: [], gender: '', ethnicityId: 'ethnicity'+i});
        }*/
        // console.log('principalOwnerList ==='+JSON.stringify(this.principalOwnerList));
    }
	
}