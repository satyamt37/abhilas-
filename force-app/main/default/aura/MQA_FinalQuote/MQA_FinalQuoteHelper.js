({
	getDataContentFQ: function(component, helper, opportunityId) {
		component.set("v.pqData", []);

		var action = component.get("c.getPricingQuotes");
		action.setParams({
			oppId : opportunityId
		});

		// Set up the callback
		action.setCallback(this, function(actionResult) {
			component.set('v.isLoading', false);
			var state = actionResult.getState();
			if (state === "SUCCESS") {
               //debugger;
				var results = actionResult.getReturnValue();
				if(results.success) {
                    //console.log(results.pricingQuotesdetails);
                    //console.log(component.get("v.opportunity.currencyIsoCode"));
                    if(results.pricingQuotesdetails != null) {
                        for (var i = 0; i< results.pricingQuotesdetails.length; i++) {
                            switch(results.pricingQuotesdetails[i].IST__FinanceType__c) {
                                case 'OperatingLease':
                                    results.pricingQuotesdetails[i].IST__FinanceType__c = $A.get("$Label.c.MQA_OperatingLease")
                                    break;
                                case 'FinanceLease':
                                    results.pricingQuotesdetails[i].IST__FinanceType__c = $A.get("$Label.c.MQA_FinanceLease");
                                    break;
                                case 'Loan':
                                    results.pricingQuotesdetails[i].IST__FinanceType__c = $A.get("$Label.c.MQA_Loan");
                                    break;
                                default:
                      
                            }
                        }
                    }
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
})