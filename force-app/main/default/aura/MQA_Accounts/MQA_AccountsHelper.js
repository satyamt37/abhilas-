({
	getDataContent: function(component, event, helper, option) {
		var action = component.get("c.getAccounts");
		action.setParams({
			requestType : option
		});

		// Set up the callback
		component.set('v.IsLoading', true);
		action.setCallback(this, function(actionResult) {
			component.set('v.IsLoading', false);

			var state = actionResult.getState();
			if (state === "SUCCESS") {
				var results = actionResult.getReturnValue();
				var accounts = results.accounts;
				component.set("v.tableData", accounts);
				component.set("v.unfilteredItems", accounts);

			} else {
				component.set("v.tableData", []);
				component.set("v.unfilteredItems", []);
				helper.showExceptionToast(component);
			}
		});
		$A.enqueueAction(action);
        
        //console.log("table data: " + component.get("v.tableData"));
	},

	showExceptionToast: function(component) {
		component.find('notifLib').showToast({
			"message": $A.get("$Label.c.Error_occured_processing_request"),
			"variant": "error",
			"mode": "dismissable"
		});
	},

	navigate : function(component, event, row){
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({
			"url": '/account/' + row.id
		});
		urlEvent.fire();
	},
})