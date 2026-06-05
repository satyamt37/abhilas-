({
	showError: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Error",
            "mode": "sticky",
            "title": "",
            "message": message
        });
        resultsToast.fire();    
    },
    loadLetters: function(component){
    	var caseIdValue = component.get('v.recordId');
    	if(caseIdValue != null){
	        //get letter types
	        var getLetterList = component.get('c.getLetterList');

	        getLetterList.setParams({
			      "caseId": caseIdValue  
			    });

	        getLetterList.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();          
		        component.set('v.letterList',results);
	        })
	        $A.enqueueAction(getLetterList);
	    }
    }
})