({
	showError: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Error",
            "mode": "sticky",
            "title": $A.get("$Label.c.Enroll_Manage_DirectPay"),
            "message": message
        });
        resultsToast.fire();    
    },
    showSuccess: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Success",
            "mode": "dismissible",
            "title": $A.get("$Label.c.Enroll_Manage_DirectPay"),
            "duration": "5000",
            "message": message
        });
        resultsToast.fire();    
    }
})