({
	doInit : function(component, event, helper) {
		var creditAppId = component.get('v.recordId');
		if(creditAppId != null){
			//get letter types
	        var getLetterTypes = component.get('c.getLetterTypes');
	        getLetterTypes.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
	            component.set('v.letterTypes',results);
	        })
	        $A.enqueueAction(getLetterTypes);  

	        helper.loadLetters(component);
	    }
	},
	generateLetter : function(component, event, helper) {
		var selectedLetterTypeValue = component.get('v.selectedLetterType');
		if(selectedLetterTypeValue == null || selectedLetterTypeValue == ''){
			helper.showError($A.get("$Label.c.Invalid_Letter_Type"));
		}
		else{
			var creditAppIdValue = component.get('v.recordId');

			var generateCreditLetter = component.get('c.generateCreditLetter');
			generateCreditLetter.setParams({
		      "selectedLetterType": selectedLetterTypeValue,
		      "creditAppId": creditAppIdValue  
		    });

			generateCreditLetter.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
	            if(results.isSuccess){
	            	//reset credit letter to null
	            	component.set('v.selectedLetterType', null);

	            	//refresh credit letters list
	            	helper.loadLetters(component);

	            }
	            else{
	            	helper.showError(results.message);
	            }
	        })
	        $A.enqueueAction(generateCreditLetter);  
		}        
	},
	navigateToCreditApp : function(component, event, helper) {
		var creditAppId = component.get('v.recordId');
		var navEvt = $A.get("e.force:navigateToSObject");
	    navEvt.setParams({
	      "recordId": creditAppId      
	    });
	    navEvt.fire();		       
	}
})