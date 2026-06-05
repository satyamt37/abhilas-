({
    init: function (component, event, helper) {  

    },
	saveAndExit : function(component, event, helper) {
		var saveAndExit = component.getEvent("saveAndExit");
		saveAndExit.fire();
	},
	nextSection : function(component, event, helper) {
		var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
            inputCmp.showHelpMessageIfInvalid();
            return validSoFar && inputCmp.get('v.validity').valid;
        }, true);

		var ownerForms = [];
		ownerForms.push(component.find('ownerForm'));
		var ownersValid = ownerForms.reduce(function(validSoFar, inputCmp) {
			return validSoFar && inputCmp.runValidation();
		}, true);
    
        if (allValid && ownersValid) {
            var nextSection = component.getEvent("nextSection");
            nextSection.fire();
        } else {
            alert($A.get("$Label.c.GC_OCA_Invalid_Form_Error_Message"));
        }
	}
})