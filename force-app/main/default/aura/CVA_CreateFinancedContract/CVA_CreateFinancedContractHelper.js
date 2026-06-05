({
    checkValidation:function (component, event, helper) {
        
    },
    generateContractRecord: function (component, event, helper) {
        debugger;
        var action = component.get("c.createContract");
        action.setParams({ 
            "asstId": component.get("v.recordId")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                debugger;
                $A.get("e.force:closeQuickAction").fire();
                var res = response.getReturnValue(); 
                if(res != null )
                {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Success",
                        "message": "Contract ID: "+res+" created successfully ",
                        "type": "Success"
                    });
                    toastEvent.fire();
                    
                }
                else
                {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": $A.get("$Label.c.GP_Error"),
                        "message": $A.get("$Label.c.CVA_Contract_Database_Error"), //$A.get("$Label.c.CVA_One_Model_Error"),
                        "type": "error"
                    });
                    toastEvent.fire();
                    
                }
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": $A.get("$Label.c.GP_Error"),
                            "message": $A.get("$Label.c.CVA_Contract_Failed_Generation_Error"), //$A.get("$Label.c.CVA_One_Model_Error"),
                            "type": "error"
                        });
                        toastEvent.fire();
                        
                    //    console.log("Error message: " + 
                              //      errors[0].message);
                    }
                } 
                else {
                   // console.log("Unknown Error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    
})