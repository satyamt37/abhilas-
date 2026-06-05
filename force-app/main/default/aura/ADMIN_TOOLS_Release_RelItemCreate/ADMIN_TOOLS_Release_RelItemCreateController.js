({
    doInit : function(component, event, helper){
        var recId = component.get('v.recId');        
        var recInfo = component.get("c.getUserInfo");
        recInfo.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var recDataResponse = response.getReturnValue();
                //console.log('User ID: '+recDataResponse);
                component.set('v.recUserId',recDataResponse);
                component.set('v.recRelId',recId);
            }
        });
        $A.enqueueAction(recInfo);
    },
    
    
    handleSubmit : function(component,event,helper){ // This is to handle the functionality upon clicking 'Save'.
        //Initiate spinner to show processing request
        event.preventDefault();
        //retrieve field values from the component
        var fields = event.getParam('fields');
        
        //console.log('fields:::'+JSON.stringify(fields));
        component.find('RelItem_Record').submit(fields);
        
    },
    
    handleSuccess : function(component,event,helper){ // This function is for handling success ob form submittal
        var record = event.getParam("response");
        //console.log('Rec ID: '+record.id);
        //console.log('response:::'+JSON.stringify(record));
        
        component.find('overlayLib').notifyClose();
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Success!",
            "message": "The Release Item has been created!"
        });        
        toastEvent.fire();
        $A.get('e.force:refreshView').fire();
    },
    
    handleErrors : function(component,event,helper){
        //console.log('error:'+JSON.stringify(event.getParam('error')));
    },
})