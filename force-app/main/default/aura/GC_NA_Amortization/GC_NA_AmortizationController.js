({
	afterScriptsLoaded: function (component, event, helper) {
		var contractId = _GCUtility.getURLParamValue('contractId');

		if (contractId != null) {
			component.set("v.recordId", contractId);
		}
		helper.getAmortizationData(component, event, helper);
	},

	filterData: function (component, event, helper) {
		helper.filterData(component, event, helper);
	},

	openPDFLink: function (component, event, helper) {
		var contractId = component.get("v.recordId");
		//window.open('/CP_Amortization?contractId=' + contractId + '&renderAs=PDF');
		
        //Added by Shashi P. ALM #2585. This will open new VF page created for US users to display Amortization PDF version.
		window.open('/GC_NA_AmortizationPDF?contractId=' + contractId + '&type=pdf');
	},
	setStartDate: function (component, event, helper) {
		var startDate = event.getParam("startDate");
		component.set("v.startDateValue", startDate);
	},
	setEndDate: function (component, event, helper) {
		var endDate = event.getParam("endDate");
		component.set("v.endDateValue", endDate);
	},
})