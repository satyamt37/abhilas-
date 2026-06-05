({
	doInit : function(component, event, helper) {
        let accountRecordId = component.get("v.recordId");
        // console.log('accountRecordId@@@' + accountRecordId);
     	
        var action = component.get("c.validatePrepaidAccount");
        action.setParams({
            accountId :accountRecordId
        })
        action.setCallback(this, function(response) {
            // console.log('response@@@'+ response); 
            var state = response.getState();
            var responseVal = response.getReturnValue();
         
           // console.log('state@@@'+ state);            
           // console.log(responseVal);            
            
            var isSuccess = false;
            
            if (state === "SUCCESS") {
                var title = '';
                var type = '';
                if(responseVal == 'VAN already exists.'){
                	title = 'Error'; 
                    type = 'Error';
                }
                else{
                    title =  'Prepaid Button';
                    type = 'success';
                    isSuccess = true;
                }  
                
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": title,
                    "message": responseVal,
                    "type": type
                });
                toastEvent.fire();
                 $A.get("e.force:closeQuickAction").fire();
                
                if(isSuccess){
                    helper.callPrepaidAccount(component, event, helper,accountRecordId); 
                }
               
            }
            else{
                var toastEvent1 = $A.get("e.force:showToast");
                toastEvent1.setParams({
                    "title": 'Error',
                    "message": responseVal,
                    "type": "error"
                });
                toastEvent1.fire();
            }
        });
      
        $A.enqueueAction(action);
        
	},
    
    doneRendering: function(cmp, event, helper) {
        $A.get("e.force:closeQuickAction").fire();
    }
})