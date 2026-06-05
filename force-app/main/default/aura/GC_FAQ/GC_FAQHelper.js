({

    getShowCatCard : function(component) {
		var action = component.get("c.getShowCatCard");
        action.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            component.set("v.showCatCard", results);
        });
        $A.enqueueAction(action);
	},
})