({
    init: function (component, event, helper) {
        helper.getCurrencyOptions(component, event);
        component.set("v.accountFormOptions", [
            {
                label: $A.get("$Label.c.MQA_Select_Existing_Account"),
                value: "existing"
            },
            { label: $A.get("$Label.c.MQA_Create_New_Account"), value: "new" }
        ]);
        
        
        let canUserSeeCurrencyField = component.get(
            "v.quoteInputSettings.Currency.visibleToUser"
        );
        //console.log('v.quoteInputSettings --> ' + JSON.stringify(component.get("v.quoteInputSettings")));
        let canUserSeeCustomerIntentField = component.get(
            "v.quoteInputSettings.CustomerIntent.visibleToUser"
        );
        
        let canUserSelectCurrency =
            component.get("v.userType") != "Internal" &&
            component.get("v.quoteInputSettings.Currency.overrideValue");
        
        canUserSelectCurrency =
            canUserSelectCurrency || component.get("v.userType") == "Internal";
        
        component.set("v.canUserSeeCurrencyField", canUserSeeCurrencyField);
        component.set("v.canUserSeeCustomerIntentField", canUserSeeCustomerIntentField);
        component.set("v.canUserSelectCurrency", canUserSelectCurrency);
        
        //debugger;
        /*component
        .find("commonFunctions")
        .MoveLabelUpIfHasValue(component.find("fieldId"));*/
        
        var fields = component.find("fieldId");
        component.find("commonFunctions").MoveLabelUpIfHasValue(fields);
   
 
        
        
        var template = _GCUtility.getURLParamValue("template");
        if(component.get("v.userType") != "Internal" && (template == "edit" || template == "create"))
            component.set("v.templatePage", true);
        else
            component.set("v.templatePage", false);
        
        
    },
    
    nextSection: function (component, event, helper) {
        try {
            
            if(!component.get("v.templatePage")){
                var isvalid =  helper.validateForm(component, event, helper);
                if (isvalid !== true) {
                    component.find("notifLib").showToast({
                        message: $A.get("$Label.c.GP_Required_Information_missing"),
                        variant: "error",
                        mode: "dismissable"
                    });
                    return;
                }
                var customerComponent = component.find("customer");
                var isValid = customerComponent.validateAccountInputs(
                    component,
                    event,
                    helper
                );
                //checking status
                if (isValid == 'F') {
                    component.find("notifLib").showToast({
                        message: $A.get("$Label.c.MQA_Missing_Customer"),
                        variant: "error",
                        mode: "dismissable"
                    });
                    return false;
                }
                if(isValid == 'E')
                {
                    return false;
                }
            }
            else
            {
                var isvalid =  helper.validateTemplateForm(component, event, helper);
                if (isvalid =='S') {
                    component.find("notifLib").showToast({
                        message: $A.get("$Label.c.GP_Required_Information_missing"),
                        variant: "error",
                        mode: "dismissable"
                    });
                    return;
                }
            }
            var nextSection = component.getEvent("nextSection");
            nextSection.fire();
        } catch (ex) {
            alert(ex.message);
        }
    },
    cancelSection: function (component, event, helper) {
        var cancelSection = component.getEvent("cancelSection");
        cancelSection.fire();
    },
    
    itemChange: function (component, event, helper) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        if (inputVal == null || inputVal == "" || inputVal == "undefined") {
            target.set("v.variant", "label-hidden");
        } else {
            target.set("v.variant", "");
        }
    }
});