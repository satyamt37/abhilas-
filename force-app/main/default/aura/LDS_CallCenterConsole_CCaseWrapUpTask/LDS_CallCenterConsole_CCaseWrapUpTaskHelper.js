({ 
    //Retrieve field information from the Custom Meta Data Type
    getComFieldData: function(component,fieldComID){
        var getFieldData = component.get("c.getMetaData");
        var fieldCMT = component.get(fieldComID+".CMT")
        //console.log('Field CMT: '+fieldCMT);
        //Retrieve field information for one field or a controlling field
        getFieldData.setParams({
            attributeID : fieldCMT,
        });
        getFieldData.setCallback(this, function(response){
            var status = response.getState();
            if(status === "SUCCESS"){
                var fieldDataResponse = response.getReturnValue();
                //console.log('Field Default: '+fieldDataResponse.fieldDefaultValue);
                //console.log('Field Required: '+fieldDataResponse.fieldRequired);
                //console.log('Field Disabled: '+fieldDataResponse.fieldDisabled);
                if(fieldDataResponse.fieldDefaultValue!=null){
                    component.set(fieldComID+".Default",fieldDataResponse.fieldDefaultValue);//Retreive the field's default value
                }else{
                    component.set(fieldComID+".Default","");                    
                }                
                if(fieldDataResponse.fieldRequired){
                    component.set(fieldComID+".Required",1);//Retreive the field's required option
                }
                if(fieldDataResponse.fieldDisabled){
                    //console.log('Field Disabled');
                    component.set(fieldComID+".Disabled",1);//Retreive the field's disabled option
                } 
            }
        });
        $A.enqueueAction(getFieldData);
        //console.log('Value:'+component.get(fieldComID+".Default"));
    },   
    
    getPickVal: function(component,fieldName){
        var action = component.get("c.getPicklistItems");
        //console.log('Field Name: '+component.get(fieldName+".API"));
        action.setParams({
            ObjectName : component.get("v.objectName"),
            parentField : component.get(fieldName+".API"),
        });
        action.setCallback(this, function(response){
            var status = response.getState();
            if(status === "SUCCESS"){
                var pickListResponse = response.getReturnValue();
                
                //save response 
                //component.set("v.pickListMap",pickListResponse.pickListMap);
                component.set(fieldName+".Label",pickListResponse.parentFieldLabel);
                
                // create a empty array for store parent picklist values 
                var parentkeys = []; // for store all map keys 
                var parentField = []; // for store parent picklist value to set on lightning:select. 
				var opts = []; //For holding options in the multi select picklist
                
                // Iterate over map and store the key
                for (var pickKey in pickListResponse.pickListMap) {
                    parentkeys.push(pickKey);
                }
                
                //set the parent field value for lightning:select
                if (parentkeys != undefined && parentkeys.length > 0) {
                    var fieldAPI = component.get(fieldName+".API");
                    var fieldDefValue = component.get(fieldName+".Default");
                    var reqField = component.get(fieldName+".Required");
                    if(reqField==0){
                        parentField.push({key: false, value: "--None--"});
                    }
                    for (var i = 0; i < parentkeys.length; i++) {
                        if(fieldAPI=="Call_Attempt_Type__c"){
                            opts.push({
                                class: "optionClass",
                                label: parentkeys[i],
                                value:parentkeys[i]
                            });
                        }else{
                            if(parentkeys[i] == fieldDefValue) {
                                parentField.push({key: parentkeys[i], value: parentkeys[i], selected:true});
                                component.set(fieldName+".Value",fieldDefValue);
                            } else {
                                parentField.push({key: parentkeys[i], value: parentkeys[i]});    
                            }
                        }
                    }
                }
                
                  
                // set the parent picklist
                var nameList = component.get(fieldName+".List");
                //console.log('List: '+nameList);
                if(fieldAPI=="Call_Attempt_Type__c"){
                    component.set(nameList, opts);
                }else{
                    component.set(nameList, parentField);
                } 
            }
        });
        $A.enqueueAction(action);
    },
    getDepPickVal: function(component,fieldName,fieldDepName){
            var action = component.get("c.getPicklistItems");
            //console.log('Field Name: '+component.get(fieldName+".API"));
        	//console.log('DepField Name: '+component.get(fieldDepName+".API"));
        	//console.log('Object Name: '+component.get("v.objectName"));
        	//console.log('Action: '+action);
            action.setParams({
                ObjectName : component.get("v.objectName"),
                parentField : component.get(fieldName+".API"),
                childField : component.get(fieldDepName+".API")
            });
            action.setCallback(this, function(response){
                var status = response.getState();
                //console.log('Status: '+status);
                if(status === "SUCCESS"){
                    
                    var pickListResponse = response.getReturnValue();
                    //console.log('$$$ '+JSON.stringify(pickListResponse));
                    var parentDefault = component.get(fieldName+".Default");
                    var childDefault = component.get(fieldDepName+".Default");
                    var pickListMap = pickListResponse.pickListMap;
                    
                    //save response 
                    component.set(fieldName+".DepPickMap",pickListMap);
                    component.set(fieldName+".Label",pickListResponse.parentFieldLabel);
                    component.set(fieldDepName+".Label",pickListResponse.childFieldLabel);
                    
                    // create a empty array for store parent picklist values 
                    var parentkeys = []; // for store all map keys 
                    var parentField = []; // for store parent picklist value to set on lightning:select. 
                    var childField = [];
                    // Iterate over map and store the key
                    for (var pickKey in pickListResponse.pickListMap) {
                        parentkeys.push(pickKey);
                    }
                    //console.log('First Parent Map: '+parentkeys);

                    if (parentkeys != undefined && parentkeys.length > 0) {
                        var reqField = component.get(fieldName+".Required");
                        if(reqField==0){
                            parentField.push({key: false, value: "--None--"});
                        }
                        for (var i = 0; i < parentkeys.length; i++) {
                            if(parentkeys[i] == parentDefault) {
                                parentField.push({key: parentkeys[i], value: parentkeys[i], selected:true});
                                component.set(fieldName+".Value",parentDefault);
                            } else {
                                parentField.push({key: parentkeys[i], value: parentkeys[i]});    
                            }
                        }
                    }
                    // set the parent picklist
                    var parentList = component.get(fieldName+".List");
                    var childList = component.get(fieldDepName+".List");
                    //console.log('$$$ 1 '+parentDefault);
                    //console.log('$$$ 2 '+childDefault);
                    //console.log('$$$ 3 '+JSON.stringify(pickListMap));
                    var childValues = pickListMap[parentDefault];
                    
                    //console.log('First Child Map: '+childValues);
                    var reqDepField = component.get(fieldDepName+".Required");
                    if(reqDepField==0){
                        childField.push({key: false, value: "--None--"});
                    }
                    if(childValues!= undefined) {
                        for (var i = 0; i < childValues.length; i++) {
                        if(childValues[i] == childDefault) {
                            childField.push({key: childValues[i], value: childValues[i], selected:true});
                            component.set(fieldDepName+".Value",childDefault);
                        } else {
                            childField.push({key: childValues[i], value: childValues[i]});    
                        }
                    }
                    component.set(parentList, parentField);
                    component.set(childList, childField); 

                    }
                                     }
         });
        $A.enqueueAction(action);
    },
    getTest: function(component,fieldName,fieldDepName){
        var getAPI = component.get(fieldName+".API");
		component.set(fieldName+".Label",getAPI);
        component.set(fieldDepName+".Label",'Test2');
    },
    //SP
    getEmailTemplates : function(component, event, helper) {

        // in the server-side controller
        var action = component.get("c.getEmailTemplatesData");
        action.setParams({});

        // Create a callback that is executed after 
        // the server-side action returns
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                //console.log(JSON.stringify(response.getReturnValue()))
                var emailTemplates = [];
                var templates = response.getReturnValue();
                for(var key in templates){
                    var value = templates[key];
                    emailTemplates.push({template:value, Id:key}); //Here we are creating the list to show on UI.
                }
                component.set("v.emailTemplates", emailTemplates);
            }
            else if (state === "INCOMPLETE") {
                //console.log('Apex Server call Incomplete..');
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        //console.log("Error message: " + 
                                 //errors[0].message);
                    }
                } else {
                    //console.log("Unknown error");
                }
            }
        });

        $A.enqueueAction(action);
    },
    getEmailTemplateBodyFromServer : function(component, event, helper, body, subject) {
        // create a one-time use instance of the server action
        // in the server-side controller
        var action = component.get("c.getEmailTemplateBodyData");
        action.setParams({ emailBody : body, subject : subject, recordId : component.get("v.recordId") });

        // Create a callback that is executed after 
        // the server-side action returns
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                let emailBody = response.getReturnValue();
                //console.log(JSON.stringify(emailBody));
                
                component.set("v.emailBody", emailBody);
                
                var retrieveSubject = component.get("c.getEmailTemplateBodyData");
        		retrieveSubject.setParams({ emailBody : subject, recordId : component.get("v.recordId") });

                // Create a callback that is executed after 
                // the server-side action returns
                retrieveSubject.setCallback(this, function(retrieveSubjectResponse) {
                    var state = retrieveSubjectResponse.getState();
                    if(state === "SUCCESS"){
                        let emailSubject = retrieveSubjectResponse.getReturnValue();
                        //console.log('subject response:::'+JSON.stringify(emailSubject));
                        component.set("v.emailSubject", emailSubject);
                    }else if (state === "INCOMPLETE") {
                        //console.log('Apex Server call Incomplete..');
                    }
                    else if (state === "ERROR") {
                        var errors = response.getError();
                        if (errors) {
                            if (errors[0] && errors[0].message) {
                                //console.log("Error message: " + 
                                         //errors[0].message);
                            }
                        } else {
                            //console.log("Unknown error");
                        }
                    }
                });
                $A.enqueueAction(retrieveSubject);
                
            }
            else if (state === "INCOMPLETE") {
                //console.log('Apex Server call Incomplete..');
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        //console.log("Error message: " + 
                                // errors[0].message);
                    }
                } else {
                    //console.log("Unknown error");
                }
            }
        });

        $A.enqueueAction(action);
    },
    getEmailSignature : function(component, event, helper) {

        // in the server-side controller
        var action = component.get("c.getEmailSign");
        action.setParams({});

        // Create a callback that is executed after 
        // the server-side action returns
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                
                var signature = response.getReturnValue();
                //console.log('email singature:', JSON.stringify(signature));
                var emailBody = component.find('emailBody').get('v.value');
                var catString = 'Caterpillar Financial Services Corporation';
                var repPhone = 'Direct Line '+ signature.DirectLine + ' | Fax '+ signature.Fax;
                var tollFree = ' | Toll Free ' + signature.tollfree;
                emailBody = emailBody + '\n\n' + signature.Name + '\n' + signature.Title + '\n' + catString + '\n' + repPhone + '\n' + signature.Email + tollFree;
                component.find('emailBody').set('v.value', emailBody);
            }
            else if (state === "INCOMPLETE") {
                //console.log('Apex Server call Incomplete..');
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        //console.log("Error message: " + 
                                 //errors[0].message);
                    }
                } else {
                    //console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    }//SP
})