({
	afterScriptsLoaded: function (component, event, helper) {
		var contractId = _GCUtility.getURLParamValue('contractId');

		if (contractId != null) {
			component.set("v.recordId", contractId);
		}
		helper.getContractData(component, event, helper);
	},

	handlePDFClick: function(component, event, helper){
		helper.openPDF(component, event, helper);
	},

	filterData: function (component, event, helper) {
		helper.filterData(component, event, helper);
	},

	handleRowAction: function (component, event, helper) {
		helper.openPDF(component, event, helper);
	},

	openPDFLink: function (component, event, helper) {
		var contractId = component.get("v.recordId");
		window.open('/CP_InvoiceDetails?contractId=' + contractId + '&renderAs=PDF' + '&type=pdf');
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