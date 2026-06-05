({
	init : function(component, event, helper) {
        component.set("v.contractColumns", [
			{label: 'Payment Info', fieldName: 'PaymentInfo', type: 'string', sortable: true},
			{label: 'Contract Number', fieldName: 'ContractNumber', type: 'text', sortable: true},
			{label: 'Past Due Total', fieldName: 'PastDueTotal', type: 'currency', sortable: true},
			{label: 'Net Investment', fieldName: 'NetInvestment', type: 'currency', sortable: true},
            {label: 'Next Due Date', fieldName: 'NextDueDate', type: 'date', sortable: true},
            {label: 'Promise To Pay Date', fieldName: 'PromiseToPayDate', type: 'date', sortable: true},
            {label: 'Current Contract', fieldName: 'CurrentContract', type: 'string', sortable: true},
            {label: 'Payment Received Date', fieldName: 'PaymentReceivedDate', type: 'date', sortable: true},
            {label: 'Reportable Collection Status', fieldName: 'ReportableCollectionStatus', type: 'string', sortable: true},
            {label: 'Past Due Months', fieldName: 'PastDueMonths', type: 'string', sortable: true}
		]);
        helper.getCaseContracts(component);
	},
    handleRowSelected: function (component, event, helper) {
		var action = event.getParam("selectedRows");
        component.set("v.selectedItems", action);
	},
    buttonHandler : function (component, event, helper) {
		var selectedItems = component.get("v.selectedItems");
        if(selectedItems.length < 1) {
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                title : 'Error Message',
                message: "No Case Contracts Selected",
                duration:' 5000',
                key: 'info_alt',
                type: 'error',
                mode: 'pester'
            });
            toastEvent.fire();
        }
        else {
            var buttonId = event.getSource().getLocalId();
            var caseId = selectedItems[0].caseId;
            var accId = selectedItems[0].accId;
                
            if(buttonId == 'clearPayment') {
                helper.clearPayment(component, selectedItems, accId, caseId);
            }
            else {
                var urlParams = selectedItems[0].id;
                for(var i=1; i<selectedItems.length; i++) {
                    urlParams += "," + selectedItems[i].id;
                }
                var urlEvent = $A.get("e.force:navigateToURL");
            
                if(buttonId == 'promiseToPay')
                    urlEvent.setParams({"url": "/apex/PromiseToPayDetails?AccId=" + accId + "&CaseId=" + caseId + "&caseCon=" + urlParams});
                else if(buttonId == 'schedulePayment')
                    urlEvent.setParams({"url": "/apex/SchedulePayment?AccId=" + accId + "&CaseId=" + caseId + "&caseCon=" + urlParams});
                urlEvent.fire();
            }
        }
    }
})