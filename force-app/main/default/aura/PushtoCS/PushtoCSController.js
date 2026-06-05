({
	init : function(component, event, helper) {
         alert($A.get("$Label.c.CS_Opp_Update_Wait_Msg"));
		var action = component.get("c.OnloadReq");
		action.setParams({
            "recId": component.get("v.recordId")
        });
         debugger;
       
        action.setCallback(this, function(response) {
            var state = response.getState();
            debugger;
           // alert(state);
            if(state == 'SUCCESS') {
                var response = response.getReturnValue();
                if(response.IsError == true)
                {
                   debugger;  
                      helper.showErrorToast(component, event, helper,response.strMsg);
                    $A.get("e.force:closeQuickAction").fire();
                     
                }
                else
                {
                    helper.showSuccessToast(component, event, helper,response.strMsg);
                     $A.get("e.force:closeQuickAction").fire();
                      $A.get('e.force:refreshView').fire();
                    
                }
                
            }
        });
        $A.enqueueAction(action); 
        
	}
})