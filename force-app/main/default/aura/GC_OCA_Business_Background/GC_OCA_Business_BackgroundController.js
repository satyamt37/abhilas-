({
    init: function (component, event, helper) {
        var indList = component.get('v.OCAIndustryList');
        if(indList != '' && indList != null && typeof indList != undefined){
        indList.sort(function (a, b) {
            return (a.label < b.label) ? -1 : ((a.label > b.label) ? 1 : 0);
        });
        component.set('v.OCAIndustryList', indList);
    }

        var device = $A.get("$Browser.formFactor");
     // console.log('ocaregistration=='+component.find('ocaRegistration'));
        if(device == 'PHONE')
            component.set("v.ocamobile", "yes");
        else
            component.set("v.ocamobile", "no");
        
        try {
       console.log('@@@@ Resolve 1');
        if(component.get('v.ocaRegistration.OCA_Locale__c') == 'es_MX'){
        component.set('v.countryMexico', true);
        }
       else{
        component.set('v.countryMexico', false);
        console.log('@@@@ Resolve');
        }
        helper.getUpdatedOCAfromChild(component, event, helper).then(
            function(resolveHandler){
                 //console.log('@@@@ Resolve');
               console.log('@@@ '+JSON.stringify(component.get('v.businessTypeList')));
                var Cat_Card_Record_Type = 'Cat Card Record Type';
                var SalesTaxExemptOptions = $A.get("$Label.c.GC_OCA_Business_Background_SalesTaxExemptOptions");
                var PriorBankruptcyOptions = $A.get("$Label.c.GC_OCA_Business_Background_PriorBankruptcyOptions");
                var POWOptions = $A.get("$Label.c.GC_OCA_Business_Background_POW_Options");
                var powOption = component.get('v.ocaRegistration.PO_Required__c');
                var InvoiceOptions = $A.get("$Label.c.GC_OCA_Business_Background_Invoice_Options");
                var invoiceOption = component.get('v.ocaRegistration.Invoice_Requested__c');
                var salesTaxOption = component.get('v.ocaRegistration.Sales_Tax_Exempt__c');
                var isJointApp = component.get('v.ocaRegistration.isJointApp__c');
              //  console.log('@@@@ Resolve 37'+component.get('v.ocaRegistration.Business_Type__c'));
               
                   component.set('v.ocaBusinessType',component.get('v.ocaRegistration.Business_Type__c'));
                   //component.set('v.individualBusinessType',false);
             
               // console.log('federal taxid 52'+component.get('v.ocaRegistration.Federal_Tax_ID_Number__c'));
               component.set('v.isJointApp', isJointApp);
                component.set('v.SalesTaxExemptOptions', (typeof SalesTaxExemptOptions === 'object') ? SalesTaxExemptOptions : JSON.parse(SalesTaxExemptOptions.replace(/\r\n/gi,'').replace(/\s+/g, ' ')))
                component.set('v.PriorBankruptcyOptions', (typeof PriorBankruptcyOptions === 'object') ? PriorBankruptcyOptions : JSON.parse(PriorBankruptcyOptions.replace(/\r\n/gi,'').replace(/\s+/g, ' ')))
                component.set('v.POWOptions', (typeof POWOptions === 'object') ? POWOptions : JSON.parse(POWOptions.replace(/\r\n/gi, '').replace(/\s+/g, ' ')));
                component.set('v.POWOption', powOption.toString());
                component.set('v.InvoiceOptions', (typeof InvoiceOptions === 'object') ? InvoiceOptions : JSON.parse(InvoiceOptions.replace(/\r\n/gi,'').replace(/\s+/g, ' ')))        
                component.set('v.InvoiceOption', invoiceOption.toString());
                component.set('v.SalesTaxExemptOption', salesTaxOption.toString());
             //   console.log('federal taxid = '+component.get('v.ocaRegistration.Federal_Tax_ID_Number__c'));
                component.set('v.federalTaxId', component.get('v.ocaRegistration.Federal_Tax_ID_Number__c'));
                component.set('v.ocaBusinessName', component.get('v.ocaRegistration.Account__r.Name'));
                component.set('v.phoneNumber', component.get('v.ocaRegistration.Business_Phone__c'));
             
                if((component.get('v.ocaRegistration.Account__r.RecordType.Name') == 'Prospect Account Type')  
                 && (component.get('v.ocaRegistration.Account__r.Name').includes('oca'))){
                 
                     component.set('v.ocaRegistration.Account__r.Name','');
                    component.set('v.ocaRegistration.Account__r.Cust_DBA__c','');
              }
                var steps =  component.get('v.progressStepper');
                var currentIndex = component.get('v.SectionIndex');
           
				var bankruptcyocaRegistration = component.get('v.ocaRegistration.Prior_Bankruptcy__c');
                component.set('v.PriorBankruptcyOption', bankruptcyocaRegistration);
                if (component.get('v.ocaRegistration.Prior_Bankruptcy__c') != 'No' && component.get('v.ocaRegistration.Prior_Bankruptcy__c') != undefined){
                    component.set('v.displayBankruptcyReason', true);
                }
              //  console.log('business type form oCA'+component.get('v.ocaRegistration.Business_Type__c'));

                if (component.get('v.ocaRegistration.Account__r.OCA_Industry__c')!= undefined){
                    var industry = component.get('v.ocaRegistration.Account__r.OCA_Industry__c');
                    component.set('v.selectedIndustry', industry);
                }
             
                if((component.get('v.ocaRegistration.RecordTypeId') != undefined) && (component.get('v.ocaRegistration.RecordType.Name') == Cat_Card_Record_Type)){
                     component.set('v.isCatCard', true);
                  //console.log('---isCatCard'+isCatCard);
                }
              
           
                try{
                    var requiredFields = new Map();
                    //added by ankita
                    
                   
                    let intervalId = setInterval(() => {
                        let flds = component.find('ocaRegistration');
                        if(flds && flds.length && flds.length > 0){
                            clearInterval(intervalId);
                            var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
                                var fieldName = inputCmp.get('v.name');	
                               // console.log('input name = ' + inputCmp.get('v.name'));
                                //console.log('input value = ' + inputCmp.get('v.value'));
                                if (!inputCmp.get('v.name').includes("BusinessStartDate")
                                    && !inputCmp.get('v.name').includes("State")
                                     && !inputCmp.get('v.name').includes("PriorBankruptcy")
                                      && !inputCmp.get('v.name').includes("Phone") ) {
                                    if (inputCmp.get('v.value') == null || inputCmp.get('v.value') == '' || inputCmp.get('v.value') == 'undefined' || inputCmp.get('v.value') === undefined){
                                        
                                        if(inputCmp.get("v.name").includes("Industry")){
                                            component.set("v.hideIndustryLabel", "hideLabel");
                                            component.set("v.industryDefault", true);
                                            //console.log('hide label');                
                                        }else {
                                            inputCmp.set("v.variant", "label-hidden");
                                        }
                                        if(inputCmp.get("v.name").includes("businessType")){
                                            component.set("v.hidebusinessTypeLabel", "hideLabel");
                                         //   component.set("v.industryDefault", true);
                                            // console.log('hide label');                
                                        }else {
                                            //  console.log('hide label in else'); 
                                            inputCmp.set("v.variant", "label-hidden");
                                        }
                                      
                                    }else{
                                          
                                        if(inputCmp.get("v.name").includes("Industry")){
                                            component.set("v.hideIndustryLabel", "");
                                            component.set("v.industryDefault", false);
                                        } else{
                                            inputCmp.set("v.variant", "");                    
                                        }
                                        // console.log('hide label in else 131'); 
                                        // if(inputCmp.get("v.name").includes("businessType")){
                                        //     component.set("v.hidebusinessTypeLabel", "hideLabel");
                                        //  //   component.set("v.industryDefault", true);
                                        //  console.log('hide label in else 135'); 
                                        //     //console.log('hide label');                
                                        // }else {
                                        //     console.log('hide label in else 138'); 
                                        //     inputCmp.set("v.variant", "");
                                           // component.set("v.hidebusinessTypeLabel", "");
                                        //}
                                    }


                                    

                                    
                                }
                                if (inputCmp.get('v.name').includes("BusinessStartDate")){
                                    var inputVal = inputCmp.get("v.value");
                                 
                                    if(inputVal){
                                        if(!$A.util.hasClass(inputCmp,'value-added')){
                                            $A.util.addClass(inputCmp,'value-added');
                                        }
                                    }else{
                                        if($A.util.hasClass(inputCmp,'value-added')){
                                            $A.util.removeClass(inputCmp,'value-added');  
                                        }
                                    }
                                }
                                if (inputCmp.get('v.name').includes("Display_Fiscal_Code__c")){
                                    
                              
                                    if(inputCmp.get('v.value') == null || inputCmp.get('v.value') == '' || inputCmp.get('v.value') == 'undefined' || inputCmp.get('v.value') === undefined){
                                    
                                        inputCmp.set("v.variant", "label-hidden");
                                    
                                    }else{
                                        //$A.util.removeClass("label-hidden");
                                        inputCmp.set("v.variant", "");
                                     
                                    }

                                } 
                                if (inputCmp.get('v.name').includes("YearOfExperience")){
                                    
                              
                                    if(inputCmp.get('v.value') == null || inputCmp.get('v.value') == '' || inputCmp.get('v.value') == 'undefined' || inputCmp.get('v.value') === undefined){
                                    
                                        inputCmp.set("v.variant", "label-hidden");
                                    
                                    }else{
                                        //$A.util.removeClass("label-hidden");
                                        inputCmp.set("v.variant", "");
                                     
                                    }

                                } 
                                if (inputCmp.get('v.name').includes("Doing_Business_As_Required__c")){
                                    
                              
                                    if(inputCmp.get('v.value') == null || inputCmp.get('v.value') == '' || inputCmp.get('v.value') == 'undefined' || inputCmp.get('v.value') === undefined){
                                    
                                        inputCmp.set("v.variant", "label-hidden");
                                    
                                    }else{
                                        $A.util.removeClass("label-hidden");
                                        inputCmp.set("v.variant", "");
                                     
                                    }

                                } if (inputCmp.get('v.name').includes("Business_Name_Required__c")){
                                  //  console.log('input name 220');
                              
                                    if(inputCmp.get('v.value') == null || inputCmp.get('v.value') == '' || inputCmp.get('v.value') == 'undefined' || inputCmp.get('v.value') === undefined){
                                     // console.log('in 223');
                                        inputCmp.set("v.variant", "label-hidden");
                                    
                                    }else{
                                        $A.util.removeClass("label-hidden");
                                        inputCmp.set("v.variant", "");
                                     
                                    }

                                }
                                if (inputCmp.get('v.name').includes("Business_Description_Required__c")){
                                    
                              
                                    if(inputCmp.get('v.value') == null || inputCmp.get('v.value') == '' || inputCmp.get('v.value') == 'undefined' || inputCmp.get('v.value') === undefined){
                                    
                                        inputCmp.set("v.variant", "label-hidden");
                                    
                                    }else{
                                        $A.util.removeClass("label-hidden");
                                        inputCmp.set("v.variant", "");
                                     
                                    }

                                }
                               
                                   // console.log('hide label');   
                                    // if(inputCmp.get("v.name").includes("businessType")){
                                    //     console.log('hide label 1');   
                                    //     component.set("v.hidebusinessTypeLabel", "hideLabel");
                                    //     component.set("v.businessTypeDefault", true);
                                    //     console.log('hide label 2');                
                                    // }else {
                                    //     console.log('in 2');
                                    //     if(inputCmp.get('v.value') == null || inputCmp.get('v.value') == '' || inputCmp.get('v.value') == 'undefined' || inputCmp.get('v.value') === undefined){
                                    //         component.set("v.hidebusinessTypeLabel", "hideLabel");
                                    //     }else{
                                    //         console.log('in 3');
                                    //     component.set("v.hidebusinessTypeLabel", "");
                                    //     inputCmp.set("v.variant","");
                                    //     }
                                    // }
                            
                                
                                  
                                if (inputCmp.get('v.required')) {
                                    //console.log(inputCmp.get('v.name')+':::::::::::'+inputCmp.get('v.value'));
                                    if(!$A.util.isEmpty(inputCmp.get('v.value'))){
                                        requiredFields[inputCmp.get('v.name')] = inputCmp.get('v.value');
                                    }else{
                                        requiredFields[inputCmp.get('v.name')] = '';
                                    } 
                                }
                            }, true);
                            
                            component.set('v.requiredFields',requiredFields);
                            var fieldValues = Object.values(requiredFields);
        
                            for(var i=0; i< fieldValues.length; i++){
                                if(fieldValues[i] == null || fieldValues[i] == ''){
                                    component.set('v.DisableNextSection', true);
                                    break;
                                }else{
                                    component.set('v.DisableNextSection', false);
                                }
                            }
                            
                            //console.log('required fields value is:'+JSON.stringify(component.get('v.requiredFields')));
                        }
                    },500);
                  
                }catch (e){
                    //console.log('@@@ error is:'+e.message);
                }
                if(component.get('v.DisableCustomerFields') == true) {
                    var resultsToast = $A.get("e.force:showToast");
                    resultsToast.setParams({
                        "type": "warning",
                        "mode": "dismissible",
                        "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                        "message": $A.get("$Label.c.GC_OCA_Customer_Account_Type_Error")
                    }); 
                    resultsToast.fire();
                }
            },
            function(rejectHandler){
                //console.log('rejected');
            }
        );
    
        }catch (e){
            //console.log('@@@ '+e.message)
        }
        /* Added by Ashwini for country list*/
                    let countriesList = libphonenumber.getCountries();
                    
                    /* MCF UI: princmr - initialize new list to combine country with country code */
                    let countryAndCodeList = [];
                    
                    /* Loop through country list and append country code */
                    countriesList.forEach(function(item) {
                        let countryCode= libphonenumber.getCountryCallingCode(item);
                        let countryAndCode = item + ' (+' + countryCode + ')';
                        countryAndCodeList.push(countryAndCode);
                    });
                    component.set('v.countriesList', countryAndCodeList);
        //console.log('country list = ' + component.get('v.countriesList'));
        /*   new changes for phone */
        component.set('v.phoneNumber', component.get('v.ocaRegistration.Business_Phone__c'));
        //console.log('phoneNumber p2=== ' + component.get('v.phoneNumber'));
        component.set('v.UsedOption', 'Yes');
                   /* if(component.get('v.ocaRegistration.Business_Phone__c.Phone') != undefined && component.get('v.phoneNumber') == undefined){
                        component.set('v.phoneNumber', component.get('v.ocaRegistration.Business_Phone__c.Phone'));
                        //console.log('phoneNumber p3=== ' + component.get('v.phoneNumber'));
                        component.set('v.UsedOption', 'No');
                    } */
                  //   helper.OCABusiTypeSettings(component,helper,results,event);
               //  console.log('safter helper calling');
               if(component.get('v.businessTypeLabels') == 'None'){
             //   console.log('in if 254');
                component.set('v.DisableNextSection', true);
            }else{
               // console.log('in else 257');
                component.set('v.DisableNextSection', false);
            }
    },
    handleChange: function (component, event, helper) {
       //component.set(event.getSource().get('v.id'), event.getSource().get('v.value'));
       
        var toggle = event.getSource().get('v.value');
        var ocaRegistration = JSON.parse(JSON.stringify(component.get("v.ocaRegistration")));
  
        if(toggle = 'No') {
           component.set('v.ocaRegistration.Bankruptcy_Description__c', "");
        }    else {
            
                    component.set(event.getSource().get('v.id'), event.getSource().get('v.value'));

        }
        helper.validateAllFieldsHelper(component, event, helper);
        helper.hideFieldLabel(component, event, helper);
    },
    checkCountry: function(component, event, helper) {
		var country = event.getSource().get('v.value');
		helper.stateCheck(component, country, component.get('v.formSettings').Country_of_Incorporation_Required__c);
	},
 //san change for other countries
     checkCountryincorp: function(component, event, helper){
        var gender = event.getSource().get('v.value');
		helper.stateCheck(component, gender, "v.BirthStateList", "ownerBirthState", "v.BirthEnableState", component.get('v.formSettings').Owner_State_Of_Birth_Required__c);
     },
    Datevalidation : function(component, event, helper) {
        helper.DatevalidationHelper(component, event, helper);
        //helper.itemsChangeHelper (component, event);
        helper.validateAllFieldsHelper(component, event, helper);
    },

    saveAndExit : function(component, event, helper) {
        //console.log('in save exit method');
        helper.saveAndExitHelper(component, event);
        /*component.set('v.ocaRegistration.Invoice_Requested__c', component.get('v.InvoiceOption'));
        component.set('v.ocaRegistration.PO_Required__c', component.get('v.POWOption'));
        component.set('v.ocaRegistration.Sales_Tax_Exempt__c', component.get('v.SalesTaxExemptOption'));
        component.set('v.ocaRegistration.Business_Phone__c', component.get('v.phoneNumber'));
        component.set('v.ocaRegistration.Business_Phone_Country_Code__c', component.get('v.phoneCountry'));
		var saveAndExit = component.getEvent("saveAndExit");
		saveAndExit.fire();*/
	},
    handlerCatCardEvts : function(component, event, helper) {
        // console.log('in hadnler cat card event');
        var screenDescription = event.getParam("description");
        var buttonDesc = event.getParam("buttonDesc");
        
       // console.log('Fired33'+isCoApplicantsValid);
        if(screenDescription == "BusinessContact" && buttonDesc == "SaveAndExit"){
            var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
                inputCmp.showHelpMessageIfInvalid();
                //console.log(`~~~ ${inputCmp.get('v.name')} -> ${inputCmp.get('v.value')}`);
        		if(inputCmp.get('v.value') == null || inputCmp.get('v.value') == ""){
                   // console.log(`true a`);
                    return true && validSoFar;
        		}
        		else{
                    //console.log(`~ validity ${inputCmp.get('v.validity').valid}`);
                	return validSoFar && inputCmp.get('v.validity').valid;
        		}
            }, true);
            if(allValid){
                helper.saveAndExitHelper(component, event);
            }
            else {
                var resultsToast = $A.get("e.force:showToast");
                resultsToast.setParams({
                    "type": "error",
                    "mode": "sticky",
                    "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                    "message": $A.get("$Label.c.GC_OCA_Invalid_Form_Error_Message")
                }); 
                resultsToast.fire();
                // Close the action panel
                var dismissActionPanel = $A.get("e.force:closeQuickAction");
                dismissActionPanel.fire();
            }
        }
	},
	nextSection : function(component, event, helper) {
        var validateBusinessContact = component.get("v.validateBusinessContact");
        var isBusinessContactValid = event.getParam("isAllValid");
		var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
            inputCmp.showHelpMessageIfInvalid();
            return validSoFar && inputCmp.get('v.validity').valid;
        }, true);
        //console.log('im here next'+allValid);
        if ((validateBusinessContact && isBusinessContactValid && allValid) || (validateBusinessContact == false && allValid)) {
            var countryPhoneCode = component.get('v.phoneCountry');
            var industry = component.get('v.ocaRegistration.Account__r.OCA_Industry__c');
      
   // Added to combine the value of Contact Full name add update the Account name US: 41110     
  if(((component.get('v.selectedBusinessType') =='Individual') ||  component.get('v.ocaRegistration.Business_Type__c') == 'Sole Proprietor' || 
  component.get('v.ocaRegistration.Business_Type__c') == 'Individual with business activity' || component.get('v.selectedBusinessType') =='Individual with business activity') && component.get('v.countryMexico') == true);
  {
    var firstName = component.get('v.ocaRegistration.Business_Contact__r.FirstName');  
    var LastName = component.get('v.ocaRegistration.Business_Contact__r.LastName');  
    var middleName = component.get('v.ocaRegistration.Business_Contact__r.Middle_Name__c');     
    var SecondLastName = component.get('v.ocaRegistration.Business_Contact__r.Second_Last_Name__c');
    
    if(component.get('v.countryMexico') == true)
    {
    if(middleName != null && middleName != '' && middleName!= undefined && middleName!= 'undefined')
    {
        var combineVal = firstName + ' ' + middleName + ' ' + LastName + ' ' + SecondLastName;
    }
    else if(middleName == null || middleName == '' || middleName == undefined || middleName == 'undefined')
    {
        var combineVal = firstName + ' ' + LastName + ' ' + SecondLastName;
    }
    component.set('v.ocaRegistration.Account__r.Name',combineVal);
  } 
}     
        if(component.get('v.selectedBusinessType') =='Individual')
        {
         component.set('v.ocaRegistration.Business_Type__c','Sole Proprietor');   
         component.set('v.ocaRegistration.Business_Phone__c','');
         }
         else if( (component.get('v.selectedBusinessType') =='Individual with business activity'))
         {
            component.set('v.ocaRegistration.Business_Type__c','Individual with business activity');
            component.set('v.ocaRegistration.Business_Phone__c','');
         }
         else if(component.get('v.selectedBusinessType') =='Company')
         {
         component.set('v.ocaRegistration.Business_Type__c','Corporation');
         component.set('v.ocaRegistration.Business_Phone__c', component.get('v.phoneNumber'));
         component.set('v.ocaRegistration.Business_Phone_Country_Code__c', component.get('v.phoneCountry'));
         component.set('v.ocaRegistration.Business_Contact__r.Mobile_Country_Code__c', countryPhoneCode);
         }
         else {     
        component.set('v.ocaRegistration.Business_Type__c', component.get('v.selectedBusinessType'));
        component.set('v.ocaRegistration.Business_Phone__c', component.get('v.phoneNumber'));
        component.set('v.ocaRegistration.Business_Phone_Country_Code__c', component.get('v.phoneCountry'));
        component.set('v.ocaRegistration.Business_Contact__r.Mobile_Country_Code__c', countryPhoneCode);
         }
            component.set('v.ocaRegistration.Federal_Tax_ID_Number__c', component.get('v.federalTaxId'));
         //   component.set('v.ocaRegistration.Business_Type__c', component.get('v.ocaBusinessType'));
            component.set('v.ocaRegistration.Account__r.OCA_Industry__c', component.get('v.selectedIndustry'));
            component.set('v.ocaRegistration.Invoice_Requested__c', component.get('v.InvoiceOption'));
            component.set('v.ocaRegistration.PO_Required__c', component.get('v.POWOption'));
            component.set('v.ocaRegistration.Sales_Tax_Exempt__c', component.get('v.SalesTaxExemptOption'));
            //console.log('prior bankruptcy = ' + component.get('v.PriorBankruptcyOption'));
            component.set('v.ocaRegistration.Prior_Bankruptcy__c', component.get('v.PriorBankruptcyOption'));
           
          //  component.set('v.ocaRegistration.Account__r.Name', component.get('v.ocaBusinessName'));
            var indexNumber = component.get('v.SectionIndex');
            var steps =  component.get('v.progressStepper');
            
            indexNumber = indexNumber + 1;
            var currentStep = steps[indexNumber].name;
            component.set('v.ocaRegistration.OCA_Saved_State_Index_Number__c', indexNumber);
            component.set('v.ocaRegistration.Last_Saved_Step__c', currentStep);
            //console.log('Business type 444=' + component.get('v.ocaRegistration.Business_Type__c'));
            var nextSection = component.getEvent("nextSection");
            // nextSection.setParams({
            //     "businessType": component.get('v.ocaRegistration.Business_Type__c')
            // }) 
            nextSection.fire();
            
        } else {
            var resultsToast = $A.get("e.force:showToast");
            resultsToast.setParams({
                "type": "error",
                "mode": "sticky",
                "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                "message": $A.get("$Label.c.GC_OCA_Invalid_Form_Error_Message")
            }); 
            resultsToast.fire();
            // Close the action panel
            var dismissActionPanel = $A.get("e.force:closeQuickAction");
            dismissActionPanel.fire();
        }
	},
    gotoPrevious : function(component) {
        try{
            component.set('v.ocaRegistration.Invoice_Requested__c', component.get('v.InvoiceOption'));
            component.set('v.ocaRegistration.PO_Required__c', component.get('v.POWOption'));
            component.set('v.ocaRegistration.Sales_Tax_Exempt__c', component.get('v.SalesTaxExemptOption'));
            component.set('v.ocaRegistration.Prior_Bankruptcy__c', component.get('v.PriorBankruptcyOption'));
            component.set('v.ocaRegistration.Business_Phone__c', component.get('v.phoneNumber'));
            component.set('v.ocaRegistration.Business_Phone_Country_Code__c', component.get('v.phoneCountry'));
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
    validateAllFields: function (component, event, helper)
    {
        
        helper.itemsChangeHelper(component, event);
        helper.validateAllFieldsHelper(component, event, helper);
        
        /*try{
            component.set('v.ocaRegistration.Invoice_Requested__c', JSON.parse(component.get('v.InvoiceOption')));
            component.set('v.ocaRegistration.PO_Required__c', JSON.parse(component.get('v.POWOption')));
            component.set('v.ocaRegistration.Sales_Tax_Exempt__c', JSON.parse(component.get('v.SalesTaxExemptOption')));
            component.set('v.ocaRegistration.Prior_Bankruptcy__c', component.get('v.PriorBankruptcyOption'));
            if(event.getSource().get('v.required')){
                var fieldValue = event.getSource().get('v.value');
                var fieldName = event.getSource().get('v.name');
                var fieldNameValueMap = component.get('v.requiredFields');
                fieldNameValueMap[fieldName] = fieldValue;
                component.set('v.requiredFields',fieldNameValueMap);
                //console.log('map values is:'+JSON.stringify(fieldNameValueMap));
                
                var fieldValues = Object.values(fieldNameValueMap);
                
                for(var i=0; i< fieldValues.length; i++){
                    if(fieldValues[i] == null || fieldValues[i] == ''){
                        component.set('v.DisableNextSection', true);
                        break;
                    }else{
                        component.set('v.DisableNextSection', false);
                    }
                }
                
            }
            
        }catch (e){
            //console.log(e.message);
        } */
    },
    validatePhone: function (component, event, helper) {
        helper.validatePhoneHelper(component, event, helper);
    },
    //for country code
    updateCountryCode: function (component, event, helper) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        var code = inputVal.slice(0, 2);
        component.set('v.phoneCountryCode', code);
    },

    handleValidate : function (cmp, event, helper){
        // acn validation
        var target = event.getSource();
        var inputVal = target.get("v.value");
       if(cmp.get('v.countryMexico') == false)
        {
        if (inputVal != null &&  inputVal != 'undefined' && inputVal.length < 9){
            cmp.set("v.minValue",9);
        } 
    }
    },

selectBusinessType:function(component,event,helper){
    //console.log('in event');
    component.set("v.hidebusinessTypeLabel", "");
    var selectedValue = event.getSource().get("v.value");
      //console.log('in event 519='+selectedValue);
    component.set('v.selectedBusinessType',selectedValue);
     helper.validateAllFieldsHelper(component, event, helper);
     if((selectedValue =='Individual')){
        component.set('v.ocaRegistration.Business_Type__c','Sole Proprietor');
        component.set('v.individualBusinessType',false);
     }
     else if(selectedValue =='Individual with business activity'){
        component.set('v.ocaRegistration.Business_Type__c','Individual with business activity');
        component.set('v.individualBusinessType',false);
     }
     else if(selectedValue =='Company'){
        component.set('v.ocaRegistration.Business_Type__c','Corporation');
        component.set('v.individualBusinessType',true);
     }
     else {
        component.set('v.ocaRegistration.Business_Type__c',selectedValue);
     }
     helper.itemsChangeHelper (component, event);
}

})