/**
 * @author  dbacher, salesforce.com
 * @date    9/6/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 9/6/18     dbacher           US554
 */
({
	doInit: function(component, event, helper){
		helper.defineColumns(component);

		// get country picklist values
		var actionCountryList = component.get("c.getCountryListValues");
		actionCountryList.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				component.set("v.countryList", response.getReturnValue());
			}
			else{
				//console.log("Unknown error");
			}
		});
		$A.enqueueAction(actionCountryList);
	},

	onCountrySelectChange: function(component, event, helper){
		component.set("v.countrySelect", component.find("countrySelectList").get("v.value"));

		var actionVendorList = component.get("c.getVendorList");
		actionVendorList.setParams({
			merchandiseId : component.get("v.recordId"),
			countryCodes : component.get("v.countrySelect")
		});
		actionVendorList.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				component.set("v.accountList", response.getReturnValue());
			}
			else{
				//console.log("Unknown error");
			}
		});
		$A.enqueueAction(actionVendorList);
	},

	handleRowSelection: function(component, event, helper){
		component.set("v.accountSelect", event.getParam("selectedRows"));
	},

	onSaveDealers: function(component, event, helper){
		var actionSaveDealers = component.get("c.saveDealers");
		actionSaveDealers.setParams({
			merchandiseId : component.get("v.recordId"),
			countryCodes : component.get("v.countrySelect"),
			selectedAccounts : component.get("v.accountSelect"),
			allAccounts: component.get("v.accountList")
		});
		actionSaveDealers.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				// refresh the view to update the related lists
				$A.get('e.force:refreshView').fire();
				helper.postToast(component, "Save success!", "success", "dismissable");

				// clear all the local fields to mimic VF functionality
				component.set("v.countrySelect", "");
				component.find("countrySelectList").set("v.value", "");
				component.set("v.accountSelect", []);
				component.set("v.accountList", []);
			}
			else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					for(var i = 0; i < errors.length; i++){
						helper.postToast(component, errors[i].message, "error", "dismissable");
					}
				}
			}
			else{
				//console.log("Unknown error");
			}
		});
		$A.enqueueAction(actionSaveDealers);
	},

	showSpinner: function(component, event, helper) {
		component.set("v.isSpinner",true);
	},

	hideSpinner: function(component, event, helper) {
		component.set("v.isSpinner",false);
	},
})