({
	init : function(component, event, helper) {
        component.set("v.contractColumns", [
			{label: 'Contract Name', fieldName: 'Name', type: 'string', sortable: true},
			{label: 'Record Type', fieldName: 'RecordType.Name', type: 'string', sortable: true},
			{label: 'Contract Type', fieldName: 'Contract_Type__c', type: 'string', sortable: true},
			{label: 'Default Flag', fieldName: 'Default_Flag__c', type: 'boolean', sortable: true},
            {label: 'Next Due Date', fieldName: 'Next_Due_Date__c', type: 'date', sortable: true},
            {label: 'Balance Remaining', fieldName: 'Balance_Remaining__c', type: 'currency', sortable: true},
            {label: 'Active Assets', fieldName: 'Active_Assets__c', type: 'string', sortable: true},
            {label: 'Repo Flag', fieldName: 'Repo_Flag__c', type: 'boolean', sortable: true},
            {label: 'Total Past Due', fieldName: 'Total_Past_Due__c', type: 'currency', sortable: true},
            {label: 'Modification Flag', fieldName: 'Mod_Flag__c', type: 'boolean', sortable: true},
            {label: 'Contract Status', fieldName: 'Contract_Status__c', type: 'string', sortable: true},
            {label: 'Reportable Collection Status', fieldName: 'Reportable_Collection_Status__c', type: 'string', sortable: true}
		]);
        helper.getActiveCaseContracts(component);
        helper.getInactiveCaseContracts(component);
	},
    handleRowSelected: function (component, event, helper) {
		var selectedItems = event.getParam("selectedRows");
        component.set("v.selectedItems", selectedItems);
    },
    buttonHandler : function (component, event, helper) {
        //check for empty list system.label.Select_Contract    
        var buttonId = event.getSource().getLocalId();
        if(buttonId == "save") {
            var action = component.get("c.SaveCaseContract");
            action.setParams({
                caseId : component.get("v.recordId"),
                selectedCaseContracts : component.get("v.selectedItems")
            });
            action.setCallback(this, function(actionResult) {
                var rtrnVal = actionResult.getReturnValue();
                var state = actionResult.getState();
            	if (state === "ERROR") {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Error Message',
                        message: actionResult.getError()[0].message,
                        duration:' 5000',
                        key: 'info_alt',
                        type: 'error',
                        mode: 'pester'
                    });
            		toastEvent.fire();
                }
                else if (state === "SUCCESS") {
                    if(rtrnVal) {
                    helper.getActiveCaseContracts(component);
                    helper.getInactiveCaseContracts(component);
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Success',
                        message: "Contracts added to Case",
                        duration:' 5000',
                        key: 'info_alt',
                        type: 'success',
                        mode: 'pester'
                    });
            		toastEvent.fire();
                    }	
                }                
			});
        	$A.enqueueAction(action);
        }
    }
})