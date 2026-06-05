({
	saveRecord : function(component, helper, redirect) {
		var activityNameValue = component.get('v.activityName');
		var activitySequenceValue = component.get('v.activitySequence');
		var kcpActivityPlanId = component.get('v.recordId');

		if(kcpActivityPlanId != null){
			//validate that all form fields are good
			var formElements = component.find('kcpactivitydata');
			var allValid = true;

			if(Array.isArray(formElements)){
			
				allValid = formElements.reduce(function (validSoFar, inputCmp) {
	            inputCmp.showHelpMessageIfInvalid();
	            return validSoFar && inputCmp.get('v.validity').valid;
	        	}, true);
			}
			if(allValid){
				component.set('v.processing', true);
				var insertNewKCPAction = component.get('c.insertNewKCP');
				insertNewKCPAction.setParams({
			      "kCPPlanId": kcpActivityPlanId,
			      "activityName":activityNameValue,
			      "sequence":activitySequenceValue
			    });

		        insertNewKCPAction.setCallback(this, function(actionResult) {
		        	component.set('v.processing', false);
		            var results = actionResult.getReturnValue();
		            if(results.isSuccess){
		            	$A.get('e.force:refreshView').fire(); 
		            	helper.showSuccess('record created');
		            	//navigate to newly created activity
		            	if(redirect){
		            		var navEvt = $A.get("e.force:navigateToSObject");
					        navEvt.setParams({					      
					            "recordId": results.message
					        });
					        navEvt.fire();
		            	}
		            	//reset form values
		            	else{
		            		component.set('v.activityName', null);
		            		component.set('v.activitySequence', null);
		            	}
		            }
		            else{
		            	helper.showError(results.message);
		            }
		            
		        });
		        $A.enqueueAction(insertNewKCPAction); 
			}
		}
	},
	closeDialog : function(){
		$A.get("e.force:closeQuickAction").fire();
	},
	showError: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Error",
            "mode": "dismissible",
            "title": "",
            "message": message,
            "duration" :"5000"
        });
        resultsToast.fire();    
    },
    showSuccess: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "success",
            "mode": "dismissible",
            "title": "",
            "message": message,
            "duration" :"5000"
        });
        resultsToast.fire();    
    }
})