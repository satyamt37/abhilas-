({
	getAmortizationData : function(component, event, helper) {
		component.set("v.tableIsLoading", true);

		var action = component.get("c.getAmortizationSchedule");

		var contractId = component.get("v.recordId");

		action.setParams({
			contractId: contractId
		});
		action.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var results = response.getReturnValue();
				component.set("v.contract", results.contract);
				component.set("v.currencyCode", results.contract.CurrencyIsoCode);
				if (results.isSuccess) {
					component.set("v.amortItems", results.items);
					component.set("v.unfilteredItems", results.items);
					component.set("v.contractRate", results.rate);
					helper.setColumns(component, event, helper);
				} else {
					component.find('notifLib').showToast({
						"message": results.message,
						"variant": "error",
						"mode": "sticky"
					});
				}
			} else {
				component.find('notifLib').showToast({
					"message": response.getError()[0].message,
					"variant": "error",
					"mode": "sticky"
				});
			}
			component.set("v.tableIsLoading", false);
		});
		$A.enqueueAction(action);
	},

	setColumns: function (component, event, helper) {
		var curCode = component.set("v.currencyCode");

		component.set("v.columns", [
			{
				label:      $A.get('$Label.c.GP_Payment_Number'),
				fieldName:  'paymentNumber',
				type:       'number',
				sortable:   true
			},
			{
				label:      $A.get('$Label.c.Date'),
				fieldName:  'dueDate',
				type:       'date',
				typeAttributes: {
					timeZone: "GMT"
				},
				sortable:   true,
				initialWidth: 100
			},
			{
				label:      $A.get('$Label.c.Payment_Amount_01'),
				fieldName:  'paymentAmount',
				type:       'currency',
				typeAttributes: {
					currencyCode: curCode,
					currencyDisplayAs: 'code'
				},
				sortable:   true,
				initialWidth: 120
			},
			{
				label:      $A.get('$Label.c.Interest'),
				fieldName:  'interest',
				type:       'currency',
				typeAttributes: {
					currencyCode: curCode,
					currencyDisplayAs: 'code'
				},
				sortable:   true,
				initialWidth: 120
			},
			{
				label:      $A.get('$Label.c.Principal'),
				fieldName:  'principal',
				type:       'currency',
				typeAttributes: {
					currencyCode: curCode,
					currencyDisplayAs: 'code'
				},
				sortable:   true,
				initialWidth: 120
			},
			{
				label:      $A.get('$Label.c.Ending_Balance'),
				fieldName:  'endingBalance',
				type:       'currency',
				typeAttributes: {
					currencyCode: curCode,
					currencyDisplayAs: 'code'
				},
				sortable:   true,
				initialWidth: 120
			}
		]);
	},

	filterData: function (component, event, helper) {
		var startDate = component.get("v.startDateValue");
		var endDate = component.get("v.endDateValue");
		var unfilteredItems = component.get("v.unfilteredItems");
		var amortItems = component.get("v.amortItems");

		if(startDate != null && endDate != null){
			var filtered = unfilteredItems.filter(function(item){
				var dueDate = item.dueDate;
				return dueDate >= startDate && dueDate <= endDate;
			});
			component.set("v.amortItems", filtered !== null ? filtered : []);
		} else {
			component.set("v.amortItems", unfilteredItems);
		} 
		component.find("amortTable").resetSort(component.get("v.defaultSortColumn"), "asc");
	}
})