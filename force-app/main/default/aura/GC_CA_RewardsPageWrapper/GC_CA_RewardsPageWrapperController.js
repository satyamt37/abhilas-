({
    onInit: function (component, event, helper) {
        var action = component.get("c.checkAccount");
        let params = helper.getQueryParameters();
        let acctId = params[1];
        acctId = acctId.split('=')[1];
        action.setParams({
            acctId: acctId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var data = response.getReturnValue();
               // console.log("response:" + data);
                component.set("v.isVIPAcct", data.isVIPAcct);
        		component.set("v.isManagedAcct", data.isManagedAcct);
            }
        });
        
        $A.enqueueAction(action);
        component.set("v.isLoaded", true);
        
    },
})