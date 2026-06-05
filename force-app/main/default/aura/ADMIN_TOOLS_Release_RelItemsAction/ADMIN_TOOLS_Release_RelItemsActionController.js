({
    showModal : function(component,event){
        var actionType = event.getSource().get('v.name');
        var header = 'Add Components to Release Item';
        $A.createComponent(
            'c:ADMIN_TOOLS_Release_CompCreate', // To open up the pop-up component when the 'New' button is clicked.
            {
                releaseItemId:component.get('v.recordId'),
            },
            function(createdComponent,status,errorMessage){
                if(status === 'SUCCESS'){
                    createdComponent.find('overlayLib').showCustomModal({
                        header:header,
                        body:createdComponent,
                        showCloseButton:true // To display the 'X' button to close the pop-up component.
                    });
                }else if(status === 'INCOMPLETE'){
                    //console.log('No response from server or client is offline.');
                }else{
                    //console.log('Component Create Error: ' + errorMessage);
                }
            }
        ); 
    },
    
    showUploadModal : function(component,event){
        var actionType = event.getSource().get('v.name');
        var header = 'Upload Components';
        $A.createComponent(
            'c:ADMIN_TOOLS_Release_CompUpload', // To open up the pop-up component when the 'New' button is clicked.
            {
                releaseItemId:component.get('v.recordId'),
            },
            function(createdComponent,status,errorMessage){
                if(status === 'SUCCESS'){
                    createdComponent.find('overlayLib').showCustomModal({
                        header:header,
                        body:createdComponent,
                        showCloseButton:true // To display the 'X' button to close the pop-up component.
                    });
                }else if(status === 'INCOMPLETE'){
                    //console.log('No response from server or client is offline.');
                }else{
                    //console.log('Component Create Error: ' + errorMessage);
                }
            }
        ); 
    },
    
    showTransferModal : function(component,event){
        var actionType = event.getSource().get('v.name');
        var header = 'Transfer Release Item';
        $A.createComponent(
            'c:ADMIN_TOOLS_Release_RelItemTransfer', // To open up the pop-up component when the 'New' button is clicked.
            {
                releaseItemId:component.get('v.recordId'),
            },
            function(createdComponent,status,errorMessage){
                if(status === 'SUCCESS'){
                    createdComponent.find('overlayLib').showCustomModal({
                        header:header,
                        body:createdComponent,
                        showCloseButton:true // To display the 'X' button to close the pop-up component.
                    });
                }else if(status === 'INCOMPLETE'){
                    //console.log('No response from server or client is offline.');
                }else{
                    //console.log('Release Item Transfer Error: ' + errorMessage);
                }
            }
        ); 
    },
    
    showCheckConModal : function(component, event, helper) {
        //console.log('Yes');
        component.set('v.showConScanStatus', true);
        var recId = component.get('v.recordId');
        //console.log(recId);
        var delAllComps = component.get("c.compCompareProcess");
        delAllComps.setParams({
            recID: recId
        })
        delAllComps.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var userRecordResponse = response.getReturnValue();
                //console.log('Response: '+userRecordResponse);
                var toastEvent = $A.get("e.force:showToast");
                component.set('v.showConScanStatus', false);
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
                component.set('v.showConScanStatus', false);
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
    
    showDeleteAllModal : function(component,event){
        component.set('v.showConfirmDialog', true);
        var recId = component.get('v.recordId');
        //console.log(recId);
    },
    
    handleConfirmDialogYes : function(component, event, helper) {
        //console.log('Yes');
        component.set('v.showConfirmDialog', false);
        component.set('v.showCompDelStatus', true);
        var recId = component.get('v.recordId');
        //console.log(recId);
        var delAllComps = component.get("c.compDelete");
        delAllComps.setParams({
            relItemID: recId,
            deleteType:'All'
        })
        delAllComps.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set('v.showCompDelStatus', false);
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
                component.set('v.showCompDelStatus', false);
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