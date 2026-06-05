({
    init: function (component, event, helper) {
         //console.log('inside model init');
        let reg = component.get('v.ocaRegistration');
        var isCatCard = component.get('v.isCatCard');
        helper.getCountrySettings(component, event, helper);
        //console.log("Im after the getcountrysettings");
        //component.set("v.catCardReason","v.ocaRegistration.Reason_for_Cat_Card__c");
        helper.fillCreditLimitOptions(component, event, helper);
        //console.log("Im after the fillcreditlimitoptions");
        helper.fillreasonforcatcardoptions(component, event, helper);
        //console.log(`~~~ cat card reason ${component.get("v.ocaRegistration.Reason_for_Cat_Card__c")}`);
        if(component.get("v.ocaRegistration.Reason_for_Cat_Card__c") ){
        	component.set("v.catCardReason",component.get("v.ocaRegistration.Reason_for_Cat_Card__c"));
        //console.log(`~~~ cat card reason ${component.get("v.ocaRegistration.Reason_for_Cat_Card__c")}`);
    	}
        if (isCatCard) {
            helper.setReasonFieldLabel(component, event, helper);
        }
        //component.set("v.catCardReason","v.ocaRegistration.Reason_for_Cat_Card__c");
        helper.getUpdatedOCAHelper(component, event, helper);
        //console.log(`~~~ form Settings ${JSON.stringify(component.get("v.formSettings"))}`);
        var device = $A.get("$Browser.formFactor");
        if (device == 'PHONE')
            component.set("v.ocamobile", "yes");
        else
            component.set("v.ocamobile", "no");
        var parentMethod = component.get('v.parentMethod');
        var componentName = 'GC_OCA_Model';
        var ocaId = component.get('v.ocaRegistration.Id');
        var steps = component.get('v.progressStepper');
        var currentIndex = component.get('v.SectionIndex');
        var finalClosure = component.get("v.finalCLosure");
        // Added for CA financial Disclosur Note

        if (finalClosure == 'true') {
            component.set("v.finalClosureLabel", true);
        }
        else if (finalClosure == 'false') {
            component.set("v.finalClosureLabel", false);
        }
        //  if(component.get('ocaRegistration.OCA_Locale__c,en_CA')){
        //     component.set("v.displayTranslationTab", true); 
        //  }else{
        //     component.set("v.displayTranslationTab", false); 
        //  }
        //  component.set("v.finalClosureLabel",finalClosure);
        //console.log(` display translation tab ${component.get('v.displayTranslationTab')} ${component.get('v.preliminaryFormSettings.Locale__c')}`);
        if(component.get('v.preliminaryFormSettings.Locale__c')!= undefined && component.get('v.preliminaryFormSettings.Locale__c').includes(component.get('v.ocaRegistration.OCA_Locale__c'))){
            component.set('v.displayTranslationTab',true);
        }else{
            component.set('v.displayTranslationTab',false);
        }
        //console.log(` 11 display translation tab ${component.get('v.displayTranslationTab')}`);
        //console.log('finalClosure in model'+component.get("v.finalClosureLabel"));
        var MachineOperatorOptionsOne = $A.get("$Label.c.GC_OCA_Model_Operator_One");
        component.set('v.MachineOperatorOptionsOne', (typeof MachineOperatorOptionsOne === 'object') ? MachineOperatorOptionsOne : JSON.parse(MachineOperatorOptionsOne.replace(/\r\n/gi, '').replace(/\s+/g, ' ')))
        var MachineOperatorOptionsTwo = $A.get("$Label.c.GC_OCA_Model_Operator_Two");
        component.set('v.MachineOperatorOptionsTwo', (typeof MachineOperatorOptionsTwo === 'object') ? MachineOperatorOptionsTwo : JSON.parse(MachineOperatorOptionsTwo.replace(/\r\n/gi, '').replace(/\s+/g, ' ')))
        var existingMechOp = component.get('v.ocaRegistration.Machine_Operator__c');
        var lastIndex = component.get('v.MachineOperatorOptionsOne').length - 1;
        var lastOption = component.get('v.MachineOperatorOptionsOne')[lastIndex].value;
        if (!(existingMechOp === undefined)) {
            if (existingMechOp.startsWith(lastOption)) {
                component.set('v.displayMechTwo', true);
                component.set('v.MachineOperatorOne', lastOption);
                var mechOneLength = lastOption.length;
                var mechTwo = existingMechOp.substring(mechOneLength + 1);
                //console.log('mech two = ' + mechTwo);
                component.set('v.MachineOperatorTwo', mechTwo);
            } else {
                component.set('v.MachineOperatorOne', existingMechOp);
            }

        }
        ////console.log('selected family before init = '
		if(component.get('v.ocaRegistration.Product_Family__c') != undefined && component.get('v.ocaRegistration.Product_Family__c') != null) {
        	component.set("v.SelectedFamily", component.get('v.ocaRegistration.Product_Family__c'));
		}
        component.set('v.ocaLocale', component.get('v.ocaRegistration.Business_Contact__r.Portal_Locale__c'));
        //console.log('oca_locale ==' + JSON.stringify(component.get('v.ocaRegistration')));
        helper.populateModelHelper(component, event, helper);
        /*//console.log('selected model at init ' + component.get('v.SelectedModel'));
        if (component.get('v.SelectedModel')=== undefined){
            component.set('v.SelectedModel', '');
            //console.log('selected model after init ' + component.get('v.SelectedModel'));
        }*/
        console.log('selected model = ' + component.get('v.ocaRegistration.Product__c'));
        component.set('v.SelectedModel', component.get('v.ocaRegistration.Product__c'));

        if (component.get('v.ocaRegistration.Product_Price__c') != 0 && !(component.get('v.ocaRegistration.Product_Price__c') === undefined)) {
            component.set('v.Price', component.get('v.ocaRegistration.Product_Price__c'));
        } else {
            component.set('v.Price', component.get('v.DefaultPrice'));
        }
        if (!(component.get('v.ocaRegistration.Used_or_New__c') === undefined)) {
            component.set('v.UsedOption', component.get('v.ocaRegistration.Used_or_New__c'));
        }
        var UsedOptions = $A.get("$Label.c.GC_OCA_Model_Option");
        component.set('v.UsedOptions', (typeof UsedOptions === 'object') ? UsedOptions : JSON.parse(UsedOptions.replace(/\r\n/gi, '').replace(/\s+/g, ' ')))
        //component.set('v.SelectedModel', component.get('v.ocaRegistration.Product__c'));

        //added by ankita for erewardContactStory
        var options = $A.get("$Label.c.GC_OCA_RewardContact_YesNo");
        component.set('v.contactRewardOptions', (typeof options === 'object') ? options : JSON.parse(options.replace(/\r\n/gi, '').replace(/\s+/g, ' ')))
        // //console.log('before map');
        //helper.validateAllFieldsHelper(component, event, helper);
        var requiredFields = new Map();

        var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
            var formList = component.find('ocaRegistration');
            //formList.forEach(function(inputCmp){
            //added by krishna on oct4
            if (inputCmp.get('v.name').includes("Family") || inputCmp.get('v.name').includes("Model_Required__c") || inputCmp.get('v.name').includes("Reason_for_Cat_Card")) {
                var inputVal = inputCmp.get("v.value");
                if (inputVal == null || inputVal == '' || inputVal === undefined) {
                    inputCmp.set("v.variant", "label-hidden");
                    $A.util.addClass(inputCmp, 'label-hidden');
                } else {
                    inputCmp.set("v.variant", "");
                    if ($A.util.hasClass(inputCmp, 'label-hidden')) {
                        $A.util.removeClass(inputCmp, 'label-hidden');
                    }
                }
            }
            if (inputCmp.get('v.required')) {
                // console.log(inputCmp.get('v.name')+':::::::::::'+inputCmp.get('v.value'));
                if (!$A.util.isEmpty(inputCmp.get('v.value'))) {
                    requiredFields[inputCmp.get('v.name')] = inputCmp.get('v.value');
                } else {
                    requiredFields[inputCmp.get('v.name')] = '';
                }
            }
        }, true);
        // Added by SM to handle required field validation
        var isCatCard = component.get('v.isCatCard');
        if (isCatCard) {
            var creditLimit = component.find("creditLimit");
            if (typeof creditLimit != undefined) {
                if (component.get('v.ocaRegistration.Credit_Amount__c')) {
                    if (helper.isCreditLimitAmountInCreditLimitOptions(component, event, helper)) {
                        component.set('v.creditLimitSelected', component.get('v.ocaRegistration.Credit_Amount__c').toString());
                    }
                    else {
                        component.set('v.creditLimitSelected', $A.get("$Label.c.GC_OCA_Model_creditlimitoption_Other"));
                    }
                }
                component.set('v.otherCreditAmt', component.get('v.ocaRegistration.Credit_Amount__c'));

                if (creditLimit.get('v.required')) {
                    if (!$A.util.isEmpty(creditLimit.get('v.value'))) {
                        requiredFields[creditLimit.get('v.name')] = creditLimit.get('v.value');

                    } else {
                        requiredFields[creditLimit.get('v.name')] = '';
                    }
                }
            }

            // Added by harshdeep for MX- Update financing pages fields
            if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true){
                component.set('v.isMXLocale', true); 
                if(component.get('v.ocaRegistration.Business_Type__c') == 'Individual with business activity')
                {
                    component.set('v.isIndividualWithBusiness', true); 
                }
                else if(component.get('v.ocaRegistration.Business_Type__c') == 'Corporation')
                {
                component.set('v.isCompany', true);    
                }
                else if(component.get('v.ocaRegistration.Business_Type__c') == 'Sole Proprietor')
                {
                    component.set('v.isIndividual', true);    
                }               
            }

            if(component.get('v.ocaRegistration.Rental_Rebuild_Repair_Price__c')== 0 )
               { 
                component.set('v.rentalRebuildRepair',null);    
            }
            else 
            {     
            component.set('v.rentalRebuildRepair',component.get("v.ocaRegistration.Rental_Rebuild_Repair_Price__c"));    
            component.set('v.isComplete', false);
            }

            
            if (component.get('v.ocaRegistration.Need_more_Authorized_Users__c') != undefined || component.get('v.ocaRegistration.Need_more_Authorized_Users__c') != '' )
            {
            component.set('v.needMoreAU', component.get('v.ocaRegistration.Need_more_Authorized_Users__c'));
            component.set('v.isComplete', false);
            }

            //Added by harshdeep to reslove the label display issue on load for MX
            let rentalrebuildrepair = component.get('v.ocaRegistration.Rental_Rebuild_Repair_Price__c');
            if (rentalrebuildrepair) {
               
                component.find('rentalrebuildrepair').set("v.variant", "");
                }
 
            
            let needMoreAU = component.get('v.ocaRegistration.Need_more_Authorized_Users__c');
                if (needMoreAU) {
                    component.find('needMoreAU').set("v.variant", "");
                }
                      
            let catCardPromo = component.get('v.ocaRegistration.Cat_Card_Promo_Code__c');
            if (catCardPromo) {
                //component.find('catCardPromo').set("v.variant", "");
                component.set("v.hideCatCardPromoLabel", "");
            }  
            else{
                component.set("v.hideCatCardPromoLabel", "hideLabel");
            } 
            
                    
            let additionaluser2 = component.get('v.ocaRegistration.Additional_Authorized_User_Name_2__c');
                if (additionaluser2) {
                    component.find('additionaluser2').set("v.variant", "");
                }  

            let additionaluser = component.get('v.ocaRegistration.Additional_Authorized_User_Name__c');
            if (additionaluser) {
                component.find('additionaluser').set("v.variant", "");
            }
           //added by ankita for contact reward story
            var rewardContact = component.find("rewardContact");
            if (component.get('v.ocaRegistration.Are_you_the_rewards_contact__c') != undefined) {
            //    console.log('rewardContact' + rewardContact);
                if (component.get('v.ocaRegistration.Are_you_the_rewards_contact__c')) {

                    component.set('v.selectedContactRewardOption', component.get('v.ocaRegistration.Are_you_the_rewards_contact__c'));
                    component.set('v.isComplete', false);
                }

            }
            if(rewardContact != null && typeof (rewardContact) != 'undefined')
            if (rewardContact.get('v.required')) {
                if (!$A.util.isEmpty(rewardContact.get('v.value'))) {
                   // console.log('rewardcontact value 154' + rewardContact.get('v.value'));
                  //  console.log('rewardcontact value 155' + rewardContact.get('v.name'));

                    requiredFields[rewardContact.get('v.name')] = rewardContact.get('v.value');

                } else {
                    requiredFields[rewardContact.get('v.name')] = '';
                }
            }

           helper.setFieldLabel(component);

            //console.log('comcheck--creditLimit1'+creditLimit.get('v.value'));
        }


        // console.log('required fields value is:'+JSON.stringify(requiredFields));
        component.set('v.requiredFields', requiredFields);
        var fieldValues = Object.values(requiredFields);
        for (var i = 0; i < fieldValues.length; i++) {
            if (fieldValues[i] == null || fieldValues[i] == '') {
                component.set('v.isComplete', false);
                break;
            } else {
                component.set('v.isComplete', true);
            }
        }

        if (isCatCard) {
            let creditLimitselection = component.get('v.creditLimitSelected');
            if (creditLimitselection === $A.get("$Label.c.GC_OCA_Model_creditlimitoption_Other")) {
                let amt = parseInt(component.get('v.otherCreditAmt'));
                if (isNaN(amt) || amt < 10001) {
                    // component.find('otherCreditAmtInp').reportValidity();
                    component.set('v.isComplete', false);
                }
            }

        }
        ////console.log('selected family before init = ' + component.get('v.SelectedFamily'));
        ////console.log('step = ' + JSON.stringify(steps[currentIndex + 1]));
        //component.set('v.nextSectionLabel', steps[currentIndex + 1].name);
        /*component.set('v.SelectedModel', component.get('v.ocaRegistration.Product__r.Name'));
        if (!component.get('v.SelectedModel') === undefined){
            component.set('v.isModelList', true);
        } */
        ////console.log('Next Step = ' + component.get('v.nextSectionLabel'));
        /*parentMethod.getUpdatedOCA(ocaId, componentName, function(result){
            //console.log('updated oca = ' + JSON.stringify(result.updatedOCA));                	
            component.set('v.ocaRegistration', result.updatedOCA);
            component.set('v.SelectedFamily', component.get('v.ocaRegistration.Product_Family__c'));
            //component.set('v.Price', component.get('v.ocaRegistration.Product_Price__c'));
            //console.log('selected family in init = ' + component.get('v.SelectedFamily'));
           // helper.populateModelHelper(component, event, helper);
            //component.set('v.SelectedModel', component.get('v.ocaRegistration.Product__r.Name'));
            component.set('v.Price', component.get('v.ocaRegistration.Product_Price__c'));
            //console.log('price in init = ' + component.get('v.Price'));
            helper.checkCompleteHelper(component, event, helper);
        });*/
        // helper.setDefaultValue(component, event, helper);
        if(component.get('v.ocaRegistration.Rewards_Contact_Phone_Number__c')!= null){
          //  helper.validatePhoneFormat(component,event,helper);
            component.set('v.isPhoneValidation',true);
           // helper.validatePhoneFormat(component,event,helper);
        }
        //console.log('contact list = ' + component.get('v.ocaRegistration.Rewards_Contact_Email_Address__c'));
        if(component.get('v.ocaRegistration.Rewards_Contact_Email_Address__c')!= null){
            component.set('v.isEmailValidation',true);
        }
        var validResult = helper.validateCatCardData(component);
        component.set('v.isComplete', validResult);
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
       // console.log('country list = ' + component.get('v.countriesList'));
        var portalLocale = component.get('v.ocaRegistration.Account__r.Billing_Country_OCA__c');
        // component.set('v.phoneCountry',portalLocale);
       // var defaultCountry = component.get("v.phoneCountryCode");
        //console.log('default country = ' + defaultCountry);
        let countryCodeDefault= libphonenumber.getCountryCallingCode(portalLocale);
        let countryAndCodeDefault = portalLocale + ' (+' + countryCodeDefault + ')';
        component.set('v.phoneCountry', countryAndCodeDefault);
    },
    populateModel: function (component, event, helper) {
        /*var parentMethod = component.get('v.parentMethod');
        var selectedFamily = component.get('v.SelectedFamily');
        component.set('v.isComplete', false);
        ////console.log('selected family is:'+selectedFamily);
        parentMethod.populateModel(selectedFamily, function(result){
            ////console.log('response from oca component:'+JSON.stringify(result));
            component.set('v.ModelList', result);
            if (component.get('v.ModelList').length>0){
                component.set('v.isModelList', true);
            }else{
                component.set('v.isModelList', false);
            }
            
        });*/
        helper.populateModelHelper(component, event, helper);
        helper.validateAllFieldsHelper(component, event, helper);
    },
    checkComplete: function (component, event, helper) {
        var isCatCard = component.get('v.isCatCard');
        if (isCatCard) {
            var validResult = helper.validateCatCardData(component);
            component.set('v.isComplete', validResult);
        } else
            helper.validateAllFieldsHelper(component, event, helper);
        //helper.checkCompleteHelper(component, event, helper);
    },
    handleCreditChangClick: function (component, event, helper) {
        if (component.get('v.creditLimitSelected') !== $A.get("$Label.c.GC_OCA_Model_creditlimitoption_Other")) {
            component.set('v.otherCreditAmt', '');
        }
    },

    handleCreditChangeValue: function (component, event, helper) {
        if (typeof component.get('v.creditLimitSelected') != 'undefined' && component.get('v.creditLimitSelected') !== $A.get("$Label.c.GC_OCA_Model_creditlimitoption_Other")) {
            component.set('v.popUpDisplayed', false);
        }
        if (component.get('v.creditLimitSelected') === $A.get("$Label.c.GC_OCA_Model_creditlimitoption_Other")) {
            component.set('v.ocaRegistration.Credit_Amount__c', component.get('v.otherCreditAmt'));
        }
        else {
            var selectedVal = component.get('v.creditLimitSelected');
            component.set('v.otherCreditAmt', '');
            component.set('v.ocaRegistration.Credit_Amount__c', parseInt(selectedVal));
        }
        var validResult = helper.validateCatCardData(component);

        if (component.get('v.creditLimitSelected') == $A.get("$Label.c.GC_OCA_Model_creditlimitoption_Other") && component.get('v.popUpDisplayed') === false) {
            component.set('v.openPopUpOnOther', true);
            component.set('v.popUpDisplayed', true);

            // console.log('openPopUpOnOther=='+component.get('v.openPopUpOnOther') );
        }
        component.set('v.isComplete', validResult);
        // let validOtherAmt = true;
        // if(component.get('v.creditLimitSelected') == $A.get("$Label.c.GC_OCA_Model_creditlimitoption_Other")){
        //     let amt = parseInt(component.get('v.otherCreditAmt'));
        //     if (isNaN(amt) || amt  < 10001 ){
        //         component.set('v.isComplete', false);
        //         validOtherAmt = false;
        //     }
        // }
        // component.set('v.isComplete', validResult && validOtherAmt);
    },

    saveAndExit: function (component, event, helper) {
        helper.validateCatCardData(component);
        component.set('v.ocaRegistration.Product_Family__c', component.get('v.SelectedFamily'));
       // alert(component.get('v.Price'));
        component.set('v.ocaRegistration.Product_Price__c', component.get('v.Price'));
        component.set('v.ocaRegistration.OCA_Saved_State_Index_Number__c', component.get('v.SectionIndex'));
        component.set('v.ocaRegistration.Used_or_New__c', component.get('v.UsedOption'));

        var indexNumber = component.get('v.SectionIndex');
        var steps = component.get('v.progressStepper');
        var currentStep = steps[indexNumber].name;
        component.set('v.ocaRegistration.Last_Saved_Step__c', currentStep);
        if(component.get('v.needMoreAU')== 'No')
        {
         component.set('v.ocaRegistration.Additional_Authorized_User_Name_2__c','');  
        }
        var saveAndExit = component.getEvent("saveAndExit");
        saveAndExit.fire();
    },
    nextSection: function (component, event, helper) {
       /* var countryData = component.get("v.countrySettings");
        var enrolledForPilotProgram = component.get("v.isEnrolledForPilotProgram");
      
        if(countryData.OCA_Pilot_Program__c === true && countryData.Enable_Dual_Design__c === true && enrolledForPilotProgram === 'true') {
            var resultsToast = $A.get("e.force:showToast");
            resultsToast.setParams({
                "type": "error",
                "mode": "sticky",
                "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                "message": $A.get("$Label.c.GC_OCA_Selectnonpilotdealer")
            });
            resultsToast.fire();
        } else { */
            var isCatCard = component.get('v.isCatCard');
            //console.log('added iscatcard--'+isCatCard );
            //console.log('@@@ '+component.get('v.ocaRegistration.Additional_Authorized_User_Name__c'));
            var typeBus = component.get('v.ocaRegistration.Account__r.Customer_Classification__c');
            if (isCatCard) {
                var validResult = helper.validateCatCardData(component);
                //console.log('next validResultvalidResult = ' + validResult);
                if (validResult) {
                    if(component.get('v.needMoreAU')== 'No')
                    {
                     component.set('v.ocaRegistration.Additional_Authorized_User_Name_2__c','');  
                    }
                    var nextSection = component.getEvent("nextSection");
                 
                     //console.log('next section in model = ' + component.get('v.rentalRebuildRepair'));
                    var BusinessType = component.get('v.ocaRegistration.Account__r.Customer_Classification__c');
    
                    nextSection.setParams({
                        "businessType": BusinessType
                    })
                    //component.set('v.ocaRegistration.Product_Price__c', component.get('v.Price'));
                    nextSection.fire();
                } else {
                    //console.log('i am here');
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
    
            } else {
                if (component.get('v.Price') != undefined) { // Add Catcard check here - SM
                    component.set('v.ocaRegistration.Product_Family__c', component.get('v.SelectedFamily'));
                    //let price = component.get('v.Price');
                    component.set('v.ocaRegistration.Product_Price__c', component.get('v.Price'));
                    if(component.get('v.SelectedModel')){
                        component.set('v.ocaRegistration.Product__c', component.get('v.SelectedModel'));
                    }
                    component.set('v.ocaRegistration.OCA_Saved_State_Index_Number__c', component.get('v.SectionIndex'));
                    component.set('v.ocaRegistration.Used_or_New__c', component.get('v.UsedOption'));
    
                    var indexNumber = component.get('v.SectionIndex');
                    var steps = component.get('v.progressStepper');
                    steps[indexNumber].completed = true;
                    component.set('v.progressStepper', steps);
                    indexNumber = indexNumber + 1;
                    var currentStep = steps[indexNumber].name;
                    //console.log('current step in model next section = ' + currentStep);
                    component.set('v.ocaRegistration.OCA_Saved_State_Index_Number__c', indexNumber);
                    component.set('v.ocaRegistration.Last_Saved_Step__c', currentStep);
                    var nextSection = component.getEvent("nextSection");
    
                    ////console.log('next section = ' + nextSection);
                    var BusinessType = component.get('v.ocaRegistration.Account__r.Customer_Classification__c');
    
                    nextSection.setParams({
                        "businessType": BusinessType
                    })
    
    
                    nextSection.fire();
    
                } else {
                    //console.log('i am here');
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
               // }
            }
        }
    },

    gotoPrevious: function (component) {
        try {
            var sectionIndex = component.get('v.SectionIndex');
            var previousSection = String(sectionIndex - 1);
            //console.log('previous section index:'+previousSection);
            var jumpToSectionEvent = component.getEvent("goBack");
            jumpToSectionEvent.setParams({
                "currentStep": previousSection
            });
            jumpToSectionEvent.fire();
        } catch (e) {
            //console.log('go back page error is: '+e.message);
        }

    },

    handleChange: function (component, event, helper) {
          // console.log('inside method');
        helper.toggleLabel(component, event);
        //    console.log('inside method 1');
        var validResult = helper.validateCatCardData(component);
        component.set('v.isComplete', validResult);
          //  console.log('handle chnge'+ component.get('v.isComplete'));
         //   var rewardContactPhoneNum = component.find("rewardsphonenumber");

    },
    showOtherValuePopup: function (component, event, helper) {
        // console.log('inside method');

        // component.set('v.openPopUpOnOther', true);
    },
    closeModal: function (component, event, helper) {
        //  console.log('inside close method');
        component.set('v.openPopUpOnOther', false);
    },
    handlereasonforcatcardOnChange: function (component, event, helper) {
       component.set("v.ocaRegistration.Reason_for_Cat_Card__c",component.get("v.catCardReason"));
        //   helper.populateModelHelper(component, event, helper);
        helper.validateAllFieldsHelper(component, event, helper);
        var validResult = helper.validateCatCardData(component);

        component.set('v.isComplete', validResult);
       // console.log('field val 419' + component.get('v.isComplete'));
      // helper.setDefaultValue(component, event, helper);
       // console.log('new field val `417');
       
    },
        
    handleRewardContactValue: function (component, event, helper) {
        var selectedVal = component.get('v.selectedContactRewardOption');
        component.set('v.ocaRegistration.Are_you_the_rewards_contact__c', selectedVal);
        var validResult = helper.validateCatCardData(component);

        component.set('v.isComplete', validResult);

        if(selectedVal == 'No'){
            helper.setFieldLabel(component);
        }
        else if (selectedVal == 'Yes'){
            component.set('v.ocaRegistration.Rewards_Contact_First_Name__c', '');
            component.set('v.ocaRegistration.Rewards_Contact_Last_Name__c', '');
            component.set('v.ocaRegistration.Rewards_Contact_Phone_Number__c', '');
            component.set('v.ocaRegistration.Rewards_Contact_Email_Address__c', '');
            component.set('v.isEmailValidation',false);
        }
    },

    // Added onchange methods by harshdeep for MX fields
    
    handleChangeRentalRebuildRepair: function (component, event, helper) {
         component.set("v.ocaRegistration.Rental_Rebuild_Repair_Price__c",component.get("v.rentalRebuildRepair"));
        //component.set("v.ocaRegistration.Rental_Rebuild_Repair_Price__c",component.get("v.ocaRegistration.Rental_Rebuild_Repair_Price__c"));
        //console.log('Im inside rental rebuild onchange' + component.get("v.rentalRebuildRepair"));
        helper.itemsChangeHelper(component, event);
        helper.toggleLabel(component, event);
        var validResult = helper.validateCatCardData(component);
        component.set('v.isComplete', validResult);
    },

    handleChangeNeedMoreAU: function (component, event, helper) {
        //console.log('Im inside need more AU onchange'+ component.get("v.needMoreAU") );     
        component.set("v.ocaRegistration.Need_more_Authorized_Users__c",component.get("v.needMoreAU"));  
        if(component.get("v.needMoreAU")== 'No')
        {
            component.set('v.ocaRegistration.Additional_Authorized_User_Name_2__c','');    
        }
        helper.toggleLabel(component, event);
        var validResult = helper.validateCatCardData(component);
        component.set('v.isComplete', validResult);
    }, 

    handleChangeAddUser2: function (component, event, helper) {
        //console.log('Im inside Add authorized 2');
        helper.toggleLabel(component, event);
        var validResult = helper.validateCatCardData(component);
        component.set('v.isComplete', validResult);
    }, 

 validateInput: function (component, event, helper) {

    helper.toggleLabel(component, event);
    var target = event.getSource();
    var inputVal = target.get("v.value");
    var emailPattern =/^[^\s@]+@[^\s@]+\.[^\s@]+$/;

  if(!inputVal == true){  
    target.setCustomValidity($A.get("$Label.c.GC_OCA_CompleteThisfield"));
    target.reportValidity();
    component.set('v.isEmailValidation',false);
  }else{
    //console.log('465 Email address is');
     if (!emailPattern.test(inputVal)) {
        target.setCustomValidity($A.get("$Label.c.GC_OCA_InvalidEmailAddress"));
        component.set('v.isEmailValidation',false);
        target.reportValidity();
    // component.set("v.errorMessage", "valid");
       //  console.log('Email address is invalid. in if');
     } else {
  // Invalid email address
      target.setCustomValidity("");
       target.reportValidity();
       component.set('v.isEmailValidation',true);
     // console.log('Email address is valid 476 '+component.get('v.isEmailValidation'));
    //   component.set("v.errorMessage", "invalid");
        }
    }
        var validResult = helper.validateCatCardData(component);
        component.set('v.isComplete', validResult);
    },
    phoneValidation:function (component, event, helper) {
       var isValid = helper.checkPhoneValidation(component, event, helper); 
       component.set('v.isPhoneValidation',isValid);
        var validResult = helper.validateCatCardData(component);
        component.set('v.isComplete', validResult);
      
    }, 
    phoneFormat:function (component, event, helper) {
         helper.validatePhoneFormat(component, event, helper); 
    },
    contactDealer : function (component, event, helper) {
        var isDealerContacted = component.find("catDealerContact").get("v.value");//event.getSource().getLocalId();
        helper.validateAllFieldsHelper(component, event, helper);
        ////console.log('isDealerContacted: '+isDealerContacted);
        if(isDealerContacted.startsWith('yes')){
            component.set('v.ocaRegistration.Dealer_Contact__c', true);            
            component.set('v.postalCode', '');
            component.set('v.contactedDealer', '2');
            component.set('v.displayJointApp', 'false');
            component.set('v.isCompleteDealerContact', false);
            component.set('v.isDisplaySalesPerson', 'false');
            component.set('v.isDisplayCustomerNumber', 'false');
            component.set('v.locatedDealer', false);
            component.set('v.displayJointApp', false);
            component.set('v.ocaRegistration.Dealer_Salesperson__c', '');
            component.set('v.ocaRegistration.Account__r.DCN__c', '');
            component.set('v.ocaRegistration.isJointApp__c', false);
            component.set('v.searchString', '');
            ////console.log('DealerContacted: '+component.get('v.contactedDealer'));
        }else if (isDealerContacted.startsWith('no')){
            ////console.log('isDealerContacted in block: '+isDealerContacted);
            component.set('v.ocaRegistration.Dealer_Contact__c', false);
            component.set('v.contactedDealer', '1');
            component.set('v.isCompleteDealerContact', false);
            component.set('v.locatedDealer', false);
            component.set('v.displayJointApp', false);
            component.set('v.searchString', '');
            component.set('v.ocaRegistration.Dealer_Salesperson__c', '');
            component.set('v.ocaRegistration.Account__r.DCN__c', '');
            component.set('v.ocaRegistration.isJointApp__c', false);
            ////console.log('Dealer not Contacted: '+component.get('v.contactedDealer'));
        }else {
            component.set('v.searchString', '');
            component.set('v.isCompleteDealerContact', false);
            component.set('v.contactedDealer', '3');
            component.set('v.displayJointApp', 'false');
            component.set('v.ocaRegistration.Dealer_Salesperson__c', '');
            component.set('v.ocaRegistration.Account__r.DCN__c', '');
            component.set('v.ocaRegistration.isJointApp__c', false);
            ////console.log('is complete = ' + component.get('v.isComplete'));
        }
        
    },
    findDealer: function (component, event, helper){
        var postalCode = component.get("v.postalCode");
        component.set('v.dealerAccount',null);
        component.set('v.locatedDealer', false);
        component.set('v.isCompleteDealerContact', false);
        var p = component.get("v.parentMethod");
        component.set('v.isSearching', true);
        p.locateDealer(postalCode, function(result){
            //console.log("callback for aura:method was executed");
            //console.log("result: " + result);
            //console.log("dealer name = " + JSON.stringify(result));
            if (result.dealerAccounts.length > 0){
                let infoEncoded = encodeURI(result.dealerAccounts);
                let infoDecode = decodeURI(infoEncoded);
               // component.set('v.dealerAccountList',infoDecode);
               component.set('v.dealerAccountList',result.dealerAccounts);
            }
            
            //console.log('Dealer account name is: '+JSON.stringify(component.get('v.dealerAccountList')));
            
            //component.set('v.dealerId', component.get('v.dealerAccount.Id'));
            //console.log('Dealer search result successful ? '+JSON.stringify(result.dealerAccountResult));
            if(result.dealerAccountResult){
                component.set('v.locatedDealer', true);
                component.set('v.isSearching', false);
            }else{
                component.set('v.locatedDealer', false);
                component.set('v.isSearching', false);
                var resultsToast = $A.get("e.force:showToast");
                resultsToast.setParams({
                    "type": "error",
                    "mode": "sticky",
                    "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                    "message": $A.get("$Label.c.GC_OCA_Invalid_Postal_Code")
                }); 
                resultsToast.fire();
                // Close the action panel
                var dismissActionPanel = $A.get("e.force:closeQuickAction");
                dismissActionPanel.fire();
            }
            
        });
        //var dealer = component.get("v.dealerAccount.name");
        ////console.log('dealer account = '+ dealer);
        //component.set('v.dealerAccount', p.locateDealer(postalCode));
        //component.set('v.displayJointApp', true);
        //component.set('v.isComplete', true);
        ////console.log('display joint app? ' + component.get('v.displayJointApp'));
    },
    searchDealer : function(component, event, helper) {
        ////console.log('Custom search string is:'+component.get('v.searchString'));
        helper.itemsChangeHelper(component, event, helper);
        component.set('v.ocaRegistration.Dealer_Salesperson__c', '');
        component.set('v.ocaRegistration.Account__r.DCN__c', '');
        component.set('v.ocaRegistration.isJointApp__c', false);
        var searchString = component.get('v.searchString');
        if(searchString.length > 0){
            const typedQuery = event.getSource().get('v.value');            
            try{
                helper.autoComplete(component, event, typedQuery);
            }
            catch(e){
                //console.log(e.message);
            }
        }else{
            component.set('v.dealerId', '');
            component.set('v.isCompleteDealerContact', false);
        }
        
    },
    itemsChange  : function(component, event, helper) {
        helper.itemsChangeHelper(component, event, helper);
    },
    handlesuggestionClick  : function(cmp, event, helper) {
        try{
            const qrySuggBox = cmp.find('query-suggest-box');
            const qryBox = cmp.find('query-box');
            $A.util.addClass(qrySuggBox, 'slds-hide');
            cmp.set('v.dealerId',event.currentTarget.id);
            cmp.set('v.ocaRegistration.Dealer_Name__c', cmp.get('v.dealerId'));
            var selectedItem = event.currentTarget;
            var recName = selectedItem.dataset.record;
            //console.log('recName: ',selectedItem.dataset.billingstate );
            
            qryBox.set('v.value', recName);
            cmp.set('v.isDisplaySalesPerson', true);
            cmp.set('v.isDisplayCustomerNumber', true);
            // console.log('isDisplayCustomerNumber: ', cmp.get('v.isDisplayCustomerNumber') );
            // console.log('contactedDealer: ', cmp.get('v.contactedDealer') );
            cmp.set('v.displayJointApp', true);
            cmp.set('v.isCompleteDealerContact', true);
            if(recName != undefined && selectedItem != undefined && selectedItem.dataset.billingpostalcode != undefined && selectedItem.dataset.billingstreet != undefined && selectedItem.dataset.billingcity != undefined && selectedItem.dataset.billingstate != undefined){
                cmp.set('v.selectedDealerName',recName);
                //cmp.set('v.isEnrolledForPilotProgram', selectedItem.dataset.enrolledpilotprogram);
                let temp =  selectedItem.dataset.billingstreet + ', ' + selectedItem.dataset.billingcity + ', ' + selectedItem.dataset.billingstate + ', ' + selectedItem.dataset.billingpostalcode;
                temp = temp.replace('undefined, ','');
                
                cmp.set('v.selectedDealerAddress', temp);
           		// cmp.set('v.selectedDealerPhone', selectedItem.dataset.value.Dealer_Main_Phone__c);
                // cmp.set('v.selectedDealerEmail', selectedItem.dataset.value.Dealer_Email__c);
                
                cmp.set('v.selectedDealerPhone', selectedItem.dataset.dealermainphone);
                cmp.set('v.selectedDealerEmail', selectedItem.dataset.dealeremail);
                helper.constructDealerInfo(cmp);
            }
        }catch (e){
            //console.log('error is: '+e.message);
        }
        
    },
    selectAsDealer: function(component, event, helper){
        var dealerId = event.getSource().get("v.value");
        var dealerAddress = event.getSource().get("v.name");
        component.set('v.selectedDealerAddressForButton', dealerAddress);
        component.set('v.dealerId', dealerId);
        component.set('v.displayJointApp', true);
        component.set('v.isCompleteDealerContact', true);
        component.set('v.contactedDealer', '1');
        component.set('v.isDisplaySalesPerson', false); 
        component.set('v.isDisplayCustomerNumber', false);
        component.set('v.ocaRegistration.Dealer_Name__c', component.get('v.dealerId'));
        
        for (var i=0; i < component.get('v.dealerAccountList').length; i++) {
            if(component.get('v.dealerAccountList')[i].dealer.Id == dealerId){
                
              
                component.set('v.selectedDealerAddress', component.get('v.dealerAccountList')[i].dealerSFDCAddress);
                let infoEncoded = encodeURI(component.get('v.dealerAccountList')[i].dealer.Name);
                let infoDecode = decodeURI(infoEncoded);
                component.set('v.selectedDealerName',infoDecode);
              //  component.set('v.selectedDealerName', component.get('v.dealerAccountList')[i].dealer.Name);

                // component.set('v.selectedDealerPhone', component.get('v.dealerAccountList')[i].phone);
                component.set('v.selectedDealerPhone', component.get('v.dealerAccountList')[i].dealer.Dealer_Main_Phone__c);
                component.set('v.selectedDealerEmail', component.get('v.dealerAccountList')[i].dealer.Dealer_Email__c);
                //component.set('v.selectedDealerEmail', component.get('v.dealerAccountList')[i].dealer.);
                helper.constructDealerInfo(component);
            }          
        }
        ////console.log('dealer name = ' + dealerName + ' and dealer id = ' + dealerId);
    },
    handleClick: function (cmp, event, helper) {
        var isFrenchTabClicked = event.getParam('isFrenchTabClicked');
        //console.log('isFrenchTabClicked 396 ='+isFrenchTabClicked);
        cmp.set("v.isFrenchTabClicked", isFrenchTabClicked);
        // console.log(' set value 398 ='+ cmp.get("v.isFrenchTabClicked"));
            helper.getLabelTranlations(cmp,event,helper);
              
        },

        

    // updateCountryCode:function (component, event, helper) {
    //     console.log(component.get('v.ocaRegistration.Reward_Contact_Phone_Country_Code__c'))
    // }
   
    
})