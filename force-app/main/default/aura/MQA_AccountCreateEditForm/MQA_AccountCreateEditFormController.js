({
    doInit: function(component, event, helper) {
        component.set('v.accountTypeOptions', [
            {label: $A.get('$Label.c.MQA_QApp_Business'), value: 'Business'},
            {label: $A.get('$Label.c.MQA_QApp_Individual'), value: 'Individual'}
        ]);

        var accId = component.get('v.accountId');
        var action = component.get('c.getAccountInfo');
        action.setParams({
            accId: accId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();            
            if (state === "SUCCESS") {
                var results = response.getReturnValue();                  
                component.set('v.countryOptions', results.countries);
                component.set('v.stateOptions', results.countries[0].states);

                results.acc.BillingCountry = results.countries[0].value;

                component.set('v.acc', results.acc);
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

})