({
	getApplicationAccess : function(component, event, helper) {
			// fetch the active OCA for the running user
			var getApplicationAccess = component.get("c.getApplicationAccessInformation");
			getApplicationAccess.setCallback(this, function(response) {
				var state = response.getState();
				if (state === "SUCCESS") {
					var returnVal = response.getReturnValue();
					component.set("v.hasCatCardOrOCA", returnVal.hasCatCardOrOCA);
					component.set("v.hasCatCard", returnVal.hasCatCard);
					component.set("v.hasOCA", returnVal.hasOCA);
					component.set("v.dualEnabled", returnVal.enableDual);
					component.set("v.pilotDealerDual",returnVal.pilotProgram);
				}
				
			});
			$A.enqueueAction(getApplicationAccess); 
	},
	checkSubmittedApplication : function(component, event, helper) { 
		// console.log('Check - checkSubmittedApplication ')
		var checkIsAppSubmitted = component.get("c.checkForSubmittedApplication");
		checkIsAppSubmitted.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var returnVal = response.getReturnValue();
				component.set("v.isSubmittedApplicationExist",returnVal.displaySubmittedApplication);
				component.set("v.enableNewUIDesign",returnVal.enableNewUIDesign);
				// console.log('Is App Submitted',returnVal);
			}
		});
		$A.enqueueAction(checkIsAppSubmitted);
	},
	getUrlParameter: function(component, event, helper) { 
	// Logic to Retrieve URL Parameter
	const query = window.location.search || "";
	    const match = query.match(/[?&]displayTilePage=([^&]*)/);
	    const raw = match ? decodeURIComponent(match[1]) : null;
	    const val = raw === "true" || raw === true;
		// console.log('Url Params', val);
		component.set("v.displayProductOfInterestTilePage",val);
	}
})