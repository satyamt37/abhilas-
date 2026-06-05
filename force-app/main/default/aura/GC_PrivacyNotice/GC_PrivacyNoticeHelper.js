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
    }
})