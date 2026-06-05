({
    doInit : function(component, event, helper){
        var recId = component.get('v.recId');
        var modAct = component.get('v.modAction');
        if (modAct == "SME"){
            component.set('v.showSMEDialog',true);
        }else {
            component.set('v.showMergeDialog',true);
            //component.find('Field_SME_Question_Type').set("v.value","AutoRabit");
            //component.find('Field_SME_Question_Sub_Type').set("v.value","Merge Request");
        }        
        var recInfo = component.get("c.getRecordInfo");       
        recInfo.setParams({
            'recID': 	recId,
            'actionReq': modAct,
            'qType' : 'AutoRabit'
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
                //console.log('AutoRabit Branch: '+recDataResponse.arBranch);
                //console.log('AutoRabit Commit Label: '+recDataResponse.arComLabel);
                
                component.set('v.recTypeId',recDataResponse.recTypeId);
                component.set('v.recObjName',recDataResponse.objName);
                component.set('v.recUserId',recDataResponse.userId);
                component.set('v.recQueueId',recDataResponse.queueId);
                component.set('v.recChangeNote',recDataResponse.changeNote);
                component.set('v.recArBranch',recDataResponse.arBranch);
                component.set('v.recArComLabel',recDataResponse.arComLabel);
                
            }
        });
        $A.enqueueAction(recInfo);
    },
    
    TypeChange : function(component,event,helper){ // This is to handle the functionality upon clicking 'Save'.
        var rid = component.get("v.recId");
        var queType = component.find("Field_SME_Question_Type").get("v.value");
        
        
        var smeInfo = component.get("c.getRecordInfo");
        smeInfo.setParams({
            'recID': 	rid,
            'actionReq': 'SME',
            'qType' : queType
        });
        smeInfo.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var recDataResponse = response.getReturnValue();
                //console.log('Queue ID: '+recDataResponse.queueId);
                component.set('v.recQueueId',recDataResponse.queueId);            
            }
        });
        $A.enqueueAction(smeInfo);
        
    },
        
    handleSubmit : function(component,event,helper){ // This is to handle the functionality upon clicking 'Save'.
        var rid = component.get("v.recId");
        var recType = component.get("v.recTypeId");
        var objName = component.get("v.recObjName");
        var cN = component.get("v.recChangeNote");
        var tNum = component.get("v.recTickNum");
        var dtNow = new Date();      
        var qID = component.get("v.recQueueId");
        
        var modAct = component.get('v.modAction');
        if (modAct == "SME"){
            //console.log('Comp : '+ qID);
            //Initiate spinner to show processing request
            event.preventDefault();
            //retrieve field values from the component
            var fields = event.getParam('fields');
            //Add the account ID to the form for submitting to relate the account to the new record
            fields['OwnerId'] = qID;
            fields['RecordTypeId'] = recType;
            fields['Question_Date__c'] = dtNow.toISOString();
            fields['Notes_on_Changes__c'] =cN;
            fields[objName] = rid;
            
            //console.log('fields:::'+JSON.stringify(fields));
            component.find('SME_Record').submit(fields);
        }else {
            //console.log('Comp : '+ qID);
            //Initiate spinner to show processing request
            event.preventDefault();
            //retrieve field values from the component
            var fields = event.getParam('fields');
            //Add the account ID to the form for submitting to relate the account to the new record
            fields['OwnerId'] = qID;
            fields['RecordTypeId'] = recType;
            fields['Notes_on_Changes__c'] =cN;
            fields[objName] = rid;
            
            //console.log('fields:::'+JSON.stringify(fields));
            component.find('Merge_Record').submit(fields);
        }
                
    },
    
    handleSuccess : function(component,event,helper){ // This function is for handling success ob form submittal
        var record = event.getParam("response");
        //console.log('response:::'+JSON.stringify(record));
        //console.log('Case ID: '+record.id)
        component.find('overlayLib').notifyClose();
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Success!",
            "message": "The Question has been submitted!"
        });        
        toastEvent.fire();
        $A.get('e.force:refreshView').fire();
    },
    
    handleErrors : function(component,event,helper){
        //console.log('error:'+JSON.stringify(event.getParam('error')));
    },
})