({
	init : function(component, event, helper) {
        var action = component.get("c.hasVLAccess");
		var hasVLAccess = 0;
        action.setCallback(this, function(actionResult) {
            hasVLAccess = actionResult.getReturnValue();
            if(hasVLAccess == 1) {
                helper.releaseOwnership(component);
            }
            else {
                var closeQuickAction = $A.get("e.force:closeQuickAction");
                if (closeQuickAction != null) { closeQuickAction.fire(); }
                var refreshView = $A.get('e.force:refreshView');
            	if (refreshView != null) { refreshView.fire(); }
                var toastEvent = $A.get("e.force:showToast");
            	if (toastEvent != null) {
                    toastEvent.setParams({
                        title: 'Error Message',
                        message: "You don't have access to Release lease ownership",
                        duration: ' 5000',
                        key: 'info_alt',
                        type: 'error',
                        mode: 'pester'
                    });
                    toastEvent.fire();
                }
            }
        });
        $A.enqueueAction(action);
    }
})