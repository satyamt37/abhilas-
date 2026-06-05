({
	updateState: function(component, steps, index, total) {
		component.set('v.currentStep', steps[index].component);
		component.set('v.currentIndex',index);
		component.set('v.progressStepper',steps);
		component.set('v.totalSteps',total);
		component.set('v.progressPercentage', (index/total) * 100);
	},
	showError: function(message){
		var pageTitle = $A.get("$Label.c.GC_OCA_Additional_Title")
		var resultsToast = $A.get("e.force:showToast");
		if (resultsToast != null) {
			resultsToast.setParams({
				"type": "Error",
				"mode": "sticky",
				"title": pageTitle,
				"message": message
			});
			resultsToast.fire();
		}
	},
	showSuccess: function(message){
		var pageTitle = $A.get("$Label.c.GC_OCA_Additional_Title")
		var resultsToast = $A.get("e.force:showToast");
		if (resultsToast != null) {
			resultsToast.setParams({
				"type": "Success",
				"mode": "dismissible",
				"title": pageTitle,
				"duration": "5000",
				"message": message
			});
			resultsToast.fire();
		}
	},
	saveApplication : function(component, event, helper, callback) {
		component.set("v.savingForm", true);

		var ocaRegistration = component.get('v.ocaRegistration');
		var contactInfo = component.get('v.ownerContactInfo');
		var saveOwnershipInfo = component.get("c.saveOwnershipInfo");

		saveOwnershipInfo.setParams({
			ocaSFDCId: ocaRegistration.Id,
			ownerOCAInfo: contactInfo
		});

		saveOwnershipInfo.setCallback(this, function(response) {
			component.set("v.savingForm", false);
			var state = response.getState();
			if(state === "SUCCESS") {
				var results = response.getReturnValue();
				if(results.isSuccess){
					component.set('v.userCanEditForm', true);
					component.set('v.ocaRegistration', results.oca);
					component.set('v.ownerContactInfo', results.ownerContactInfo);
					component.set('v.ownerOCAInfo', results.ownerOCAInfo);
					component.set('v.ocaOwnerName', results.ocaOwnerName);

					if(typeof callback === 'function') {
						callback.call()
					}
					helper.showSuccess($A.get("$Label.c.GC_OCA_Application_Updated_Success_Message"));
				}
				else{
					helper.showError(results.errorMessage);
				}
			} else if (state === "ERROR") {
				helper.showError($A.get("$Label.c.GC_OCA_Problem_Saving_Application_Error_Message"));
				var errors = response.getError();
				if (errors) {
					if (errors[0] && errors[0].message) {
						//console.log("Error message: " +errors[0].message);
					}
				}
			} else {
				helper.showError('Unknown problem!');
			}

		});
		// Send the request to update ownership info
		$A.enqueueAction(saveOwnershipInfo);
	},
	submitApplication : function(component, event, helper, callback) {
		component.set("v.savingForm", true);
		var ocaRegistration = component.get('v.ocaRegistration');
		var contactInfo = component.get('v.ownerContactInfo');

		var submitOwnershipForm = component.get("c.submitAdditionalOwnerForm");
		submitOwnershipForm.setParams({
			ocaSFDCId: ocaRegistration.Id,
			ownerOCAInfo: contactInfo
		});

		submitOwnershipForm.setCallback(this, function(response) {
			component.set("v.savingForm", false);
			var state = response.getState();
			if(state === "SUCCESS") {
				var results = response.getReturnValue();
				if(results.isSuccess){
					helper.showSuccess($A.get("$Label.c.GC_OCA_Application_Updated_Success_Message"));
					if(typeof callback === 'function') {
						callback.call()
					}
				}
				else{
					helper.showError(results.errorMessage);
				}
			} else if (state === "ERROR") {
				helper.showError($A.get("$Label.c.GC_OCA_Problem_Saving_Application_Error_Message"));
				var errors = response.getError();
				if (errors) {
					if (errors[0] && errors[0].message) {
						//console.log("Error message: " +errors[0].message);
					}
				}
			} else {
				helper.showError('Unknown problem!');
			}

		});

		// Send the request to submit ownership info
		$A.enqueueAction(submitOwnershipForm);
	},
	goToOCAHome: function(){
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({ "url" : '/gc-oca-tab' });
		urlEvent.fire();
	},
	goToHome: function(){
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({ "url" : '/' });
		urlEvent.fire();
	}
})