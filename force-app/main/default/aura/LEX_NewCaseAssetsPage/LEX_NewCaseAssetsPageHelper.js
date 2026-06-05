({
    getErrors : function(component, event, helper) {
        var recordId = component.get("v.recordId");
        var action = component.get("c.checkError");
        action.setParams({caseId: recordId});
        action.setCallback(this, function(actionResult) {
			var error = actionResult.getReturnValue();
            if(error != null && error.hasError) {
            	var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title : 'Error Message',
                    message: error.errorMessage,
                    duration:' 5000',
                    key: 'info_alt',
                    type: 'error',
                    mode: 'pester'
                });
                toastEvent.fire();
            }
            else {
                helper.getActiveCaseAssets(component);
                helper.getInactiveCaseAssets(component);
            }
        });
        $A.enqueueAction(action);
    },
    getActiveCaseAssets : function(component) {
		var recordId = component.get("v.recordId");
        var action = component.get("c.getActiveCaseAssets");
        action.setParams({caseId: recordId});
        action.setCallback(this, function(actionResult) {
			var caseAssets = actionResult.getReturnValue();
            component.set("v.activeCaseAssets", caseAssets);
		});
        $A.enqueueAction(action);
    },
    getInactiveCaseAssets : function(component) {
		var recordId = component.get("v.recordId");
        var action = component.get("c.getInactiveCaseAssets");
        action.setParams({caseId: recordId});
        action.setCallback(this, function(actionResult) {
			var caseAssets = actionResult.getReturnValue();
            component.set("v.inactiveCaseAssets", caseAssets);
		});
        $A.enqueueAction(action);
    }
})