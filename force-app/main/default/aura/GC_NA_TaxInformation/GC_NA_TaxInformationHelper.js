({
	loadAccount : function(component, event, helper) {
		var action = component.get("c.getContract");
		var contractId = component.get("v.contractId");
		action.setParams({
			contractId : contractId
		});
		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var returnValue = response.getReturnValue();
				if(returnValue != null) {
					component.set("v.contract", returnValue);
				}
			}
			else if (state === "ERROR") {
				var errors = response.getError();
				// console.log(errors);
				if (errors) {
					if (errors[0] && errors[0].message) {
						helper.postErrorToast(component, errors[0].message);
					}
				}
				else {
					// console.log("Unknown error");
				}
			}
		});
		$A.enqueueAction(action);
	},
	checkNRLA : function(component, event, helper) {
		var action = component.get("c.isNRLACountry");
		action.setCallback(this, function(actionResult) {
            var state = actionResult.getState();
            if (state === "SUCCESS") {
				var results = actionResult.getReturnValue();
				component.set("v.isNRLA", results);
				var currentYear = new Date().getFullYear();
				if(results && results.isNRLA){
					component.set("v.startYear", (currentYear - 1).toString() );
					component.set("v.endYear", currentYear.toString() );
					if(results.isMX){
						component.set("v.taxDisclaimer", $A.get("$Label.c.GC_TaxInfo_Disclaimer_NRLA_MX"));
					} else {
						component.set("v.taxDisclaimer", $A.get("$Label.c.GC_TaxInfo_Disclamer_NRLA"));
					}
				}else {
					component.set("v.startYear", (currentYear - 3).toString() );
					component.set("v.endYear", currentYear.toString() );
				}
            }
        });
		$A.enqueueAction(action);
	},

	postErrorToast: function (component, message){
		component.find('notifLib').showToast({
			"message": message,
			"variant": "error",
			"mode": "sticky"
		});
	},

	generateLetter: function (component, event, helper) {
		component.set("v.generatingLetter", true);
		component.set("v.pdfURL", null);

		var action = component.get("c.getTaxInformation");

		var contractId = component.get("v.contract.Id");
		var selectedYear = component.get("v.selectedYear");
		var selectedMonth = component.get("v.selectedMonth");
		var accountId = component.get("v.contract.Account__c");
		var selectedDate = new Date(selectedYear, parseInt(selectedMonth) - 1);
		var now = Date.now();

		if(now < selectedDate){
			helper.postErrorToast(component, component.get("v.dateErrorMessage"));
			component.set("v.generatingLetter", false);
			return;
		}

		action.setParams({
			contractId: contractId,
			selectedYear: selectedYear,
			selectedMonth: selectedMonth,
			accountId: accountId
		});

		action.setCallback(this, function (response) {
			component.set("v.generatingLetter", false);
			var state = response.getState();
			if (state === "SUCCESS") {
				var returnValue = response.getReturnValue();
				if (returnValue.isSuccess) {
					component.set("v.pdfURL", returnValue.downloadUrl);
				} else {
					helper.postErrorToast(component, returnValue.message);
				}
			}
			else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					if (errors[0] && errors[0].message) {
						helper.postErrorToast(component, errors[0].message);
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