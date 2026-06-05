({
	/* MCF UI: princmr - commenting out below code as not needed, cmp is only for contract sharing */
	/*loadData : function(component, event, helper) {
		var action = component.get('c.getContracts');

		// Set up the callback
		component.set('v.IsLoading', true);
		action.setCallback(this, function(actionResult) {
			component.set('v.IsLoading', false);
			var results = actionResult.getReturnValue();
			component.set('v.tableData', results);
			component.set('v.Data', results);
		});
		$A.enqueueAction(action);
	},

	navigate : function(component, event, row){
		var action = component.get('c.checkNavigate');
		action.setParams({
			contractId : row.Id,
		});

		// Set up the callback
		component.set('v.IsLoading', true);
		action.setCallback(this, function(actionResult) {
			component.set('v.IsLoading', false);
			var state = actionResult.getState();
			if(state == 'SUCCESS'){
				var results = actionResult.getReturnValue();
				if(results.isSuccess){
					var urlEvent = $A.get("e.force:navigateToURL");
					urlEvent.setParams({
						"url": '/contract-c/' + row.Id
					});
					urlEvent.fire();
				}
				else{
					component.find('notifLib').showToast({
						"message": results.message,
						"variant": "error",
						"mode": "dismissable"
					});
				}
			}
		});
		$A.enqueueAction(action);
	}, */
    
    userContractsShare : function(component, event, helper) {
        //calling the apex method.
		var action = component.get('c.shareContracts');

		// Set up the callback
		component.set('v.IsLoading', true);
		action.setCallback(this, function(actionResult) {
			component.set('v.IsLoading', false);
			var state = actionResult.getState();
			if(state == 'SUCCESS'){
            	var results = actionResult.getReturnValue();
            }else{
            }
		});
		$A.enqueueAction(action);
	},
	/*
    //S.P 3/31
    getCountryConfigs : function(component, event, helper) {
        return new Promise($A.getCallback(function(resolve, reject){
            
    		var action = component.get('c.getCountrySettings');
            action.setParams({});
            
            // Set up the callback
            action.setCallback(this, function(actionResult) {
                var state = actionResult.getState();
                if(state == 'SUCCESS'){
                    var countrySettings = actionResult.getReturnValue();
                    resolve(countrySettings);
                }else{
                    reject('Rejected');
                }
            });
            $A.enqueueAction(action);	
    
        })); 
    }
	//S.P 3/31
	*/
})