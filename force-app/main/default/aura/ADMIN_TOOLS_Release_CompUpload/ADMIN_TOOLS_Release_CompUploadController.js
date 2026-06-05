({
	doInit: function(component, event, helper) {
        var recId = component.get('v.releaseItemId');
        var tempList = component.get('v.listRecAttachment');
        component.set('v.boolCSVSelectedUploaded', false);
        var checkAttach = component.get("c.getAttachments");
        checkAttach.setParams({
                recID: recId
            })
        checkAttach.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var attResponse = response.getReturnValue();
                //console.log('Response: '+attResponse);
                for (var att in attResponse) {
                    tempList.push(attResponse[att]);
                }
                component.set('v.listRecAttachment', attResponse);
                if (response.getReturnValue()!=null){
                    component.set('v.boolCSVUploaded', true);
                }
            }
        });
        $A.enqueueAction(checkAttach);  
    },
    csvSelected:function(component, event, helper){
        component.set('v.boolCSVSelected', true);
        //console.log('CSV: '+event.getSource().get('v.value'));
		component.set('v.stringCsvFileName', event.getSource().get('v.value'));        
    },
    
    selectCSV: function(component, event, helper) {
        component.set('v.boolCSVSelected', false);
        component.set('v.boolCSVSelectedUploaded', true);
        
        
        var recId = component.get('v.releaseItemId');
        var csvFileId = component.get('v.stringCsvFileName');
        //console.log('CSV: '+csvFileId);
        
 		var importComps = component.get("c.importCSV");
        importComps.setParams({
            'recID':	recId,
            'docID': csvFileId,
            'listType': 'CSV'
        });
        importComps.setCallback(this, function(response) {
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
        $A.enqueueAction(importComps);        
    }
})