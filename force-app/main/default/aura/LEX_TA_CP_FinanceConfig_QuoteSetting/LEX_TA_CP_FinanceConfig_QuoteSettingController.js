({
	doInit : function(component, event, helper) {
		var qsId = component.get('v.recordId');
		if(qsId != null){
			//get Database field
			var getDatabaseFieldAction = component.get('c.getDatabaseField');
			getDatabaseFieldAction.setParams({
		      "qsId": qsId		      
		    });

		    getDatabaseFieldAction.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
	            component.set('v.dbField',results);
	        })
	        $A.enqueueAction(getDatabaseFieldAction);

			//get rate list
	        var getInitializationData = component.get('c.getInitializationData');
	        getInitializationData.setParams({
		      "qsId": qsId		      
		    });
	        
	        getInitializationData.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
	            component.set('v.ratesList',results);
	            $A.get('e.force:refreshView').fire(); 
	        })
	        $A.enqueueAction(getInitializationData);
	    }
	},
	saveConfiguration: function(component, event, helper) {
		var rateList = component.get('v.ratesList');
		if(rateList.length && rateList.length > 0){

			component.set('v.processing', true);

			var saveConfigAction = component.get('c.saveConfig');
			saveConfigAction.setParams({
		      "rateList": rateList      
		    });

		    saveConfigAction.setCallback(this, function(actionResult) {
		    	component.set('v.processing', false);
	            var results = actionResult.getReturnValue();
	            if(results.isSuccess){
	            	helper.showSuccess('Configuration Saved.');
	            }else{
	            	helper.showError(results.message);
	            }
	        })
	        $A.enqueueAction(saveConfigAction);

		}
	},
	calculate: function(component, event, helper) {
		var qsId = component.get('v.recordId');
		var machinePrice = component.get('v.machinePrice');
		var term = component.get('v.term');		

		component.set('v.processing', true);

		var checkCalculationAction = component.get('c.checkCalculation');
		checkCalculationAction.setParams({
	      "machinePrice": machinePrice,   
	      "term": term, 
	      "qsId": qsId  
	    });

	    checkCalculationAction.setCallback(this, function(actionResult) {
	    	component.set('v.processing', false);
            var results = actionResult.getReturnValue();
            if(results.isSuccess){
            	component.set('v.calcCost', results.message);
            }else{
            	helper.showError(results.message);
            }
        })
        $A.enqueueAction(checkCalculationAction);
	},
	setupConfig: function(component, event, helper) {
		var qsId = component.get('v.recordId');
		if(qsId != null){
		
			component.set('v.processing', true);

			var setupValuesAction = component.get('c.setupValues');
			setupValuesAction.setParams({
		      "qsId": qsId  
		    });

		    setupValuesAction.setCallback(this, function(actionResult) {
		    	component.set('v.processing', false);
	            var results = actionResult.getReturnValue();

	            if(results.isSuccess){
	            	component.set('v.ratesList', results.rateList);
	            }else{
	            	helper.showError(results.message);
	            }
	        })
	        $A.enqueueAction(setupValuesAction);
	    }
	},
	openModalDialog: function(component, event, helper) {
		component.set('v.openDialog', true);
	},
	closeModalDialog: function(component, event, helper) {
		component.set('v.openDialog', false);
	}
})