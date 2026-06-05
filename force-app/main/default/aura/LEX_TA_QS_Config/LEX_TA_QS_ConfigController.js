({
	doInit : function(component, event, helper) {
		var quoteSettingIdValue = component.get('v.recordId');
		var isDefault = component.get('v.isDefault');
		
		if(quoteSettingIdValue != null){
			
	        var getInitializationData = component.get('c.getInitializationData');
	        getInitializationData.setParams({
		      "qsId": quoteSettingIdValue,
		      "isDefault": isDefault
		    });
	        getInitializationData.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
	            component.set('v.quoteStngsList',results);
	        })
	        $A.enqueueAction(getInitializationData); 
	    }
	},
	updateSettings : function(component, event, helper) {
		var quoteSettingIdValue = component.get('v.recordId');
		if(quoteSettingIdValue != null){
			var quoteStngsList = component.get('v.quoteStngsList');
			
			if(quoteStngsList.length &&  quoteStngsList.length > 0){
				//validate all form fields are good
				var formElements = component.find('quoteConfigData');
				var allValid = true;

				if(Array.isArray(formElements)){
				
					allValid = formElements.reduce(function (validSoFar, inputCmp) {
		            inputCmp.showHelpMessageIfInvalid();
		            return validSoFar && inputCmp.get('v.validity').valid;
		        	}, true);
				}

				if(allValid){
					component.set('v.processing', true);
					
			        var saveSettingsAction = component.get('c.saveSettings');

			        saveSettingsAction.setParams({
				      "qsStngsListJSON": JSON.stringify(quoteStngsList)
				    });

			        saveSettingsAction.setCallback(this, function(actionResult) {
			        	component.set('v.processing', false);
			            var results = actionResult.getReturnValue();
			            if(results.isSuccess){
			            	component.set('v.quoteStngsList', results.quoteStngsList);
			            	$A.get('e.force:refreshView').fire(); 
			            	helper.showSuccess('Settings Saved.');
			            }
			            else{
			            	helper.showError(results.message);
			            }
			            
			        })
			        $A.enqueueAction(saveSettingsAction); 
			    }
		    }
		    else{
		    	helper.showError('No Settings to save.');
		    }
	    }
	},
	addQuoteSettings : function(component, event, helper) {
		var quoteSettingIdValue = component.get('v.recordId');
		if(quoteSettingIdValue != null){
			component.set('v.processing', true);
			
	        var initializeQuoteSettings = component.get('c.initializeOptionQuoteSettings');
	        initializeQuoteSettings.setParams({
		      "qsId": quoteSettingIdValue
		    });
	        initializeQuoteSettings.setCallback(this, function(actionResult) {
	        	component.set('v.processing', false);
	            var results = actionResult.getReturnValue();
	            var currentList = component.get('v.quoteStngsList');
	            currentList.push(results);
	            component.set('v.quoteStngsList',currentList);
	        })
	        $A.enqueueAction(initializeQuoteSettings); 
	    }
	},
	deleteRow : function(component, event, helper) {
		var selectedRow = event.currentTarget;
        var recId = selectedRow.dataset.recordid;
        var quoteStngsList = component.get('v.quoteStngsList');
      
        component.set('v.processing', true);
         
        var deleteQuoteSettingsAction = component.get('c.deleteQuoteSettings');
        deleteQuoteSettingsAction.setParams({
	      "delQuoteSettId": recId,
	      "qsStngsListJSON": JSON.stringify(quoteStngsList)
	    });
        deleteQuoteSettingsAction.setCallback(this, function(actionResult) {
        	component.set('v.processing', false);
            var results = actionResult.getReturnValue();
            
            if(results.isSuccess){
            	component.set('v.quoteStngsList', results.quoteStngsList);
            }
            else{
            	helper.showError(results.message);
            }            
        })
        $A.enqueueAction(deleteQuoteSettingsAction);
	}
})