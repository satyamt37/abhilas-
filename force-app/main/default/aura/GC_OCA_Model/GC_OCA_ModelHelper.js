({
    getUpdatedOCAHelper: function (component, event, helper) {
        var parentMethod = component.get('v.parentMethod');
        var componentName = 'GC_OCA_Model';
        var ocaId = component.get('v.ocaRegistration.Id');
        parentMethod.getUpdatedOCA(ocaId, componentName, function (result) {
           // console.log('updated oca = ' + JSON.stringify(result.updatedOCA));
            component.set('v.ocaRegistration', result.updatedOCA);
            if(component.get('v.ocaRegistration.Product_Family__c') != undefined && component.get('v.ocaRegistration.Product_Family__c') != null) {
        		component.set("v.SelectedFamily", component.get('v.ocaRegistration.Product_Family__c'));
			}
            //component.set('v.SelectedFamily', component.get('v.ocaRegistration.Product_Family__c'));
            //component.set('v.SelectedModel', component.get('v.ocaRegistration.product__r.Name'));
            component.set('v.Price', component.get('v.ocaRegistration.Product_Price__c'));
            /* START #62861: Checking if default price is ‘0’ then assigning default first value from 'PriceRange' list. */
            var isPrice = component.get('v.Price');
            var defaultPrice = component.get('v.PriceRange[0]');
            if(isPrice == 0 && defaultPrice != undefined){
                component.set('v.Price', component.get('v.PriceRange[0]'));
            }
            // console.log('[#] Price >>> ' + component.get('v.Price'));
            /* END #62861: Checking if default price is ‘0’ then assigning default first value from 'PriceRange' list. */
        });
    },
    checkCompleteHelper: function (component, event, helper) {
        //var checkModel = component.get('v.SelectedModel');
        //console.log('im here in check complete helper');
        var checkPrice = component.get('v.Price');
        var family = component.get('v.SelectedFamily');
        var familyList = component.get('v.FamilyList');
        var usedOrNew = component.get('v.UsedOption');
        var mechOperator = component.get('v.MachineOperatorOne');
        //console.log('used or new = ' + usedOrNew);
        //console.log('selected family = ' + family);
        //console.log('list length =  ' + familyList.length);

        if (checkPrice > 0 && family != '' && !(family === undefined) && !(usedOrNew === undefined)) {
            component.set('v.ocaRegistration.Product_Family__c', component.get('v.SelectedFamily'));
            component.set('v.ocaRegistration.Product_Price__c', component.get('v.Price'));
            component.set('v.ocaRegistration.Used_or_New__c', component.get('v.UsedOption'));
            component.set('v.isComplete', true);
        } else {
            component.set('v.isComplete', false);
        }
    },
    validateAllFieldsHelper: function (component, event, helper) {
        try {
        //   console.log('inside validation');
            var target = event.getSource();
            var inputVal = target.get("v.value");
            // console.log('target name = ' + target.get("v.name"));
            // console.log('input val = ' + inputVal);
            if (target.get("v.name").includes("Family") || target.get("v.name").includes("Model")
                || target.get("v.name").includes("Price") || target.get("v.name").includes("Reason_for_Cat_Card") || target.get("v.name").includes("Contact_Cat_Dealer")) {
                //console.log('in here');
                if (inputVal == null || inputVal == '' || inputVal === undefined) {
                    target.set("v.variant", "label-hidden");
                    $A.util.addClass(target, 'label-hidden');
                    if (target.get("v.name") == 'Family') {
                        var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
                            if (inputCmp.get('v.name') == 'Model_Required__c') {
                                inputCmp.set("v.variant", "label-hidden")
                            }
                        }, true);
                    }
                    //console.log('hidden');
                }
                else {
                    // console.log('in else 1');
                    if (target.get("v.name").includes("Family")) {
                        let modelList = component.get('v.ModelList').map(a => a.Id);
                        if (target.get("v.name").includes("Reason_for_Cat_Card")) {
                            if ($A.util.hasClass(target, 'label-hidden')) {
                                $A.util.removeClass(target, 'label-hidden');
                            }
                        }
                        var formList = component.find('ocaRegistration');
                        formList.forEach(function (inputCmp) {
                            //console.log('input name = ' + inputCmp.get('v.name'));
                            //console.log('input value = ' + inputCmp.get('v.value'));
                            if (inputCmp.get('v.name') == 'Model_Required__c' && !modelList.includes(inputCmp.get('v.value'))) {
                                //console.log('i got here');
                                inputCmp.set("v.value", "");
                                component.set('v.modelDefault', true);
                            }
                            
                        });
                    
                    }
                    target.set("v.variant", "");
                    if ($A.util.hasClass(target, 'label-hidden')) {
                        $A.util.removeClass(target, 'label-hidden');
                    }
                    //console.log('not hidden');
                }
            }
            var machineOp = component.get('v.MachineOperatorOne');
            var lastIndex = component.get('v.MachineOperatorOptionsOne').length - 1;
            var lastOption = component.get('v.MachineOperatorOptionsOne')[lastIndex].value;
            var mechTwoChosen = true;
          //  console.log('selected op = ' + machineOp);
            //console.log('mech option = ' + component.get('v.MachineOperatorOptionsOne')[lastIndex].value);
            if (machineOp == lastOption) {
                //console.log('im in here');
                component.set('v.displayMechTwo', true);
                if (JSON.parse(component.get('v.MachineOperatorTwo') != '')) {
                    machineOp = machineOp + ' ' + component.get('v.MachineOperatorTwo');
                } else {
                    var mechTwoChosen = false;
                }
            } else {
                component.set('v.displayMechTwo', false);
                component.set('v.MachineOperatorTwo', '');
                machineOp = component.get('v.MachineOperatorOne');
                mechTwoChosen = true;
            }

            //console.log('machine op = ' + machineOp);
            component.set('v.ocaRegistration.Machine_Operator__c', machineOp);
            //console.log('got to validation');
            if (event.getSource().get('v.required')) {
                var fieldValue = event.getSource().get('v.value');
                var fieldName = event.getSource().get('v.name');
                var fieldNameValueMap = component.get('v.requiredFields');
                //console.log('map values is:' + JSON.stringify(fieldNameValueMap));
                fieldNameValueMap[fieldName] = fieldValue;
                component.set('v.requiredFields', fieldNameValueMap);
               //  console.log('map values is:' + JSON.stringify(fieldNameValueMap));

                var fieldValues = Object.values(fieldNameValueMap);

                for (var i = 0; i < fieldValues.length; i++) {
                    if (fieldValues[i] == null || fieldValues[i] == '') {
                        component.set('v.isComplete', false);
                        break;
                    } else {
                        component.set('v.isComplete', true);
                    }
                }
                if (mechTwoChosen == false) {
                    component.set('v.isComplete', false);
                }
            }
           // console.log('method end');
        } catch (e) {
            //console.log(e.message);
        }
    },
    populateModelHelper: function (component, event, helper) {
        var parentMethod = component.get('v.parentMethod');
        var selectedFamily = component.get('v.SelectedFamily');
        
        ////console.log('selected family is:'+selectedFamily);
        parentMethod.populateModel(selectedFamily, function (result) {
            component.set('v.ModelList', result);
            //component.set('v.modelDefault', true);
            if (component.get('v.ocaRegistration.Product__c')) {
                component.set('v.SelectedModel', component.get('v.ocaRegistration.Product__c'));
                
                component.set('v.isComplete', true);
            } else {
                component.set('v.SelectedModel', '');
                
                component.set('v.isComplete', false);
            }

            if (component.get('v.ModelList').length > 0) {
                component.set('v.isModelList', true);
            } else {
                component.set('v.isModelList', false);
            }


        });
    },

    validateCatCardData: function (component, event, helper) {
        let creditLimit = component.get('v.creditLimitSelected');
        let ocaRec = component.get('v.ocaRegistration');
        let isValid = true;
        var requiredFields = component.get('v.requiredFields');
    //   var reasoncc = component.find('v.reasonFieldDefault');
    // var target = event.getSource();
    // var inputVal = target.get("v.value");
    var reasoncc=component.find("reasoncc")
         // console.log('reasoncc'+reasoncc.get("v.value"));

         var isCatCard = component.get('v.isCatCard');
    		var creditLimitFlag = false;
        if(isCatCard){
            var creditLimits = component.find("creditLimit");
            if(typeof creditLimits != undefined  ){
                   if(creditLimits.get('v.required')) {
                    if(!$A.util.isEmpty(creditLimits.get('v.value'))){
                        requiredFields[creditLimits.get('v.name')] = creditLimits.get('v.value');
            			creditLimitFlag = true;
                    }else{
                        requiredFields[creditLimits.get('v.name')] = '';
                                 console.log('comcheck--isCatCard'+isCatCard);

                    }
                }
            }
            var rewardContact = component.find("rewardContact");
            // console.log('reward contact'+ rewardContact);
            if(rewardContact != null && typeof (rewardContact) != 'undefined')
            if(rewardContact.get('v.required')) {
                if(!$A.util.isEmpty(rewardContact.get('v.value'))){
                    requiredFields[rewardContact.get('v.name')] = rewardContact.get('v.value');
        
                }else{
                    requiredFields[rewardContact.get('v.name')] = '';
                }
            }
          //  console.log('required fields ='+creditLimits.get('v.value'));
           //  console.log('required fields choice ='+rewardContact.get('v.value'));
            //  var rewardContactFirstName = component.find("rewardsfirstname");
            //  var rewardContactLastName = component.find("rewardslastname");
            //   var rewardContactPhoneNum = component.find("rewardsphonenumber");
            //  var rewardContactEmail = component.find("rewardsemail");
          //   console.log('required fields ='+rewardContactEmail.get('v.value'));
             if((creditLimits.get('v.value')== null || creditLimits.get('v.value') == undefined) //|| (rewardContact.get('v.value') == null || rewardContact.get('v.value') == undefined )
             ||(reasoncc.get("v.value") == null || reasoncc.get("v.value") == undefined))
           {
            isValid = false;
          //  console.log('199 console log'+isValid);
            }
            if(rewardContact != null && typeof (rewardContact) != 'undefined') 
            if(rewardContact.get('v.value')=='No'){
               
               var rewardContactFirstName = component.find("rewardsfirstname");
             var rewardContactLastName = component.find("rewardslastname");
              var rewardContactPhoneNum = component.find("rewardsphonenumber");
             var rewardContactEmail = component.find("rewardsemail");
          //  console.log('required fields 219='+rewardContactFirstName.get('v.value'));
        //  var isPhoneValValid = helper.checkPhoneValidation(component, event, helper);
         //console.log('221 isPhoneValValid in helper='+component.get('v.isEmailValidation'));
            if( (rewardContactLastName.get('v.value') == '' || rewardContactLastName.get('v.value') == undefined)|| (rewardContactFirstName.get('v.value')== '' || rewardContactFirstName.get('v.value') == undefined)
             || (rewardContactPhoneNum.get('v.value')== '' || rewardContactPhoneNum.get('v.value') == undefined || component.get('v.isPhoneValidation')==false) || (rewardContactEmail.get('v.value') == undefined || component.get('v.isEmailValidation')==false)){
               // console.log('217 console log'+isValid);
                isValid = false;
            }}

        }
         // console.log('required fields isValid 230 ='+isValid);
        component.set('v.requiredFields',requiredFields);
 
       //   component.set('v.requiredFields',requiredFields);
        if(creditLimit ===  $A.get("$Label.c.GC_OCA_Model_creditlimitoption_Other")){
            let amt = parseInt(component.get('v.otherCreditAmt'));
            if( isNaN(amt) || amt < component.get('v.minCreditLimitAmt')){
                // component.find('otherCreditAmtInp').reportValidity();
                isValid = false;
            } else {
                ocaRec.Credit_Amount__c = component.get('v.otherCreditAmt');

            }
        }
      
        let billPreferences = document.getElementsByName('billpref');
        var flagSelected = false;
        billPreferences.forEach(pref => {
            if(pref.checked && creditLimit != null && isValid == true ){
                ocaRec.Billing_Preference__c = pref.value;
                flagSelected = true;
            }
        });
        if((!ocaRec.Reason_for_Cat_Card__c)){
           
            isValid = false;
        }
        
        component.set('v.ocaRegistration', ocaRec);
        return isValid;
    },

    isCreditLimitAmountInCreditLimitOptions: function (component, event, helper) {
        var creditLimitAmt = component.get('v.ocaRegistration.Credit_Amount__c');
        var creditLimitOptions  = component.get('v.creditLimitOptions');

        for (var i = 0; i < creditLimitOptions.length; i++) {
            if (parseInt(creditLimitOptions[i].value) === creditLimitAmt) {
                return true;
            }
        }
        return false;
    },

    fillCreditLimitOptions : function(component, event, helper){
        let creditlimitoptions = $A.get("$Label.c.GC_OCA_Model_creditlimitoptions");   
           
        component.set('v.creditLimitOptions', (typeof creditlimitoptions === 'object') 
                                                  ? creditlimitoptions 
                                                : JSON.parse(creditlimitoptions.replace(/\r\n/gi,'').replace(/\s+/g, ' ')));               

    },

    fillreasonforcatcardoptions : function(component, event, helper){
        let reasonforcatcardoptionsStr = $A.get("$Label.c.GC_OCA_Model_reasonforcatcardoptions");  
      
        component.set('v.reasonforcatcardoptions', JSON.parse(reasonforcatcardoptionsStr));         
     
              

    },

    toggleLabel : function (component, event) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
    
        if (inputVal == null || inputVal == '' || inputVal === undefined) {
            target.set("v.variant", "label-hidden");
            $A.util.addClass(target, 'label-hidden');
            if (target.get("v.name") == 'Family') {
                var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
                    if (inputCmp.get('v.name') == 'Model_Required__c') {
                        inputCmp.set("v.variant", "label-hidden")
                    }
                }, true);
            }
        } else {
            target.set("v.variant", "");
            if ($A.util.hasClass(target, 'label-hidden')) {
                $A.util.removeClass(target, 'label-hidden');
            }
        }
      
        let catCardPromo = component.get('v.ocaRegistration.Cat_Card_Promo_Code__c');
            if (catCardPromo) {
                component.find('catCardPromo').set("v.variant", "label-hidden");
                component.set("v.hideCatCardPromoLabel", "");
            }  
            else{
                component.set("v.hideCatCardPromoLabel", "hideLabel");
            }
     
    },
    setDefaultValue:function (component, event) {
 
        var target = event.getSource();
        var inputVal = target.get("v.value");
        let reasonList = component.get('v.reasonforcatcardoptions').map(a => a.Id);
   
       if (inputVal.get('v.name') == 'Reason_for_Cat_Card' && !reasonList.includes(inputCmp.get('v.value'))) {
      
          inputCmp.set("v.value", "");
           component.set('v.reasonFieldDefault', true);
                            }
                       
    },
    setReasonFieldLabel:function (component, event,helper) {
       var reasoncc=component.find("reasoncc")
           
            if(reasoncc.get("v.value") === undefined || reasoncc.get("v.value") =='')
            {
                reasoncc.set("v.variant", "label-hidden");
          
                $A.util.addClass(reasoncc,'label-hidden');
            }else{
            
                reasoncc.set("v.variant", "");
                $A.util.removeClass(reasoncc,'label-hidden');
                
            }
    },

    setFieldLabel : function(component){
        //'rewardsphonenumber',
        var catcardFields = ['rewardsfirstname','rewardslastname','rewardsemail'];
        catcardFields.forEach(fld => {
           
            var field = component.find(fld);
            if(field){
            if(field.get("v.value")){
            
                field.set("v.variant", "");
                $A.util.removeClass(field,'label-hidden');
            }
             else{
             
                field.set("v.variant", "label-hidden");
                $A.util.addClass(field,'label-hidden');
            }}
        })
    },
        
    checkPhoneValidation:function (component, event,helper){
    
       var ocaRec = component.get('v.ocaRegistration');
       var isValid = false;
     
        var portalLocale = component.get('v.ocaRegistration.Account__r.Billing_Country_OCA__c');
        var phoneInput = event.getSource();
        var inputVal = phoneInput.get("v.value");
       
       
                       
                        if(inputVal == null || inputVal == undefined || inputVal == ''){
                            isValid = false;
                        }
                        else{
                        
                        let isValidPhone = new libphonenumber.parsePhoneNumberFromString(inputVal, portalLocale);
                      
                        // MCF UI: princmr - use the method below to check type of phone entered for use with libphonenumberjsmax
                      //  let phoneNumType = isValidPhone.getType();
                
                        let phoneNum = isValidPhone.isValid();
                 
                       
                          if(phoneNum == false) {
                            isValid = false;
                            
                            var errorLabel = $A.get("$Label.c.GC_Phone_Invalid_Error");
                            phoneInput.setCustomValidity(errorLabel);   
                        } 
                        else  {
                            isValid = true;
                           
                            component.set("v.errors", null);
                            phoneInput.setCustomValidity("");
                            
                        } 
                    }
                        
                        phoneInput.reportValidity();   
                        return isValid;    
    },
    validatePhoneFormat:function (component, event,helper){
      
        var phoneInput = event.getSource();
        var value = phoneInput.get("v.value");
        var portalLocale = component.get('v.ocaRegistration.Account__r.Billing_Country_OCA__c');
        var phonecode = component.get('v.ocaRegistration.Reward_Contact_Phone_Country_Code__c').substr(0,2);
       
        var regex = /[a-zA-Z]/;
     
       if(regex.test(value)){
        var errorLabel = $A.get("$Label.c.GC_Mobile_Only_Nums_Error");
        phoneInput.setCustomValidity(errorLabel);
        phoneInput.reportValidity();
       component.set('v.isPhoneValidation',false);
     
       }
      else  if(value.length > 4 && value.length != 6){
        var cmpTarget = component.get("v.phoneCountryCode");
        let phonenum = new libphonenumber.AsYouType(phonecode).input(value);
      
        
        if (phonenum == ''){
          
            var errorLabel = $A.get("$Label.c.GC_Mobile_Only_Nums_Error");
                            phoneInput.setCustomValidity(errorLabel);
                            phoneInput.reportValidity();
        }else{
         
        phoneInput.set("v.value", phonenum);
        }
       
        }else {
           component.set('v.isPhoneValidation',true);
            phoneInput.setCustomValidity('');
            phoneInput.reportValidity();
        }
           
    
    },
    autoComplete : function(component, event, inp){
        let activeSuggestionArray = [];
        const querySuggestBox = component.find('query-suggest-box');
        ////console.log('query suggest box element is:'+querySuggestBox);
        this.querySuggest(component, event, inp).then(function(suggestions){
    		////console.log('suggestions: '+  suggestions.length);
            ////console.log('dealer list = ' + JSON.stringify(suggestions));
            //console.log('suggestions length is:'+suggestions.length);
            if(suggestions.length > 0){
                component.set('v.searchDealerAccountsList', suggestions);
                component.set('v.searchDealerResult', true);
            }else{
                component.set('v.searchDealerAccountsList', []);
                component.set('v.searchDealerResult', false);
            }
            /*---class validation to hide/display suggestion box---*/
            if(suggestions.length > 0 && 
               $A.util.hasClass(querySuggestBox, "slds-hide")){
                ////console.log('displaying the suggestion box');
                $A.util.removeClass(querySuggestBox, 'slds-hide');
            }
            else if(suggestions.length == 0){
                //console.log('entering..');
                $A.util.addClass(component.find('query-suggest-box'), 'slds-hide');
                //console.log('has hide? ' + $A.util.hasClass(querySuggestBox, "slds-hide"));
            }
        });
        
    },
    itemsChangeHelper: function (component, event) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        var auraID = target.getLocalId();
        ////console.log('Input value = ' + inputVal);
        ////console.log('auraID = ' + auraID);
        // princmr - labels are never shown for search fields so no need to run through logic to show/hide labels
        if (auraID == "dealerSalesPerson" || auraID == "dealerCustomerNumber") {
            if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
                target.set("v.variant", "label-hidden");
                ////console.log("label hidden");
            }
            else {
                target.set("v.variant", "");
                ////console.log("label normal");
        	}
        }
        else {
             return;
        }

	},

    
    querySuggest : function(component, event, inp) {
        return new Promise($A.getCallback(function(resolve, reject) {
		/*query endpoint for suggestion */
        ////console.log('query string: '+inp); 
        ////console.log('country code is ' + JSON.stringify(component.get('v.formSettings.Country_Code__c')));
        
        var searchString = component.get('v.searchString');
        var p = component.get("v.parentMethod");
            p.searchDealerAccount(searchString, component.get('v.preliminaryFormSettings.Credit_App_Setting__r.Country_Code__c'), function(result){
                /*
                var dealerAccounts = new Array ();
                console.debug('result  = ' +  result);
                
                dealerAccounts.push(result);
                component.set('v.searchDealerAccountsList',dealerAccounts);
                */
                ////console.log('Dealer account name is: '+JSON.stringify(component.get('v.searchDealerAccountsList')));
                
                //console.log('dealer account search result length is:'+result.length);
                
                if(result.length > 0){
                    component.set('v.locatedDealer', true);
                    
                    component.set('v.searchDealerResult', true);
                    ////console.log('dealer account length ' + result.length);
                    resolve(result);
                }else{
                    component.set('v.locatedDealer', false);                    
                    component.set('v.searchDealerResult', false);
                    /*var resultsToast = $A.get("e.force:showToast");
                    resultsToast.setParams({
                        "type": "error",
                        "mode": "sticky",
                        "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                        //"message": $A.get("$Label.c.GC_OCA_Invalid_Postal_Code")
                        "message": "We could not fnd any account. Please Use correct Dealer name."
                    }); 
                    resultsToast.fire();
                    // Close the action panel
                    var dismissActionPanel = $A.get("e.force:closeQuickAction");
                    dismissActionPanel.fire();*/
                    //reject("Rejected");
                    resolve(result);
                }
                
                
                
            });
    
      
    }));
        
    },
    constructDealerInfo: function(component) {

        let info  = '';
        let prefix = '';
        
        if(component.get('v.selectedDealerAddress')){
            info = info  + prefix + component.get('v.selectedDealerAddress');
            prefix = ', ';
        }
        
        if(component.get('v.selectedDealerPhone')){
            info = info  + prefix + component.get('v.selectedDealerPhone');
            prefix = ', ';
        }

        if(component.get('v.selectedDealerEmail')){
            info = info  + prefix + component.get('v.selectedDealerEmail');
            prefix = ', ';
        }  
        let infoEncoded = encodeURI(info);
        let infoDecode = decodeURI(infoEncoded);
       component.set('v.dealerInfo', infoDecode);   
     //  component.set('v.dealerInfo', info);                    
    },
    getLabelTranlations: function (cmp, event, helper) {
        // console.log('In getLabelTranlations helper');
        let allLabels =['GC_OCA_IsJointApp','GC_OCA_IsJoint_App_Part_1','GC_OCA_IsJoint_App_Part_3','GC_OCA_IsJointApp_Part_2'];
        // console.log('In getLabelTranlations helper allLabels ' + allLabels);
        var getLabelTranslation = cmp.get('c.getLabelTranslation');
        // console.log('In getLabelTranlations helper 180');
        // console.log('In getLabelTranlations 180 ' + JSON.stringify(getLabelTranslation));
        getLabelTranslation.setParams({
        sfdclabels:allLabels,
        locale: 'fr_CA'
             });
            // console.log('In getLabelTranlations helper 185');

            getLabelTranslation.setCallback(this, function(actionResult) {           
                    var state = actionResult.getState();
                    var results = actionResult.getReturnValue();
                    let translationResult = new Object;
                    for(let i=0;i<results.length;i++){
                        let labelN = results[i].labelName;
                        let leabelT = results[i].localeTranslation;
                       // console.log("~~ labelN"+labelN);
                        // console.log("~~ labelTT "+ leabelT);
                        translationResult[labelN] = leabelT;
                     }
                    // console.log("~~~ "+ JSON.stringify(translationResult));
                    cmp.set("v.frenchTranslation",translationResult);
                
            });
                 $A.enqueueAction(getLabelTranslation);
             },
                 //to get country setting of login user
     getCountrySettings : function(component, event, helper) {
        //console.log("Im inside the getcountry");
        var action = component.get('c.getCountrySettingvalue');        
        action.setCallback(this, function(response){
            var state = response.getState(); // get the response state
            if(state == 'SUCCESS') {
                //console.log("In state sucess"); 
                component.set('v.countrySettings', response.getReturnValue());
            }
        });
        $A.enqueueAction(action);
    }
})