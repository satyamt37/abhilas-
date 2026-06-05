/*
 * $Label.c.GC_Contract_Link_Success
 */
({
    processAssets: function(component, event, helper) {
        var assetId = component.get("v.recordId");
        if (assetId != null) {
            var action = component.get("c.processAssets");
            action.setParams({assetId: assetId});
            action.setCallback(this, function (response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var returnValue = response.getReturnValue();
                    if (returnValue.isSuccess) {
                        helper.showSuccess(component, $A.get("$Label.c.GC_Contract_Link_Success"));
                    } else {
                        helper.postErrorToast(component, returnValue.message);
                    }
                }
                else if (state === "ERROR") {
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            helper.postErrorToast(component, errors[0].message);
                        }
                    }
                    else {
                        //console.log("Unknown error");
                    }
                }
                helper.reloadPage(component, event, helper);
            });
            $A.enqueueAction(action);
        }
    },
    postErrorToast: function (component, message){
        var notifLib = component.find('notifLib');
        if (notifLib != null) {
            notifLib.showToast({
                "variant": "error",
                "message": message,
                "mode": "sticky"
            });
        }
    },
    showSuccess: function(component, message){
        var notifLib = component.find('notifLib');
        if (notifLib != null) {
            notifLib.showToast({
                "variant": "success",
                "message": message,
                "mode": "dismissable",
                "duration": "5000"
            });
        }
    },
    reloadPage: function(component, event, helper) {
        var closeAction = $A.get("e.force:closeQuickAction");
        var refreshView = $A.get('e.force:refreshView');
        if (refreshView != null) {
            refreshView.fire();
        }
        if (closeAction != null) {
            closeAction.fire();
        }
    },
})