({
	init : function(component, event, helper) {
        component.set("v.assetColumns", [
			{label: 'Contract Number', fieldName: 'Contract_Number__r.Name', type: 'string', sortable: true},
			{label: 'Asset Number', fieldName: 'Name', type: 'string', sortable: true},
			{label: 'Asset Type', fieldName: 'Equipment_Type__c', type: 'string', sortable: true},
			{label: 'Serial Number', fieldName: 'SerialNumber__c', type: 'string', sortable: true},
            {label: 'Asset Model', fieldName: 'Model__c', type: 'string', sortable: true}
		]);
        helper.getErrors(component, event, helper);
	},
    handleRowSelected: function (component, event, helper) {
		var selectedItems = event.getParam("selectedRows");
        component.set("v.selectedItems", selectedItems);
    },
    buttonHandler : function (component, event, helper) {
		var buttonId = event.getSource().getLocalId();
        if(buttonId == "save") {
            var action = component.get("c.SaveCaseAsset");
            action.setParams({
                caseId : component.get("v.recordId"),
                selectedAssetList : component.get("v.selectedItems")
            });
            action.setCallback(this, function(actionResult) {
                var rtrnVal = actionResult.getReturnValue();
                if(rtrnVal) {
                    helper.getActiveCaseAssets(component);
                    helper.getInactiveCaseAssets(component);
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Success',
                        message: "Assets added to Case",
                        duration:' 5000',
                        key: 'info_alt',
                        type: 'success',
                        mode: 'pester'
                    });
            		toastEvent.fire();
                }
			});
        	$A.enqueueAction(action);
        }
    }
})