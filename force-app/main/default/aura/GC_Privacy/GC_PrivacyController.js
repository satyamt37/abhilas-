({
	scriptsLoaded : function(component, event, helper) {
		var clocaleCookie = _GCUtility.getCookie('localeCookie');

		var action = component.get('c.getCountry');
		action.setParams({ localeCookie : clocaleCookie });

		action.setCallback(this, function(response) {       
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set('v.country', response.getReturnValue());
             }
             else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action); 
	}
})