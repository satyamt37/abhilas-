({
	pollApex : function(component, event, helper, pollid) {
        var getApplication = component.get("c.getApplicationConfirmationForPaperApp");
        //console.log("getApplication " + getApplication);

        getApplication.setParams({ "ocaId" : component.get('v.ocaId')});
        getApplication.setCallback(this, function(actionResult) { 
            var state = actionResult.getState();
            var errors = actionResult.getError();
        

            if (state === "SUCCESS") {
                var application = actionResult.getReturnValue();
                var autoDecision = application.oca.Auto_Decision__c;
                var applicationId =  application.oca.Application_ID__c;
                
                component.set("v.oca", application);
                var flagset = false; 
              
                if(typeof application.oca.Name != 'undefined') {
                    component.set("v.ocaNumber", application.oca.Name);
                }
                 
				// Added by Santoshi to control the display logic
				if((typeof autoDecision != 'undefined' && autoDecision == 'Pended for Review')){
					component.set("v.application", autoDecision);
					flagset=true;
					
                }
                else if(((applicationId == 'Callout Failed' || typeof applicationId == 'undefined') && typeof autoDecision != 'undefined' && autoDecision != 'Approved' && autoDecision != 'Approved with Conditions') ||
                        (typeof applicationId != 'undefined' && (autoDecision == 'Pended for Review' || autoDecision == 'Callout Failed' || autoDecision == null || autoDecision == '')) ){
                          
                        autoDecision = 'Pended for Review';
					    component.set("v.application", autoDecision);
                        flagset = true;
					
               
                } else if ((typeof applicationId != 'undefined' && applicationId == 'Callout Failed' && typeof autoDecision != 'undefined' && autoDecision == 'Approved')){
                    autoDecision = 'Pended for Review';
                    component.set("v.application", autoDecision);
					flagset = true;
                     
                }
                    else if ((typeof applicationId != 'undefined' && applicationId != 'Callout Failed') &&(typeof autoDecision != 'undefined' && autoDecision != null && autoDecision != '')) {
                    component.set("v.application", autoDecision);
                    flagset=true;
              
                }
                
                else if (((typeof applicationId == 'undefined' || applicationId == 'Callout Failed'||typeof applicationId == '') && typeof autoDecision != 'undefined' && autoDecision == 'Approved with Conditions')){
                    autoDecision = 'Approved with Conditions';
                    component.set("v.application", autoDecision);
					flagset = true;
                    
                }
                else {
   					 // Catch-all case: No matching condition, probably no callout made
  				  	component.set("v.application", "Pended for Review");
    				flagset = true;
				}
                              
                if(application.oca.Status__c != 'Submitted' && application.oca.Status__c != 'Approved'){
                    window.open("gc-oca-tab", "_self");
                } else {
                  	component.set("v.isLoading",flagset);
					if(flagset == true){
						window.clearInterval(pollid);
						
					}
                }
                
            } else if (state === "ERROR") {
                var errors = actionResult.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        // log the error passed in to AuraHandledException
                        
                    }
                }
            }
            
        });
        $A.enqueueAction(getApplication);
    },
   })