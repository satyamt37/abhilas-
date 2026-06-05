({
	nextSection : function(component, event, helper) {
        var nextSection = component.getEvent("nextSection");
		nextSection.fire();
	}
})