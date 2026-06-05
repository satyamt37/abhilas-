({
	showPrivacy : function(component, event, helper) {
		var privacyLinkSection = component.find("privacyLinkSection");
		var privacyDetailSection = component.find("privacyDetailSection");

		$A.util.toggleClass(privacyDetailSection, "hidden");
		$A.util.toggleClass(privacyLinkSection, "hidden");			
		
	},
	redirectToLoginPage : function(component, event, helper) {
		$A.get("e.force:navigateToURL").setParams({ 
       "url": "/gc-login" 
    	}).fire();
	},
	redirectTologinCustomerNew: function(component, event, helper) {
		var clocaleCookie = _GCUtility.getCookie('localeCookie');

		var action = component.get('c.getLoginCustomerNewURL');
		action.setParams({ localeCookie : clocaleCookie });

		action.setCallback(this, function(response) {       
            var state = response.getState();
            if (state === "SUCCESS") {
            	var url = response.getReturnValue();
                if(url != null){
                	$A.get("e.force:navigateToURL").setParams({ "url": url}).fire();
                }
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