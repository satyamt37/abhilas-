({
    onRecordLoaded: function (component, event, helper) {
        var flag;
        var action = component.get("c.handleGetActivity");
        action.setParams({
            "acctID": component.get("v.recordId")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                //var res = response.getReturnValue();
                var resultTitle  = response.getReturnValue()['resultTitle'];
                var resultStatus  = response.getReturnValue()['resultStatus'];
                var resultMsg  = response.getReturnValue()['resultMsg'];
                if(resultStatus === 'success'){
                	var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "" + resultTitle,
                        "message": "" + resultMsg,
                        "type": "Success",
                        "mode": "sticky"
                    });
                    toastEvent.fire();
                    //$A.get('e.force:refreshView').fire();
                    $A.get("e.force:closeQuickAction").fire();
                } else {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "" + resultTitle,
                        "message": "" + resultMsg,
                        "type": "Error",
                        "mode": "sticky"
                    });
                    toastEvent.fire();
                    $A.get("e.force:closeQuickAction").fire();
                }
                $A.get('e.force:refreshView').fire();
                
            } else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                     //   console.log("Error message: " + 
                    //              errors[0].message);
                    }
                } else {
                   // console.log("Unknown Error");
                }
            }
            
        });
        $A.enqueueAction(action);
    },
})