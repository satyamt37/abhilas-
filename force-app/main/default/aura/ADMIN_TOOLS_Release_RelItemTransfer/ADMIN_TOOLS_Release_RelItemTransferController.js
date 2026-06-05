({
    doInit: function(component, event, helper) {
        var recId = component.get('v.releaseItemId');
        var tempList = component.get('v.listReleases');
        var checkReleases = component.get("c.getReleases");
        checkReleases.setParams({
            recID: recId
        })
        checkReleases.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var relResponse = response.getReturnValue();
                //console.log('Response: '+relResponse);
                if (relResponse != ''){
                    for (var rel in relResponse) {
                        tempList.push(relResponse[rel]);
                    }
                    component.set('v.listReleases', relResponse);
                    component.set("v.listDefault", "Choose One...");
                    component.find("tReas").set("v.required", true);
                    
                }else{
                    component.set("v.listDefault", "No Future Releases");
                    component.find("relName").set("v.disabled", true);
                    component.find("tReas").set("v.disabled", true);
                }
            }
        });
        $A.enqueueAction(checkReleases);  
    },
    relSelected:function(component, event, helper){
        component.set('v.boolRelSelected', true);
        //console.log('Release: '+event.getSource().get('v.value'));
        component.set('v.stringRel', event.getSource().get('v.value'));        
    },
    
    relReasoned:function(component, event, helper){
        component.set('v.boolRelReason', true);        
    },
    
    transferRelItem: function(component, event, helper) {
        component.set('v.boolRelSelected', false);
        component.set('v.boolRelSelectedTransfered', true);
        var tReason = component.find("tReas").get("v.value");
        
        var recId = component.get('v.releaseItemId');
        var relId = component.get('v.stringRel');
        //console.log('Release: '+relId);
        
 		var transRelItem = component.get("c.relItemTransfer");
        transRelItem.setParams({
            'recID':	recId,
            'relID': 	relId,
            'strReason': tReason
        });
        transRelItem.setCallback(this, function(response) {
            var state = response.getState();
            //console.log('State: '+state);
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
        $A.enqueueAction(transRelItem);        
    }
})