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
    	var creditAppIdValue = component.get('v.recordId');
        //get letter types
        var getLetterList = component.get('c.getLetterList');

        getLetterList.setParams({
		      "creditAppId": creditAppIdValue  
		    });

        getLetterList.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();          
	        component.set('v.letterList',results);
        })
        $A.enqueueAction(getLetterList);
    }
})