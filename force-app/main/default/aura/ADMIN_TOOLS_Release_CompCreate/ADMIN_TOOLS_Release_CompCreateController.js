({     
    onTextChange: function(component, event, helper) {
        //get the value of select option
        var controllerId = event.getSource().getLocalId();
        var controllerValue = event.getSource().get("v.value");
        component.set("v."+controllerId,controllerValue)
    },
    
    onRadioChange: function(component, event, helper) {
        //get the value of select option
        var radioId = event.getSource().getLocalId();
        var radioValue = event.getSource().get("v.value");
        if(radioValue=='single'){
            component.set('v.boolRadSing', true);
            component.set('v.boolRadList', false);
        }
        if(radioValue=='list'){
            component.set('v.boolRadSing', false);
            component.set('v.boolRadList', true);
        }
        var changeValue = event.getParam("value");
        component.set('v.radSelection',changeValue);
    },
    
    clickSubmit : function(component, event, helper){
        var recId = component.get('v.releaseItemId');
        var cType = component.get('v.aiCompType');
        var formType=component.get('v.radSelection');
        var cBlob;
        //console.log('format type: '+formType);
        
        if(formType=='single'){
            //var cType = component.find("aiCompType").get("v.value");
            var cComponent = component.get('v.aiCompComponent');
            //var cComponent = component.find("aiCompComponent").get("v.value");
            var cFilePath = component.get('v.aiCompFilePath');
            //var cFilePath = component.find("aiCompFilePathe").get("v.value");
            var cAction = component.get('v.aiCompAction');
            //var cAction = component.find("aiCompAction").get("v.value");
            cBlob = cType +','+cComponent+','+cFilePath+','+cAction;
            //console.log('RelId: '+recId);
        	//console.log('cBlob: '+cBlob);
        }
        
        if(formType=='list'){
            cBlob = component.get('v.aiCompList');
            //console.log('RelId: '+recId);
            //console.log('cBlob: '+cBlob);
        }
        
        
        var submitComp = component.get("c.importCSV");
        submitComp.setParams({
            'recID': 	recId,
            'listType': 'List',
            'subComp':	cBlob
        });        
        submitComp.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var userRecordResponse = response.getReturnValue();
                //console.log('Response: '+userRecordResponse);
                component.find('overlayLib').notifyClose();
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    mode: 'dismissible',
                    message: 'required message',
                    messageTemplate: '{0} {1}',
                    messageTemplateData: ['Component Creation ', {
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
        $A.enqueueAction(submitComp);
        
        
    }    
})