({
	
    doInit : function(component, event, helper){
        component.set("v.NotLoaded", true);
 		component.set("v.Field_Opportunity_Name", '');
        component.set("v.Field_Opportunity_Account", '');
        component.set("v.Field_Opportunity_TotalFinancedAmount", '');
        component.set("v.Field_Opportunity_ExpectedFundingDate", '');
        component.set("v.Field_Opportunity_Stage", '');
        component.set("v.Field_Opportunity_Aftermarket", '');
        var wait = component.get("c.Wait");
        wait.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.NotLoaded", false);
            }
        });
        $A.enqueueAction(wait);        
	},
    
     handleSubmit : function(component,event,helper){ // This is to handle the functionality upon clicking 'Save'.
        var rid = component.get("v.recordId");
            //Initiate spinner to show processing request
        	component.set("v.NotLoaded", true);
            event.preventDefault();
            //retrieve field values from the component
            var fields = event.getParam('fields');
            //Add the account ID to the form for submitting to relate the account to the new record
            //fields['AccountId'] = rid;
            fields['FPD_Call_Center_Console_Generated__c'] = true;
                
            //console.log('fields:::'+JSON.stringify(fields));
            component.find('createOpp').submit(fields); // Submit form
         
    },
    
    handleSuccess : function(component,event,helper){ // This function is for handling success ob form submittal
        var record = event.getParam("response");
       // console.log('response:::'+JSON.stringify(record));
       // console.log('Case ID: '+record.id)
        var utilityAPI = component.find("utilitybar");
        utilityAPI.minimizeUtility();
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Success!",
            "message": "The opportunity has been created successfully."
        });        
        toastEvent.fire();
        $A.get('e.force:refreshView').fire();
        //Open new record in a subtab
        var workspaceAPI = component.find("workspace");
        workspaceAPI.getFocusedTabInfo().then(function(response) {
            var focusedTabId = response.tabId;
            workspaceAPI.openSubtab({
                parentTabId: focusedTabId,
                recordId: record.id,
                focus: true
            });
        })
		var reset = component.get('c.doInit');
        $A.enqueueAction(reset);//reset the fields back to their default values
    },
    
     handleErrors : function(component,event,helper){
        //console.log('error:'+JSON.stringify(event.getParam('error')));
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
    }
})