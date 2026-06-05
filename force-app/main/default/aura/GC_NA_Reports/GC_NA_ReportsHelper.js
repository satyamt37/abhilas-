({
	getDealerRegions : function(component) {
		var action = component.get("c.getDealerRegions");
		action.setCallback(this, function(actionResult) {
			var results = actionResult.getReturnValue();
			component.set("v.fdregion", results);
		});
		$A.enqueueAction(action);
	},
	isDealerUser : function(component) {
		var action = component.get("c.isDealerUser");
		action.setCallback(this, function(actionResult) {
			var results = actionResult.getReturnValue();
			component.set("v.isDealerUser", results);
		});
		$A.enqueueAction(action);
	}
})