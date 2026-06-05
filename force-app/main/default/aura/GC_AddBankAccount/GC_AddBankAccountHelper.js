({
    postToast: function (component, variant, message){
        if (!variant) variant = "error";
        var notlib = component.find('notifLib');
        component.find('notifLib').showToast({
            "message": message,
            "variant": variant,
            "mode": "sticky"
        });
    },
    redirectToManageBankAccountPage: function(component) {
        var contractIdParam = "contractId=" + component.get("v.recordId");
        var url = "/gc-manage-bank-accounts?" + contractIdParam;

        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url" : url
        });
        urlEvent.fire();
    },
})