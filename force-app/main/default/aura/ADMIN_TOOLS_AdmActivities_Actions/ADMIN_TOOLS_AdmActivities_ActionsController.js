({
	doInit: function(component, event, helper) {
  		var recId = component.get('v.recordId');
        var getRecordInfo = component.get("c.getAdmActRecordInfo");
        getRecordInfo.setParams({
            recID: recId            
        })
        getRecordInfo.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var recResponse = response.getReturnValue();
                component.set('v.stringRecTypeName', recResponse.recTypeName);
                if(recResponse.recTypeName!='User Record Transfer'){
                    component.set('v.boolCompButtons', true);                    
                }
                             
                if(recResponse.recTypeName=='User Record Transfer'){
                    component.set('v.stringRecTransType', recResponse.recTransType);
                    component.set('v.boolRecTransfer', true);
                    if(recResponse.recTransType=='All Records'){
                        component.set('v.boolAllRecs', true);                    
                    }
                    if(recResponse.recTransType=='Accounts Provided'){
                        component.set('v.boolRecProvided', true);                    
                    }
                    component.set('v.idPrevOwnerId', recResponse.recPrevOwner);
                    component.set('v.stringPrevOwnerName', recResponse.recPrevOwnerName);
                    component.set('v.idNewOwnerId', recResponse.recNewOwner);
                    component.set('v.stringNewOwnerName', recResponse.recNewOwnerName);                    
                }             
            }
        });
        $A.enqueueAction(getRecordInfo);
    },
    refreshCSV: function(component, event, helper) {
        var recId = component.get('v.recordId');
        var tempList = component.get('v.listRecAttachment');
        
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
                component.set('v.listRecAttachment', tempList);
                if (response.getReturnValue()!=null){
                    component.set('v.boolCSVUploaded', true);
                }
            }
        });
        $A.enqueueAction(checkAttach);  
    },
    csvSelected:function(component, event, helper){
        component.set('v.boolCSVSelected', true);
		component.set('v.stringCsvFileName', component.find("csvFileName"));        
    },
    
    selectCSV: function(component, event, helper) {
        component.set('v.boolRecProvided', false);
        var recId = component.get('v.recordId');
        var csvNameFile = component.get('v.stringCsvFileName');
        
 		var getRecs = component.get("c.getSelectRecords");
        getRecs.setParams({
                csvName: csvNameFile,
            	recID:	recId
            })
        getRecs.setCallback(this, function(response) {
            var state = response.getState();
            //console.log('State: '+state);
            if (state === "SUCCESS") {
                var userRecordResponse = response.getReturnValue();
                //console.log('Response: '+userRecordResponse);
                component.set('v.intAccountCount', userRecordResponse.recAccountCount);
                component.set('v.intOpptsCount', userRecordResponse.recOpptsCount);
                component.set('v.intContactCount', userRecordResponse.recContactCount);
                component.set('v.intSalesToolsCount', userRecordResponse.recSalesToolsCount);
            }
        });
        $A.enqueueAction(getRecs);
        component.set('v.boolShowCounts', true);        
    },
    
    
    seeRecords: function(component, event, helper) {
        var userId = component.get('v.idPrevOwnerId');
        var userName = component.get('v.stringPrevOwnerName');
        var recId = component.get('v.recordId');
        //console.log('idPrevOwnerId: '+userId);
        var getRecs = component.get("c.getAllRecords");
        getRecs.setParams({
                userID: userId,
            	userName:	userName,
            	recID:	recId
            })
        getRecs.setCallback(this, function(response) {
            var state = response.getState();
            //console.log('State: '+state);
            if (state === "SUCCESS") {
                var userRecordResponse = response.getReturnValue();
                //console.log('Response: '+userRecordResponse);
                component.set('v.intAccountCount', userRecordResponse.recAccountCount);
                component.set('v.intOpptsCount', userRecordResponse.recOpptsCount);
                component.set('v.intContactCount', userRecordResponse.recContactCount);
                component.set('v.intSalesToolsCount', userRecordResponse.recSalesToolsCount);
            }
        });
        $A.enqueueAction(getRecs);
        component.set('v.boolShowCounts', true);
    },
    recTransfer: function(component, event, helper){
        var userOldId = component.get('v.idPrevOwnerId');
        var userOldName = component.get('v.stringPrevOwnerName');
        var userNewId = component.get('v.idNewOwnerId');
        var userOldName = component.get('v.stringNewOwnerName');
        var recId = component.get('v.recordId');
        var recTrans = component.get("c.transferRecs");
        recTrans.setParams({
                userOldID: userOldId,
            	userNewID:	userNewId,
            	userOldName: userOldName,
            	recID:	recId
            })
        recTrans.setCallback(this, function(response) {
            var state = response.getState();
            //console.log('State: '+state);
            if (state === "SUCCESS") {
                var recTransResponse = response.getReturnValue();
            }
        });
        $A.enqueueAction(recTrans);                    
    },
    clickCancel: function(component, event, helper){
        var reset = component.get('c.doInit');
        $A.enqueueAction(reset);//reset the fields back to their default values
        component.set('v.boolShowCounts', false);
                    
    },
    showModal : function(component,event){
        var actionType = event.getSource().get('v.name');
        var contactRecord;
        var header = 'Add Components to Release Item';
        $A.createComponent(
            'c:ADMIN_TOOLS_Incident_CompCreate', // To open up the pop-up component when the 'New' button is clicked.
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
        var contactRecord;
        var header = 'Upload Components';
        $A.createComponent(
            'c:ADMIN_TOOLS_Incident_CompUpload', // To open up the pop-up component when the 'New' button is clicked.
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