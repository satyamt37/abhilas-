({
	showError: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Error",
            "mode": "sticky",
            "title": $A.get("$Label.c.GP_Update_Personal_Information"),
            "message": message
        });
        resultsToast.fire();    
    },
    showSuccess: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Success",
            "mode": "dismissible",
            "title": $A.get("$Label.c.GP_Update_Personal_Information"),
            "duration": "5000",
            "message": message
        });
        resultsToast.fire();    
    },

    getSecuritySettingsURL: function(component, event, helper) {
        var action = component.get("c.getSecuritySettingsURL");
        action.setCallback(this, function(data) {
         var response = data.getReturnValue();
            // Set fields that are enabled by country
            if (response != null) {
                component.set("v.securityLink", response);
            }
          });
       $A.enqueueAction(action);
     },
    getCountrySettings : function(component, event, helper) {
        var action = component.get("c.getInitializationData");
        action.setCallback(this, function(data) {
         var response = data.getReturnValue();
         console.log(response);
            
            // Set fields that are enabled by country
            if (response != null) {
                component.set("v.mobileNumEnabled", response.countrySetting.Enable_Mobile_Number__c);
                component.set("v.isRoleFieldEnable", response.countrySetting.GC_Enable_Role_Field_On_User_Settings__c);// added for company role field Enable for user story 9148 by amol amit on 29 oct 2021
            }
            if(component.get("v.isRoleFieldEnable") == true){
                helper.getRoleDependentPicklistValue(component, event, helper); 
            }

          });
       $A.enqueueAction(action);
     },
    phoneLengthCheck : function(component,phoneCountryCheck){
        console.log('*phoneCountryCheck**'+phoneCountryCheck);
        if(phoneCountryCheck == 'US'){
            component.set('v.phoneMaxLen',14);
        }else{
            component.set('v.phoneMaxLen',25);
        }
    },
    checkValidity: function (component, event, helper) {
        component.set("v.enableInfo", false);
        var portalCountry = component.get("v.portalCountry");
        console.log('get country ' + portalCountry);
        //SP ALM3022
        var phoneInput = component.find("phone");
        if(phoneInput){ 
                        
        	var value = phoneInput.get("v.value");
             // SP 04/01/2021 ALM3022
            if(value != null && value != undefined &&  value != '') {
            //SP ALm3022 Changes end
            let isValidPhone = new libphonenumber.parsePhoneNumberFromString(value, portalCountry);
            console.log("isValidPhone " , isValidPhone);
            if(isValidPhone.country){
                // MCF UI: princmr - use the method below to check type of phone entered for use with libphonenumberjsmax
                let phoneNumType = isValidPhone.getType();
                
                let phoneNum = isValidPhone.isValid();
                console.log("isValidPhone phoneNum" , phoneNum);
                var regex = /[a-zA-Z]/g;
                var containsAlpha = value.match(regex);
                console.log('phone num ' + phoneNum);
                console.log('phoneNumType ' + phoneNumType);
                console.log('phoneNumType Valid## ' + (phoneNumType != "FIXED_LINE_OR_MOBILE" && phoneNumType != "MOBILE" && phoneNumType != "PAGER"));
                // Added by DP for validating type.
                if (!phoneNum || (phoneNumType != "FIXED_LINE_OR_MOBILE" && phoneNumType != "MOBILE" && phoneNumType != "PAGER") || containsAlpha != null) {
                    console.log('phone inLoop##### ' + phoneNumType);
                    var errorLabel = $A.get("$Label.c.GC_Mobile_Invalid_Error");
                    phoneInput.setCustomValidity(errorLabel);
                    component.set("v.isValidPhone", false);
                }
                else{
                    component.set("v.errors", null);
                    phoneInput.setCustomValidity("");
                    component.set("v.isValidPhone", true);
                }
            }else{
                var errorLabel = $A.get("$Label.c.GC_Mobile_Invalid_Error");
                phoneInput.setCustomValidity(errorLabel);
                component.set("v.isValidPhone", false);
            }
            phoneInput.reportValidity();
        }
        }
        else{
            // because the code will flow to else only when phone input is undefined.
            //SP ALM3022
            //phoneInput.setCustomValidity('');
            component.set("v.isValidPhone", true);
            //phoneInput.reportValidity();
            //SP ALM3022 Changes end.
        }
    },
     //Start added to get Dependent Picklist Value  By Amol Oct 20 US 9148
    getRoleDependentPicklistValue : function(component, event, helper) {
        var action = component.get("c.getDependentPicklistValues");
        action.setCallback(this, function(data) {
            var response = data.getReturnValue();
            console.log('response.Customer:',response.Customer);
            if (response != null) {
                component.set("v.options", response.Customer);
            }
            
        });
        $A.enqueueAction(action);
    },
    //End added to get Dependent Picklist Value  By Amol Oct 20 US 9148
})