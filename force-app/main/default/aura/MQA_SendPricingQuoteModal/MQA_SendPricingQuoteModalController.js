/**
 * @author  dbacher, salesforce.com
 * @date    2/28/19
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 2/28/19     dbacher
 */
({
	init: function (component, event, helper) {
		// create a one-time use instance of the getContractTypesOptions action in the server-side controller
		var action = component.get("c.getPicklistOptions");
		// Create a callback that is executed after the server-side action returns
		action.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var result = response.getReturnValue();
				component.set('v.languageOptions', result.langOptions);
				component.set('v.selectedLanguage', result.defaultLangauge);

			}
		});

		// Add the server-side action to the queue
		$A.enqueueAction(action);

		if (component.get('v.opportunityId')) {
			helper.getTheQuote(component, helper);
			helper.getDataContentPQ(component, helper);
		}
	},

	sendEmail: function (component, event, helper) {
		var selectedPQ = component.get("v.selectedPricingQuotes");
		if(selectedPQ && selectedPQ.length > 0){
			helper.sendPricingQuoteEmail(component, helper, selectedPQ);
		}
		else{
			component.find('notifLib').showToast({
				"message": $A.get("$Label.c.MQA_ErrorEmailChooseATerm"),
				"variant": "error",
				"mode": "dismissable"
			});
		}
	},

	onCancel: function (component, event, helper) {
		helper.goToLink(component);
	},

	getQuote: function (component, event, helper) {
		helper.getTheQuote(component, event, helper);
		helper.getDataContentPQ(component, helper);
	},

	quoteRowSelected: function (component, event, helper) {
		var selectedRows = event.getParam('selectedRows');
		var tableIdentifier = event.getParam('tableIdentifier');
		//console.log(selectedRows);
		//console.log(tableIdentifier);

		component.set('v.selectedPricingQuotes', selectedRows);
	},

})