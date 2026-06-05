({
	doInit : function(component, event, helper){
		var recId = component.get('v.recId');        
        var recInfo = component.get("c.getRecordInfo");
        recInfo.setParams({
            'recID': 	recId,
            'actionReq': 'PAR'
        });
        recInfo.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var recDataResponse = response.getReturnValue();
                //console.log('Record Type ID: '+recDataResponse.recTypeId);
                //console.log('User ID: '+recDataResponse.userId);
                //console.log('Object Name: '+recDataResponse.objName);
                //console.log('Queue ID: '+recDataResponse.queueId);
                //console.log('Change Note: '+recDataResponse.changeNote);
                //console.log('Admin Duration: '+recDataResponse.adminDuration);
                
                component.set('v.recTypeId',recDataResponse.recTypeId);
                component.set('v.recObjName',recDataResponse.objName);
                component.set('v.recUserId',recDataResponse.userId);
                component.set('v.recQueueId',recDataResponse.queueId);
                component.set('v.recChangeNote',recDataResponse.changeNote);
                component.set('v.adminDuration',recDataResponse.adminDuration);
            }
        });
        $A.enqueueAction(recInfo);
    },
    
    handleSubmit : function(component,event,helper){ // This is to handle the functionality upon clicking 'Save'.
        var rid = component.get("v.recId");
        var recType = component.get("v.recTypeId");
        var reqBy = component.get("v.recUserId");
        var objName = component.get("v.recObjName");
        var qID = component.get("v.recQueueId");
        var dtReq = component.find("Field_Par_Requested_Access_Start_Date_Time").get("v.value");
        var aDuration = component.get("v.adminDuration");
        var dtExp = new Date(dtReq);
        var chN = component.get("v.recChangeNote");
        
        dtExp.setDate(dtExp.getDate() + aDuration);
 
        //Initiate spinner to show processing request
        event.preventDefault();
        //retrieve field values from the component
        var fields = event.getParam('fields');
        //Add the account ID to the form for submitting to relate the account to the new record
        fields['OwnerId'] = qID;
        fields['RecordTypeId'] = recType;
        fields['Requested_By__c'] = reqBy;
        fields['Requested_Access_Expiration_Date_Time__c'] = dtExp.toISOString();
        fields[objName] = rid;
        fields['Notes_on_Changes__c'] = chN;
        
        //console.log('fields:::'+JSON.stringify(fields));
        component.find('PAR_Record').submit(fields);
        
    },
    
    handleSuccess : function(component,event,helper){ // This function is for handling success ob form submittal
        var record = event.getParam("response");
        //console.log('response:::'+JSON.stringify(record));
        //console.log('Case ID: '+record.id)
        component.find('overlayLib').notifyClose();
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Success!",
            "message": "The Access Request has been submitted!"
        });        
        toastEvent.fire();
        $A.get('e.force:refreshView').fire();
    },
        
    handleErrors : function(component,event,helper){
        //console.log('error:'+JSON.stringify(event.getParam('error')));
    },
})