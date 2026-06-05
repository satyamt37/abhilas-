({
	getContractData : function(component, event, helper) {
		var action = component.get("c.getContractDetails");
		var contractId = component.get("v.recordId");
		if (contractId != "") {
			action.setParams({contractId: contractId});
			action.setCallback(this, function (response) {
				var state = response.getState();
				if (state === "SUCCESS") {
					var results = response.getReturnValue();
					component.set("v.contract", results);
					helper.getInvoiceData(component, event, helper);
				} else {
					component.find('notifLib').showToast({
						"message": response.getError().reduce((accumulator, currentValue) => accumulator + currentValue.message),
						"variant": "error",
						"mode": "dismissable"
				});
				}
			});
			$A.enqueueAction(action);
		}
	},

	getInvoiceData : function(component, event, helper) {
		component.set("v.tableIsLoading", true);

		var action = component.get("c.getInvoiceItems");

		var contractId = component.get("v.contract.Id");

		action.setParams({
			contractId: contractId
		});
		action.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var results = response.getReturnValue();
				component.set("v.currencyCode", results.currencyCode);
				component.set("v.invoiceItems", results.items);
				component.set("v.unfilteredItems", results.items);
				helper.setColumns(component, event, helper);
			} else {
				component.find('notifLib').showToast({
					"message": response.getError()[0].message,
					"variant": "error",
					"mode": "dismissable"
				});
			}
			component.set("v.tableIsLoading", false);
		});
		$A.enqueueAction(action);
	},

	setColumns: function (component, event, helper) {
		var curCode = component.get("v.currencyCode");

		component.set("v.columns", [
			{
				fieldName:  'invoiceNumber',
				type:       'button',
				typeAttributes: {
					name: 		'rowPDFButton',
					iconName:	'utility:download',
					class:		{fieldName: 'buttonClass'}
				},
				sortable:   false,
				initialWidth: 20
			},
			{
				label:      $A.get('$Label.c.Invoice_Number'),
				fieldName:  'invoiceNumber',
				type:       'string',
				sortable:   true
			},
			{
				label:      $A.get('$Label.c.Due_Date'),
				fieldName:  'dueDate',
				type:       'date',
				typeAttributes: {
					timeZone: "GMT"
				},
				sortable:   true,
				initialWidth: 100
			},
			{
				label:      $A.get('$Label.c.GP_Description'),
				fieldName:  'description',
				type:       'string',
				sortable:   true,
				initialWidth: 120
			},
			{
				label:      $A.get('$Label.c.GP_Invoice_Amount'),
				fieldName:  'invoiceAmount',
				type:       'currency',
				typeAttributes: {
					currencyCode: curCode,
					currencyDisplayAs: 'code'
				},
				sortable:   true,
				initialWidth: 100
			},
			{
				label: $A.get('$Label.c.Amount_Paid'),
				fieldName: 'amountPaid',
				type:       'currency',
				typeAttributes: {
					currencyCode: curCode,
					currencyDisplayAs: 'code'
				},
				sortable:   true,
				initialWidth: 100
			},
			{
				label:      $A.get('$Label.c.Date_Paid'),
				fieldName:  'datePaid',
				type:       'date',
				typeAttributes: {
					timeZone: "GMT"
				},
				sortable:   true,
				initialWidth: 100
			},
			{
				label:      $A.get('$Label.c.Check_Number'),
				fieldName:  'checkNumber',
				type:       'string',
				sortable:   true
			}
		]);
	},

	filterData: function (component, event, helper) {
		var startDate = component.get("v.startDateValue");
		var endDate = component.get("v.endDateValue");
		var unfilteredItems = component.get("v.unfilteredItems");
		var amortItems = component.get("v.invoiceItems");

		if(startDate != null && endDate != null){
			var filtered = unfilteredItems.filter(function(item){
				var dueDate = item.dueDate;
				return dueDate >= startDate && dueDate <= endDate;
			});
			component.set("v.invoiceItems", filtered !== null ? filtered : []);
		} else {
			component.set("v.invoiceItems", unfilteredItems);
		}
		component.find("invoiceTable").resetSort(component.get("v.defaultSortColumn"), component.get("v.defaultSortDirection"));
	},

	openPDF: function (component, event, helper){
		var action = component.get("c.getItemPDFURL");

		var contractId = component.get("v.contract.Id");
		var invoiceNumber = event.getParam('row').invoiceNumber;

		action.setParams({
			contractId: contractId,
			invoiceNumber: invoiceNumber
		});
		action.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var results = response.getReturnValue();
				window.open(results);
			} else {
				component.find('notifLib').showToast({
					"message": response.getError()[0].message,
					"variant": "error",
					"mode": "dismissable"
				});
			}
		});
		$A.enqueueAction(action);
	}
})