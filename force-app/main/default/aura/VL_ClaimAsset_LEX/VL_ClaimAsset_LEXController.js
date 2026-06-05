({
	init : function(component, event, helper) {
        component.set("v.notificationMessage", 'Working...');
        var action = component.get("c.callVLClaimAsset");
        action.setParams({"theId": component.get("v.recordId")});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if(component.isValid() && state == "SUCCESS"){
        		component.set("v.notificationMessage", 'Done. You can close the window.');
            } else {
                var errs = response.getError();
                if(errs){
                    if(errs[0] && errs[0].message){
                        //console.log("Error message: " + errs[0].message);
                    }else{
                        //console.log("Unknown error");
                    }
                }
            }

        });
        $A.enqueueAction(action);
	},
    
    closeWindow : function(component, event, helper) {
        $A.get('e.force:refreshView').fire();
    	$A.get("e.force:closeQuickAction").fire();
    }
})