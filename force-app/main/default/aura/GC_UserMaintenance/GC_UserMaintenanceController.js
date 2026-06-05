({
    init: function (component, event, helper) {
        helper.getCountrySettings(component, event, helper); 
        helper.getSecuritySettingsURL(component, event, helper); 
        var successMessage = _GCUtility.getURLParamValue('newLangMsg');
        if(successMessage){
            helper.showSuccess($A.get("$Label.c.GP_Information_successfully_changed"));
        }
        
        //get list of languages
        var getLanguageList = component.get('c.getLanguageList');
        getLanguageList.setCallback(this, function (actionResult) {
            var results = actionResult.getReturnValue();
            component.set('v.languageList', results);
            console.log('Language list JS Controller--->',results);
        });
        $A.enqueueAction(getLanguageList);

        //get user info
        var getUserInfo = component.get('c.getUserInfo');
        getUserInfo.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var results = response.getReturnValue();
                var passChangeLink = encodeURI(results.passwordChangeLink);
                if(results.user.ContactId == null) {
                    component.set('v.isInternalUser', true);
                    var internal = component.get('v.isInternalUser');
                    console.log('is internal?' + internal);
                }
                component.set('v.user', results.user);
                component.set('v.confirmEmail', results.confirmEmail);
                component.set('v.primaryLocSelect', results.primaryLocSelect);
                console.log('primaryLocSelect in getUser Info JS Controller--->',results.primaryLocSelect);
                component.set('v.passwordChangeLink', passChangeLink);
                component.set('v.portalCountry', results.portalCountry);
                component.set('v.mobileCountryCode', results.mobileCountryCode);
                // added for company role field value for user story 9148 by amol amit on 29 oct 2021
                component.set('v.selectedValue', results.role);
                console.log('results.role'+results.role);
                
                // Check if user has already set Mobile Country Code
                var defCountryCode = component.get("v.mobileCountryCode");
                if (defCountryCode) {
                    component.set('v.portalCountryMap', defCountryCode);
                    var defCountryOnly = defCountryCode.slice(0, 2);
                    component.set("v.portalCountry", defCountryOnly);
                    
                }   
                
                // If user has not set Mobile Country Code, use portal country as default option
                else {
                    // MCF UI: princmr - set default country code in dropdown based on user's portal country
                    var defaultCountry = component.get("v.portalCountry");
                    
                    let countryCodeDefault= libphonenumber.getCountryCallingCode(defaultCountry);
                    let countryAndCodeDefault = defaultCountry + ' (+' + countryCodeDefault + ')';
                    component.set('v.portalCountryMap', countryAndCodeDefault);	
                }
                
                // Format phone number based on country if num exists
                if (results.mobilePhone) {
                    component.set('v.mobilePhone', results.mobilePhone);
                    
                    var phone = component.get("v.mobilePhone");
                    var country = component.get("v.portalCountry");
                    
                    /*let phonenumber = libphonenumber.formatNumber({ 
                                              country: country,
                                              phone: '02071838750'
                                            }, 'NATIONAL');*/
                    
                    // Format phone number based on country code
                    let phonenum = new libphonenumber.AsYouType(country).input(phone);
                    
                    console.log(phonenum);
                    
                    component.set('v.mobilePhone', phonenum);
                    
                }
                
                else {
                    component.set('v.mobilePhone', results.mobilePhone);
                }
                
                // MCF UI: princmr - if mobile device and phone num is blank, set label to hidden & add placeholder text
                var mq = window.matchMedia( "(max-width: 570px)" );
                if (mq.matches) { 
                    if (results.mobilePhone == null || inputVal == '' || inputVal == 'undefined') {
                        component.set('v.phoneVariant', 'label-hidden');
                        
                        var mobilePlaceholder = $A.get("$Label.c.GC_MobilePhone");
                        component.set('v.phonePlaceholder', mobilePlaceholder);
                    }
                }
                
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    for (var i = 0; i < errors.length; i++) {
                        if (errors[i] && errors[i].message) {
                            helper.showError(errors[i].message);
                        }
                    }
                }
                else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(getUserInfo);
        
        /* Added by DP for country list*/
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

        //get Customer Portal User Info
        var getCustomerPortalUser = component.get('c.getCustomerPortalUser');
        getCustomerPortalUser.setCallback(this, function (actionResult) {
            var results = actionResult.getReturnValue();
            component.set('v.customerPortalUser', results);
        });
        $A.enqueueAction(getCustomerPortalUser);

        //get Dealer Portal User Info
        var getDealerPortalUser = component.get('c.getDealerPortalUser');
        getDealerPortalUser.setCallback(this, function (actionResult) {
            var results = actionResult.getReturnValue();
            component.set('v.dealerPortalUser', results);
        });
        $A.enqueueAction(getDealerPortalUser);

        //get Internal Portal User Info
        var getInternalPortalUser = component.get('c.getInternalPortalUser');
        getInternalPortalUser.setCallback(this, function (actionResult) {
            var results = actionResult.getReturnValue();
            component.set('v.internalPortalUser', results);
        });
        $A.enqueueAction(getInternalPortalUser);
        
    },
    
    resetFormData: function (component, event, helper) {
        //get latest information for user from server and update form values
        component.set('v.savingForm', true);
        
        
        var resetForm = component.get('c.resetForm');
        resetForm.setCallback(this, function (response) {
            component.set('v.savingForm', false);
            var state = response.getState();
            if (state === "SUCCESS") {
                var results = response.getReturnValue();
                component.set('v.user', results.user);
                component.set('v.confirmEmail', results.confirmEmail);
                
                // Format phone number based on country if num exists
                if (results.mobilePhone) {
                    component.set('v.mobilePhone', results.mobilePhone);
                    
                    var phone = component.get("v.mobilePhone");
                    var country = component.get("v.portalCountry");
                    
                    // Format phone number based on country code
                    let phonenum = new libphonenumber.AsYouType(country).input(phone);
                    component.set('v.mobilePhone', phonenum);
                }
                
                else {
                    component.set('v.mobilePhone', results.mobilePhone);
                }
                
                component.set('v.primaryLocSelect', results.primaryLocSelect);
                component.find("phonecode").set("v.value", component.get("v.portalCountryMap"));
                var phone = component.find("phone");
                phone.setCustomValidity("");
                phone.reportValidity();
                
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    for (var i = 0; i < errors.length; i++) {
                        if (errors[i] && errors[i].message) {
                            helper.showError(errors[i].message);
                        }
                    }
                }
                else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(resetForm);
        
    },
    updateUserData: function (component, event, helper) {
        component.set('v.savingForm', true);
        var getUserInfo = component.get('c.getUserInfo');
        getUserInfo.setCallback(this, function (actionResult) {
            var results = actionResult.getReturnValue();
            component.set('v.user', results.user);
        });
        helper.checkValidity(component, event, helper);
        var allValid = (component.find('userdata') || []).reduce(function (validSoFar, inputCmp) {
            inputCmp.showHelpMessageIfInvalid();
            return validSoFar && inputCmp.get('v.validity').valid;
        }, true);
        
        console.log('all valid outside');
        
        var languageSelect = component.find("languageSelect");
        var allValid = allValid && languageSelect.get("v.validity");
        var selectedLanguage = languageSelect.get("v.value");
        
        console.log('selectedLanguage---------->',selectedLanguage);
        var mobileEnabled = component.get('v.mobileNumEnabled');
        var phone = component.find("phone");
        // Even when the phne field is not present in the page, 
        // still the phone value was being accessed which was leading to error. 
        // Now, before getting the phone value, 
        // we are checking if the phone value is present in the page. 
        //SP ALM3022
        var phoneVal;
        if(phone){
            phoneVal = phone.get("v.value");
        }
        //SP Changes end
        console.log('Phone Value', phoneVal);
        // SP ALM3022 changed phoneVal to undefined
        if (mobileEnabled && phoneVal != undefined) {
            
            var phoneValid = phone.get("v.validity").valid;
            console.log("is this phone valid? " + phoneValid);
            
            // Added by DP country code mapping
            
            var countryCode = component.find("phonecode");
            var selectedCC = countryCode.get("v.value");
            console.log('selectedCC## '+ selectedCC);
            
            
            if (selectedCC == '' || selectedCC == null || selectedCC == undefined) {
                selectedCC = component.get("v.portalCountryMap");
                console.log('selectedCC## '+ selectedCC);
            }
        }
        
        if (allValid) {
            //check email and confirm email match
            
            //if (phoneValid) {
            if (component.get('v.user.Email') == component.get('v.confirmEmail')) {
                
                if(component.get('v.isValidPhone')){
                    //update user data
                    var updateUserInfo = component.get('c.updateUserInfo');
                    
                    if (mobileEnabled) {
                        var mobilePhoneRep = component.get('v.mobilePhone');
                        
                        // If mobile num is blank, set mobile country code to null and don't perform stripping of formatting
                        if (mobilePhoneRep == null || mobilePhoneRep == "") {
                            mobilePhoneRem = "";
                            selectedCC = null;
                        }
                        
                        // Remove special characters from phone number before saving to Contact
                        else {
                            var mobilePhoneRem = mobilePhoneRep.replace(/\D/g,'');
                        }
                    }
                    
                    else {
                        var mobilePhoneRem = component.get("v.mobilePhone");
                        var selectedCC = component.get("v.mobileCountryCode");
                    }

                    console.log('***********');
                    console.log(component.get('v.user.Email'));
                    console.log(component.get('v.confirmEmail'))
                    //set method parameters
                    updateUserInfo.setParams({
                        confirmEmail: component.get('v.confirmEmail'),
                        mobilePhone: mobilePhoneRem,
                        user: component.get('v.user'),
                        primaryLocSelect: selectedLanguage,
                        countryCode : selectedCC,
                        role : component.get('v.selectedValue')
                    });
                    
                    updateUserInfo.setCallback(this, function (response) {
                        component.set('v.savingForm', false);
                        console.log('update-userInfo resp---->',response);
                        console.log(response);
                        var state = response.getState();
                        if (state === "SUCCESS") {
                            var results = response.getReturnValue();
                            var url = window.location.href.split('?')[0];
                            //window.location = url + '?newLangMsg=true';
                            //SP Encoding url 03/18/2021
                            url = url + '?newLangMsg=true';
                            window.location = encodeURI(url);
                        }
                        else if (state === "ERROR") {
                            console.log(response.getError());
                            var errors = response.getError();
                            if (errors) {
                                for (var i = 0; i < errors.length; i++) {
                                    if (errors[i] && errors[i].message) {
                                        helper.showError(errors[i].message);
                                    }
                                }
                            }
                            else {
                                console.log("Unknown error");
                            }
                        }
                    });
                    $A.enqueueAction(updateUserInfo);                    
                }else{
                    component.set('v.savingForm', false);
                    // Check for mobile number validity
                    helper.showError($A.get("$Label.c.GC_Mobile_Invalid_Error"));                   
                }               
            }
            else {
                component.set('v.savingForm', false);
                helper.showError($A.get("$Label.c.GP_Email_does_not_match_or_is_invalid"));
            }
            
            /* }
            else {
                helper.showError($A.get("$Label.c.GC_Mobile_Invalid_Error"));
            } */
        }
        else {
            component.set('v.savingForm', false);
            helper.showError($A.get("$Label.c.GP_Required_Information_missing"));
        }
    },
    
    /* MCF UI: princmr - Check if input field has changed, if so then auto format phone number */
    itemsChange: function (component, event) {
        
        var target = event.getSource();
        var inputVal = target.get("v.value");        
        var auraID = target.get("v.id");
        var country = component.get("v.portalCountry");
        console.log('***'+inputVal.length);
        // MCF UI: princmr - if mobile device and phone num is blank, set label to hidden & add placeholder text
        var mq = window.matchMedia( "(max-width: 570px)" );
        if (mq.matches) { 
            // window width is at less than 570px
            
            if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
                target.set("v.variant", "label-hidden");
                var mobilePlaceholder = $A.get("$Label.c.GC_MobilePhone");
                component.set('v.phonePlaceholder', mobilePlaceholder);
            }
            else {
                target.set("v.variant", "");
                component.set('v.phonePlaceholder', "");
            }
        }
        
        // Check if user is typing alphabetic chars in mobile num field
        var regex = /[a-zA-Z]/g;
        var containsAlpha = inputVal.match(regex);
        // If input is phone, format phone number only when length is greater than 4 and length is != 6
        // Has to be done this way or it will not let you backspace/delete all digits from input
        // Verify inputVal does not contain a-z, A-Z
        //if (auraID == "phone" && inputVal.length > 4 && containsAlpha == null) {
        console.log('**auraID*'+auraID+'**len*'+inputVal.length+'**containsAlpha*'+containsAlpha)
        if (auraID == "phone" && inputVal.length > 4 && inputVal.length != 6 && containsAlpha == null) {
            // Get country code
            var cmpTarget = component.get("v.portalCountry");
            
            // Format phone number based on country code
            let phonenum = new libphonenumber.AsYouType(cmpTarget).input(inputVal);
            
            // Set value on input field
            target.set("v.value", phonenum);
        }
        
        // Runs if input field contains alphabetic chars
        else if (auraID == "phone" && (inputVal.length <= 4 && containsAlpha != null)) {
            var errorLabel = $A.get("$Label.c.GC_Mobile_Only_Nums_Error");
            
            var phoneInput = component.find("phone");
            phoneInput.setCustomValidity(errorLabel);
            
            phoneInput.reportValidity();
        }
        
        // Entering mobile number is not required, so set current inputVal even if blank
            else {
                target.set('v.value', inputVal);  
            }
    },
    
    /* MCF UI: princmr -  Get value of country code dropdown */
    updateChoice: function (component, event, helper) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        
        // Strip out country call code from response and send to formatter
        var code = inputVal.slice(0, 2);
        
        component.set('v.portalCountry', code);
        // Clear out input field when new code is selected
        var phoneInput = component.find("phone");
        phoneInput.set("v.value", null);
        
        // Clear out error messages
        phoneInput.setCustomValidity("");
    },
    showInfo: function (component, event, helper) {
        component.set("v.enableInfo", true);
    },
    
    // MCF UI: princmr - Check if phone num entered is valid
    checkValidity: function (component, event, helper) {
        helper.checkValidity(component, event, helper);
    },
    onChangeRole: function (component, event, helper) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        component.set("v.selectedValue", inputVal);
        
    },

    // Open Delete My Account pop-up
    deleteMyAccount: function (component, event, helper) {
        component.set('v.deleteAccount', true);
    },

    goToLink: function(component, event, helper) {
		var page = event.getSource().get("v.name");
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({ "url" : page });
		urlEvent.fire();
	},
    
})