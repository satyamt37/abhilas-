({
    init: function (component, event, helper) {
        var device = $A.get("$Browser.formFactor");
        if (device == 'PHONE')
            component.set("v.ocamobile", "yes");
        else
            component.set("v.ocamobile", "no");
        var ocaRegistration = JSON.parse(JSON.stringify(component.get("v.ocaRegistration")));
        // console.log('step 10= '+JSON.stringify(ocaRegistration));
        var steps = component.get('v.progressStepper');
        var currentIndex = component.get('v.SectionIndex');
        //console.log('step = ' + JSON.stringify(steps[currentIndex + 1]));
        //  component.set('v.nextSectionLabel', steps[currentIndex + 1].name);
        //console.log('Next Step = ' + component.get('v.nextSectionLabel')); 
        var shippingCountryField = document.getElementById("ocaRegistration.Account__r.BillingState");

        // Function to set the label
        function setLabelIfBlank() {
            if (shippingCountryField.value === '') {
                // console.log('step = ');
                shippingCountryField.value = $A.get("$Label.c.GC_OCA_Field_Label_Contact_Mailing_State"); // Replace 'Label Value' with the desired label text
            }
        }
        window.onload = setLabelIfBlank;
            
        try {
            component.set('v.billingStateVal',ocaRegistration.Account__r.BillingState);
            helper.checkPhysicalStateFields(component, event, helper).then(
                helper.stateCheck(component, ocaRegistration.Account__r.ShippingCountry, "v.enablePhysicalState", "Physical_State", "v.PhysicalStateList")
            ).then(
                helper.itemsChangeInit(component, event)
            ).then(
                helper.checkRequiredFields(component, event, helper)
            );
            helper.checkBillingStateFields(component, event, helper).then(
                helper.stateCheck(component, ocaRegistration.Account__r.Billing_Country_OCA__c, "v.enableBillingState", "Billing_State", "v.BillingStateList")
            ).then(
                helper.itemsChangeInit(component, event)
            ).then(
                helper.checkRequiredFields(component, event, helper)
            );
            /*then(
                helper.getCreditAppSetting(component, event, helper)
            ).then(
                helper.businessContactFormSettings(component, event, helper)
            ).then(            	
                helper.checkRequiredFields(component, event, helper)                
            );*/
            // if (ocaData.CA_BillingState__c == true) {
            //         component.set('v.containsCalifornia',true);
            //     }else{
            //         component.set('v.containsCalifornia', false);
            //     }
            
            if(component.get('v.ocaRegistration.OCA_Locale__c') == 'es_MX'){
                component.set('v.countryMexico', true);
                helper.getStreetAddress(component, event, helper);
                helper.getBillingStreetAddress(component,event,helper);
                }

               
            //console.log('in 62'+component.set('v.billingStateVal'));
        //    if(ocaRegistration.Account__r.Billing_Country_OCA__c == undefined){
        //     ocaRegistration.Account__r.Billing_Country_OCA__c ='';
        //     ocaRegistration.Account__r.BillingState = '';

        //     console.log('in 62');
        //    }
        //    else{
        //     component.set('v.billingCountryForMX',component.get('v.ocaRegistration.Account__r.Billing_Country_OCA__c'));
        //     component.set('v.billingStateForMX',component.get('v.ocaRegistration.Account__r.ocaRegistration.Account__r.BillingState'));
        //    }
        //  component.set('v.billingCountryDefault', true);
        //  component.set('v.billingStateDefault', true);
        //  component.set('v.enableBillingState', true);
        var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
            inputCmp.showHelpMessageIfInvalid();
            return validSoFar && inputCmp.get('v.validity').valid;
        }, true);
        if(allValid){
            component.set('v.DisableNextSection', false);
        }
        } catch (e) {
            // console.log('error is:'+e.message);
        }
        /*if(component.get('v.DisableCustomerFields') == true) {
            var resultsToast = $A.get("e.force:showToast");
            if (resultsToast != null) {
                resultsToast.setParams({
                    "type": "warning",
                    "mode": "dismissible",
                    "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                    "message": $A.get("$Label.c.GC_OCA_Customer_Account_Type_Error")
                });
                resultsToast.fire();
            }
        }*/
        // if (ocaData.CA_BillingState__c == true) {
        //     component.set('v.containsCalifornia',true);
        // }else{
        //     component.set('v.containsCalifornia', false);
        // }
       
    },
    handleSameAddressChange: function (component, event, helper) {
        // console.log('In handleSameAddressChange');
        var toggle = event.getSource().get('v.value');
      //  console.log('In handleSameAddressChange'+toggle);
        var ocaRegistration = JSON.parse(JSON.stringify(component.get("v.ocaRegistration")));
        var fieldNameValueMap = component.get('v.requiredFields');
        //console.log('In if toggle'+JSON.stringify(fieldNameValueMap));
        //console.log('In if toggle in 122'+JSON.stringify(component.get('v.formSettings')));
       
        if (toggle && (ocaRegistration.Account__r != null)) {
          
          if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true ){

             //   console.log('In if toggle country');
                component.set("v.billingStreetAddress", component.get("v.streetAddress"));
            component.set("v.billinghouseNumberExternal", component.get("v.houseNumberExternal"));
            component.set("v.billinghouseNumberInternal", component.get("v.houseNumberInternal"));
            component.set("v.billingNeighborhoodVal", component.get("v.neighborhoodVal"));
          
           }
           else{
           // console.log('In if toggle country 118');
            ocaRegistration.Account__r.BillingStreet = ocaRegistration.Account__r.ShippingStreet;
           }
            ocaRegistration.Account__r.BillingCity = ocaRegistration.Account__r.ShippingCity;
            //ocaRegistration.Account__r.BillingState = ocaRegistration.Account__r.ShippingState;
            ocaRegistration.Account__r.BillingPostalCode = ocaRegistration.Account__r.ShippingPostalCode;
            ocaRegistration.Account__r.Billing_County__c = ocaRegistration.Account__r.Shipping_County__c;
           // ocaRegistration.Account__r.Billing_Country_OCA__c = ocaRegistration.Account__r.ShippingCountry;
          // console.log('In if toggle country 130'+ocaRegistration.Account__r.Billing_Country_OCA__c);
           //console.log('In if toggle country 129'+ocaRegistration.Account__r.ShippingCountry);

           component.set('v.billingCountryVal',ocaRegistration.Account__r.ShippingCountry);
           component.set('v.billingStateVal',ocaRegistration.Account__r.ShippingState);
          
         
            var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
                var inputVal = inputCmp.get("v.value");
              //  console.log('required fields is1111222~~~~:' +inputCmp.get("v.name"));
                if (inputCmp.get("v.name").includes("Billing")) {
                  //  console.log('required fields is 1~~~~:' +inputVal);
                    if(inputCmp.get("v.name") == 'Billing_House_Number_Internal_required__c' && component.get('v.ocaRegistration.Mexico_Business_type__c') == true
                && (inputVal == '' || inputVal == null || inputVal == '#NA' ))
                       {
                        inputCmp.set("v.variant", "label-hidden");

                       }else{
                        inputCmp.set("v.variant", "");
                       }
                 //  console.log('required fields is 2~~~~:' +inputCmp.get("v.variant"));

                }
            }, true);
			//console.log('required fields is1111222~~~~:' + JSON.stringify(component.get('v.requiredFields')));
            fieldNameValueMap['Billing_Address_Required__c'] = ocaRegistration.Account__r.ShippingStreet ? ocaRegistration.Account__r.ShippingStreet : "";
            fieldNameValueMap['Billing_City_Required__c'] = ocaRegistration.Account__r.ShippingCity ? ocaRegistration.Account__r.ShippingCity : "";
            fieldNameValueMap['Billing_Address_Required__c'] = ocaRegistration.Account__r.BillingStreet ? ocaRegistration.Account__r.BillingStreet : "";
          
            if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true ){
            fieldNameValueMap['Billing_Address_Required__c'] = component.get("v.billingStreetAddress") ? component.get("v.billingStreetAddress") : "";
            fieldNameValueMap['Billing_House_Number_External_required__c'] = component.get("v.billinghouseNumberExternal") ? component.get("v.billinghouseNumberExternal") : "";
       //     fieldNameValueMap['Billing_House_Number_Internal_required__c'] = component.get("v.billinghouseNumberInternal") ? component.get("v.billinghouseNumberInternal") : "";
            fieldNameValueMap['Billing_Neighborhood_required__c'] = component.get("v.billingNeighborhoodVal") ? component.get("v.billingNeighborhoodVal") : "";
            }
           // console.log('required ~~~:' + JSON.stringify(component.get('v.requiredFields')));
           
            if (fieldNameValueMap.hasOwnProperty('Billing_State_Province_Required__c')) {
            
                fieldNameValueMap['Billing_State_Province_Required__c'] = ocaRegistration.Account__r.ShippingState;
            }
            fieldNameValueMap['Billing_Zip_Postal_Code_Required__c'] = ocaRegistration.Account__r.ShippingPostalCode ? ocaRegistration.Account__r.ShippingPostalCode : "";
            if (fieldNameValueMap.hasOwnProperty('Billing_Country_Required__c')) {
              
                fieldNameValueMap['Billing_Country_Required__c'] = ocaRegistration.Account__r.ShippingCountry;
            }
        
            component.set('v.requiredFields', fieldNameValueMap);
          
          //  console.log('required fields is222:' + JSON.stringify(component.get('v.requiredFields')));
            var fieldValues = Object.values(fieldNameValueMap);
          
            for (var i = 0; i < fieldValues.length; i++) {
                if (fieldValues[i] == null || fieldValues[i] == '') {
                    component.set('v.DisableNextSection', true);
                 
                    break;
                } else {
                    component.set('v.DisableNextSection', false);
                
                }
            }
          
            helper.stateCheck(component, component.get('v.billingCountryVal'), "v.enableBillingState", "Billing_State", "v.BillingStateList").then(
                function (resolve) {
                    //component.set('v.DisableNextSection', false);
                    
                }

            );
          
        } else {
            // console.log('In else toggle');
            // console.log('In else ShippingCountry =='+ component.get(ocaRegistration.Account__r.ShippingCountry));
            // var country = event.getSource().get('v.value');
            // console.log('In else toggle country'+country);
			
            ocaRegistration.Account__r.BillingStreet = null;
            ocaRegistration.Account__r.BillingCity = null;
            ocaRegistration.Account__r.BillingState = '';
            ocaRegistration.Account__r.BillingPostalCode = null;
            ocaRegistration.Account__r.Billing_County__c = null;
         //   ocaRegistration.Account__r.Billing_Country_OCA__c = '';
             component.set('v.billingCountryVal','');
             component.set('v.billingStateVal','');
            component.set("v.billingStreetAddress", '');
            component.set("v.billinghouseNumberExternal",'');
            component.set("v.billinghouseNumberInternal",'');
            component.set("v.billingNeighborhoodVal",'');
            var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
                var inputVal = inputCmp.get("v.value");
                if (inputCmp.get("v.name").includes("Billing")) {
                 
                    inputCmp.set("v.variant", "label-hidden");
                    inputCmp.set("v.value", '');
                }
                
            
            }, true);
            component.set('v.billingCountryDefault', true);
            component.set('v.billingStateDefault', true);
           // console.log('in 218 billing val'+component.get('v.billingCountryVal'));
           if(component.get('v.billingCountryVal')==''||component.get('v.billingCountryVal')==undefined){
            //console.log('in 220');
            component.set('v.enableBillingState', false);
           }else{
            component.set('v.enableBillingState', true);
           }
           
            if (fieldNameValueMap.has('Billing_Country_Required__c')) {
                fieldNameValueMap['Billing_Country_Required__c'] = '';
            }
            if (fieldNameValueMap.has('Billing_State_Province_Required__c')) {
                fieldNameValueMap['Billing_State_Province_Required__c'] = '';
            }
          if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true)
          {
            if (fieldNameValueMap.has('Billing_Address_Required__c')) {
                fieldNameValueMap['Billing_Address_Required__c'] = '';
            }
            if (fieldNameValueMap.has('Billing_City_Required__c')) {
                fieldNameValueMap['Billing_City_Required__c'] = '';
            }
            if (fieldNameValueMap.has('Billing_Zip_Postal_Code_Required__c')) {
                fieldNameValueMap['Billing_Zip_Postal_Code_Required__c'] = '';
            }
          }else{


            fieldNameValueMap['Billing_Address_Required__c'] = '';
            fieldNameValueMap['Billing_City_Required__c'] = '';
           
            fieldNameValueMap['Billing_Zip_Postal_Code_Required__c'] = '';
          }
            component.set('v.requiredFields', fieldNameValueMap);
            var fieldValues = Object.values(fieldNameValueMap);
            //console.log(`fieldValues ${fieldValues}`);
            for (var i = 0; i < fieldValues.length; i++) {
                if (fieldValues[i] == null || fieldValues[i] == '') {
                    component.set('v.DisableNextSection', true);
                    break;
                } else {
                    component.set('v.DisableNextSection', false);
                   // console.log(`~~~Enable Next Section: `);
                }
            }
           // component.set('v.DisableNextSection', true);
            var fieldValues = Object.values(fieldNameValueMap);
            var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
             // console.log('in 244'+ JSON.stringify(component.get('v.requiredFields')));
            },true);
        }
        component.set("v.SameAddress", toggle);
        component.set("v.ocaRegistration", ocaRegistration);
   
    },
    handlePhysicalAddressChange: function (component, event, helper) {
        helper.itemsChangeHelper(component, event);
        helper.copyShippingAddressToBillingAddress(component, event, helper);
    },
    saveAndExit: function (component, event, helper) {
        let triggerNextValidation = component.get('v.triggerNextValidation');

        if (triggerNextValidation) {
           // console.log('cat card 266'+component.get('v.ocaRegistration.Mexico_Business_type__c'));
           if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true ){

            helper.saveStreetAddress(component, event, helper);
            helper.saveBillingStreetAddress(component, event, helper);
            }
            //console.log('country 287'+component.get('v.billingCountryVal'));
            component.set('v.ocaRegistration.Account__r.Billing_Country_OCA__c', component.get('v.billingCountryVal'));
           component.set('v.ocaRegistration.Account__r.BillingState', component.get('v.billingStateVal'));
          //  console.log('In  triggerNextValidation = ');
            var catCardEvt = $A.get("e.c:OCA_CatCard_Evt");
            catCardEvt.setParams({"description":"BusinessContact"});
            catCardEvt.setParams({"buttonDesc":"SaveAndExit"});
            catCardEvt.fire();
        } else{
        component.set('v.ocaRegistration.OCA_Saved_State_Index_Number__c', component.get('v.SectionIndex'));
        component.set('v.ocaRegistration.Account__r.Billing_Country_OCA__c', component.get('v.billingCountryVal'));
        component.set('v.ocaRegistration.Account__r.BillingState', component.get('v.billingStateVal'));
        var indexNumber = component.get('v.SectionIndex');
        var steps = component.get('v.progressStepper');
        var currentStep = steps[indexNumber].name;
       // console.log('In  Section Index 111 = '+indexNumber);
        component.set('v.ocaRegistration.Last_Saved_Step__c', currentStep);

        var saveAndExit = component.getEvent("saveAndExit");
        saveAndExit.fire();
        }
    },
    nextSection: function (component, event, helper) {
        let triggerNextValidation = component.get('v.triggerNextValidation');

        var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
            inputCmp.showHelpMessageIfInvalid();
            return validSoFar && inputCmp.get('v.validity').valid;
        }, true);
       // console.log('cat card 266'+allValid);
        if (triggerNextValidation) {
         //   console.log('cat card 266'+component.get('v.ocaRegistration.Mexico_Business_type__c'));
            if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true ){
            helper.saveStreetAddress(component, event, helper);
            helper.saveBillingStreetAddress(component, event, helper);
            }
            
           component.set('v.ocaRegistration.Account__r.Billing_Country_OCA__c', component.get('v.billingCountryVal'));
           component.set('v.ocaRegistration.Account__r.BillingState', component.get('v.billingStateVal'));
           var BusinessContact = $A.get("e.c:Business_Contact_Evt");
            BusinessContact.setParams({ "isAllValid": allValid });
            BusinessContact.fire();
        }
        else if (allValid /*&& component.find('Physical_State').get('v.validity').valid && component.find('Billing_State').get('v.validity').valid*/) {
            var indexNumber = component.get('v.SectionIndex');
            var steps = component.get('v.progressStepper');
            indexNumber = indexNumber + 1;
            var currentStep = steps[indexNumber].name;
            component.set('v.ocaRegistration.Account__r.Billing_Country_OCA__c', component.get('v.billingCountryVal'));
           component.set('v.ocaRegistration.Account__r.BillingState', component.get('v.billingStateVal'));
            component.set('v.ocaRegistration.OCA_Saved_State_Index_Number__c', indexNumber);
            component.set('v.ocaRegistration.Last_Saved_Step__c', currentStep);
            //console.log('next section about to fire');
            var nextSection = component.getEvent("nextSection");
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
    checkPhysicalCountry: function (component, event, helper) {
        var country = event.getSource().get('v.value');
       
        helper.stateCheck(component, country, "v.enablePhysicalState", "Physical_State", "v.PhysicalStateList");
    },
    checkBillingCountry: function (component, event, helper) {
        component.set("v.BillingCountry", event.getSource().get('v.value'));
        var country = event.getSource().get('v.value');
        helper.stateCheck(component, country, "v.enableBillingState", "Billing_State", "v.BillingStateList");
    },
    gotoPrevious: function (component) {
        try {
            var sectionIndex = component.get('v.SectionIndex');
            var previousSection = String(sectionIndex - 1);
            ////console.log('previous section index:'+previousSection);
            var jumpToSectionEvent = component.getEvent("goBack");
            jumpToSectionEvent.setParams({
                "currentStep": previousSection
            });
            jumpToSectionEvent.fire();
        } catch (e) {
            //console.log('go back page error in business contact page is: '+e.message);
        }

    },
    validateAllFields: function (component, event, helper) {
       // console.log('In validateAllFields');
        helper.itemsChangeHelper(component, event);
        
        try {
            if (event.getSource().get('v.required')) {
                var fieldValue = event.getSource().get('v.value');
                var fieldName = event.getSource().get('v.name');
                //console.log(` fieldValue ~~ ${fieldValue} fieldName ${fieldName}`);
                var fieldNameValueMap = component.get('v.requiredFields');
               // console.log('~~12 '+JSON.stringify(fieldNameValueMap));
                fieldNameValueMap[fieldName] = fieldValue;
            var toggle = component.get("v.SameAddress");
            var ocaRegistration = JSON.parse(JSON.stringify(component.get("v.ocaRegistration")));
            if(toggle && ocaRegistration.Account__r != null) {
            fieldNameValueMap['Billing_Address_Required__c'] = ocaRegistration.Account__r.ShippingStreet ? ocaRegistration.Account__r.ShippingStreet : "";
            fieldNameValueMap['Billing_City_Required__c'] = ocaRegistration.Account__r.ShippingCity ? ocaRegistration.Account__r.ShippingCity : "";
            fieldNameValueMap['Billing_State_Province_Required__c'] = ocaRegistration.Account__r.ShippingState ? ocaRegistration.Account__r.ShippingState : "";
            fieldNameValueMap['Billing_Zip_Postal_Code_Required__c'] = ocaRegistration.Account__r.ShippingPostalCode ? ocaRegistration.Account__r.ShippingPostalCode : "";
            fieldNameValueMap['Billing_Country_Required__c'] = ocaRegistration.Account__r.ShippingCountry ? ocaRegistration.Account__r.ShippingCountry : "";
            }
                component.set('v.requiredFields', fieldNameValueMap);
               // console.log('~~~map values is:' + JSON.stringify(fieldNameValueMap));

                var fieldValues = Object.values(fieldNameValueMap);
                //console.log(`fieldValues ${fieldValues}`);
                for (var i = 0; i < fieldValues.length; i++) {
                    if (fieldValues[i] == null || fieldValues[i] == '') {
                        component.set('v.DisableNextSection', true);
                        break;
                    } else {
                        component.set('v.DisableNextSection', false);
                        //console.log(`~~~Enable Next Section: `);
                    }
                }

            }

        } catch (e) {
            //console.error(e.message);
        }
    }
})