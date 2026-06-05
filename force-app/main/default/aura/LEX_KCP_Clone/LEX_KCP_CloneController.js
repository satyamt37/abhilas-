({
	doInit : function(component, event, helper) {
		//get case types
        var getCaseTypes = component.get('c.getCaseTypes');
        
        getCaseTypes.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            component.set('v.caseTypes',results);
        })
        $A.enqueueAction(getCaseTypes);
	},
	clone : function(component, event, helper) {
		var kcpActivityPlanId = component.get('v.recordId');
		var selectedCaseType = component.get('v.newKCPName');

		var cloneWithActivities = component.get('c.cloneWithActivities');
		cloneWithActivities.setParams({
	      "clonedFromId": kcpActivityPlanId,
	      "newKCPName": selectedCaseType		      
	    });
	    cloneWithActivities.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            if(results.isSuccess){
            	var navEvt = $A.get("e.force:navigateToSObject");
			    navEvt.setParams({
			      "recordId": results.message     
			    });
			    navEvt.fire();
            }
            else{
            	//show error message
            	var errorToast = $A.get("e.force:showToast");
		        resultsToast.setParams({
		            "type": "Error",
		            "mode": "dismissible",
		            "title": "",
		            "message": results.message,
		            "duration": "10000"
		        });
		        resultsToast.fire(); 
		    }
        })
        $A.enqueueAction(cloneWithActivities);
	},
	navigateToKCPActivityPlan: function(component, event, helper) {
		var kcpActivityPlanId = component.get('v.recordId');
		var navEvt = $A.get("e.force:navigateToSObject");
	    navEvt.setParams({
	      "recordId": kcpActivityPlanId      
	    });
	    navEvt.fire();	
	}
})