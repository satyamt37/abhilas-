({
	doInit : function(component, event, helper){
		component.set('v.showConfirmDialog', true);
	},
    
    handleConfirmDialogYes : function(component, event, helper) {
        //console.log('Yes');
        component.set('v.showConfirmDialog', false);
        component.set('v.showRelClosingStatus', true);
        var recId = component.get('v.recordId');
        //console.log(recId);
        var delAllComps = component.get("c.relClose");
        delAllComps.setParams({
            relItemID: recId,
            deleteType:'All'
        })
        delAllComps.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set('v.showRelClosingStatus', false);
                var userRecordResponse = response.getReturnValue();
                //console.log('Response: '+userRecordResponse);
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    mode: 'dismissible',
                    message: 'required message',
                    messageTemplate: '{0} {1}',
                    messageTemplateData: ['Action: ', {
                        label: userRecordResponse
                    }],                                         
                    type:'success'
                });
                
                toastEvent.fire();
                $A.get('e.force:refreshView').fire();
                
            }else if(state === "ERROR"){
                component.set('v.showRelClosingStatus', false);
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
        $A.enqueueAction(delAllComps)
        
    },
    
    handleConfirmDialogNo : function(component, event, helper) {
        //console.log('No');
        component.set('v.showConfirmDialog', false);
    }
    
})