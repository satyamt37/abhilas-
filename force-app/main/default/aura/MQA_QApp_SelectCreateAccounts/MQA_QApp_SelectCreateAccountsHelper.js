({
    handleNext: function(component, event, helper){
        var isNew = (component.get('v.selectedAccountForm') == 'new');
        if(isNew == true) {
            alert("isNew true");
            var newAccount = component.get('v.newAccount');
            var isComplete = (
                helper.validate(newAccount.Name) &&
                helper.validate(newAccount.FirstName) &&
                helper.validate(newAccount.LastName) &&
                helper.validate(newAccount.BillingCountry) &&
                helper.validate(newAccount.BillingStreet) &&
                helper.validate(newAccount.BillingCity) &&
                helper.validate(newAccount.BillingState) &&
                helper.validate(newAccount.BillingPostalCode)
            );
            if(isComplete){
                alert("isComplete");
                newAccount.Customer_Contact_Name__c = newAccount.FirstName + ' ' + newAccount.LastName;

                var action = component.get('c.insertAccount');
                action.setParams({
                   acc: newAccount
                });
                action.setCallback(this, function (response) {
                    alert("setCallback");
                    component.set('v.savingForm', false);
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        alert("getState SUCCESS");
                        var results = response.getReturnValue();
                        //console.log(results);
                        component.set('v.existingAccountId', results);
                        helper.sendAccountIdToParent(component, event, helper);
                    }
                    else {
                        alert("showErrorToast");
                        helper.showErrorToast(component, response.getError().reduce((accumulator, currentValue) => accumulator + currentValue.message));
                    }
                });
                component.set('v.savingForm', true);
                alert("savingForm and enqueueAction");
                $A.enqueueAction(action);
            }
            else {
                helper.showErrorToast(component, $A.get('$Label.c.Please_enter_in_all_fields'));
            }
        }
        else {
            if(component.get('v.existingAccount') == null){
                helper.showErrorToast(component, $A.get('$Label.c.MQA_QApp_Please_Select_Account'));
            }
            else {
                alert("bottom else");
                helper.sendAccountIdToParent(component, event, helper);
            }
        }
    },

    validate: function(value){
        return value != null && value != '';
    },

    concatAddressFields: function(accounts){
        accounts.forEach(function(acc){
            if(acc.BillingAddress != null){
                acc.address =
                    acc.BillingAddress.street + ', ' +
                    acc.BillingAddress.city + ', ' +
                    acc.BillingAddress.state;
            }
        });
        return accounts;
    },

    sendAccountIdToParent: function(component, event, helper){
        var accountId = component.get('v.existingAccountId');
        if(accountId == undefined || accountId == null){
            accountId = component.get('v.existingAccount').Id;
        }
        var getAccountId = component.getEvent('getAccountId');
        getAccountId.setParams({
            accountId: accountId
        });
        getAccountId.fire();
    },

    saveTemplate: function(component, event, helper){
        var templateDetails = component.get('v.templateDetails');
        var saveToTemplate = component.getEvent('saveToTemplate');
        saveToTemplate.setParams({
            templateDetails: templateDetails
        });
        saveToTemplate.fire();
    },

    showErrorToast: function(component, message){
        component.find('notifLib').showToast({
            "message": message,
            "variant": "error",
            "mode": "dismissable"
        });
    },
})