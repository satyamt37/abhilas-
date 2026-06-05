({
	init : function(component, event, helper) {
		//get visibility settings
		var getVisibilityControlSettings = component.get('c.getVisibilityControlSettings');

        getVisibilityControlSettings.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            component.set('v.formSettings', results.formSettings);
			component.set('v.prelimQuestionsSettings', results.prelimQuestionsSettings);
			component.set('v.businessContactSettings', results.businessContactSettings);
			component.set('v.businessBackgroundSettings', results.businessBackgroundSettings);
			component.set('v.ownershipSettings', results.ownershipSettings);
			component.set('v.referenceSettings', results.referenceSettings);
			component.set('v.signSubmitSettings', results.signSubmitSettings);
        })
        $A.enqueueAction(getVisibilityControlSettings);

        //load oca 
        var getApplication = component.get('c.getApplication');
        getApplication.setParams({ 
    		ocaSFDCId : component.get('v.recordId')
    	});

        getApplication.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            component.set('v.ocaRegistration', results.oca);
			component.set('v.ocaOwners', results.ocaOwners);

			var ocaBankReferences = results.ocaBankReferences;
			// pull out the first 2 bank references and assign them
			if(ocaBankReferences.length >= 1){
				component.set("v.ocaBankRef1", ocaBankReferences[0]);
			}
			if(ocaBankReferences.length >= 2){
				component.set("v.ocaBankRef2", ocaBankReferences[1]);
			}
        })
        $A.enqueueAction(getApplication);
	}
})