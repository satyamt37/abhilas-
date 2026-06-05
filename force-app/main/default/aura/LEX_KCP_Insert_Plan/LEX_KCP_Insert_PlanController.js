({
	doInit : function(component, event, helper) {
		//get field labels
        var getFieldLabels = component.get('c.getFieldLabels');
        getFieldLabels.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            component.set('v.fieldLabels',results);
        })
        $A.enqueueAction(getFieldLabels); 

        //get activity Name picklist values   
        var getActivityNameTypes = component.get('c.getActivityNameTypes');
        getActivityNameTypes.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            component.set('v.activityNameTypes',results);
        })
        $A.enqueueAction(getActivityNameTypes); 
	},
	saveRecord : function(component, event, helper) {
		helper.saveRecord(component, helper, true);
	},
	saveRecordAndNew : function(component, event, helper) {
		helper.saveRecord(component, helper, false);
	},
	closeDialog : function(component, event, helper) {
		helper.closeDialog();
	}
})