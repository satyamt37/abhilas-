({
    showNewRelItemModal : function(component,event){
        var actionType = event.getSource().get('v.name');
        var header = 'New Release Item';
        $A.createComponent(
            'c:ADMIN_TOOLS_Release_RelItemCreate', // To open up the pop-up component when the 'New' button is clicked.
            {
                recId:component.get('v.recordId'),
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
                    //console.log('Release Item Create Error: ' + errorMessage);
                }
            }
        ); 
    },
    
    showCloseModal : function(component,event){
        var action = event.getSource().get('v.name');
        
        if(action=='Generate'){
            component.set('v.confirmMSG', 'Are you sure you want to generate a Component list?');
        } else {
            component.set('v.confirmMSG', 'Are you sure you want to close this Release and Release Items?');
        }
        component.set('v.showConfirmDialog', true);
    },
    
    handleConfirmDialogYes : function(component, event, helper) {
        var action = event.getSource().get('v.name');
        var recId = component.get('v.recordId');
        
        //console.log('Action: '+action);
        //console.log('Rel ID: '+recId);
        //console.log('Yes');
        component.set('v.showConfirmDialog', false);
        
        if(action=='Generate'){
            component.set('v.statusHeader', 'Generate Components');
            component.set('v.statusAction', 'Generating Components...');
            component.set('v.showRelClosingStatus', true);
            var genAllComps = component.get("c.genComps");
            genAllComps.setParams({
                relID: recId
            })
            genAllComps.setCallback(this, function(response) {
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
            $A.enqueueAction(genAllComps)
        } else {
            var delAllComps = component.get("c.genComps");
            component.set('v.statusHeader', 'Release Closure');
            component.set('v.statusAction', 'Closing Release...');
            component.set('v.showRelClosingStatus', true);
            delAllComps.setParams({
                relID: recId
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
        }
    },
    
    handleConfirmDialogNo : function(component, event, helper) {
        //console.log('No');
        component.set('v.showConfirmDialog', false);
    }
    
})