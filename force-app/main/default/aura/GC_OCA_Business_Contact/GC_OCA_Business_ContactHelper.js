({
	stateCheck : function(component, country, enableState, inputComponent, stateList) {
        return new Promise($A.getCallback(function (resolve){
            var ocaRegistration = JSON.parse(JSON.stringify(component.get("v.ocaRegistration")));
            // console.log('input country =================== ' + country);
            // console.log('input component =================== ' + component);
            // console.log('input enableState =================== ' + enableState);
            // console.log('input inputComponent =================== ' + inputComponent);
            // console.log('input stateList =================== ' + stateList);
           if(component.find('ocaRegistration')){
            var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {            
               // let stateList = component.get('v.PhysicalStateList').map(a => a.Abbreviation__c);  
            
            if (inputCmp.get('v.name').includes("State") && inputCmp.get('v.value') ){
            inputCmp.set("v.variant", "");
            //component.set('v.ocaRegistration.Account__r.ShippingCountry','')
        }
    });}
            //console.log('input component111 = ' + inputComponent);
            if (ocaRegistration && ocaRegistration.Account__r && ocaRegistration.Account__r.ShippingCountry) {
                
                var getCountrySettings = component.get('c.getCountrySettings');
                var inputField = component.find(inputComponent);
                //console.log('input component22 = ' + inputComponent);
                
                getCountrySettings.setParams({
                    countryName: (country === 'United States'? 'US' : country).toUpperCase()
                });
                //inputField.set('v.validity', { valid: true, badInput: false });
                getCountrySettings.setCallback(this, function(actionResult) {
                    var state = actionResult.getState();
                    
                    if(state == 'SUCCESS') {
                        
                        var getSettings = actionResult.getReturnValue();
                        component.set('v.getCountrySettings', getSettings);
                        
                        var status = getSettings.country.Has_States_or_Territories__c;
                        component.set(stateList, getSettings.states);
        
                     
                        component.set(enableState, status);
                        //added to set billing state val onload & oncheckbox check
                       // console.log('in item change helper state 46= '+component.get("v.ocaRegistration.Account__r.BillingState"));
                       // console.log('in item change helper state 47= '+component.get("v.SameAddress"));
                        if(component.get("v.SameAddress") == true && (component.get("v.ocaRegistration.Account__r.BillingState")== undefined||component.get("v.ocaRegistration.Account__r.BillingState")== '')){
                          // console.log('billingstate 47');
                            component.set('v.billingStateVal',component.get("v.ocaRegistration.Account__r.ShippingState"));
                            component.set('v.ocaRegistration.Account__r.BillingState',component.get("v.ocaRegistration.Account__r.ShippingState"));
                        }else if(component.get("v.SameAddress") == false && (component.get("v.ocaRegistration.Account__r.BillingState")== undefined||component.get("v.ocaRegistration.Account__r.BillingState")== '')){
                            //console.log('billingstate 65'+component.get("v.enableBillingState"));
                           // component.set('v.billingStateDefault', 'true');
                          // component.set('v.enableBillingState', false);

                           component.set("v.ocaRegistration.Account__r.BillingState",'');
                           component.set('v.billingStateVal','');
                        }
                        else{
                            //console.log('billingstate 50'+component.get("v.ocaRegistration.Account__r.BillingState"));
                           // console.log('billingstate 51'+component.get("v.SameAddress"));
                         component.set('v.billingStateVal',component.get("v.ocaRegistration.Account__r.BillingState"));
                         }
                   
                            //added to resolve billing state label issue when it is blank and go next and come back 
                           if(component.get("v.SameAddress") == false && (component.get('v.ocaRegistration.Mexico_Business_type__c') == true )){
                           if(((component.get("v.ocaRegistration.Account__r.Billing_Country_OCA__c") == undefined) && 
                            (component.get("v.ocaRegistration.Account__r.BillingState") == undefined))||
                            ((component.get('v.billingStateVal') == undefined) && (component.get('v.billingCountryVal') == undefined))){
                             
                                component.set('v.billingStateDefault', 'true');
                            }
                        }
                    
    
                        if (inputComponent === 'Billing_State'){
                            let stateList = component.get('v.BillingStateList').map(a => a.Abbreviation__c);
                            if (!stateList.includes(component.get("v.ocaRegistration.Account__r.BillingState")) && !stateList.includes(component.get("v.billingStateVal"))){
            
                                component.set("v.ocaRegistration.Account__r.BillingState", "");
                                component.set('v.billingStateVal','');
                                component.set('v.billingStateDefault', 'true');
                            }
                        }                    
                        
                        if (inputComponent === 'Physical_State') {
                            //component.set("v.ocaRegistration.Account__r.ShippingState", '');
                            //component.set('v.physicalStateDefault', 'true');
                            let stateList = component.get('v.PhysicalStateList').map(a => a.Abbreviation__c);
                            //console.log('stateList = ' + stateList);
                            if (!stateList.includes(component.get("v.ocaRegistration.Account__r.ShippingState"))){
                                
                                component.set("v.ocaRegistration.Account__r.ShippingState", '');
                                component.set('v.StateBirthDefault', 'true');
                            }
                            var businessContact = component.getEvent("BusinessContact_Update");
                            businessContact.setParams({"BusinessContact_enableState": status});
                            businessContact.setParams({"BusinessContact_StateList": getSettings.State_or_Territory__r});
                            businessContact.fire();
                        }
                        
                    }
                    else{
                        component.set(stateList, []);
                        component.set(enableState, false);
                        
                    }
                    
                	resolve('Resolved');                    
                })
                $A.enqueueAction(getCountrySettings);
            }else{
                component.set(stateList, []);
                component.set(enableState, false);
                ////console.log('nested promiseeeee');
                resolve('Resolved');
            }
        }));
	},
    checkPhysicalStateFields: function (component, event, helper) {
        return new Promise($A.getCallback(function (resolveHandler){
            var ocaRegistration = JSON.parse(JSON.stringify(component.get("v.ocaRegistration")));
            if (ocaRegistration && ocaRegistration.Account__r ) {
                //console.log('i amgoing to call state check');
                /*helper.stateCheck(component, ocaRegistration.Account__r.ShippingCountry, "v.enablePhysicalState", "Physical_State", "v.PhysicalStateList").then(
                    function(nestedPromiseResolveHandler){
                        resolveHandler('Resolved');
                    }
                     
                );*/
                resolveHandler('Resolved');
            } 
    
            
        }));
    },
    checkBillingStateFields : function (component, event, helper) {
        return new Promise($A.getCallback(function (resolveHandler){
            var ocaRegistration = JSON.parse(JSON.stringify(component.get("v.ocaRegistration")));
            if (ocaRegistration && ocaRegistration.Account__r ) {
                /*helper.stateCheck(component, ocaRegistration.Account__r.Billing_Country_OCA__c, "v.enableBillingState", "Billing_State", "v.BillingStateList").then(
                	function(nestedPromiseResolveHandler){
                    	resolveHandler('Resolved');
                    }
                );*/
                resolveHandler('Resolved');
            } 
    
            if(ocaRegistration && ocaRegistration.Account__r && ocaRegistration.Account__r.ShippingStreet && ocaRegistration.Account__r.ShippingStreet === ocaRegistration.Account__r.BillingStreet) {
                component.set('v.SameAddress', true);
            }
           // component.set('v.billingStateVal',ocaRegistration.Account__r.BillingState);
           // console.log('in 152'+component.get('v.billingStateVal'));
        }));
    },
    copyShippingAddressToBillingAddress: function (component, event, helper) {
       // console.log('in 154');
		var toggle = component.get("v.SameAddress");
		var ocaRegistration = JSON.parse(JSON.stringify(component.get("v.ocaRegistration")));
		if(toggle && ocaRegistration.Account__r != null) {
			//ocaRegistration.Account__r.BillingStreet =  ocaRegistration.Account__r.ShippingStreet;
            if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true ){
               
                component.set("v.billingStreetAddress", component.get("v.streetAddress"));
                component.set("v.billinghouseNumberExternal", component.get("v.houseNumberExternal"));
                component.set("v.billinghouseNumberInternal", component.get("v.houseNumberInternal"));
                component.set("v.billingNeighborhoodVal", component.get("v.neighborhoodVal"));
                if(component.get("v.billinghouseNumberInternal") != ''){
                  

                    var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {              
                        if (inputCmp.get('v.name').includes("Billing_House_Number_Internal_required__c") && inputCmp.get('v.value') != ''){
                        inputCmp.set("v.variant", "");
                      //  console.log('in 173');
                        //component.set('v.ocaRegistration.Account__r.ShippingCountry','')
                       }
                     });
                }
               }
               else{
                ocaRegistration.Account__r.BillingStreet = ocaRegistration.Account__r.ShippingStreet;
               }
			ocaRegistration.Account__r.BillingCity = ocaRegistration.Account__r.ShippingCity;
          
			ocaRegistration.Account__r.BillingState = ocaRegistration.Account__r.ShippingState;
			ocaRegistration.Account__r.BillingPostalCode = ocaRegistration.Account__r.ShippingPostalCode;
			ocaRegistration.Account__r.Billing_County__c = ocaRegistration.Account__r.Shipping_County__c;
			//ocaRegistration.Account__r.Billing_Country_OCA__c = ocaRegistration.Account__r.ShippingCountry;
            component.set('v.billingCountryVal',ocaRegistration.Account__r.ShippingCountry);
           
            component.set('v.billingStateVal',ocaRegistration.Account__r.ShippingState);
            //console.log('in 152'+component.get('v.billingStateVal'));
			//helper.stateCheck(component, ocaRegistration.Account__r.Billing_Country_OCA__c, "v.enableBillingState", "Billing_State", "v.BillingStateList");
            helper.stateCheck(component,component.get('v.billingCountryVal'), "v.enableBillingState", "Billing_State", "v.BillingStateList");  
			component.set("v.ocaRegistration", ocaRegistration);
            //component.set('v.DisableNextSection', false);
		}
	},
    checkRequiredFields : function (component, event, helper){
        var requiredFields = new Map ();
        component.set('v.requiredFields', requiredFields);
        setTimeout(function(){ 
        var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
            if(inputCmp.get('v.required') ){
                ////console.log(inputCmp.get('v.name')+':::::::::::'+inputCmp.get('v.value'));
                if(!$A.util.isEmpty(inputCmp.get('v.value'))){
                    
                    requiredFields[inputCmp.get('v.name')] = inputCmp.get('v.value');
                    if (inputCmp.get('v.name') == 'Physical_Country_Required__c'){
                        component.set('v.enablePhysicalState', true);
                    }
                    if (inputCmp.get('v.name') == 'Billing_Country_Required__c'){
                        component.set('v.enableBillingState', true);
                    }
                }else{
                    requiredFields[inputCmp.get('v.name')] = '';
                } 
            }
        }, true);
        component.set('v.requiredFields', requiredFields);
        //console.log('required fields is:' +JSON.stringify(component.get('v.requiredFields')));
        if(Object.keys(component.get('v.requiredFields')).length === 0 || Object.entries(component.get('v.requiredFields')).length === 0){
            var formSettings = component.get('v.formSettings');
           // console.log('type of form settings is:'+JSON.stringify(formSettings));
            var businessContactFormSettings = new Map();
            for(let key in formSettings){
                
                if((key.startsWith('Physical') && key.endsWith('Required__c')) || (key.startsWith('Billing') && key.endsWith('Required__c'))){
                   // console.log('key is:'+key+' value is:'+formSettings[key]);
                    businessContactFormSettings[key] = '';
                }
            }
          //  console.log('requiredddddddddddd'+JSON.stringify(businessContactFormSettings));
            component.set('v.requiredFields', businessContactFormSettings);
          //  console.log('required fields is111:' +JSON.stringify(component.get('v.requiredFields')));
        }
        
        requiredFields = component.get('v.requiredFields');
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
        
        }, 3000);
        
    },
    businessContactFormSettings : function (component, event, helper){
        return new Promise($A.getCallback(function(resolve){
            var creditAppSettings = component.get('v.creditAppSettings');
            ////console.log('resultssssssssss'+JSON.stringify(creditAppSettings));
            var getBusinessContactSetting = component.get('c.getBusinessContactSetting');
            getBusinessContactSetting.setParams({
                creditAppSettingId: creditAppSettings.Id
            });
            getBusinessContactSetting.setCallback(this, function(response) {
                var settingResults = response.getReturnValue();
                
                allSettings = Object.assign(allSettings, settingResults);
                component.set('v.formSettings', allSettings);
                resolve('Resolved');
            });
            $A.enqueueAction(getBusinessContactSetting);
        }));
        
    },
    getCreditAppSetting : function(component, event, helper){
        return new Promise($A.getCallback(function(resolve){
        var allSettings = {};
        var getCreditApplicationSetting = component.get('c.getCreditApplicationSetting');
		getCreditApplicationSetting.setCallback(this, function(actionResult) {
			var state = actionResult.getState();
			if (state === "SUCCESS") {
				var results = actionResult.getReturnValue();
				allSettings = Object.assign(allSettings, results);
                component.set('v.creditAppSettings', allSettings);
                
            }
            resolve('Resolved');
        });
        $A.enqueueAction(getCreditApplicationSetting);
        }));    
    },
    itemsChangeHelper: function (component, event) {
       
        var target = event.getSource();
        var inputVal = target.get("v.value");
     
        if (!target.get("v.name").includes("Phone") && !target.get("v.name").includes("sameAsPhysical")){
            var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
               // console.log('target value 1 = '+ inputCmp.get("v.name") + 'value'+inputVal);
                if (!inputCmp.get("v.name").includes("Phone")){
                    if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
                        //console.log('target value 2 = '+ inputCmp.get("v.name"));
                        target.set("v.variant", "label-hidden");
                       
                    }
                    else {
                        target.set("v.variant", "");
                       
                    }
                }
                ////console.log('target = '+ target.get('v.name'));
                ////console.log('target value = '+ inputVal);
                //if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
                    
                    if (target.get('v.name') == 'Physical_Country_Required__c'){
                        if(inputCmp.get('v.name')== 'Physical_State_Province_Required__c'){   
                            //console.log('in here');
                            /*let stateList = component.get('v.PhysicalStateList').map(a => a.Abbreviation__c);
                            //console.log('stateList = ' + stateList);
                            if (!stateList.includes(inputCmp.get('v.value'))){
                                component.set("v.ocaRegistration.Account__r.ShippingState", '');
                                component.set('v.physicalStateDefault', 'true');
                            }*/
                            let stateList = component.get('v.PhysicalStateList').map(a => a.Abbreviation__c);
                            if(!stateList.includes(inputCmp.get('v.value'))){
                              //  console.log('in item change helper = ');
                                inputCmp.set("v.variant", "")
                                //component.set('v.ocaRegistration.Account__r.ShippingCountry','')
                            }
                            
                            //inputCmp.set("v.class", "label-hidden")
                        }
                    }
                    if (target.get("v.name") == 'Billing_Country_Required__c'){           
                       // console.log('in item change helper =283 '+inputCmp.get('v.value'));
                        if(inputCmp.get('v.name')== 'Billing_State_Province_Required__c'){    
                         
                            let stateList = component.get('v.BillingStateList').map(a => a.Abbreviation__c);
                            if(!stateList.includes(inputCmp.get('v.value'))){     
                                      
                                inputCmp.set("v.variant", "label-hidden")
                                inputCmp.set("v.value", '')
                            }
                            //inputCmp.set("v.class", "label-hidden")
                        }
                    }
                //}             
            }, true);
        }
        //  else{
        //  console.log('target in 296 = ');
            
        //  }
    
        
        

        // Check if user is typing alphabetic chars in mobile num field
        var regex = /[a-zA-Z]/;
        var containsAlpha = inputVal.match(regex);
        
         // If input is phone, format phone number only when length is greater than 4 and length is != 6
         // Has to be done this way or it will not let you backspace/delete all digits from input
         // Verify inputVal does not contain a-z, A-Z
         //if (auraID == "phone" && inputVal.length > 4 && containsAlpha == null) {
        //console.log('containsAlpha: ' + containsAlpha);
        if (target.get("v.name").includes("Phone") && inputVal.length > 4 && inputVal.length != 6 && containsAlpha == null) {
            // Get country code
            
            var cmpTarget = component.get("v.phoneCountryCode")
            //console.log('cmpTarget = ' + cmpTarget);
            // Format phone number based on country code
            let phonenum = new libphonenumber.AsYouType(cmpTarget).input(inputVal);
            //console.log('phonenum = ' + phonenum);
            // Set value on input field
            target.set("v.value", phonenum);
         }
        
         // Runs if input field contains alphabetic chars
         else if (target.get("v.name").includes("Phone") && inputVal.length <= 4 && containsAlpha != null) {
             var errorLabel = $A.get("$Label.c.GC_Mobile_Only_Nums_Error");
             //console.log('target = ' + target);
             //var phoneInput = component.find("Phone_Required__c");
             target.setCustomValidity(errorLabel);
             
             target.reportValidity();
         }
        

    },
    itemsChangeInit: function(component,event) {
        setTimeout(function(){
          // console.log('oca form = ' + component.find('ocaRegistration'));
            var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {            
              //console.log('target item init=== 2 '+inputCmp.get('v.name') );
                if ( !inputCmp.get('v.name').includes("Phone") && !inputCmp.get('v.name').includes("sameAsPhysical") ){
                    if (inputCmp.get('v.value') == null || inputCmp.get('v.value') == '' || inputCmp.get('v.value') == 'undefined' || inputCmp.get('v.value') === undefined){
                        inputCmp.set('v.variant', "label-hidden");
                    }else{
                       
                        inputCmp.set('v.variant', "");
                    }
                }
               // console.log('in target item init=== 359'+component.get('v.billingStateVal'));
            }, true);    
        }, 3000);
    },
   
    saveStreetAddress: function(component, event, helper){
        var inputVal = component.get("v.streetAddress");
        var input1Value = component.get("v.houseNumberExternal");
        var input2Value = component.get("v.houseNumberInternal") ;
        var input3Value = component.get("v.neighborhoodVal") ;
        var combineVal; 
        if(inputVal !=''&& inputVal != undefined){
          combineVal = inputVal;
          }
           
           if(input1Value !='' && input1Value != undefined){
               combineVal += ";"+input1Value;
           }
           if(input2Value !='' && input2Value != undefined){
               combineVal += ";"+input2Value;
           }else{
            combineVal += ";"+'#NA';
        }
           if(input3Value !='' && input3Value != undefined)
           {
               combineVal += ";"+input3Value;
           }
   //  console.log('combineVal 389'+combineVal);
     if(combineVal == undefined){
        component.set('v.ocaRegistration.Account__r.ShippingStreet','');
     }else{

      component.set('v.ocaRegistration.Account__r.ShippingStreet',combineVal);
     }
     // console.log('combineVal 391'+component.get('v.ocaRegistration.Account__r.ShippingStreet'));
    },
    getStreetAddress: function(component, event, helper){
        var ocaRegistration = JSON.parse(JSON.stringify(component.get("v.ocaRegistration")));
        var shippingCountryField = document.getElementById("ocaRegistration.Account__r.ShippingStreet");
       // console.log('In if toggle 381'+shippingCountryField);
        var streetAddress = component.get('v.ocaRegistration.Account__r.ShippingStreet');
       
        if(component.get('v.ocaRegistration.Account__r.ShippingStreet') == undefined){
            component.set("v.streetAddress", '');
            component.set("v.houseNumberExternal",'');
            component.set("v.houseNumberInternal", '');
            component.set("v.neighborhoodVal",'');
        }else{
        var splitValues = streetAddress.split(';');
       // console.log('combineVal 372'+splitValues);
        
        // Assign values to the attributes
        component.set("v.streetAddress", splitValues[0] !== undefined ? splitValues[0] : '');
        component.set("v.houseNumberExternal", splitValues[1] !== undefined ? splitValues[1] : '');
        component.set("v.houseNumberInternal", splitValues[2] !== '#NA' ? splitValues[2] : '');

        component.set("v.neighborhoodVal", splitValues[3] !== undefined ? splitValues[3] : splitValues[3]);
    //    if(splitValues[3] == undefined){
    //     component.set("v.houseNumberInternal",'');
    //    }else{
    //     component.set("v.houseNumberInternal", splitValues[2] !== undefined ? splitValues[2] : '');
    //    }
      //  console.log('combineVal 78');
        }
    },
    saveBillingStreetAddress: function(component, event, helper){

        var inputVal = component.get("v.billingStreetAddress");
        var input1Value = component.get("v.billinghouseNumberExternal");
        var input2Value = component.get("v.billinghouseNumberInternal") ;
        var input3Value = component.get("v.billingNeighborhoodVal") ;
  
       var combineVal;
       if(inputVal !='' && inputVal != undefined && inputVal !='undefined'){
        combineVal = inputVal;
      }
     // console.log('combineVal 78'+input1Value);
        if(input1Value !='' && input1Value != undefined){
            combineVal += ";"+input1Value;
        
       // console.log('combineVal 80'+input2Value);
        if(input2Value != undefined){
            combineVal += ";"+(input2Value ==''? '#NA' : input2Value);
          //  console.log('combineVal 80'+input2Value);
        }
        }
        // if(input2Value !='' && input2Value != undefined){
        //     combineVal += ";"+input2Value;
        // }else{
        //  combineVal += ";"+'#NA';
        //    }
        if(input3Value !='' && input3Value != undefined)
        {
            combineVal += ";"+input3Value;
        }
      //  console.log('combineVal 82'+combineVal);
       if(combineVal == undefined ){
       // console.log('combineVal 83'+combineVal);
        component.set('v.ocaRegistration.Account__r.BillingStreet','');
       }else{
      //  console.log('combineVal 84'+combineVal);
        component.set('v.ocaRegistration.Account__r.BillingStreet',combineVal);
       }
    
      },
    getBillingStreetAddress: function(component,event,helper){
    
        var streetAddress = component.get('v.ocaRegistration.Account__r.BillingStreet');
        if(component.get('v.ocaRegistration.Account__r.BillingStreet') == undefined){
            component.set("v.billingStreetAddress", '');
            component.set("v.billinghouseNumberExternal",'');
            component.set("v.billinghouseNumberInternal", '');
            component.set("v.billingNeighborhoodVal",'');
        }else{
        var splitValues = streetAddress.split(';');
      //  console.log('mmm  511'+splitValues[1]);
        component.set("v.billingStreetAddress", splitValues[0]);
        component.set("v.billinghouseNumberExternal", splitValues[1]);
        component.set("v.billinghouseNumberInternal", splitValues[2] !== '#NA' ? splitValues[2] : '' );
        component.set("v.billingNeighborhoodVal", splitValues[3] !== undefined ? splitValues[3] : splitValues[3]);
       // component.set("v.billingNeighborhoodVal", splitValues[3]);
        // if(splitValues[3] == undefined){
        //     component.set("v.billinghouseNumberInternal",'');
        //    }else{
        //     component.set("v.billinghouseNumberInternal", splitValues[2] !== undefined ? splitValues[2] : '');
        //    }
        }
    },
    

})