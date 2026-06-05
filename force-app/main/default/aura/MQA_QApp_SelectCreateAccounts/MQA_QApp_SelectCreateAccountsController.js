({
    doInit: function(component, event, helper) {
        component.set('v.accountFormOptions', [
            {label: $A.get('$Label.c.MQA_Select_Existing_Account'), value: 'existing'},
            {label: $A.get('$Label.c.MQA_Create_New_Account'), value: 'new'}
        ]);

        component.set('v.accountTableColumns', [
            {
                label:      $A.get('$Label.c.Name'),
                fieldName:  'Name',
                type:       'text'
            },
            {
                label:      $A.get('$Label.c.Address'),
                fieldName:  'address',
                type:       'text'
            }
        ]);

        if(component.get('v.existingAccountId')){
            component.set('v.hasAccount', true);
        }

        component.set('v.newAccount', {
            Business_Type__c: 'Business'
        });

        var today = new Date();
        component.set('v.todaysDate', today.toISOString().split('T')[0]);

        var action = component.get('c.getUserInfo');
        action.setParams({
            existingAccountId: component.get('v.existingAccountId')
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var results = response.getReturnValue();
                //console.log(results);

                results.recentAccounts = helper.concatAddressFields(results.recentAccounts);

                component.set('v.isDealer', results.isDealer);
                component.set('v.templateDetails', {
                    startDate: results.startDate,
                    expirationDate: results.expDate
                });
                component.set('v.recentAccounts', results.recentAccounts);
                component.set('v.existingAccount', results.existingAccount);

                var newAccount = component.get('v.newAccount');
                if(results.dealerAccount != null){
                    newAccount.Dealer_Account__c = results.dealerAccount.Id;
                    component.set('v.dealerAccountName', results.dealerAccount.Name);
                }
                component.set('v.newAccount', newAccount);
            } else {
                component.find('notifLib').showToast({
                    "message": response.getError().reduce((accumulator, currentValue) => accumulator + currentValue.message),
                    "variant": "error",
                    "mode": "dismissable"
                });
            }
        });

        $A.enqueueAction(action);
    },

    detectSearchBegin: function(component, event, helper){
        var isEnterKey = (event.keyCode === 13);
        if(isEnterKey){
            var searchTerm = component.find('existingSearch').get('v.value');
            if(searchTerm.length < 2){
                helper.showErrorToast(component, $A.get('$Label.c.MQA_QApp_Search_Minimum_Message'));
            } else {
                component.set('v.searchIsUnderway', true);
                var action = component.get('c.performAccountSearch');
                action.setParams({
                   searchTerm: searchTerm
                });
                action.setCallback(this, function (response) {
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        var results = response.getReturnValue();
                        results = helper.concatAddressFields(results);
                        component.set('v.searchAccounts', results);
                    } else {
                        component.find('notifLib').showToast({
                            "message": response.getError().reduce((accumulator, currentValue) => accumulator + currentValue.message),
                            "variant": "error",
                            "mode": "dismissable"
                        });
                    }
                    component.set('v.searchIsUnderway', false);
                });

                $A.enqueueAction(action);
            }
        }
    },

    detectSearchClear: function(component, event, helper){
        var searchTerm = component.find('existingSearch').get('v.value');
        if(searchTerm.length === 0){
            component.set('v.searchAccounts', null);
        }
    },

    accountRowSelected: function(component, event, helper){
        var selectedRows = event.getParam('selectedRows');
        var tableIdentifier = event.getParam('tableIdentifier');
        //console.log(selectedRows);
        //console.log(tableIdentifier);

        component.set('v.existingAccount', selectedRows[0]);
        if(tableIdentifier == 'searchAccountTable'){
            component.find('recentAccountTable').set('v.selectedRows', null);
        } else {
            component.find('searchAccountTable').set('v.selectedRows', null);
        }
    },

    nextSection: function(component, event, helper) {
        helper.handleNext(component, event, helper);
    },

    cancelSection : function(component, event, helper) {
        var cancelSection = component.getEvent("cancelSection");
        cancelSection.fire();
    },

    showTemplateModal: function(component, event, helper){
        component.set('v.showTemplateModal', true);
    },

    saveTemplateConfirmed: function(component, event, helper){
        var templateDetails = component.get('v.templateDetails');

        if(templateDetails.name == null) {
            component.find('templateNameInput').showHelpMessageIfInvalid();
        } else {
            helper.saveTemplate(component, event, helper);
        }
    },

    saveTemplateCanceled: function(component, event, helper){
        component.set('v.showTemplateModal', false);
    },
})