({
    checkRunning: function(component, event, helper) {
        var action = component.get("c.checkRunning");
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var returnValue = response.getReturnValue();
                component.set("v.isRunning", returnValue);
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
        });
        $A.enqueueAction(action);
    },
    postErrorToast: function (component, message){
        component.find('notifLib').showToast({
            "message": message,
            "variant": "error",
            "mode": "sticky"
        });
    },

})