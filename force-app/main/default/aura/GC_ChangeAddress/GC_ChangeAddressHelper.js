/**
 * @author  dbacher, salesforce.com
 * @date    8/24/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 8/24/18     dbacher
 */
({
    allValid: function(component){
        var isValid = (component.find('newAddress') || []).reduce(function (validSoFar, inputCmp) {
            inputCmp.showHelpMessageIfInvalid();
            return validSoFar && inputCmp.get('v.validity').valid;
        }, true);
        
        var isValidEmail = this.checkEmailAddresses(component);
        
        return isValid && isValidEmail;
    },
    
    checkEmailAddresses: function(component){
        var emailField = component.get("v.emailAddr");
        var emailConfirmField = component.get("v.emailAddrConfirm");
        
        if(emailField != emailConfirmField){
            this.postErrorToast(component, $A.get("$Label.c.GP_Email_does_not_match_or_is_invalid"));
            return false;
        }
        return true;
    },
    
    postSuccessToast: function (component, message){
        component.find('notifLib').showToast({
            "message": message,
            "variant": "success",
            "mode": "dismissable"
        });
    },
    
    postErrorToast: function (component, message){
        component.find('notifLib').showToast({
            "message": message,
            "variant": "error",
            "mode": "dismissable"
        });
    },
    
    generateTableColumns: function(component){
        var dataWrapper = component.get('v.dataWrapper');
        var country = dataWrapper.country;
        var dueDateField = country == 'US' ? 'Next_Due_Date__c' : 'Oldest_Reportable_Open_Billable_Date__c';
        
        component.set("v.contractColumns", [
            {label: $A.get("$Label.c.GP_Contract"), fieldName: 'Name', type: 'text', sortable: true},
            {label: $A.get("$Label.c.GP_Assets"), fieldName: 'Active_Assets__c', type: 'number', sortable: true},
            {label: $A.get("$Label.c.GP_Next_Invoice_Date"), fieldName: dueDateField, type: 'date', sortable: true},
            {label: $A.get("$Label.c.GP_Commencement_Date"), fieldName: 'Commencement_Date__c', type: 'date', sortable: true},
            {label: $A.get("$Label.c.GP_Term_in_Months"), fieldName: 'Term__c', type: 'number', sortable: true}
        ]);
        
        component.set("v.accountColumns", [
            {label: $A.get("$Label.c.GC_CA_Account_Number"), fieldName: 'accNumber', type: 'text', sortable: true},
            {label: $A.get("$Label.c.GC_CA_Name"), fieldName: 'name', type: 'text', sortable: true},
            {label: $A.get("$Label.c.GC_CA_Account_Balance"), fieldName: 'outAmt', type: 'currency', sortable: true},
            {label: $A.get("$Label.c.GC_CA_CreditLimit"), fieldName: 'creditLimit', type: 'currency', sortable: true},
            {label: $A.get("$Label.c.GC_CA_Payment_Due_Date"), fieldName: 'paymentDate', type: 'date', sortable: true}
        ]);
    },
    handleActiveContactsAndAccounts: function(component, value){
        if(value.indexOf($A.get("$Label.c.GP_Business")) > -1 || value.indexOf($A.get("$Label.c.GP_Billing")) > -1 || value.indexOf($A.get("$Label.c.GP_EquipLocation")) > -1){
            component.set("v.showActiveContracts", true);
        }else{
            component.set("v.showActiveContracts", false);
        }
        if(value.indexOf($A.get("$Label.c.GP_CAT_CARD_BILLING")) > -1 || value.indexOf($A.get("$Label.c.GP_CAT_CARD_BUSINESS")) > -1){
            component.set("v.showActiveAccounts", true);
        }else{
            component.set("v.showActiveAccounts", false);
        }
    },
    
    createCaseForContracts : function(component, event, helper, address){
        var allContracts = component.get("v.allContracts");
        var activeContracts = allContracts ? component.get("v.dataWrapper").activeContracts : component.get("v.selectedActiveContract");
        var inactiveContracts = allContracts ? component.get("v.dataWrapper").inactiveContracts : component.get("v.selectedInActiveContract");
        //var allAccounts = allAccounts ? component.get("v.dataWrapper").activeAccounts : 
        if(activeContracts.length > 0 || inactiveContracts.length > 0 ){
            var action = component.get("c.changeAddress");
            action.setParams({
                allContracts: allContracts,
                addressJson: JSON.stringify(address),
                activeContracts: activeContracts,
                inactiveContracts: inactiveContracts
            });
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    if(!component.get("v.reloadOnSuccess")){
                        component.set("v.reloadOnSuccess", true);
                        helper.postSuccessToast(component, $A.get("$Label.c.GP_Your_Address_change"));
                        window.location.reload();
                    }  
                }
                else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        for(var i = 0; i < errors.length; i++){
                            if (errors[i] && errors[i].message) {
                                helper.postErrorToast(component, errors[i].message);
                            }
                        }
                    }
                    else {
                    }
                }
            });
            $A.enqueueAction(action);
        } /*else{
            helper.postErrorToast(component, 'There are no contracts available.');
        }       */
    },
    
    createCaseForAccount : function(component, event, helper, address){
        var allAccounts = component.get("v.allAccounts");
        var selectedAccount = allAccounts ? component.get("v.dataWrapper").statmentAccountWrapper : component.get("v.selectedAccounts");
        
        var action = component.get("c.changeAddressAccount");
        
        action.setParams({
            addressJson: JSON.stringify(address),
            selectedAccount: JSON.stringify(selectedAccount),
            accountName: selectedAccount[0].name
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                if(!component.get("v.reloadOnSuccess")){
                    component.set("v.reloadOnSuccess", true);
                    helper.postSuccessToast(component, $A.get("$Label.c.GP_Your_Address_change"));
                    window.location.reload();
                }                
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    for(var i = 0; i < errors.length; i++){
                        if (errors[i] && errors[i].message) {
                            helper.postErrorToast(component, errors[i].message);
                        }
                    }
                }
                else {
                }
            }
        });
        $A.enqueueAction(action);
    }
})