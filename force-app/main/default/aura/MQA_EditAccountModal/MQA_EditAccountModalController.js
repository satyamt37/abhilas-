({
    init: function(component, event, helper) {
    },

    updateAccount: function(component, event, helper){
        var newAccount = component.get('v.accountRecord');
        var isComplete = (
            helper.validate(newAccount.Name) &&
            helper.validate(newAccount.BillingCountry) &&
            helper.validate(newAccount.BillingStreet) &&
            helper.validate(newAccount.BillingCity) &&
            helper.validate(newAccount.BillingState) &&
            helper.validate(newAccount.BillingPostalCode)
        );
        if(isComplete){
            newAccount.Customer_Contact_Name__c = newAccount.FirstName + ' ' + newAccount.LastName;

            var action = component.get('c.updateAccountRecord');
            action.setParams({
                acc: newAccount
            });
            action.setCallback(this, function (response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    component.set('v.showModal', false);
                }
            });
            $A.enqueueAction(action);
        } else {
            helper.showErrorToast(component, $A.get('$Label.c.Please_enter_in_all_fields'));
        }
    },
    validate: function(value){
        return value != null && value != '';
    },

})