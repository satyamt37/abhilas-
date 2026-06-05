({
    init: function (component, event, helper) {

        var action = component.get("c.getDealerLogo");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var returnVal = response.getReturnValue();
                component.set("v.dealerLogo", returnVal);
            }
        });
        $A.enqueueAction(action);
    },
})