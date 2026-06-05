({
    doInit: function(component, event, helper) {        
        var action = component.get("c.getRolePickList"); // Calling the method from the Controller to display the picklist values for Role field. 
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                var roleMap = [];
                for(var key in result){
                    roleMap.push({key: key, value: result[key]});
                }
                component.set("v.roleMap", roleMap);
            }
        });
        $A.enqueueAction(action);
    },
    handleSuccess : function(component,event,helper){ // This function is for handling success messages.
        var actionType = component.get('v.actionName');
        var saveAction = component.get('v.saveAction');
        var message;
        if(actionType === 'New'){
            message = ' was created.'; // To display message after a Contact is created successfully.
        }else{
            message = ' was updated.'; // To display message after a Contact is edited successfully.
        }
        
        if(saveAction === 'Save'){
            component.find('overlayLib').notifyClose(); // To close the pop-up component when Cancel is clicked.
        }else{
            component.find("conFirstName").set('v.value','');
        	component.find("conLastName").set('v.value','');
        	component.find("conEmail").set('v.value','');
        	component.find("conMobilePhone").set('v.value','');
        	component.find("rolePicklist").set('v.value','--None--');
        }
        var record = event.getParam("response");
        
        var label;
        if(record.fields.FirstName.value != undefined || record.fields.LastName.value != undefined || record.fields.FirstName.value != null || record.fields.LastName.value != null){
            if(record.fields.FirstName.value != undefined || record.fields.FirstName.value != null){
                label = record.fields.FirstName.value + ' ' + record.fields.LastName.value + message;
            }else{
                label = record.fields.LastName.value + message;
            }
        }
        
    	var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            mode: 'dismissible',
            message: 'required message',
            messageTemplate: '{0} {1}',
            messageTemplateData: ['Contact', {
                url: '/' + record.id,
                label: label
                }
            ],
            type:'success'
        });
        
        toastEvent.fire();
        $A.get('e.force:refreshView').fire(); // This event is used to refresh the 'LDS_CallCenterCon_ContactInformation' component as soon as a Contact is edited or created.

    },
    handleErrors : function(component,event,helper){
        //console.log('error:'+JSON.stringify(event.getParam('error')));
    },
    handleSubmit : function(component,event,helper){ // This is to handle the functionality upon clicking 'Save' or 'Save & New' button.
        event.preventDefault();
        var actionType = component.get('v.actionName');
        var fields = event.getParam('fields');
        fields['AccountId'] = component.get('v.accountId'); // This is to add the Edited/Created Contact details to the related Account ID.
        fields['Role__c'] = component.get('v.contactRecord.Role__c'); // Fetching the value of Role field from the Contact.
        if(actionType === 'New'){
            fields['FPD_Call_Center_Console_Generated__c'] = true;
            	
        }else{
            fields['FPD_Call_Center_Console_Action__c'] = true;
        }
		
        
        //console.log('fields:::'+JSON.stringify(fields));
        component.find('contactForm').submit(fields); // Submit form
        
        //console.log('button pressed:'+event.target.name);
        //console.log('button pressed:'+event.getSource().get('v.name'));        
    },
    handleSave : function(component,event,helper){
        component.set("v.saveAction", "Save");
    },
    handleSaveAndNew : function(component,event,helper){
        component.set("v.saveAction", "Save and New");
    },
    handleCancel : function(component,event,helper){
        component.find('overlayLib').notifyClose();
    }
})