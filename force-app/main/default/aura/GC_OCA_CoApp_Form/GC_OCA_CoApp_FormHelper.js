({
	stateCheck : function(component, country, enableState, inputComponent, stateList) {
        	//console.log('here first');
            var getCountrySettings = component.get('c.getCountrySettings');
            //var inputField = component.find(inputComponent);
        	
            getCountrySettings.setParams({
                countryName: (country === 'United States'? 'US' : country).toUpperCase()
            });
        	
            //inputField.set('v.validity', { valid: true, badInput: false });
            getCountrySettings.setCallback(this, function(actionResult) {
                var state = actionResult.getState();
    			////console.log('here second');
                if(state == 'SUCCESS') {
                    var getSettings = actionResult.getReturnValue();
                    component.set('v.getCountrySettings', getSettings);
    				////console.log('here third');
                    var status = getSettings.country.Has_States_or_Territories__c;
                    ////console.log('state list' + getSettings.State_or_Territory__r);
                    component.set(stateList, getSettings.states);
                    component.set('v.regionName', getSettings.country.Region_Name__c);
                    component.set('v.postalName', getSettings.country.Postal_Code_Name__c);
                    ////console.log('region name = ' + getSettings.Region_Name__c);
    
                    //inputField.showHelpMessageIfInvalid();
                    //console.log('status = ' + status);
                    component.set(enableState, status);
                }
                else{
                    component.set(stateList, []);
                    component.set(enableState, false);
                }
            })
            $A.enqueueAction(getCountrySettings);            
	},

    getsignedEncryption: function(component, event, helper, searchString){
        return new Promise($A.getCallback(function(resolve, reject){
            //console.log('before promise');
           // console.log(`search string ${searchString}`);
            const searchData = {
                searchString: searchString
            };
            
            var getsignedEncryption = component.get('c.getsignedEncryption');
            getsignedEncryption.setParams({
                "token": searchString
            });
            getsignedEncryption.setCallback (this, function(actionResult){
                var state = actionResult.getState();
                    if(state == 'SUCCESS'){
                        var token = actionResult.getReturnValue();
                        //console.log(`~~~ token ${token}`);
                        resolve(token);  
                       // console.log(`~~~ token222`);        
                    }else{
                        reject('Rejected');
                    }
            })
            $A.enqueueAction(getsignedEncryption);
        }));
    },

    getUpdatedOCAfromChild: function (component, event, helper) {
        return new Promise($A.getCallback(function(resolve) {
            var parentMethod = component.get('v.parentMethod');
            var ocaId = component.get('v.ocaRegistration.Id');
            var componentName = 'GC_OCA_Primary_Applicant';
            //console.log('current component name is:'+componentName);
            try{
                parentMethod.getUpdatedOCA(ocaId, componentName, function(result){
                    //console.log('updated oca = ' + result.updatedOCA);
                    if(result.ownerList != null || result.ownerList != undefined){
                        //console.log('prime owner = ' + result.ownerList[0]);
                        component.set('v.primeOCAOwner', result.ownerList[0]);
                    }
                    
                    component.set('v.ocaRegistration', result.updatedOCA);
 					                 
                    if (component.get('v.ocaRegistration.Business_Contact__r.MailingCountry')!= null){
                        component.set('v.contactStateList', result.stateList);
                        component.set('v.enableContactState', true);
                    }   
                    
                    resolve('Resolved');
                    //console.log('updated oca = ' + component.get('v.ocaRegistration.Are_you_oca_owner__c'));
                    //console.log('prime owner = ' + component.get('v.primeOCAOwner'));
                });
            }catch (e){
                //console.log('primary applicant get updated child error is:'+e.message);
            }
                
        }));
	},
    itemsChangeHelper: function (component, event) {
        
        var target = event.getSource();
        var inputVal = target.get("v.value");
        //console.log('target name = ' + target.get("v.name"));

        if(!target.get('v.name').includes("HomeOwner") && !target.get("v.name").includes("Phone")
           && !target.get("v.name").includes("signFormCheck") && !target.get('v.name').includes("DOB_Requied__c")){
            if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
                target.set("v.variant", "label-hidden");
            }
            else {
                target.set("v.variant", "");
            }
        }
        
    /*    var isValidAge = true;
        if(target.get('v.name').includes("DOB_Requied__c")){
            
            var currentDate = new Date().toJSON().slice(0,10)+' 01:00:00';
            var optimizedBirthday = target.get('v.value').replace(/-/g, "/");
            var myBirthday = new Date(optimizedBirthday);
            
            //console.log('currentDate =' + currentDate);
            //console.log('myBirthday =' + myBirthday);
            
            var myAge = ~~((Date.now(currentDate) - myBirthday) / (31557600000));
            //console.log('myAge =' + myAge);
            if(myAge < 18) {
                isValidAge = false;
                component.set('v.DisableNextSection', true);
                target.setCustomValidity( $A.get( "$Label.c.GC_OCA_Field_Label_Second_Last_Name" ) );
                target.reportValidity();
            }else{ 
                target.setCustomValidity('');
                target.reportValidity();
            }        
        } */
		
        //console.log('phone check');
        //console.log('input val = ' +JSON.stringify(target) );
        // Check if user is typing alphabetic chars in mobile num field
        var regex = new RegExp(/[a-zA-Z]/);
        //console.log('match result = ' + regex);	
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
        
      /*  else if(target.get("v.name").includes("Tax_ID_Required__c")){
                var regex = /[^\d]/;
                var value = target.get("v.value");      
             var errorLabel = $A.get("$Label.c.GC_Mobile_Only_Nums_Error");
                if (value) {
                  
                    var containsAlpha = value.match(regex);  
                      //console.log(';;;;;regex'+containsAlpha);
                    if (containsAlpha != null) {  
                        
                         //console.log(';;;;;regex1111'+containsAlpha);
                        target.setCustomValidity(errorLabel);
                        target.reportValidity();
                    }
                    else {    
                          //console.log(';;;;;regex22222'+containsAlpha);
                        target.setCustomValidity('');
                        target.reportValidity();
                    } 
                }
            }*/
        

    },  
    validatePhoneHelper: function (component, event, helper) {
        //component.set("v.enableInfo", false);
        var phoneCountry = component.get("v.phoneCountryCode");
        //console.log('get country ' + phoneCountry);

        var phoneInput = event.getSource();
        var value = phoneInput.get("v.value");
        
        //console.log("value " + value);

        let isValidPhone = new libphonenumber.parsePhoneNumberFromString(value, phoneCountry);
        
        // MCF UI: princmr - use the method below to check type of phone entered for use with libphonenumberjsmax
        let phoneNumType = isValidPhone.getType();

        let phoneNum = isValidPhone.isValid();
        //console.log('phone num ' + phoneNum);
        //console.log('phoneNumType ' + phoneNumType);
        
        var ocaLocale = component.get('v.portalLocale');
        //console.log('oca locale = ' + ocaLocale);        

        /*if (ocaLocale.includes('AU') && (phoneNum == false || phoneNumType === undefined || !phoneNumType.includes("MOBILE") )) {
            var errorLabel = $A.get("$Label.c.GC_Mobile_Invalid_Error");
            phoneInput.setCustomValidity(errorLabel);
        }else */
        
        if (!phoneNum) {

            var errorLabel = $A.get("$Label.c.GC_Phone_Invalid_Error");
            phoneInput.setCustomValidity(errorLabel);   
        }else {
            component.set("v.errors", null);
            phoneInput.setCustomValidity("");
            
        }  
        
        phoneInput.reportValidity();
    },    
    hideFieldLabel: function (component, event, helper) {
        var requiredFields = new Map ();
        var allValid = (component.find('ocaOwner') || []).reduce(function (validSoFar, inputCmp) {
            var fieldName = inputCmp.get('v.name');
            if ( !inputCmp.get('v.name').includes("HomeOwner") && !inputCmp.get("v.name").includes("Phone")
                 && !inputCmp.get('v.name').includes("signFormCheck") && !inputCmp.get('v.name').includes("DOB_Requied__c") && !inputCmp.get('v.name').includes("ResidedAtthisAddress")){
                if (inputCmp.get('v.value') == null || inputCmp.get('v.value') == '' || inputCmp.get('v.value') == 'undefined' || inputCmp.get('v.value') === undefined){
                    inputCmp.set('v.variant', "label-hidden");
                }else{
                    inputCmp.set('v.variant', "");
                }
            }
            
            if(inputCmp.get('v.required') ){
                //console.log(inputCmp.get('v.name')+':::::::::::'+inputCmp.get('v.value'));
                if(!$A.util.isEmpty(inputCmp.get('v.value'))){
                    requiredFields[inputCmp.get('v.name')] = inputCmp.get('v.value');
                }else{
                    requiredFields[inputCmp.get('v.name')] = '';
                } 
            }
            
        }, true);
        component.set('v.requiredFields',requiredFields);
    },
    showError: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Error",
            "mode": "sticky",
            "title": "",
            "message": message
        });
        resultsToast.fire();    
    }, 
    showSuccess: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "success",
            "mode": "sticky",
            "title": "",
            "message": message
        });
        resultsToast.fire();    
    },

    getDealerInfoByOCAId: function(component, event, helper){
        var ocaOwner = component.get('v.ocaOwner');
        const params = {
            ocaId: ocaOwner.Online_Credit_Application__c
        }
       // this.params = btoa(JSON.stringify(params));
       var paramtcs = btoa(JSON.stringify(params)); // added because this.params is not working now and causing issue with application notices US:89604
        helper.getsignedEncryption(component, event, helper, paramtcs).then(function(token){
            var getDealerInfoByOCAId = component.get('c.getDealerInfoByOCAId'); 
            getDealerInfoByOCAId.setParams({
                    "token": token
            });
            getDealerInfoByOCAId.setCallback(this, function(actionResult) {
                var result = actionResult.getReturnValue();        
                component.set('v.dealerName',result.dealerName);
                            
                    let info  = '';
                    let prefix = '';
                    
                    if(result.dealerAddress.street){
                        info = info + result.dealerAddress.street;
                        prefix = ', ';
                    }
                    
                    if(result.dealerAddress.city){
                        info = info + prefix + result.dealerAddress.city;
                        prefix = ', ';
                    }
                    
                    if(result.dealerAddress.state){
                        info = info  + prefix +  result.dealerAddress.state;
                        prefix = ', ';
                    }

                    if(result.dealerAddress.postalCode){
                        info = info  + prefix +  result.dealerAddress.postalCode;
                        prefix = ', ';
                    }

                    if(result.dealerAddress.country){
                        info = info  + prefix +  result.dealerAddress.country;
                        prefix = ', ';
                    }

                    if(result.dealerPhone){
                        info = info  + prefix +  result.dealerPhone;
                        prefix = ', ';
                    }

                    if(result.dealerEmailAddress){
                        info = info  + prefix +  result.dealerEmailAddress;
                    }

                component.set('v.dealerInfo', info);                    
            })
            $A.enqueueAction(getDealerInfoByOCAId);
        }).catch(function (error){
           // console.log('token Error: '+error);
        });
    },
    CallApexMethod: function (cmp, event, helper) {
       // console.log('in helper');
        var oca = cmp.get('v.ocaRegistration');
        var ocaOwner = cmp.get('v.ocaOwner');
      //  var language = cmp.get('v.language');
        let isCatCard = cmp.get('v.isCatCard');
        var language = 'fr_CA';
        var urlString = (window.location.href.replace(/\+/g, "%20"))
        var url = new URL(urlString);
        var urlParams = url.searchParams.get("link");

        const params = {
            dealerId: ocaOwner.Online_Credit_Application__r.Dealer_Name__c,
            locale: language,
            isCatCard: cmp.get('v.hasCatCard'),
            urlParams :urlParams
        }
        this.params = btoa(JSON.stringify(params));
        helper.getsignedEncryption(cmp, event, helper, this.params).then($A.getCallback(function(token){
            var getInitializationData = cmp.get('c.getTCS');
            getInitializationData.setParams({
                "token": token
            });       
       // console.log(' set value13');
            getInitializationData.setCallback(this, function(actionResult) {
                var results = actionResult.getReturnValue();
                //console.log('init result 55 = ');
                //console.log('init result 55 = ' + JSON.stringify(results));
                if(results.isSuccess){
                cmp.set('v.frenchTcs', results.tcs); 
                }
            });
            $A.enqueueAction(getInitializationData);
        })).catch(function (error){
            //console.log('token Error: '+error);
        }); 
        
    },
    getLabelTranlations: function (cmp, event, helper) {
        cmp.set("v.Spinner", true);
       // console.log("~~~ ");
       //cmpcmp.set("v.spinnerForLoading", true);
        let allLabels =['GC_OCA_IsJointApp_Coapp_Part_1','GC_OCA_Label_Agree_to_Terms','GC_OCA_Cat_Terms_Of_Use_Title','GC_OCA_IsJointApp_Part_2','GC_OCA_IsJointApp'];
        var getLabelTranslation = cmp.get('c.getLabelTranslation');
        getLabelTranslation.setParams({
        sfdclabels:allLabels,
        locale: 'fr_CA'
    });
        getLabelTranslation.setCallback(this, function(actionResult) {
            cmp.set("v.Spinner", false);
            var results = actionResult.getReturnValue();
            let translationResult = new Object;
            for(let i=0;i<results.length;i++){
                let labelN = results[i].labelName;
                let leabelT = results[i].localeTranslation;
                //console.log("~~ labelN"+labelN);
                //console.log("~~ labelTT "+ leabelT);
                translationResult[labelN] = leabelT;
            }
            //console.log("~~~ "+ JSON.stringify(translationResult));
            cmp.set("v.frenchTranslation",translationResult);
            //cmp.set("v.spinnerForLoading", false);
        });
        $A.enqueueAction(getLabelTranslation);
    }

})