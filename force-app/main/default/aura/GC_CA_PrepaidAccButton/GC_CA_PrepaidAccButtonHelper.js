({
	callPrepaidAccount : function(component, helper, event,accountRecordId) {
        var action = component.get("c.callPrepaidAccount");
        action.setParams({
            accountId :accountRecordId
        })
        action.setCallback(this, function(response) {
           // console.log('response@@@'+ response); 
            var state = response.getState();
            var responseVal = response.getReturnValue();
         
           // console.log('state@@@'+ state);  
        });
      
        $A.enqueueAction(action);
    }
})