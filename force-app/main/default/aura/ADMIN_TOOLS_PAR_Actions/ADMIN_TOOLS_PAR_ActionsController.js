({  
    showConfirmModal : function(component,event){
        var actType = event.getSource().get("v.name");
        component.set('v.conDialogMsg', "Are you sure you want to " + actType + " the Access Request?");
        component.set('v.conDialogType', actType);
        component.set('v.showConfirmDialog', true);
        var recId = component.get('v.recordId');
        //console.log(recId);
    },
    
    handleConfirmDialogYes : function(component, event, helper) {
        //console.log('Yes');
        component.set('v.showConfirmDialog', false);
        var recId = component.get('v.recordId');
        var actType = component.get('v.conDialogType');
        //console.log(recId);
        var subAction = component.get("c.parAction");
        subAction.setParams({
            recID: recId,
            actionType: actType
        })
        subAction.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var userRecordResponse = response.getReturnValue();
                //console.log('Response: '+userRecordResponse);
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    mode: 'dismissible',
                    message: 'required message',
                    messageTemplate: '{0} {1}',
                    messageTemplateData: ['Component Action: ', {
                        label: userRecordResponse
                    }],                                         
                    type:'success'
                });
                
                toastEvent.fire();
                $A.get('e.force:refreshView').fire();
                
            }else if(state === "ERROR"){
                var errors = response.getError();
                let toastParams = {
                    title: "Error",
                    message: "Unknown error", // Default error message
                    type: "error"
                };
                // Pass the error message if any
                if (errors && Array.isArray(errors) && errors.length > 0) {
                    toastParams.message = errors[0].message;
                }
                // Fire error toast
                let toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams(toastParams);
			    toastEvent.fire();
        	}
        });
        $A.enqueueAction(subAction)
        
    },
    
    handleConfirmDialogNo : function(component, event, helper) {
        //console.log('No');
        component.set('v.showConfirmDialog', false);
    }
})