({
    doInit : function(component, event, helper) {
        component.set("v.NotLoaded", true);
        component.set("v.lockFields", true);
        component.set("v.disabledEmailAndQuip", true);
        
        //sp
        helper.getEmailTemplates(component, event, helper);
        // ADdded By Avinash Starts
        //var action = component.get("c.checkProfile");
        
        //action.setCallback(this, function(response) {
        //    var state = response.getState();
        //    if (state === "SUCCESS") {
        //       //alert(response.getReturnValue());
        //        component.set('v.allowedProfile', response.getReturnValue());
        //   }
        //});
        //$A.enqueueAction(action);
        // ADdded By Avinash Ends
        //if(component.get("v.allowedProfile")) {
            //Send fields to the helper to retrieve information from the Custom Meta Data Type.
            helper.getComFieldData(component,'v.taskSubjectField');        
            helper.getComFieldData(component,'v.taskCallAtemptTypeField');
            helper.getComFieldData(component,'v.taskColConOutField');
            helper.getComFieldData(component,'v.taskCallStatusField');        
            helper.getComFieldData(component,'v.taskCommentField');
            
            //Retrieve picklist vals
            helper.getPickVal(component, 'v.taskSubjectField');
            helper.getPickVal(component, 'v.taskCallAtemptTypeField');
            
            helper.getDepPickVal(component, 'v.taskColConOutField','v.taskCallStatusField');
            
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
        //}
    },
    
    onPicklistChange: function(component, event, helper) {
        //get the value of select option
        var controllerId = event.getSource().getLocalId();
        var controllerValue = event.getSource().get("v.value");
        component.set(controllerId+".Value",controllerValue)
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
            if (childValues.length==0){
                childValueList.push({key: false, value: "--None--"}); //If not a required field, give the list a --None-- value.
                component.set(depField+".Value",'-- None --'); //Also select the --None-- value
            }else{
                component.set(depField+".Required",component.get('v.reqTemp'))
                if(reqDepField==0){
                    childValueList.push({key: false, value: "-- None --"}); //If not a required field, give the list a --None-- value.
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
            component.set(depList, ['-- None --']);
            component.set(depField+".Disabled", 1);
        }
    },
    
    //Check for Open Collection Case Button to check if the Collection case exists for the account selected 
    checkOpenCase : function(component, event, helper)
    {
        var boolAccCheck = true;
        var rid1 = component.get("v.recordId");
        //console.log('Account ID: '+rid1);
        var checkOpenCaseAction = component.get("c.checkCollectionCase");
        if(rid1 == null || !(rid1.toString()).startsWith('001')) {
            alert(component.get("v.accCheckAlert"));
            boolAccCheck = false;
        }else {
            checkOpenCaseAction.setParams({
                IdVal: rid1
            })
        }
        checkOpenCaseAction.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var caseResponse = response.getReturnValue();
                if(caseResponse.caseExists!=false){
                    //console.log('Case Open Response: '+caseResponse.caseExists);
                    component.set('v.lockFields', false);
                    component.set("v.disabledEmailAndQuip", false);
                } else{
                    //console.log('Case Open Response Msg: '+caseResponse.returnMessage);
                    component.set('v.lockFields', true);
                    component.set("v.disabledEmailAndQuip", false);
                    if(boolAccCheck) {
                    	alert(caseResponse.returnMessage);    
                    }
                    
                }
            }
        });
        $A.enqueueAction(checkOpenCaseAction);
    },
    
    clickSave: function(component, event, helper) {
        //get the value of select option
        var success;
        var rid = component.get("v.recordId");
        //console.log("acct id: "+rid)
        var selectedSubject = component.get("v.taskSubjectField.Value");
        var selectedCallAttempt = component.get('v.ChosenList');
        var selectedColConOut = component.get("v.taskColConOutField.Value");
        var selectedCallStatus = component.get("v.taskCallStatusField.Value");
        var selectedComments = component.find("v.taskCommentField").get('v.value');
        var taskType = component.get('v.TaskType');        
        
        //console.log("Submitted Value: " + selectedSubject)
        //console.log("Submitted Value: " + selectedCallAttempt)
        //console.log("Submitted Value: " + selectedColConOut)
        //console.log("Submitted Value: " + selectedCallStatus)
        //console.log("Submitted Value: " + selectedComments)
        
        // Added by Avinash: Check to verify that user is on an Account object Type
        if(rid == null || !(rid.toString()).startsWith('001')) {
            alert(component.get("v.accCheckAlert"));
        } else if (selectedSubject != '' || selectedCallAttempt != '' || selectedColConOut != '' || selectedCallStatus != '' || selectedComments!='') {
            var submit = component.get("c.sendTaskRequest");
            //console.log("acct id2: "+rid)
            submit.setParams({
                ID :rid,
                typeTask: taskType,
                Subject: selectedSubject,
                CallAttempt: selectedCallAttempt,
                ColConOut: selectedColConOut,
                CallStatus: selectedCallStatus,
                Comments: selectedComments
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
        }else{
            //console.log('Error: Null Value');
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
    },
    //Added for Send email starts
    createEmail : function(cmp, event, helper) {
        cmp.set("v.disabledEmailAndQuip", true);
        var emailTemplateValue = cmp.find('emailTemplate').get('v.value');
        if(emailTemplateValue!='') {
            cmp.set('v.showModal', true);
            var action = cmp.get("c.emailTemplateRetrieval");
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    //SP
                    cmp.find('emailBody').set('v.value', cmp.get("v.emailBody"));
                    //SP
                    cmp.find('FromAddress').set('v.value',response.getReturnValue().fromAddress);
                    //SP
                    cmp.find('Subject').set('v.value',cmp.get("v.emailSubject"));
                    //SP
                    cmp.find('v.taskCommentField').set('v.value', cmp.get("v.emailBody"));
                    cmp.set("v.taskSubjectField.Value","Email");
                    cmp.set("v.ChosenList","Email");
                    cmp.set("v.taskColConOutField.Value","Contact Made");
                    cmp.set("v.taskCallStatusField.Value","See Comments");
                    
                }
            });
            $A.enqueueAction(action);
        } else {
            alert(cmp.get("v.Emailtemplateerror"));
        }
        
    },
    cancel : function(cmp, event, helper) {
        //alert('Cancel Pressed');
        cmp.set('v.showModal', false);
        cmp.set("v.disabledEmailAndQuip", false);
        $A.get('e.force:refreshView').fire(); //reset the fields back
                    var reset = cmp.get('c.doInit');
                    $A.enqueueAction(reset);//reset the fields back
    },
    sendEmail : function(cmp, event, helper) {
        //debugger;
        //alert('1');
        //alert(cmp.find('ToAddress').get('v.value'));
        //alert(cmp.find('emailBody').get('v.value'));
        cmp.get('v.sendMeAcopyCheck');
        //alert( cmp.find('Subject').get('v.value'));
        //alert(cmp.get("v.recordId"));
        var bodyCopy = cmp.get('c.copyEmailBodyToComment');
        $A.enqueueAction(bodyCopy);
        
        var action = cmp.get("c.sendEmailMethod");
        ////console.log('email body:'+cmp.find('emailBody').get('v.value'));
        action.setParams({
            toAddress : cmp.find('ToAddress').get('v.value'),
            sendMeCopy : cmp.get('v.sendMeAcopyCheck'),
            emailBody : cmp.find('emailBody').get('v.value'),
            emailSubject : cmp.find('Subject').get('v.value'),
            accountId : cmp.get("v.recordId")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var resp = response.getReturnValue();
                if(resp) {
                    var a = cmp.get('c.clickSave');
                    $A.enqueueAction(a);
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Success',
                        message: 'Email has been sent successfully',
                    });
                    toastEvent.fire();
                    cmp.set('v.showModal', false);
        			cmp.set("v.disabledEmailAndQuip", false);
                    $A.get('e.force:refreshView').fire(); //reset the fields back
                    var reset = cmp.get('c.doInit');
                    $A.enqueueAction(reset);//reset the fields back
                } else {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Failure',
                        message: 'Please check the recipient address',
                    });
                    toastEvent.fire();
                }
                
            } else {
                alert(state);
            }
        });
        $A.enqueueAction(action);
    },
    //Added for Send email ends
    checkboxSelect: function(cmp, event, helper) {
        var booleanVar = cmp.get('v.sendMeAcopyCheck');
        if(booleanVar) {
            cmp.set('v.sendMeAcopyCheck', false);
        } else {
            cmp.set('v.sendMeAcopyCheck', true);
        }
    },
    copyEmailBodyToComment : function(cmp, event, helper) {
        cmp.find('v.taskCommentField').set('v.value', cmp.find('emailBody').get('v.value'));
    },
    //SP
    getTemplateBody : function(component, event, helper) {
        var selectedTemplate = event.getSource().get("v.value");
        //console.log(selectedTemplate);
        var templatesMap = component.get("v.emailTemplates");
        templatesMap.forEach(template =>{
            if(template.Id == selectedTemplate){
                //console.log('body',template.template.Body);
            	//console.log('Subject',template.template.Subject);
            	helper.getEmailTemplateBodyFromServer(component, event, helper, template.template.Body, template.template.Subject);
            }
        });
        
    },
    getEmailSignature : function (component, event, helper){
        //alert('Need more info');
        helper.getEmailSignature(component, event, helper);
        var bodyCopy = component.get('c.copyEmailBodyToComment');
        $A.enqueueAction(bodyCopy);
    }
    //SP
})