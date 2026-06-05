({
	showError: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Error",
            "mode": "sticky",
            "title": $A.get("$Label.c.PC_ToastMsgTitle"),
            "message": message
        });
        resultsToast.fire();
    },
    showSuccess: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Success",
            "mode": "dismissible",
            "title": $A.get("$Label.c.PC_ToastMsgTitle"),
            "duration": "5000",
            "message": message
        });
        resultsToast.fire();    
    },
    
    refresh: function(component){
		$A.get('e.force:refreshView').fire();
		component.find('forceRecord').reloadRecord(true);
	},
    
    getAccountTypes: function(component){
        console.log('getAccountTypes');
        var action = component.get("c.getAccountTypes");
        action.setParams({});
        action.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            console.log('hasCatCard ' + results.hasCatCard);
            console.log('hasContract ' + results.hasContract);
            component.set("v.hasCatCard", results.hasCatCard);
            component.set("v.hasContract", results.hasContract);
        });
        $A.enqueueAction(action);
    },
    //S added to get Dependent Picklist Value  By Amol Oct 20 US 9590
    getRoleDependentPicklistValue : function(component, event, helper) {
        var action = component.get("c.getDependentPicklistValues");
        action.setCallback(this, function(data) {
            var response = data.getReturnValue();
            console.log('**response***'+response);
            console.log('**response String***'+JSON.stringify(response));
            console.log('response.Customer:',response.Customer);
            if (response != null) {
                component.set("v.options", response.Customer);
            }
            
        });
        $A.enqueueAction(action);
    },
    //End added to get Dependent Picklist Value  By Amol Oct 20 US 9590
    
   // START addded by Amit Amol for mobile field validation 26 OCT 2021
     checkValidity: function (component, event, helper) { 
        var portalCountry = component.get("v.portalCountry");
        //console.log('get country ' + portalCountry);
        //SP ALM3022
        var phoneInput = component.find("contactPhone");
         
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
                //console.log('phone num ' + phoneNum);
                //console.log('phoneNumType ' + phoneNumType);
                //console.log('phoneNumType Valid## ' + (phoneNumType != "FIXED_LINE_OR_MOBILE" && phoneNumType != "MOBILE" && phoneNumType != "PAGER"));
                // Added by DP for validating type.
                if (!phoneNum || (phoneNumType != "FIXED_LINE_OR_MOBILE" && phoneNumType != "MOBILE" && phoneNumType != "PAGER") || containsAlpha != null) {
                   // console.log('phone inLoop##### ' + phoneNumType);
                    var errorLabel = $A.get("$Label.c.GC_Mobile_Invalid_Error");
                    phoneInput.setCustomValidity(errorLabel);
                    component.set("v.isValidMobileNumber", true);
                }
                else{
                    //component.set("v.errors", null);
                    phoneInput.setCustomValidity("");
                    component.set("v.isValidMobileNumber", false);
                }
            }else{
                var errorLabel = $A.get("$Label.c.GC_Mobile_Invalid_Error");
                phoneInput.setCustomValidity(errorLabel);
                component.set("v.isValidMobileNumber", true);
            }
            phoneInput.reportValidity();
        }
            else{
                 component.set("v.isValidMobileNumber", true);
            }
        }
        else{
            // because t he code will flow to else only when phone input is undefined.
            //SP ALM3022
            //phoneInput.setCustomValidity('');
            component.set("v.isValidMobileNumber", true);
            //phoneInput.reportValidity();
            //SP ALM3022 Changes end.
        }
    }
    // END addded by Amit Amol for mobile field validation 26 OCT 2021
})