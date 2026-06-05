({
	// open modal
	onOpenModal: function (component, event, helper) {
		helper.getRatesList(component);
		component.set("v.openModal", true);
	},

	// close modal
	onCancelModal: function (component, event, helper) {
		component.set("v.openModal", false);
	},

	onCalculate: function (component, event, helper) {
		var currQuoteSetting = component.get("v.quoteSettingRecord");
		var machPrice = component.get("v.machPrice");
		var trm = component.get("v.trm");
		var residualVal = component.get("v.residualVal");
		var skipMnths = component.get("v.skipMnths");

		// if values undefined, send a 0 to prevent error
		if(!machPrice){
			machPrice = 0;
		}
		if(!trm){
			trm = 0;
		}
		if(!residualVal){
			residualVal = 0;
		}
		if(!skipMnths){
			skipMnths = 0;
		}

		var action = component.get("c.checkCalculation");
		action.setParams({
			currQuoteSetting: currQuoteSetting,
			machPrice: machPrice,
			trm: trm,
			residualVal: residualVal,
			skipmnths: skipMnths
		});
		action.setCallback(this, function(response) {
			helper.hideSpinner(component, "v.isSpinner");
			var state = response.getState();
			if (state === "SUCCESS") {
				component.set("v.calcCost", response.getReturnValue());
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
		helper.showSpinner(component, "v.isSpinner");
		$A.enqueueAction(action);
	},

	onSaveConfig: function (component, event, helper) {
		var ratesList = component.get("v.ratesList");

		var action = component.get("c.saveConfig");
		action.setParams({
			ratesList: ratesList
		});
		action.setCallback(this, function(response) {
			helper.hideSpinner(component, "v.isSpinner");
			var state = response.getState();
			if (state === "SUCCESS") {
				// TODO this controller function currently does nothing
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
		helper.showSpinner(component, "v.isSpinner");
		$A.enqueueAction(action);
	}
})