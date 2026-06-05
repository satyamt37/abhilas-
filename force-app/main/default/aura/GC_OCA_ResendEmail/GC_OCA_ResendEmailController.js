({
resendEmail : function (component, event, helper) {

    	var resendEmailAction = component.get("c.resendCoApEmail");
        // var owner = component.get("v.recordId");
        var owner = component.get('v.resendEmailOwner');

        //console.log('owner = ' + JSON.stringify(owner));
	
    
    resendEmailAction.setParams({
			owner: owner
		});
    
    
		resendEmailAction.setCallback(this, function(response) {
			var state = response.getState();
            if (state === "SUCCESS") {
                
      var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Success",
            "mode": "dismissible",
            "title": "Email",
            "message": " The email Sent successfully"
        });
                
        resultsToast.fire();
              var dismissActionPanel = $A.get("e.force:closeQuickAction");
                  dismissActionPanel.fire();
                //console.log('updated');
            }
        });
		$A.enqueueAction(resendEmailAction);
    }
})