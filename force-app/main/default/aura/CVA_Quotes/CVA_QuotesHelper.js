({
	getDataContent : function(component, event, helper) {
		var action = component.get('c.searchCVAQuotes');
		/*action.setParams({
			accountId: component.get('v.recordId')
		});*/
		action.setCallback(this, function(response) {
			component.set('v.IsLoading', false);
			var state = response.getState();
			if (state === "SUCCESS") {
				var returnValue = response.getReturnValue();
				component.set('v.activeTableData', returnValue.activeQuoteList);
				component.set('v.Data', component.get('v.activeTableData'));
			}
		});
		component.set('v.IsLoading', true);
		$A.enqueueAction(action);
	},

	setColumns: function (component, event, helper) {
		var columns = [];
		columns.push({label:$A.get("$Label.c.AccountName"), fieldName:"AccName", type:"text", sortable: true});
		columns.push({label:$A.get("$Label.c.MQA_QuoteName"), fieldName:"quoteName", type:"text", sortable: true});
		columns.push({label:$A.get("$Label.c.CVA_Machine"), fieldName:"machine", type:'text', sortable: true});
		columns.push({label:$A.get("$Label.c.GC_Status"), fieldName:"status", type:'text', sortable: true});
		columns.push(
        	{
				type:  'button',
				sortable: false,
				typeAttributes: {
					label: $A.get("$Label.c.CVA_ViewQuote"),
					name: 'Quote Letter',
					disabled: false,
                    variant: 'brand-outline',
					title: $A.get("$Label.c.CVA_ViewQuote"),
					value:'Quote Letter',
					iconPosition:'right'
				}
			}
		);
		component.set('v.Columns', columns);
	},

	gotoURL : function (url) {
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({
			"url": url
		});
		urlEvent.fire();
	},

	showErrorToast: function(component, message){
		component.find('notifLib').showToast({
			"message": message,
			"variant": "error",
			"mode": "dismissable"
		});
	},
})