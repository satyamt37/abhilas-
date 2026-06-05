({
	init: function (component, event, helper) {
		var actionDealerLink = component.get('c.getDealerLocatorLink');
		actionDealerLink.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				component.set('v.dealerLocatorURL', response.getReturnValue());
			}
			else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					if (errors[0] && errors[0].message) {
						//console.log("Error message: " + errors[0].message);
					}
				} else {
					//console.log("Unknown error");
				}
			}
		});
		$A.enqueueAction(actionDealerLink);
	},

	goToHome: function (component, event, helper) {
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({"url": '/'});
		urlEvent.fire();
	},

	goToOCA: function (component, event, helper) {
		var ocaRecord = component.get("v.ocaRegistration");
		var navEvt = $A.get("e.force:navigateToSObject");
		navEvt.setParams({
			"recordId": ocaRecord.Id
		});
		navEvt.fire();
	},
})