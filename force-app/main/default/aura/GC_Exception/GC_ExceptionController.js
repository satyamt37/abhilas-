({
	//Function to get support number
    init : function(component, event, helper) {
		var pageReference = {
			type: 'standard__component',
			attributes: {
				componentName: 'c__GC_ContactUs',
			},
			state: {
				"c__purpose": component.get("v.purpose"),
			}
		};
		component.set("v.pageReference", pageReference);

		helper.getTelephoneNumber(component, event, helper);
		helper.getIsInternalUser(component);
	},
    scriptsLoaded: function(component, event, helper) {
        var message = _GCUtility.getURLParamValue('errMsg');
        if (message != null) {
        	component.set('v.customMessage',message);
		}
        var purpose = _GCUtility.getURLParamValue('purpose');
        if (purpose != null) {
            component.set('v.purpose',purpose);
        }
		var csMessage = _GCUtility.getURLParamValue('csMsg');
		if (csMessage != null) {
			component.set('v.csMessage',csMessage);
		}
    },

    //Function to send user to Contact Us
    navigateToContactUs : function(component, event, helper) {
  		helper.navigateToContactUs(component);
 	},

    //Function to send user back
    navigateToReferrer : function(component, event, helper) {
  		helper.navigateToReferrer(component);
 	},
})