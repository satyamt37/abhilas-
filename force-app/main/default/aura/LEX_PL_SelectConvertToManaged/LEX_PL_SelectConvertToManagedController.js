/**
 * @log
 * -----------------------------------------------------------------------------
 * Date     Developer       Description
 * -----------------------------------------------------------------------------
 * 12/10/19 fusteeb         ALM
 */
({
    
    onInit : function(component, event, helper) {
        var action = component.get("c.getUserVLAccess");
        action.setCallback(this, function(response) {
            helper.hideSpinner(component, "v.isSpinner");
            var state = response.getState();
            if (state === "SUCCESS") {
                var userVLAccess = response.getReturnValue();
                //alert('UserVLAccess'  + userVLAccess); 
                if(userVLAccess > 0 ){
                    component.set("v.userVLAccess", true);
                     var updateAction = component.get('c.doUpdate');
        			$A.enqueueAction(updateAction);
                } else {
                    helper.postToast(component, "User does not have access to convert", "error", "dismissable");
                    $A.get("e.force:closeQuickAction").fire();
                }
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    for(var i = 0; i < errors.length; i++){
                        helper.postToast(component, errors[i].message, "error", "dismissable");
                    }
                }
                else {
                    console .log("Unknown error");
                }
            }
        });
        helper.showSpinner(component, "v.isSpinner");
        $A.enqueueAction(action);
    },
 
	doUpdate : function(component, event, helper){
     	var currentAssetValue = component.get("v.assetRecord");
        var action = component.get("c.selectCheckbox");
		//alert(currentAssetValue.Id);
        action.setParams({
            asst: currentAssetValue
        });

        var toastMessage = $A.get("$Label.c.PL_QueuedForConvert");
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title: "Success",
            message: toastMessage,
            type: "success"
        });
        toastEvent.fire();

        $A.enqueueAction(action);
        $A.get("e.force:closeQuickAction").fire();
	},
    
    onCancel : function(component, event, helper){
        $A.get("e.force:closeQuickAction").fire();
    },
})