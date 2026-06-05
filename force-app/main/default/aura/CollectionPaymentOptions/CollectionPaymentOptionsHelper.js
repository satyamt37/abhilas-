({
	getCaseContracts : function(component) {
		var recordId = component.get("v.recordId");
        var action = component.get("c.getCaseContracts");
        action.setParams({caseId: recordId});
        action.setCallback(this, function(actionResult) {
			var caseContracts = actionResult.getReturnValue();
            component.set("v.caseContracts", caseContracts);
		});
        $A.enqueueAction(action);
	},
    clearPayment : function(component, selectedItems, accId, caseId) {
        var idList = [];
        for(var i=0; i<selectedItems.length; i++)
            idList.push(selectedItems[i].id);
        var action = component.get("c.clearSchedulePayment");
        action.setParams({
            CaseContracts: idList,
            caseId: caseId,
            accId: accId
        });
        action.setCallback(this, function(response) {
            if(response.getReturnValue() == 'success') {
                $A.get("e.force:closeQuickAction").fire();
            	$A.get('e.force:refreshView').fire(); 
                var toastEvent = $A.get("e.force:showToast");
            	toastEvent.setParams({
                title : 'Success',
                message: "Payments Cleared",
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
})