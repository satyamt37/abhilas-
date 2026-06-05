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
	redirectToExceptionPage: function() {
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({ "url" : "/error" });
		urlEvent.fire();
	},

	goToLink: function (component,event) {
		if (component.get('v.link')) {
			var urlEvent = $A.get("e.force:navigateToURL");
			urlEvent.setParams({"url": component.get('v.link')});
			urlEvent.fire();
		}
	},

	getTheQuote : function(component, helper) {
		var action = component.get("c.getOpportunityById");
		action.setParams({ theId : component.get('v.opportunityId') });
		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				component.set('v.op', response.getReturnValue());
			}
			else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					if (errors[0] && errors[0].message) {
						component.find('notifLib').showToast({
							"message": errors[0].message,
							"variant": "error",
							"mode": "dismissable"
						});
					}
				}
			}
		});
		$A.enqueueAction(action);
	},

	getDataContentPQ: function(component, helper) {
		// define Final Quote Modal table
		component.set('v.pqColumns', [
			{label:$A.get("$Label.c.TA_Term"), fieldName:'IST__Term__c', type:'number', sortable: false},
			{label:$A.get("$Label.c.MQA_Finance_type"), fieldName: "IST__FinanceType__c", type: 'text', sortable: false},
			{label:$A.get("$Label.c.Payment"), fieldName:'IST__Payment__c', type:'currency', sortable: false,
				typeAttributes: {
					currencyCode: component.get("v.opportunity.currencyIsoCode"),
					currencyDisplayAs : "code"
				}
			}
		]);

		// get the pricing quotes
		component.set("v.pqData", []);
		var action = component.get("c.getPricingQuotes");
		action.setParams({
			oppId : component.get('v.opportunityId')
		});

		// Set up the callback
		action.setCallback(this, function(actionResult) {
			component.set('v.isLoading', false);
			var state = actionResult.getState();
			if (state === "SUCCESS") {
				var results = actionResult.getReturnValue();
				if(results.success) {
					component.set("v.pqData", results.pricingQuotesdetails !== null ? results.pricingQuotesdetails : []);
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
		component.set('v.isLoading', true);
		$A.enqueueAction(action);
	},

	sendPricingQuoteEmail: function(component, helper, selectedPQ){
		var action = component.get("c.sendEmailPricingQuote");
		action.setParams({
			opp: component.get("v.op"),
			pricingQuotes: selectedPQ
		});

		// Set up the callback
		action.setCallback(this, function (actionResult) {
			component.set('v.serverAction', false);

			var state = actionResult.getState();
			if (state === "SUCCESS") {
				var results = actionResult.getReturnValue();

				if (results.isSuccess) {
					component.set('v.showModal', false);
					component.find('notifLib').showToast({
						"message": results.message,
						"variant": "success",
						"mode": "dismissable"
					});
					helper.goToLink(component);
				}
				else {
					component.find('notifLib').showToast({
						"message": results.message,
						"variant": "error",
						"mode": "dismissable"
					});
				}
			}
			else {
				helper.redirectToExceptionPage();
			}
		});
		component.set('v.serverAction', true);
		$A.enqueueAction(action);
	}
})