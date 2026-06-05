({
    doInit: function(component, event, helper) {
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
                
                helper.itemsChange(component.find("countryField"));
                helper.itemsChange(component.find("addressField"));
                helper.itemsChange(component.find("cityField"));
                helper.itemsChange(component.find("stateField"));
                helper.itemsChange(component.find("zipField"));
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

        /* MCF UI: princmr - Check if input field has changed, if so then remove label */
		 itemsChange: function (component, event) {
            //console.log('In itemsChange');
			var target = event.getSource();
			var inputVal = target.get("v.value");
			var auraID = target.get("v.id");
			
			// princmr - labels are never shown for search fields so no need to run through logic to show/hide labels
			if (auraID != "enter-search") {
					if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
							target.set("v.variant", "label-hidden");
					}
					else {
							target.set("v.variant", "");
				}
			}
			else {
					 return;
			}
}
})