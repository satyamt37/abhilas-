({
	init : function(component, event, helper) {
        var device = $A.get("$Browser.formFactor");
        if(device == 'PHONE')
            component.set("v.ocamobile", "yes");
        else
            component.set("v.ocamobile", "no");
        //console.log('is mobile = ' + component.get("v.ocamobile"));
        // helper.percentOfOwner(component, event, helper);
        helper.getCountrySettings(component, event, helper);
		helper.getUpdatedApplicants(component, event, helper);
         helper.loadDirectors(component, event, helper);

        /*.then(

            function(resolveHandler){*/
                var typeLabel = $A.get("$Label.c.GC_OCA_Type_Percentage");
        		//console.log('owner type = ' + component.get('v.ocaRegistration.Owner_Type__c'));
        		if (component.get('v.ocaRegistration.Owner_Type__c') == 'Principal'){
                    typeLabel = $A.get("$Label.c.GC_OCA_Type");
                }
        		//console.log('owner type label = ' + component.get('v.OwnerTypeLabel'));
                if(component.get('v.ocaRegistration.Are_you_oca_owner__c') == true ){
                    component.set('v.isPrimaryorOwner', component.get('v.ocaRegistration.Owner_Type__c'));
                    //console.log('isowner from OCA = ' + component.get('v.ocaRegistration.Are_you_oca_owner__c'));
                }
                else{
                    component.set('v.isPrimaryorOwner', 'none');
                }
                
        
        
                var coApplicantColumns = [
                    
                    {label: $A.get("$Label.c.GC_OCA_CoApplicant_s"), fieldName: 'Name', type: 'text', initialWidth: 200},
                    {label: typeLabel, fieldName: 'TypeAndPrecentage', type: 'text'},
                    {type:  'button-icon',
                        sortable: false,
                        initialWidth: 20,
                        typeAttributes: {
                            label: '',
                            name: 'edit',
                            disabled: false,
                            title: $A.get("$Label.c.Edit"),
                            value:'delete',
                            iconName: 'utility:edit',
                            iconPosition:'center',
                            //variant:'bare'
                            
                        }            
                    },
                    {type:  'button-icon',
                        sortable: false,
                        initialWidth: 20,
                        typeAttributes: {
                            label: '',
                            name: 'delete',
                            disabled: false,
                            title: $A.get("$Label.c.Delete"),
                            value:'delete',
                            iconName: 'utility:delete',
                            iconPosition:'center',
                            //variant:'bare'
                        }            
                    }
                    
                    
                ];
                component.set('v.coApplicantColumns', coApplicantColumns);
                
                var primaryOrOwnerColumns = [
                    {label: $A.get("$Label.c.GC_OCA_Primary_Applicant_Summary_Title"), fieldName: 'Name',initialWidth: 200, type: 'text'},
                    {label: typeLabel, fieldName: 'TypeAndPrecentage', type: 'text'},
                ];
                component.set('v.primaryOrOwnerColumns', primaryOrOwnerColumns);
                var steps =  component.get('v.progressStepper');
                var currentIndex = component.get('v.SectionIndex');
                //console.log('step = ' + JSON.stringify(steps[currentIndex + 1]));
               // component.set('v.nextSectionLabel', steps[currentIndex + 1].name);
        		//console.log('Next Step = ' + component.get('v.nextSectionLabel'));
                var CoApplicantTypeOptions = $A.get("$Label.c.GC_OCA_CoApplicant_CS_Options");
         		component.set('v.CoApplicantTypeOptions', (typeof CoSignerTypeOptions === 'object') ? CoApplicantTypeOptions : JSON.parse(CoApplicantTypeOptions.replace(/\r\n/gi,'').replace(/\s+/g, ' ')))    
                component.set('v.CoApplicantTypeOption', 'Individual');
                //var CoApplicantTypeOptions = $A.get("$Label.c.GC_OCA_CoApplicant_CA_Options");
                //var CoApplicantTypeOptionsPrincipal = $A.get("$Label.c.GC_OCA_CoApplicant_CA_Options_Principal");    
				//component.set('v.CoApplicantTypeOptions', (typeof CoApplicantTypeOptions === 'object') ? CoApplicantTypeOptions : JSON.parse(CoApplicantTypeOptions.replace(/\r\n/gi,'').replace(/\s+/g, ' ')))    
                //component.set('v.CoSignerTypeOptions', (typeof CoSignerTypeOptions === 'object') ? CoSignerTypeOptions : JSON.parse(CoSignerTypeOptions.replace(/\r\n/gi,'').replace(/\s+/g, ' ')))    
                //component.set('v.CoApplicantTypeOptionsPrincipal', (typeof CoApplicantTypeOptionsPrincipal === 'object') ? CoApplicantTypeOptionsPrincipal : JSON.parse(CoApplicantTypeOptionsPrincipal.replace(/\r\n/gi,'').replace(/\s+/g, ' ')))   
                helper.initializeDirectorSection(component, event, helper);
                component.set("v.enableDirectorFunctionality", $A.get("$Label.c.Enable_Director_Functionality") == "true");
                component.set("v.PEPoptions", [
                    { label: $A.get("$Label.c.GP_Yes"), value: "Yes" },
                    { label: $A.get("$Label.c.GP_No"), value: "No" }
                ]);
                
	},
    displayAddCoApplicant : function(component, event, helper) {
        //console.log('Im here in add');
        component.set('v.manageOwner',{});
        helper.resetFormFields(component, event, helper);
        helper.resetCoApplicantType(component, event, helper);
        component.set('v.DisplayAddCoapplicants', true);     
        component.set('v.closeAddCoAppModal', true);     
        // helper.requiredFields(component, event, helper);
        component.set('v.CoApplicantTypeOption', 'Individual');
        helper.handleCoApplicantHelper(component, event, helper);
        helper.requiredFields(component, event, helper);
        //component.set('v.CoSignerTypeOptions',$A.get("$Label.c.GC_OCA_CoApplicant_CS_Options"));
        //console.log('cosigner options = ' + typeof component.get('v.CoSignerTypeOptions'));

        var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
            var fieldName = inputCmp.get('v.name');	
            var fieldValue =  inputCmp.get('v.value');	
            if (fieldName == 'Middle_Name_Required__c') {
                //console.log('fieldValue' + fieldValue);
                //console.log('Im here in else item helper');
                inputCmp.set("v.variant", "label-hidden");
           
        }
        
        });
	},
    hideAddCoApplicant : function(component, event, helper) {
        component.set('v.curretCoAppEditRecId', null);
        helper.resetFormFields(component, event, helper); 
        component.set('v.manageOwner',{});
		component.set('v.DisplayAddCoapplicants', false);
        //component.set('v.CoSignerTypeOption', 'Individual');
        component.set('v.closeAddCoAppModal', false);    
        component.set('v.CoApplicantTypeOption', 'Individual');
	},
    handleRowAction: function (component, event, helper) {
        var tableIdentifier =  event.getParam('tableIdentifier');
        if(tableIdentifier == 'Directors') {
            helper.handleRowActionForDirectors(component, event, helper);
        } else {
            helper.handleRowActionForCoApplicant(component, event, helper);
        }
    },
    handleCardAction: function (component, event, helper) {
        var action = event.getSource().get('v.name');
        var coapp = event.getSource().get('v.value');
        //console.log('action = ' + action);
      //  console.log('coapp = ' + JSON.stringify(coapp));
        
        switch (action) {
            case 'delete':
                component.set('v.manageOwner',coapp.owner);
                helper.confirmDelete(component, event, helper);
                break;
            case 'edit':
                component.set('v.manageOwner', coapp.owner);
                component.set('v.CoApplicantTypeOption', coapp.owner.Co_Applicant_Type__c);
                component.set('v.FirstName', coapp.owner.First_Name__c);
                component.set('v.LastName', coapp.owner.Last_Name__c);
                component.set('v.MiddleName', coapp.owner.Middle_Name__c);
                component.set('v.SecondLastName', coapp.owner.Second_Last_Name__c);
                component.set('v.BusinessName', coapp.owner.Business_Name__c); 
                component.set('v.Email', coapp.owner.Business_Email__c);
                component.set('v.OwnershipPercentage', coapp.owner.of_Ownership__c);
                //console.log('OwnershipPercentage js 164'+component.get('v.OwnershipPercentage'));
                component.set('v.closeAddCoAppModal', true);
                component.set('v.DisplayAddCoapplicants', true);
                component.set('v.curretCoAppEditRecId', coapp.id);
                component.set('v.HomeOwnerOption', coapp.owner.Are_you_a_Homeowner__c); 
				helper.handleCoApplicantHelper(component, event, helper);
				//if (component.get('v.CoApplicantTypeOption') == 'Co-Signer'){
                    //helper.handleCoSignerHelper(component, event, helper);
				//}   
				helper.requiredFields(component, event, helper);   
				helper.validateAllFieldsHelper(component, event, helper);
                break;
        }
    },
    saveCoApplicant : function (component, event, helper){
        component.set('v.curretCoAppEditRecId', null);
        var owner = component.get('v.manageOwner');
        var FirstName = component.get('v.FirstName');
        var LastName = component.get('v.LastName');
        var MiddleName = component.get('v.MiddleName');
        var SecondlastName = component.get('v.SecondLastName');
        var Email = component.get('v.Email');
        var OwnershipPercentage = component.get('v.OwnershipPercentage');
        var locale = component.get('v.ocaRegistration.OCA_Locale__c');
        
        
        var BusinessName = component.get('v.BusinessName');
        var CoApplicantTypeOption = component.get('v.CoApplicantTypeOption');
        var homeOwner = component.get('v.HomeOwnerOption');
        var relationshiptype = component.get('v.formSettings.CS_Relationship_Type__c');
        var actionName = 'edit';
        if(FirstName != null || LastName != null || MiddleName != null || SecondlastName != null || Email != null || OwnershipPercentage != null || BusinessName != null
            ){
            owner.First_Name__c = FirstName;
            owner.Last_Name__c = LastName;
            owner.Middle_Name__c = MiddleName;
            owner.Second_Last_Name__c = SecondlastName;
            owner.Business_Email__c = Email;
            owner.of_Ownership__c = OwnershipPercentage;
            if(component.get('v.countrySettings.Enable_Dodd_Frank__c') && parseInt(OwnershipPercentage) > 24)
                owner.Display_Coapp_Dodd_Frank__c = true;
            else
                owner.Display_Coapp_Dodd_Frank__c = false;
            owner.Business_Name__c = BusinessName;
            owner.Co_Applicant_Type__c = CoApplicantTypeOption;
            owner.Are_you_a_Homeowner__c = homeOwner;
            owner.CS_Relationship_Type__c = relationshiptype;
            //owner.Co_Signer_Type__c = CoSignerTypeOption;
            helper.manageApplicants(component, event, helper, owner, actionName);/*.then(
                function(resolve){
                    component.set('v.DisplayAddCoapplicants', false);
                }
            );*/
            component.set('v.DisplayAddCoapplicants', false);
            component.set('v.closeAddCoAppModal', false);
        }
    },
    handleCoApplicant : function (component, event, helper){
        helper.resetFormFields(component, event, helper);
        helper.handleCoApplicantHelper(component, event, helper);
        helper.requiredFields(component, event, helper);
    },
    handleCoSigner : function (component, event, helper){
        helper.resetFormFields(component, event, helper);
        helper.handleCoSignerHelper(component, event, helper);
        helper.requiredFields(component, event, helper);
    },
    validateAllFields : function(component, event, helper){
        helper.itemsChangeHelper (component, event);
        helper.validateAllFieldsHelper(component, event, helper);
    },
    deleteApplicant : function(component, event, helper){
        //console.log('In a deleteApplicant ');
        var actionName = 'delete';
        var owner = component.get('v.manageOwner');
        //console.log('In a deleteApplicant owner'+JSON.stringify(owner));
        helper.manageApplicants(component, event, helper, owner, actionName);/*.then(
            function(resolve){
                component.set('v.closeModal', false);
            }
        );*/
        component.set('v.closeModal', false);
    },
	cancelDelete : function (component, event, helper){
		component.set('v.closeModal', false);       
    },
	saveAndExit : function(component, event, helper) { 
        let triggerNextValidation = component.get('v.triggerNextValidation');    
        //console.log('triggerNextValidation= ' + triggerNextValidation);
        if (triggerNextValidation) 
        // added new to check all valid on primary applicant page
        { 
        
        var catCardEvt = $A.get("e.c:OCA_CatCard_Evt");
        catCardEvt.setParams({"description":"CoApplicant"});
        catCardEvt.setParams({"buttonDesc":"SaveAndExit"});
        catCardEvt.fire();
           
        }
        else{        
        component.set('v.ocaRegistration.OCA_Saved_State_Index_Number__c', component.get('v.SectionIndex'));
		var saveAndExit = component.getEvent("saveAndExit");
        // if(component.get('v.isCatCard') == true){
        //     component.set('v.ocaRegistration.Business_Contact__r.MobilePhone',component.get('v.mobilePhone'));
        //     component.set('v.ocaRegistration.Business_Contact__r.Phone',component.get('v.phone'));
           
        // } 
   
		saveAndExit.fire();
    }
	},
	nextSection : function(component, event, helper) {
        /* START: #55858 - checking condition for OCA AU */
        helper.getUpdatedApplicants(component, event, helper);
        var ocaLocal = component.get('v.ocaRegistration.OCA_Locale__c');
        var ocaBusinessType = component.get('v.ocaRegistration.Business_Type__c');
        var ocaYouOwner = component.get('v.ocaRegistration.Are_you_oca_owner__c');
        var isCoApplicant = component.get('v.checkCoAppli');
        var coAppicantValidationError = $A.get("$Label.c.GC_OCA_WithoutCoApplicantError");
        /*console.log('[#] CheckValue >>> \n '
                            + 'ocaRegistration >> ' + JSON.stringify(component.get('v.ocaRegistration')) + '\n\n'
                    		+ 'OCA_Locale__c >> ' + ocaLocal + '\n\n'
                            + 'Business_Type__c >> ' + ocaBusinessType + '\n\n'
                            + 'Are_you_oca_owner__c >> ' + ocaYouOwner + '\n\n'
                            + 'CoApplicant >> ' + isCoApplicant + '\n\n'
                           );*/

        /* NEW: Canada - must have at least one Director */
        if ((ocaLocal === 'en_CA' || ocaLocal == 'fr_CA') && ocaBusinessType != 'Sole Proprietor') {
            // Assuming directors list is stored in this attribute
            var directors = component.get("v.directorDraftValues"); 
            var hasDirector = directors && directors.length > 0;
            // console.log('Has Director');
            if (!hasDirector) {
                // console.log('HAs DIRECTOR')
                var toastEventDir = $A.get("e.force:showToast");
                toastEventDir.setParams({
                    message: $A.get("$Label.c.GC_OCA_Field_Label_Director_Next_Validation"), 
                    duration: 5000,
                    key: 'info_alt',
                    type: 'error',
                    mode: 'pester'
                });
                toastEventDir.fire();
                return; 
            }
            if (component.get('v.displayDirectorSection')) {
                // console.log('HAs DIRECTOR')
                var toastEventDirNext = $A.get("e.force:showToast");
                toastEventDirNext.setParams({
                    message: $A.get("$Label.c.GC_OCA_Field_Label_Director_Save_Cancel_Validation"), 
                    duration: 5000,
                    key: 'info_alt',
                    type: 'error',
                    mode: 'pester'
                });
                toastEventDirNext.fire();
                return; 
            }
        }

        //Aishwarya : Added a check in if condition for UK(en_GB)local as part of story #69801
        if((ocaLocal == 'en_AU' || ocaLocal == 'en_GB') && ocaYouOwner == false && isCoApplicant == false){
            
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                //title : 'Error',
                message: coAppicantValidationError, //'Please fill co-applicant information.',
                duration:' 5000',
                key: 'info_alt',
                type: 'error',
                mode: 'pester'
            });
            toastEvent.fire();
            var nextSection = component.set("nextSection",false);
            nextSection.fire();
            return;
        }
        /* END: #55858 - checking condition for OCA AU */
		
        let triggerNextValidation = component.get('v.triggerNextValidation');
		let allValid = component.get("v.DisableNextSection") ? false : true;
                  
        	if (triggerNextValidation) { // added new to check all valid on primary applicant page
                var CoApplicant = $A.get("e.c:OCA_CatCard_Evt");
                CoApplicant.setParams({ "isAllValid": allValid });
                CoApplicant.setParams({"description":"CoApplicant"});
                CoApplicant.setParams({"buttonDesc":"NextSection"});
                CoApplicant.fire();
        	}else { // existing condition
                var indexNumber = component.get('v.SectionIndex');
                indexNumber = indexNumber + 1;
                var steps =  component.get('v.progressStepper');
                var currentStep = steps[indexNumber].name;
                component.set('v.ocaRegistration.OCA_Saved_State_Index_Number__c', indexNumber);
                component.set('v.ocaRegistration.Last_Saved_Step__c', currentStep);
                var nextSection = component.getEvent("nextSection");
                nextSection.fire();
    		}
		
         
	},
    gotoPrevious : function(component) {
        try{            
            var sectionIndex = component.get('v.SectionIndex');
            var previousSection = String(sectionIndex-1);
            //console.log('previous section index:'+previousSection);
            var jumpToSectionEvent = component.getEvent("goBack");
            jumpToSectionEvent.setParams({
                "currentStep": previousSection
            });
            jumpToSectionEvent.fire();
        }catch (e){
            //console.log('go back page error is: '+e.message);
        }
    
    },

      
    percentOfOwner : function(component,event,helper) {
        var getPercent = event.getParam("percentOfOwnership");
        component.set("v.percentageOfPrimeOwner",getPercent);
        helper.getUpdatedApplicants(component, event, helper);
    },
    // added to show coapp for MX
    showCoappPage: function(component,event,helper) {
       var showCoappPage = event.getParam("showCoappPage");
       if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true){
        if(showCoappPage == undefined){
            component.set('v.showCoappPage',false);
        }else{
        component.set('v.showCoappPage',showCoappPage);
    
        }
       }
        else {
            component.set('v.showCoappPage',false);          
        }
    },

    addDirector : function(component, event, helper) {
        component.set('v.newDirector', {
            sobjectType: 'Director__c',
            FirstName__c: '',
            LastName__c: '',
            Country__c: '',
            DateOfBirth__c: null,
            PoliticallyExposed__c: false,
            PEPOptionValue: '',
            Id: null
        });
        component.set('v.displayDirectorSection',true);
    },

    handleCancelDirector: function(component, event, helper) {
        component.set('v.displayDirectorSection',false);
    },

    handleSaveNew : function(component, event, helper) {
        helper.saveDirector(component);
    },

    validateDirectorFields: function(component, event, helper) {
        //console.log('in 411');
        helper.itemsChangeHelper(component, event);
    },
    cancelDeleteDirector: function(component, event, helper) {
        component.set('v.deleteDirectorModal', false);       
    },
    removeDirector: function(component, event, helper) {
       helper.delDirector(component, event, helper);
    }
})