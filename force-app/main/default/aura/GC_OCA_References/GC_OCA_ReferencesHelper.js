({
    saveAndExit : function(component, event, helper) {
		var saveAndExit = component.getEvent("saveAndExit");
		saveAndExit.fire();
	},
	nextSection : function(component, event, helper) {
		var nextSection = component.getEvent("nextSection");
		nextSection.fire();
	}
})