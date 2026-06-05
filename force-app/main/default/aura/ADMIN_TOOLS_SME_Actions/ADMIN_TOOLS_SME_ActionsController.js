({    
    doInit : function(component, event, helper){
        var smeInfo = component.get("c.getUserPerm");
        smeInfo.setParams({
            'actionReq': 'SME'
        });
        smeInfo.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var recDataResponse = response.getReturnValue();
                //console.log('Message: '+recDataResponse);
                component.set('v.recUserId',recDataResponse);                       
            }
        });
        $A.enqueueAction(smeInfo);
    },    
    
    showAnswerModal : function(component,event){
        var uid = component.get("v.recUserId");
        if(uid!="Access Denied"){
            component.set('v.showAnswerDialog', true);
        }else {
            component.set('v.showAccessDenied', true);
        }
    },
    
    showRelateModal : function(component,event){
        var uid = component.get("v.recUserId");
        if(uid!="Access Denied"){
            component.set('v.showRelateDialog', true);
        }else {
            component.set('v.showAccessDenied', true);
        }
    },
    
    showCanResModal : function(component,event){
        component.set('v.msgType', event.getSource().get('v.name'));
        component.set('v.showConfirmDialog', true);
    },
    
    handleConfirmDialogYes : function(component,event){        
        var rid = component.get("v.recordId");
        var actionType = component.get("v.msgType");
        var smeUpdate = component.get("c.smeAction");
        smeUpdate.setParams({
            'recID': rid,
            'actionStatus': actionType
        });
        smeUpdate.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var recDataResponse = response.getReturnValue();
                //console.log('Message: '+recDataResponse);
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    mode: 'dismissible',
                    message: 'required message',
                    messageTemplate: '{0} {1}',
                    messageTemplateData: ['Component Action: ', {
                        label: recDataResponse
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
        $A.enqueueAction(smeUpdate);
        component.set('v.showConfirmDialog', false);
    },    
    
    handleSubmit : function(component,event,helper){ // This is to handle the functionality upon clicking 'Save'.
        var aid = event.getSource().getLocalId();
        //console.log('Event: '+aid);
        
        var dtNow = new Date();     
        
        
        //Initiate spinner to show processing request
        event.preventDefault();
        //retrieve field values from the component
        var fields = event.getParam('fields');
        //Add the account ID to the form for submitting to relate the account to the new record
        fields['Answer_Date__c'] = dtNow.toISOString();
        fields['Status__c'] = "Answered";
        
        //console.log('fields:::'+JSON.stringify(fields));
        component.find(aid).submit(fields);
        
    },
    
    handleSuccess : function(component,event,helper){ // This function is for handling success ob form submittal
        var record = event.getParam("response");
        //console.log('response:::'+JSON.stringify(record));
        component.set('v.showAnswerDialog', false);
        component.set('v.showRelateDialog', false);
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Success!",
            "message": "The Answer has been submitted!"
        });        
        toastEvent.fire();
        $A.get('e.force:refreshView').fire();
    },
    
    handleErrors : function(component,event,helper){
        //console.log('error:'+JSON.stringify(event.getParam('error')));
    },
    
    handleCancel : function(component, event, helper) {
        //console.log('No');
        component.set('v.showAnswerDialog', false);
        component.set('v.showRelateDialog', false);
        component.set('v.showAccessDenied', false);
        component.set('v.showConfirmDialog', false);
    }
})