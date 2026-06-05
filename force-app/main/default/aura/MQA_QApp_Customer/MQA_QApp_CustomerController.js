({
    /* ==================== start your code here ==================== */
    
    init: function (component, event, helper) {
        //debugger;
        var quoteInputs = component.get("v.quoteInputSettings");
        //US11254 SP
        if (quoteInputs["Regulated_NonRegulated"]) {
            component.set("v.showRegulated",true);
            component.set("v.RegulatedNonRegulatedOptions", quoteInputs["Regulated_NonRegulated"].choices);
        }
        
        component.set("v.accountFormOptions", [
            {
                label: $A.get("$Label.c.MQA_Select_Existing_Account"),
                value: "existing"
            },
            { label: $A.get("$Label.c.MQA_Create_New_Account"), value: "new" }
        ]);
        
        if (
            component.get("v.quoteWrapper.account") === undefined ||
            component.get("v.quoteWrapper.account.Name") === ""
        ) {
            helper.doInitialisation(component, event, helper);
            
            var accname = component.get("v.quoteWrapper.accName");         
            component.set("v.quoteWrapper.account.Name", accname);
            
            var siren = component.get("v.quoteWrapper.siren");         
            component.set("v.quoteWrapper.account.Federation_Id__c", siren);
            
            var accBillingAddress = component.get("v.quoteWrapper.accBillingAddress");         
            component.set("v.quoteWrapper.account.BillingAddress", accBillingAddress);
            
            var accountId = component.get("v.quoteWrapper.accountId");         
            component.set("v.quoteWrapper.account.Id", accountId);
            
            
            if ($A.get("$SObjectType.CurrentUser.Email").includes("dinesh")) {
                helper.setDefaultValues(component, event, helper);
            }
        } else {
            helper.fillupValues(component, event, helper);
        }
        //debugger;
        component
        .find("commonFunctions")
        .MoveLabelUpIfHasValue(component.find("fieldId"));
    },
    
    onAccountTypeChange: function (component, event, helper) {
        var accountType = component.get("v.quoteWrapper.selectedAccountForm");
        
        let wrapper = component.get("v.quoteWrapper");
        wrapper.account = helper.createAccount(component, event, helper);
        wrapper.contactName = "";
        component.set("v.quoteWrapper", wrapper);
        
        let control = helper.getControlByName(component, "contactName");
        if (control) control.set("v.variant", "label-hidden");
    },
    
    validateAccountInputs: function (component, event, helper) {
        var emailID = component.get("v.quoteWrapper.contactEmail");
        //var mailformat = /^\w+([\.-]?\w+)*@\w+([\.-]?\w+)*(\.\w{2,3})+$/; 
        //Fix on regex for CodeQL security Issue scan 
        var mailformat = /^\w+([\.-]?\w)*@\w+([\.-]?\w)*(\.\w{2,3})+$/;
        let result = mailformat.test(emailID);
        var isValidEmail = false;
        if(emailID !="" && emailID !=null && result)
        {
            isValidEmail = true;
        }
        //Adding validations for the customer information.
        var accountType = component.get("v.quoteWrapper.selectedAccountForm");
        var account = component.get("v.quoteWrapper.account");
        
        if(accountType !== "new")
        {
            if(account.Name === undefined || (typeof account.Name === "string" && account.Name.trim() === ""))
            {
                return 'F';
            }
        }
        else if(accountType === "new")
        {
            if((account.Name === undefined || (typeof account.Name === "string" && account.Name.trim() === "")) )
            {
                return 'F';
            }
            if(!isValidEmail)
            {
                component.find("notifLib").showToast({
                    message: $A.get("$Label.c.MQA_ContactEmail_Error"),
                    variant: "error",
                    mode: "dismissable"
                });
                return 'E';
            }
        }
        
        return 'S';
    },
    
    searchAccount: function (component, event, helper) {
        if (!helper.isSearchTextValid(component, event, helper)) {
            helper.showErrorToast(
                component,
                $A.get("$Label.c.GP_Error"),
                $A.get("$Label.c.MQA_QApp_Search_Minimum_Message")
            );
            return;
        }
        var searchText = component.get("v.searchValue");
        helper.showAccountPopup(component, searchText);
    },
    
    addcustomerToList: function (component, event, helper) {
        helper.addcustomer(component, event, helper);
    },
    
    itemsChangeEvent: function (component, event) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        if (inputVal == null || inputVal == "" || inputVal == "undefined") {
            target.set("v.variant", "label-hidden");
        } else {
            target.set("v.variant", "");
        }
    },
    keyCheck: function (component, event) {
        if (event.code === "Enter") {
            //this.searchAccount();
            component.find("searchButton").elements[0].click();
        }
    },
    handleRegulatedChange: function (cmp, event) {
        var changeValue = event.getParam("value");
        cmp.set("v.regulatedValue", changeValue);
        var compEvent = cmp.getEvent("regulatedValueChange"); //US13879 SP
        compEvent.setParams({
            "message" : cmp.get("v.regulatedValue") 
        });
        compEvent.fire();
    }
    
    /* ==================== end your code here ==================== */
});