({
	releaseOwnership : function(component) {
        var action1 = component.get("c.releaseOwnership");
        action1.setParams({recordId: component.get("v.recordId")});
        action1.setCallback(this, function(actionResult) {
            var closeQuickAction = $A.get("e.force:closeQuickAction");
            if (closeQuickAction != null) { closeQuickAction.fire(); }
            var refreshView = $A.get('e.force:refreshView');
            if (refreshView != null) { refreshView.fire(); }
            var toastEvent = $A.get("e.force:showToast");
            if (toastEvent != null) {
                toastEvent.setParams({
                    title: 'Success Message',
                    message: 'Ownership Released',
                    duration: ' 5000',
                    key: 'info_alt',
                    type: 'success',
                    mode: 'pester'
                });
                toastEvent.fire();
            }
        })
        $A.enqueueAction(action1);
	}
})