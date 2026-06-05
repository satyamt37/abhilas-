({
	doInit : function(component, event, helper){
        component.set("v.NotLoaded", true);
        //Send fields to the helper to retrieve information from the Custom Meta Data Type.
        helper.getComFieldData(component,'Field_BuyoutCase_Type','Field_BuyoutCase_Sub_Type');//For picklists, include the controlling field and any dependent fields together to ensure population        
        helper.getComFieldData(component,'Field_BuyoutCase_Origin');        
        helper.getComFieldData(component,'Field_BuyoutCase_Requested_By');
        helper.getComFieldData(component,'Field_BuyoutCase_Amount_Due');
        helper.getComFieldData(component,'Field_BuyoutCase_Description');
        helper.getComFieldData(component,'Field_BuyoutCase_Date_Due');
        
        //Initiate wait in order to allow all the server calls to complete and prevent inconsistent Spinner animation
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
		var typeCase = component.find("Field_BuyoutCase_Type").get("v.value");
        
        if(rid == null || !(rid.toString()).startsWith('001')) {
            //Check to see if user is on an account record before submiting the new record
            alert(component.get("v.accCheckAlert"));
            event.preventDefault();
        } else {       
            //Initiate spinner to show processing request
        	component.set("v.NotLoaded", true);
            event.preventDefault();
            //Retrieve server side date time and perform Case KPI date calculation
            var getDT = component.get("c.getDateTime");
            getDT.setParams({
                caseType : typeCase
            });
            getDT.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    
                    //console.log("DateTime: "+response.getReturnValue());
                    //retrieve field values from the component
                    var fields = event.getParam('fields');
                    //Add the account ID to the form for submitting to relate the account to the new record
                    fields['AccountId'] = rid;
                    
                    fields['FPD_Call_Center_Console_Generated__c'] = true;
                    fields['KPI_Date__c'] = response.getReturnValue();
                    
                    
                    //console.log('fields:::'+JSON.stringify(fields));
                    component.find('Buyout_Case').submit(fields); // Submit form
                }
            });
            $A.enqueueAction(getDT);
        }
                
    },
        
    handleSuccess : function(component,event,helper){ // This function is for handling success ob form submittal
        var record = event.getParam("response");
        //console.log('response:::'+JSON.stringify(record));
        //console.log('Case ID: '+record.id)
        var utilityAPI = component.find("utilitybar");
        utilityAPI.minimizeUtility();
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Success!",
            "message": "The case has been created successfully."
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
        component.set('v.allowQuickText',false);
    },
        
    handleErrors : function(component,event,helper){
        //console.log('error:'+JSON.stringify(event.getParam('error')));
    },
    
    showQuickText : function(component, helper, event) {
        var comObject = component.find('Buyout_Case').get('v.objectApiName');
        //console.log('Com Object:'+comObject);
        
        if(component.get('v.allowQuickText')) {
            component.set('v.allowQuickText',false);
        } else {
            component.set('v.allowQuickText',true);
        }
        var tempMap = component.get('v.QuickTextMap1');
        var tempMap1 = [];
        var getQuickText = component.get("c.getQuickText");
        getQuickText.setParams({
            comObject :comObject
        })
        getQuickText.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var caseResponse = response.getReturnValue();
                for (var key in caseResponse) {
                    tempMap1.push({key:key , value:caseResponse[key]});
                    tempMap[key] = caseResponse[key];
                }
                component.set('v.QuickTextMap', tempMap1);
                component.set('v.QuickTextMap1', tempMap);
            }
        });
        $A.enqueueAction(getQuickText);
    },
    
    // When we click the Quick Action button then this method is being called
    // This function is used to fill the quick text value in the comment section
    fillComment : function(component, event, helper) {
        var txt = event.getSource().get("v.value");
        var tempMap = component.get('v.QuickTextMap1');
        var txtValue = component.find('Field_BuyoutCase_Description').get('v.value');
        if(txtValue!=''){
            var newTxtValue = txtValue + txt;
            component.find('Field_BuyoutCase_Description').set('v.value',newTxtValue);
        }else{
            component.find('Field_BuyoutCase_Description').set('v.value',txt);
        }
    }
})