({
    openConfirmDeletePayment: function(component, event, helper, row) {
        component.set('v.actionObject',row);
        component.set("v.openConfirmationDialog",true)
    },

    postToast: function (component, variant, message, mode){
        if (!variant) variant = "error";
        var notlib = component.find('notifLib');
        notlib.showToast({
            "message": message,
            "variant": variant,
            "mode": mode
        });
    },
})