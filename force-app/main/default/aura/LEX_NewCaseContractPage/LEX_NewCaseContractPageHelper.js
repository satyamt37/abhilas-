({
    getActiveCaseContracts : function(component) {
		var recordId = component.get("v.recordId");
        var action = component.get("c.getActiveCaseContracts");
        action.setParams({caseId: recordId});
        action.setCallback(this, function(actionResult) {
			var caseContracts = actionResult.getReturnValue();
            component.set("v.activeCaseContracts", caseContracts);
		});
        $A.enqueueAction(action);
    },
    getInactiveCaseContracts : function(component) {
		var recordId = component.get("v.recordId");
        var action = component.get("c.getInactiveCaseContracts");
        action.setParams({caseId: recordId});
        action.setCallback(this, function(actionResult) {
			var caseContracts = actionResult.getReturnValue();
            component.set("v.inactiveCaseContracts", caseContracts);
		});
        $A.enqueueAction(action);
    }
})