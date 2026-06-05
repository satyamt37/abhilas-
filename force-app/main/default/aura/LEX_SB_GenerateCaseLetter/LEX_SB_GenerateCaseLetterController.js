({
	doInit : function(component, event, helper) {
		var caseIdValue = component.get('v.recordId');
		if(caseIdValue != null){
			//get letter types
	        var getLetterTypes = component.get('c.getLetterTypes');
	        getLetterTypes.setParams({
		      "caseId": caseIdValue
		    });	        
	        getLetterTypes.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
	            component.set('v.letterTypes',results);
	        })
	        $A.enqueueAction(getLetterTypes); 

	        //get field labels
	        var getFieldLabels = component.get('c.getFieldLabels');
	        getFieldLabels.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
	            component.set('v.fieldLabels',results);
	        })
	        $A.enqueueAction(getFieldLabels); 
	        
	        //get repo agents
	        var getRepoAgents = component.get('c.getRepoAgents');
	        getRepoAgents.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
	            component.set('v.repoAgentsList',results);
	        })
	        $A.enqueueAction(getRepoAgents); 

	        //get default options
	        var getDefaultOptions = component.get('c.getDefaultOptions');
	        getDefaultOptions.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
	            component.set('v.defaultOptions',results);
	        })
	        $A.enqueueAction(getDefaultOptions); 
	        

	        helper.loadLetters(component);
	    }
	},
	generateLetter : function(component, event, helper) {
		var selectedLetterTypeValue = component.get('v.selectedLetterType');
		if(selectedLetterTypeValue == null || selectedLetterTypeValue == ''){
			helper.showError($A.get("$Label.c.Invalid_Letter_Type"));
		}
		else{			
			var formElements = component.find('caseLetterData');
			var allValid = true;

			if(Array.isArray(formElements)){
			
				allValid = formElements.reduce(function (validSoFar, inputCmp) {
	            inputCmp.showHelpMessageIfInvalid();
	            return validSoFar && inputCmp.get('v.validity').valid;
	        	}, true);
			}
    
        	if (allValid) {

				component.set('v.savingForm', true);

				var caseIdValue = component.get('v.recordId');
				var caseLetterValue = component.get('v.caseLetter');

				var generateCaseLetter = component.get('c.generateCaseLetter');
				generateCaseLetter.setParams({
			      "selectedLetterType": selectedLetterTypeValue,
			      "caseId": caseIdValue,
			      "caseLetter": caseLetterValue
			    });

				generateCaseLetter.setCallback(this, function(actionResult) {
					component.set('v.savingForm', false);
		            var results = actionResult.getReturnValue();
		            if(results.isSuccess){
		            	//reset Case letter to null
		            	component.set('v.selectedLetterType', null);
		            	component.set('v.refClass', null);
		            	component.set('v.assetLetter', {'sobjectType': 'SB_Case_Letter__c', 'Default_Option__c':'10 Days'});

		            	//refresh Case letters list
		            	helper.loadLetters(component);

		            }
		            else{
		            	helper.showError(results.message);
		            }
		        })
		        $A.enqueueAction(generateCaseLetter);  
		    }
		}        
	},
	navigateToCase : function(component, event, helper) {
		var assetId = component.get('v.recordId');
		var navEvt = $A.get("e.force:navigateToSObject");
	    navEvt.setParams({
	      "recordId": assetId      
	    });
	    navEvt.fire();		       
	},
	selectedLetterTypeChanged : function(component, event, helper) {
		component.set('v.savingForm', true);
		component.set('v.caseLetter', {'sobjectType': 'SB_Case_Letter__c', 'Default_Option__c':'10 Days'});	
		var selectedLetterTypeValue = component.get('v.selectedLetterType');
		if(selectedLetterTypeValue == null || selectedLetterTypeValue == ''){
			component.set('v.refClass', null);
		}
		else{

			var getRefClass = component.get('c.getRefClass');
			getRefClass.setParams({
		      "selectedLetterType": selectedLetterTypeValue		      
		    });
			getRefClass.setCallback(this, function(actionResult) {
				component.set('v.savingForm', false);
	            var results = actionResult.getReturnValue();
	            if(results.isSuccess){
	            	//reset Case letter to null
	            	component.set('v.refClass', results.refClass);
	            }
	            else{
	            	helper.showError(results.message);
	            	component.set('v.refClass', null);
	            	component.set('v.selectedLetterType', null);
	            }
	        })
	        $A.enqueueAction(getRefClass);
	    }

	}
})