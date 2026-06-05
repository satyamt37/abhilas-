({
    init: function(component, event, helper) {
    },

	finalQuote : function(component, event, helper) {
		var action = component.get("c.finalizeQuote");
		action.setParams({
			pricingQuoteId : component.get("v.selectedFQ")
		});

		action.setCallback(this, function(actionResult) {
			component.set('v.IsLoading', false);

			var state = actionResult.getState();
			if (state === "SUCCESS") {
				var results = actionResult.getReturnValue();
				if(results.isSuccess){
					component.find('notifLib').showToast({
						"message": results.message,
						"variant": "success",
						"mode": "dismissable"
					});

					var urlEvent = $A.get("e.force:navigateToURL");
					urlEvent.setParams({
						"url": '/mqa-quotes'
					});
					urlEvent.fire();
				}
				else{
					component.find('notifLib').showToast({
						"message": results.message,
						"variant": "error",
						"mode": "dismissable"
					});
				}
			}
			else {
				var errors = response.getError();
				if (errors) {
					component.find('notifLib').showToast({
						"message": errors[0].message,
						"variant": "error",
						"mode": "dismissable"
					});
				}
			}
		});

		// Set up the callback
		component.set('v.IsLoading', true);
		//hiding the confirmation modal
		component.set('v.showModal', false);
		$A.enqueueAction(action);
	}
})