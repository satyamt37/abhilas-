({
    doInit: function (component, event, helper) {
        var flag;
        var action = component.get("c.fetchData");
       
        action.setParams({ 
            "asstId": component.get('v.recordId')
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                debugger;
                var res = response.getReturnValue(); 
                
                for(var i = 0; i < res.length; i++){
                    flag = 'NoError';
                    /*if(res.CVA_Contract_Generate__c != null && res.CVA_Contract_Generate__c == 'Contract Generated' ){
                        flag = 'Duplicate';
                    }
                    else if(res.CVA_Contract_Generate__c!= null && res.CVA_Contract_Generate__c == 'Ready for Contract' ){
                        flag = 'NoError';
                    }
                        else
                        {
                            flag = 'Error';
                        }*/
                } 
                component.set('v.respResult',flag);
            }
            
            else if (state === "ERROR") {
                var errors = response.getError();
               /* if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + 
                                    errors[0].message);
                    }
                } 
                else {
                    console.log("Unknown Error");
                } */
            }
        });
        $A.enqueueAction(action);
    },
    
    
    generateContract: function (component, event, helper) {
        let button = event.getSource();
        button.set('v.disabled',true);
        debugger;
        var isValid =  component.get('v.respResult');
        if(isValid == 'NoError'){
            helper.generateContractRecord(component, event, helper);
            
        }
        else if(isValid == 'Error'){
            button.set('v.disabled',false);
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": $A.get("$Label.c.GP_Error"),
                "message": $A.get("$Label.c.CVA_Contract_Validation_Error"),
                "type": "error"
            });
            toastEvent.fire();
        }
            else if(isValid == 'Duplicate'){
                button.set('v.disabled',false);
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": $A.get("$Label.c.GP_Error"),
                    "message":  $A.get("$Label.c.CVA_Contract_Generated_Error"),
                    "type": "error"
                });
                toastEvent.fire();
            }
        
        
    },
})