({
	doInit : function(component, event, helper) {
		var merchandiseSettingIdValue = component.get('v.recordId');
		if(merchandiseSettingIdValue != null){
			
	        var getInitializationData = component.get('c.getInitializationData');
	        getInitializationData.setParams({
		      "mrchPrgrmId": merchandiseSettingIdValue
		    });
	        getInitializationData.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
		        component.set('v.merchStngsList',results);
	        })
	        $A.enqueueAction(getInitializationData); 
	    }
	},
	addMerchSettings : function(component, event, helper) {
		var merchandiseSettingIdValue = component.get('v.recordId');
		if(merchandiseSettingIdValue != null){
			component.set('v.processing', true);
			
	        var initializeMerchSettings = component.get('c.initializeMerchSettings');
	        initializeMerchSettings.setParams({
		      "mrchPrgrmId": merchandiseSettingIdValue
		    });
	        initializeMerchSettings.setCallback(this, function(actionResult) {
	        	component.set('v.processing', false);
	            var results = actionResult.getReturnValue();
	            var currentList = component.get('v.merchStngsList');
	            currentList.push(results);
	            component.set('v.merchStngsList',currentList);
	        })
	        $A.enqueueAction(initializeMerchSettings); 
	    }
	},
	updateSettings : function(component, event, helper) {
		var merchandiseSettingIdValue = component.get('v.recordId');
		if(merchandiseSettingIdValue != null){
			var merchStngsList = component.get('v.merchStngsList');
			if(merchStngsList != []){				
				component.set('v.processing', true);
				
		        var saveSettingsAction = component.get('c.saveSettings');
		        saveSettingsAction.setParams({
			      "merchStngsListJSON": JSON.stringify(merchStngsList)
			    });
		        saveSettingsAction.setCallback(this, function(actionResult) {
		        	component.set('v.processing', false);
		            var results = actionResult.getReturnValue();
		            if(results.isSuccess){
		            	component.set('v.merchStngsList', results.merchStngsList);
		            	helper.showSuccess('Settings Saved.');
		            }
		            else{
		            	helper.showError(results.message);
		            }
		            
		        })
		        $A.enqueueAction(saveSettingsAction); 
		    }
		    else{
		    	helper.showError('No Settings to save.');
		    }
	    }
	},
	deleteRow : function(component, event, helper) {
		var selectedRow = event.currentTarget;
        var recId = selectedRow.dataset.recordid;
        var merchStngsList = component.get('v.merchStngsList');
      
        component.set('v.processing', true);
         
        var deleteMerchSettingsAction = component.get('c.deleteMerchSettings');
        deleteMerchSettingsAction.setParams({
	      "delMerchSettId": recId,
	      "merchStngsListJSON": JSON.stringify(merchStngsList)
	    });
        deleteMerchSettingsAction.setCallback(this, function(actionResult) {
        	component.set('v.processing', false);
            var results = actionResult.getReturnValue();
            if(results.isSuccess){
            	component.set('v.merchStngsList', results.merchStngsList);
            }
            else{
            	helper.showError(results.message);
            }            
        })
        $A.enqueueAction(deleteMerchSettingsAction); 

	}
})