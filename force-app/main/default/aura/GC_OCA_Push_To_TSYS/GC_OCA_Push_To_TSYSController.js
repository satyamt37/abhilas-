({
    handlePushToTSYS: function(component, event, helper) {
        let ocaObjectId = component.get("v.ocaObjectId");
        component.set("v.isButtonDisabled", true);

        if (!ocaObjectId) {
            alert("OCA Object ID is required.");
            return;
        }

        let action = component.get("c.pushToTSYS");
        action.setParams({ ocaObjectId: ocaObjectId });

        action.setCallback(this, function(response) {
            let state = response.getState();
             setTimeout(function() {
                    component.set("v.isButtonVisible", false);
                }, 10000);
            if (state === "SUCCESS") {
                //alert("Push To TSYS Callout Successfull.");
               
            } else {
                let errors = response.getError();
                let message = (errors && errors[0] && errors[0].message) || "Unknown error";
                alert("Error: " + message);
            }
        });

        $A.enqueueAction(action);
    }
});