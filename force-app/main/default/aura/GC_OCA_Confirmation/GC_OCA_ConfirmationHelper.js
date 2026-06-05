({
	pollApex : function(component, event, helper, pollid) {
        var getApplication = component.get("c.getApplicationConfirmation");
        getApplication.setCallback(this, function(actionResult) { 
            var state = actionResult.getState();
            if (state === "SUCCESS") {
                var application = actionResult.getReturnValue();
				var autoDecision = application.oca.Auto_Decision__c;
                var ocaStatus = application.oca.Status__c;
				var applicationId =  application.oca.Application_ID__c;
                if(application.oca.RecordType.Name == 'OCA Retail Record Type') {
                    applicationId = '0000000';
                }
                component.set("v.oca", application);
              //  console.log('oca 15'+component.get("v.oca"));
                component.set("v.recordtype", application.oca.RecordType.Name);
                component.set("v.autoDecisionVal", application.oca.Auto_Decision__c);
                component.set("v.conditionalApprovalAccepted", application.oca.Conditional_Approval_Accepted__c);
                // component.set("v.ocaLocale", application.oca.OCA_Locale__c);
                    var flagset = false;
                //  if (typeof applicationId === 'undefined' &&  autoDecision === 'undefined'){
                if(application.oca.Mexico_Business_type__c == true){
                    component.set("v.isMexico", true); 
                }
              
                if(application.ocaOwners != '' && typeof application.ocaOwners != 'undefined' &&  (typeof application.ocaOwners[0].Contact__r != 'undefined')) {
                component.set("v.ownerName", application.ocaOwners[0].Contact__r.Name);
                }
                if(application.ocaOwners != '' && typeof application.ocaOwners != 'undefined' &&  (typeof application.ocaOwners[0].Contact__r != 'undefined')) {
                    component.set("v.ownerFirstName", application.ocaOwners[0].Contact__r.FirstName);
                    }
                // Added by Harshdeep to set the Credit Amount
                if(typeof application.oca.Credit_Amount__c != 'undefined') {
                    component.set("v.creditAmount", application.oca.Credit_Amount__c);
                }
                  if(typeof application.oca.Auto_Decision_Approval_Amount__c != 'undefined') {
                    component.set("v.autoDecisionApprovalAmount", application.oca.Auto_Decision_Approval_Amount__c);
                  //  component.set("v.autoDecisionApprovalAmount", updatedPrice);
                      }
				// Added by Santoshi to control the display logic

				//Added by Ashwini - display MX Confirmation page - US : 27124
				if(application.oca.Mexico_Business_type__c == true){ //MX Country condition
                    if((ocaStatus =='DocuSign Pending')|| (ocaStatus == 'DocuSign Submitted') || (ocaStatus == 'DocuSign Completed')){
                        component.set("v.application", 'Pended for Review');
                        flagset = true;
                    }
                }else{
                    const countryName= application.oca.OCA_Locale__c.includes('_') ? application.oca.OCA_Locale__c.split('_')[1] : null;

                    if((typeof autoDecision != 'undefined' && autoDecision == 'Pended for Review')){
                        component.set("v.application", autoDecision);
                        flagset=true;
                    // }else if ((typeof applicationId != 'undefined' || applicationId =='Callout Failed') && (typeof autoDecision == 'undefined' || 
                    //            autoDecision == null || autoDecision == '' || autoDecision == 'Pended for Review' || autoDecision == 'Callout Failed')){
                    }
                    else if(countryName == 'CA'){
                        component.set("v.application", "Pended for Review");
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
                    //addede by ankita for Approved with Conditions page
                    else if (((typeof applicationId == 'undefined' || applicationId == 'Callout Failed'||typeof applicationId == '') && typeof autoDecision != 'undefined' && autoDecision == 'Approved with Conditions')){
                        autoDecision = 'Approved with Conditions';
                        component.set("v.application", autoDecision);
                        flagset = true;
                        
                    }
                     //Added by ashwini US: 56552- For the AU Dual blaze and tysy callouts are off so applicationId and autoDecision will be blank
                     else if(application.oca.OCA_Locale__c == 'en_AU'){
                        if(((applicationId == 'Callout Failed' || typeof applicationId == 'undefined') && typeof autoDecision == 'undefined') ||
                            (typeof applicationId == 'undefined' && (autoDecision == 'Pended for Review' || autoDecision == 'Callout Failed' || autoDecision == null || autoDecision == '')) ){
                                autoDecision = 'Pended for Review';
                        component.set("v.application", autoDecision);

                        flagset = true;
                        }
                    } //END US: 56552
                }
    
                 //added by ankita to show dealer model popup
                if(application.oca.Status__c == 'Waiting on Co-Applicants'){
                  component.set('v.dispalydealerTNC',true);
                  flagset = false;
                  component.set("v.isLoading",flagset);
                  helper.getDealerTNCDetails(component,event,helper);
                  window.clearInterval(pollid);

                  // Reset the polling interval
                if(flagset == true){
                    window.clearInterval(pollid);
                }
                }else{
				
                if(application.oca.Status__c != 'Submitted' && application.oca.Status__c != 'Approved' && application.oca.Status__c != 'DocuSign Pending' && application.oca.Status__c !='DocuSign Submitted' && application.oca.Status__c !='DocuSign Completed'

                ){
                    window.open("gc-oca-tab", "_self");
                }
                   else {
                component.set("v.isLoading",flagset);
					  // Reset the polling interval
					if(flagset == true){
						window.clearInterval(pollid);
					}
                }
              }
            } else if (state === "ERROR") {
                var errors = actionResult.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        //log the error passed in to AuraHandledException
                    }
                }
            }
        });
        $A.enqueueAction(getApplication);
    },
    
    getDualData: function(component, event, helper) {
        var getDualDesignData = component.get("c.getDualDesignDetails");

        getDualDesignData.setCallback(this, function(result) { 
            var state = result.getState();

            if (state === "SUCCESS") {
                var resultVar = result.getReturnValue();
                component.set("v.isDualEnabled", resultVar);
                
                if(component.get("v.conditionalApprovalAccepted") != null) {
                    helper.conditionalApprovalHelper(component, event, helper, true);
                } else {
                    if(component.get("v.application") == 'Approved with Conditions') {
                       	component.set("v.showDualEnabledScreen", false);
                    } else {
                        component.set("v.autoDecisionVal", component.get("v.application"));
                        component.set("v.showDualEnabledScreen", result.getReturnValue());
                    }
                }
            }
        });
        $A.enqueueAction(getDualDesignData);
    },
    
    conditionalApprovalHelper: function(component, event, helper, autoRedirect) {
       
        var ocaRec = component.get("v.oca");
       
        var buttonLabel=event.getSource().getLocalId();
        var acceptLimitButtonPressed = false;
        if(buttonLabel =='acceptLimit' || autoRedirect == true){
            acceptLimitButtonPressed = true;
        }
       
        var getApplication = component.get("c.conditionalApprovalDatabaseUpdate");
        getApplication.setParams({
            "ocaId" : ocaRec.oca.Id,
            acceptLimitButtonPressed:acceptLimitButtonPressed
        });
        
        getApplication.setCallback(this, function(actionResult) { 
            var state = actionResult.getState();

            var errors = actionResult.getError();
           
            if (state === "SUCCESS") {
                var getConditionalApproval = actionResult.getReturnValue();
                if(typeof getConditionalApproval != '' &&getConditionalApproval.Conditional_Approval_Accepted__c !='' && getConditionalApproval.Conditional_Approval_Accepted__c == 'Yes'){
                	var autoDecision ='Approved';
                	component.set("v.application", autoDecision);
                    if(typeof ocaRec.oca.Auto_Decision_Approval_Amount__c != ''){
                        component.set("v.creditAmount", ocaRec.oca.Auto_Decision_Approval_Amount__c);
                    }
                }
                else if(typeof getConditionalApproval != '' &&getConditionalApproval.Conditional_Approval_Accepted__c !='' && getConditionalApproval.Conditional_Approval_Accepted__c == 'No'){
                    var autoDecision ='Pended for Review';

                    component.set("v.application", autoDecision);
                }

                if(component.get("v.isDualEnabled") == true) {
                    component.set("v.autoDecisionVal", autoDecision);
               //     console.log('in line 184'+component.get("v.autoDecisionVal"));
                    component.set("v.showDualEnabledScreen", true);
                }
            }
        });
        $A.enqueueAction(getApplication);
    },
   
    getDealerTNCDetails: function(component, event, helper) {
       var ocaRec =  component.get("v.oca");
        var getDealerDetails = component.get("c.getenableDealerTermAgreement");
        getDealerDetails.setParams({
			ocaRec:JSON.stringify(ocaRec.oca)
		 }); 
         getDealerDetails.setCallback(this, function(result) { 
            var state = result.getState();
            if (state === "SUCCESS") {
                component.set('v.dealerTNCEnabled',result.getReturnValue());
                //console.log('in 212'+component.get('v.dealerTNCEnabled'));
                if(component.get('v.dealerTNCEnabled')==true && component.get('v.dispalydealerTNC')== true){
                    component.set('v.dispalydealerModel',true);

                }else{
                    window.open("gc-oca-tab", "_self");
                }// story 64334 redirection issue in case of co-applicant
               // console.log('success 195'+component.get('v.dealerTNCEnabled'));
            }
        });
        $A.enqueueAction(getDealerDetails);
    }
})