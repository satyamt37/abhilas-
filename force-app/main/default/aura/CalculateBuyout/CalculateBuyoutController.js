({
	init : function(component, event, helper) {
        var action = component.get("c.calculateBuyout");
        action.setParams({recordId: component.get("v.recordId")});
        action.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();

            var closeQuickAction = $A.get("e.force:closeQuickAction");
            if (closeQuickAction != null) { closeQuickAction.fire() };
            var refreshView = $A.get('e.force:refreshView');
            if (refreshView != null) { refreshView.fire() };

            var toastEvent = $A.get("e.force:showToast");
            if (toastEvent != null) {
                if (results != null && results.indexOf('Successfully') > 0) {
                    toastEvent.setParams({
                        title: 'Success Message',
                        message: results,
                        duration: ' 5000',
                        key: 'info_alt',
                        type: 'success',
                        mode: 'pester'
                    });
                }
                else {
                    toastEvent.setParams({
                        title: 'Error Message',
                        message: results != null ? results : "SYSTEM ERROR",
                        duration: ' 5000',
                        key: 'info_alt',
                        type: 'error',
                        mode: 'pester'
                    });
                }
                toastEvent.fire();
            }
        });
        $A.enqueueAction(action);
    }
})