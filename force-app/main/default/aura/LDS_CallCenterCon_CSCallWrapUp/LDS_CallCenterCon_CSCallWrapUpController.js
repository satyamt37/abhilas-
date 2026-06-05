({
    doInit : function(component, event, helper) {
        component.set("v.NotLoaded", true);
        var today = new Date();
        var date = today.getFullYear()+'-'+(today.getMonth()+1)+'-'+today.getDate();
        var time = (today.getHours() +1) + ":" + today.getMinutes() + ":" + today.getSeconds();
        var dateTime = date+' '+time;
        component.set("v.taskWrapUpStartField.Value", today.toISOString());
        component.set("v.taskWrapUpStartField.Max", today.toISOString());
        // ADdded By Avinash Starts
        /*var action = component.get("c.checkProfile");
        
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                //alert(response.getReturnValue());
                component.set('v.allowedProfile', response.getReturnValue());
            }
        });
        $A.enqueueAction(action);*/
        // ADdded By Avinash Ends
        if(component.get("v.allowedProfile")) {
            //Send fields to the helper to retrieve information from the Custom Meta Data Type.
            helper.getComFieldData(component,'v.taskSubjectField');        
            helper.getComFieldData(component,'v.taskReqByField');
            helper.getComFieldData(component,'v.taskCallWrapUpTypeField');
            helper.getComFieldData(component,'v.taskFirstCategoryField');        
            helper.getComFieldData(component,'v.taskFirstReasonField');
            helper.getComFieldData(component,'v.taskCommentField');
            
            //Retrieve picklist vals
            helper.getPickVal(component, 'v.taskWrapUpStartField');
            helper.getPickVal(component, 'v.taskSubjectField');
            helper.getPickVal(component, 'v.taskReqByField');
            helper.getPickVal(component, 'v.taskCallWrapUpTypeField');
            helper.getDepPickVal(component, 'v.taskFirstCategoryField','v.taskFirstReasonField');
            
            component.find('v.taskCommentField').set('v.value',component.get('v.taskCommentField.Default'));
            
            var wait = component.get("c.Wait");
            wait.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    //alert(response.getReturnValue());
                    component.set("v.NotLoaded", false);
                }
            });
            $A.enqueueAction(wait);
        }
    },
    
    onPicklistChange: function(component, event, helper) {
        //get the value of select option
        var controllerId = event.getSource().getLocalId();
        //console.log('Parent Field ID: '+controllerId);
        var controllerValue = event.getSource().get("v.value");
        //console.log('Parent Field value: '+controllerValue);
        component.set(controllerId+".Value",controllerValue)
        //console.log('Parent Field Value: '+component.get("v.taskCallWrapUpTypeField.Value"));
    },
    
    parentFieldChange : function(component, event, helper) {
        var controllerId = event.getSource().getLocalId();//Get the controlling field ID in component
        //console.log('Parent Field ID: '+controllerId);
        var controllerValue = event.getSource().get("v.value");//Get the controlling field value
        //console.log('Parent Field Value: '+controllerValue);
        var depField = component.get(controllerId+".DepField");//Get the controlling field's dependant field
        //console.log('Dependant Field: '+depField);
        var depList = component.get(depField+".List");//Get the Dependant Fields list attribute
        //console.log('Dependant List: '+depList);
        var depDisabled = component.get(depField+".Disabled");//Get the Dependant disabled boolean
        //console.log('Dependant Disabled: '+depDisabled);
        //console.log('SubType Disabled: '+"v.SubType.disabled")
        var pickListMap = component.get(controllerId+".DepPickMap");//Get the picklist map with value keys
        //console.log('Dependant Picklist Map: '+pickListMap);
        
        //Determine if the controlling field is set to --None--
        if (controllerValue != '-- None --') {
            //get child picklist value            
            component.set(controllerId+".Value",controllerValue) //Set the Value of the attribute list to the value of the picklist
            var childValues = pickListMap[controllerValue]; //Get the corresponding child values using the controller field value as the key
            //console.log('Dependent List Values1: '+childValues);
            var childValueList = [];
            
            var reqDepField = component.get(depField+".Required"); //Determine if the child field is a required field
            if(reqDepField==0){
                childValueList.push({key: false, value: "--None--"}); //If not a required field, give the list a --None-- value.
                component.set(depField+".Value",'-- None --'); //Also select the --None-- value
            }
            
            for (var i = 0; i < childValues.length; i++) {
                if (i==0 && reqDepField!=0){
                    childValueList.push({key: childValues[i], value: childValues[i]});
                    component.set(depField+".Value",childValues[i]); //Set the value to the first picklist item if the child field is required                    
                }else{
                    childValueList.push({key: childValues[i], value: childValues[i]}); //Continue filling the picklist with values    
                }
                
            }
            //console.log('Dependent List Values2: '+childValueList);
            component.set(depList, childValueList);// set the child list
            /*if(childValues.length > 0){
                component.set(depField+".Disabled", 0);  
            }else{
                component.set(depField+".Disabled", 1); 
            }*/
            
        } else {
            //If controlling field is set to --None--
            component.set(depList, ['--- None ---']);
            component.set(depField+".Disabled", 1);
        }
    },
    
    clickSave: function(component, event, helper) {
        //get the value of select option
        var success;
        var rid = component.get("v.recordId");
        //console.log("acct id: "+rid)
        var selectedStartTime = component.get("v.taskWrapUpStartField.Value");
        var selectedSubject = component.get("v.taskSubjectField.Value");
        var selectedRequestedBy = component.get("v.taskReqByField.Value");
        var selectedCallWrapUpType = component.get("v.taskCallWrapUpTypeField.Value");
        var selectedFirstCategory = component.get("v.taskFirstCategoryField.Value");
        var selectedFirstReason = component.get("v.taskFirstReasonField.Value");
        var selectedComments = component.find("v.taskCommentField").get('v.value');
        var taskType = component.get("v.TaskType");
        
        //console.log("Submitted Value: " + selectedStartTime)
        //console.log("Submitted Value: " + selectedSubject)
        //console.log("Submitted Value: " + selectedRequestedBy)
        //console.log("Submitted Value: " + selectedCallWrapUpType)
        //console.log("Submitted Value: " + selectedFirstCategory)
        //console.log("Submitted Value: " + selectedFirstReason)
        //console.log("Submitted Value: " + selectedComments)
        //console.log("Submitted Value: " + taskType)
        
        // Added by Avinash: Check to verify that user is on an Account object Type
        if(rid == null || !(rid.toString()).startsWith('001')) {
            alert(component.get("v.accCheckAlert"));
        } else {
            var submit = component.get("c.sendTaskRequest");
            //console.log("acct id2: "+rid)
            submit.setParams({
                ID :rid,
                typeTask: taskType,
                WrapUpStart: selectedStartTime,
                Subject: selectedSubject,
                RequestedBy: selectedRequestedBy,
                CallWrapUpType: selectedCallWrapUpType,
                Comments: selectedComments,
                FirstCategory: selectedFirstCategory,
                FirstReason: selectedFirstReason
            });
            submit.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    success = true;
                    component.set("v.TaskId", response.getReturnValue()); // you are setting the CaseId from server here
                    var utilityAPI = component.find("utilitybar");
                    utilityAPI.minimizeUtility();
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Success!",
                        "message": "The task has been created successfully."
                    });
                    toastEvent.fire();
                    $A.get('e.force:refreshView').fire();
                    //Reset the picklist after save
                    var reset = component.get('c.doInit');
                    $A.enqueueAction(reset);//reset the fields back to their default values
                    component.set('v.allowQuickText',false);                    
                }
                else if(state == "ERROR"){
                    alert('Error in calling server side action'+state);
                }
            });
            $A.enqueueAction(submit);
        }
    },
    // this function automatic call by aura:waiting event  
    showSpinner: function(component, event, helper) {
        // make Spinner attribute true for display loading spinner 
        component.set("v.Spinner", true); 
    },
    
    // this function automatic call by aura:doneWaiting event 
    hideSpinner : function(component,event,helper){
        // make Spinner attribute to false for hide loading spinner    
        component.set("v.Spinner", false);
    },
    // This function is used to get the value from the APex controller. Values of the Quick Text Method name :getQuickText
    showQuickText : function(cmp, helper, event) {
        //var rid1 = cmp.get("v.recordId"); // PH Changes
        //alert(rid1);// PH Changes
        if(cmp.get('v.allowQuickText')) {
            cmp.set('v.allowQuickText',false);
        } else {
            cmp.set('v.allowQuickText',true);
        }
        var tempMap = cmp.get('v.QuickTextMap1');
        var tempMap1 = [];
        var action = cmp.get("c.getQuickText");
        action.setParams({
            comObject : cmp.get("v.objectName"),
        })
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var caseResponse = response.getReturnValue();
                for (var key in caseResponse) {
                    tempMap1.push({key:key , value:caseResponse[key]});
                    tempMap[key] = caseResponse[key];
                }
                cmp.set('v.QuickTextMap', tempMap1);
                cmp.set('v.QuickTextMap1', tempMap);
            }
        });
        $A.enqueueAction(action);
    },
    // When we click the Quick Action button then this method is being called
    // This function is used to fill the quick text value in the comment section
    fillComment : function(cmp, event, helper) {
        //alert('here');
        var txt = event.getSource().get("v.value");
        //alert('here '+txt);
        var tempMap = cmp.get('v.QuickTextMap1');
        //alert('here '+txt);      
        var txtValue = cmp.find('v.taskCommentField').get('v.value');
        if(txtValue!=''){
            var newTxtValue = txtValue + txt;
            cmp.find('v.taskCommentField').set('v.value',newTxtValue);
        }else{
            cmp.find('v.taskCommentField').set('v.value',txt);
        }
    }
})