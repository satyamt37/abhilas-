({
    submitApplication : function(component, event, helper, callback) {
        component.set("v.savingForm", true);
        
        var ocaOwner = component.get('v.ocaOwner');
        var submitApplication = component.get("c.submitApplication");
        
        submitApplication.setParams({            
            ocaOwner: JSON.stringify(ocaOwner)
        });
        submitApplication.setCallback(this, function(response) {
            component.set("v.savingForm", false);
            var resultsToast = $A.get("e.force:showToast");
            var state = response.getState();
            if(state === "SUCCESS") {
                var results = response.getReturnValue(); 
                
                if(typeof callback === 'function') {
                    callback.call()
                }
                resultsToast.setParams({
                    "type": "success",
                    "mode": "sticky",
                    "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                    "message": $A.get("$Label.c.GC_OCA_Application_Updated_Success_Message")
                });
            } else if (state === "ERROR") {
                resultsToast.setParams({
                    "type": "error",
                    "mode": "sticky",
                    "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                    "message": $A.get("$Label.c.GC_OCA_Problem_Saving_Application_Error_Message") 
                });
            } else {
                resultsToast.setParams({
                    "type": "error",
                    "mode": "sticky",
                    "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                    "message": $A.get("$Label.c.GC_OCA_Problem_Saving_Application_Error_Unknown_Message") 
                });
            }
            resultsToast.fire();
            // Close the action panel
            var dismissActionPanel = $A.get("e.force:closeQuickAction");
            dismissActionPanel.fire();
        });
        // Send the request to create the new contact
        $A.enqueueAction(submitApplication);
	},
    errors: function(errorList) {
        var list = []
        var errors = JSON.parse(JSON.stringify(errorList)) || [];
        for (var i = 0; i <= errors.length - 1 ; i++) {
            var error = errors[i];
            if(error && error.pageErrors) {
                for (var j = 0; j <= error.pageErrors.length - 1; j++) {
                    var err = error.pageErrors[j];
                    list.push(err.statusCode+ ': ' +err.message);
                }
            }
        }
        
        return list.join('\n');
    },
    
    fetchCoAppLocaleCountry: function(component, event, helper) {
        
        var getCountryLocaleDualDesign = component.get('c.fetchCountryDualDesign');
            getCountryLocaleDualDesign.setParams({
                locale: component.get('v.language').split('_')[1]
            });
        getCountryLocaleDualDesign.setCallback(this, function(response) {
                var state = response.getState();
				//console.log('this is the state ' + state);    
                
                if (state== "SUCCESS"){
                    var result = response.getReturnValue();
                    //console.log(`~~~ ${result}`);
                    component.set("v.dualEnabled", result);
                }
        });
        $A.enqueueAction(getCountryLocaleDualDesign);
    }
})