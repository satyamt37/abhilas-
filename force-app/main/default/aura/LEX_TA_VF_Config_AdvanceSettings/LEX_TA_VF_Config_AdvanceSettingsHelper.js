({
	refresh: function(component){
		$A.get('e.force:refreshView').fire();
		component.find('forceRecord').reloadRecord(true);
	},

	postToast: function (component, message, variant, mode){
		component.find('notifLib').showToast({
			"message": message,
			"variant": variant,
			"mode": mode
		});
	},

	showSpinner: function(component, spinner) {
		component.set(spinner,true);
	},

	hideSpinner: function(component, spinner) {
		component.set(spinner,false);
	},

	getRatesList: function (component) {
		var currQuoteSetting = component.get("v.quoteSettingRecord");

		var action = component.get("c.getRatesList");
		action.setParams({
			currQuoteSetting: currQuoteSetting
		});
		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				component.set("v.ratesList", response.getReturnValue());
			}
			else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					for(var i = 0; i < errors.length; i++){
						helper.postToast(component, errors[i].message, "error", "dismissable");
					}
				}
				else {
					//console.log("Unknown error");
				}
			}
		});
		$A.enqueueAction(action);
	}
})