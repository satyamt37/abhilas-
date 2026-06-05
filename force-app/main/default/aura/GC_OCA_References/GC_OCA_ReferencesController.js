({
    saveAndExit : function(component, event, helper) {
		var saveAndExit = component.getEvent("saveAndExit");
		saveAndExit.fire();
	},
	nextSection : function(component, event, helper) {
		var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
          inputCmp.showHelpMessageIfInvalid();
          return validSoFar && inputCmp.get('v.validity').valid;
        }, true);
    
        if (allValid) {
            var nextSection = component.getEvent("nextSection");
			nextSection.fire();
        } else {
          	var resultsToast = $A.get("e.force:showToast");
            resultsToast.setParams({
                "type": "error",
                "mode": "sticky",
                "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                "message": $A.get("$Label.c.GC_OCA_Invalid_Form_Error_Message")
            }); 
            resultsToast.fire();
            // Close the action panel
            var dismissActionPanel = $A.get("e.force:closeQuickAction");
            dismissActionPanel.fire();
        }
	}
})