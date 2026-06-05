({
    init : function(component, event, helper) {
        var listViewId =  component.get("v.recordId");
        if ( $A.util.isUndefinedOrNull( listViewId ) ) {
            return;
        }
        var action = component.get("c.getQuoteDetails");
        action.setParams({"oppId": listViewId});
        return new Promise(function(resolve, reject) { 
            action.setCallback(this, function(response) {
                var state = response.getState();
                if(component.isValid() && state == "SUCCESS"){
                    var results = response.getReturnValue(); 
                    var finalButton = false;
                    for(var i = 0; i < results.length; i++){
                        if(results[i].Quote_Type__c == 'Final'){
                            finalButton = true;
                        }
                    }
                    
                    var columns = [{label:$A.get('$Label.c.TA_Term'),fieldName:'IST__Term__c',type:'number'},
                                   {label: 'Finance Type', fieldName: 'IST__FinanceType__c', type: 'text'},
                                   {label: 'Payment', fieldName: 'IST__Payment__c', type: 'currency'},
                                   {label: 'Status', fieldName: 'Quote_Type__c', type: 'text'}];
                    
                    if(!finalButton)
                    {
                        var column =   {type: "button", typeAttributes: {
                            label: 'Push to CS',
                            name: 'Push to CS',
                            title: 'Push to CS',
                            disabled: false,
                            value: 'Submit',
                            iconPosition: 'left'
                        }};
                        columns.push(column);
                    }
                    else{
                        var column =  {type: "button", typeAttributes: {
                            label: 'Push to CS',
                            name: 'Push to CS',
                            title: 'Push to CS',
                            disabled: true,
                            value: 'Submit',
                            iconPosition: 'left'
                        }};
                        columns.push(column);
                    }
                    component.set('v.mycolumns', columns);
                    component.set('v.conList', results);
                } else {
                    var errs = response.getError();
                   /* if(errs){
                        if(errs[0] && errs[0].message){
                            console.log("Error message: " + errs[0].message);
                        }else{
                            console.log("Unknown error");
                        }
                    } */
                }
            });
            $A.enqueueAction(action); });
    },
    handleRowAction  : function(component, event, helper) {
        component.set("v.Spinner", true);
        component.set("v.notificationMessage", '');
        var recId = event.getParam('row').Id;
        var actionName = event.getParam('action').name;
        if ( actionName == 'Push to CS' ) {
            var listViewId =  component.get("v.recordId");
            var action = component.get("c.pushQuoteAction");
            action.setParams({"oppId": listViewId,"pqId": recId});
            return new Promise(function(resolve, reject) { 
                action.setCallback(this, function(response) {
                    var state = response.getState();
                    if(component.isValid() && state == "SUCCESS"){
                        var results = response.getReturnValue(); 
                        if(results == $A.get('$Label.c.CS_Opp_Update_Success')){
                            var toastEvent = $A.get("e.force:showToast");
                            toastEvent.setParams({
                                title : 'Success',
                                message:'Opportunity Successfully Uploaded to CapitalStream',
                                key: 'info_alt',
                                type: 'success',
                                mode:'dismissible'
                            });
                            toastEvent.fire();
                            
                            
                            $A.get("e.force:closeQuickAction").fire();
                            //component.set("v.Spinner", false);
                        }
                        else
                        {
                            component.set("v.Spinner", false);
                            component.set("v.notificationMessage", 'Opportunity Not Successfully Uploaded to CapitalStream Due to Technical Issue');  
                            var toastEvent = $A.get("e.force:showToast");
                            toastEvent.setParams({
                                title : 'Error',
                                message:results,
                                key: 'info_alt',
                                type: 'error',
                                mode:'dismissible'
                            });
                            toastEvent.fire();
                            
                            
                            $A.get("e.force:closeQuickAction").fire();
                        }
                    }
                    else{
                        component.set("v.Spinner", false);
                        component.set("v.notificationMessage", 'Opportunity Not Successfully Uploaded to CapitalStream');
                        toastEvent.setParams({
                            "title": "Error",
                            "message": "Opportunity Not Successfully Uploaded to CapitalStream",
                            "type" : "error"
                        });
                        toastEvent.fire();
                        $A.get("e.force:closeQuickAction").fire();
                    }
                });
                
                $A.enqueueAction(action); 
            });     }
        component.set("v.Spinner", false);
    },    
    closeWindow : function(component, event, helper) {
        $A.get('e.force:refreshView').fire();
        $A.get("e.force:closeQuickAction").fire();
    }
})