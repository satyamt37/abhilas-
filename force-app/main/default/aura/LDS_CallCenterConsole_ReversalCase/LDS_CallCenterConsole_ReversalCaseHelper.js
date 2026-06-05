({
	//Retrieve field information from the Custom Meta Data Type
    getComFieldData: function(component,fieldComID, fieldDepComID, fieldDep1ComID){
        var getFieldData = component.get("c.getMetaData");
        //console.log('Field ID: '+fieldComID);
        //Retrieve field information for one field or a controlling field
        getFieldData.setParams({
            attributeID : fieldComID,
        });
        getFieldData.setCallback(this, function(response){
            var status = response.getState();
            if(status === "SUCCESS"){
                var fieldDataResponse = response.getReturnValue();
                //console.log('Field Default: '+fieldDataResponse.fieldDefaultValue);
                //console.log('Field Required: '+fieldDataResponse.fieldRequired);
                //console.log('Field Disabled: '+fieldDataResponse.fieldDisabled);
                if(fieldDataResponse.fieldDefaultValue!=null){
                    component.find(fieldComID).set("v.value",fieldDataResponse.fieldDefaultValue);//Retreive the field's default value
                }else{
                    component.find(fieldComID).set("v.value","");                    
                }                
                if(fieldDataResponse.fieldRequired){
                    component.find(fieldComID).set("v.required",fieldDataResponse.fieldRequired);//Retreive the field's required option
                }
                if(fieldDataResponse.fieldDisabled){
                    //console.log('Field Disabled');
                    component.find(fieldComID).set("v.disabled",fieldDataResponse.fieldDisabled);//Retreive the field's disabled option
                } 
            }
            //console.log('Value:'+component.find(fieldComID).get('v.value'));
            //Retrieve field information for a Dependant field
            if(fieldDepComID!=null){
                var getDepFieldData = component.get("c.getMetaData");
                //console.log('Field ID: '+fieldDepComID);
                getDepFieldData.setParams({
                    attributeID : fieldDepComID,
                });
                getDepFieldData.setCallback(this, function(response){
                    var status = response.getState();
                    if(status === "SUCCESS"){
                        var fieldDepDataResponse = response.getReturnValue();
                        //console.log('Field Default: '+fieldDepDataResponse.fieldDefaultValue);
                        //console.log('Field Required: '+fieldDepDataResponse.fieldRequired);
                        //console.log('Field Disabled: '+fieldDepDataResponse.fieldDisabled);
                        if(fieldDepDataResponse.fieldDefaultValue!=null){
                            component.find(fieldDepComID).set("v.value",fieldDepDataResponse.fieldDefaultValue);//Retreive the field's default value
                        }else{
                            component.find(fieldDepComID).set("v.value","");                    
                        }                
                        if(fieldDepDataResponse.fieldRequired){
                            component.find(fieldDepComID).set("v.required",fieldDepDataResponse.fieldRequired);//Retreive the field's required option
                        }
                        if(fieldDepDataResponse.fieldDisabled){
                            //console.log('Field Disabled');
                            component.find(fieldDepComID).set("v.disabled",fieldDepDataResponse.fieldDisabled);//Retreive the field's disabled option
                        } 
                    }
                    //console.log('Dep Value:'+component.find(fieldDepComID).get('v.value'));
                    //Retrieve field information for a second Dependant field
                    if(fieldDep1ComID!=null){
                        var getDep1FieldData = component.get("c.getMetaData");
                        //console.log('Field ID: '+fieldDep1ComID);
                        getDep1FieldData.setParams({
                            attributeID : fieldDep1ComID,
                        });
                        getDep1FieldData.setCallback(this, function(response){
                            var status = response.getState();
                            if(status === "SUCCESS"){
                                var fieldDep1DataResponse = response.getReturnValue();
                                //console.log('Field ID: '+fieldDep1ComID);
                                //console.log('Field Default: '+fieldDep1DataResponse.fieldDefaultValue);
                                //console.log('Field Required: '+fieldDep1DataResponse.fieldRequired);
                                //console.log('Field Disabled: '+fieldDep1DataResponse.fieldDisabled);
                                if(fieldDep1DataResponse.fieldDefaultValue!=null){
                                    component.find(fieldDep1ComID).set("v.value",fieldDep1DataResponse.fieldDefaultValue);//Retreive the field's default value
                                }else{
                                    component.find(fieldDep1ComID).set("v.value","");                    
                                }                
                                if(fieldDep1DataResponse.fieldRequired){
                                    component.find(fieldDep1ComID).set("v.required",fieldDep1DataResponse.fieldRequired);//Retreive the field's required option
                                }
                                if(fieldDep1DataResponse.fieldDisabled){
                                    //console.log('Field Disabled');
                                    component.find(fieldDep1ComID).set("v.disabled",fieldDep1DataResponse.fieldDisabled);//Retreive the field's disabled option
                                } 
                            }
                            //console.log('Dep1 Value:'+component.find(fieldDep1ComID).get('v.value'));
                        });
                        $A.enqueueAction(getDep1FieldData);
                        //console.log('Dep1 Value:'+component.find(fieldDep1ComID).get('v.value'));
                    }
                });
                $A.enqueueAction(getDepFieldData);
                //console.log('Dep Value:'+component.find(fieldDepComID).get('v.value'));
            }
        });
        $A.enqueueAction(getFieldData);
        //console.log('Value:'+component.find(fieldComID).get('v.value'));
    }
})