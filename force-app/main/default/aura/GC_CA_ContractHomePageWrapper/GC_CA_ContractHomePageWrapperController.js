({
    onInit: function (component, event, helper) {
        
        var action = component.get("c.getFlagData");
       
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var data = response.getReturnValue();
                component.set("v.hasContractCount", data.hasContractCount);
                component.set("v.hasAccountSummaryView", data.hasAccountSummaryView);
            }
        });
        
        $A.enqueueAction(action);
        component.set("v.isLoaded", true);
    },
})