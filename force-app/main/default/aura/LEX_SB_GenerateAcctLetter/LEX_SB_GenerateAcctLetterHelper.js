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
    	var accountIdValue = component.get('v.recordId');
    	if(accountIdValue != null){
	        //get letter types
	        var getLetterList = component.get('c.getLetterList');

	        getLetterList.setParams({
			      "accountId": accountIdValue  
			    });

	        getLetterList.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();          
		        component.set('v.letterList',results);
	        })
	        $A.enqueueAction(getLetterList);
	    }
    },
    resetPageData: function(component){
        component.set('v.accountLetter', {'sobjectType': 'SB_Account_Letter__c'});  
        component.set('v.assetList', []);
        component.set('v.activeContractList', []);
        component.set('v.inactiveContractList', []);
        component.set('v.selectedAssets', []);
        component.set('v.selectedActiveContracts', []);
        component.set('v.selectedInactiveContracts', []);
    }
})