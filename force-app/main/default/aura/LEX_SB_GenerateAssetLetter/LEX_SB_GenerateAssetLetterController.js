({
	doInit : function(component, event, helper) {
		var viewTypeValue = component.get('v.viewType');
		var assetId = component.get('v.recordId');
		
		if(assetId != null){
			//get letter types
	        var getLetterTypes = component.get('c.getLetterTypes');
			getLetterTypes.setParams({
                Id: assetId,
            });

			//console.log('asset id = ' + assetId);
	        getLetterTypes.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
	            component.set('v.letterTypes',results);
	        })
	        $A.enqueueAction(getLetterTypes); 

	        //get field labels
	        var getFieldLabels = component.get('c.getFieldLabels');
	        getFieldLabels.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
	            component.set('v.fieldLabels',results);
	        })
	        $A.enqueueAction(getFieldLabels); 
	        
	        //get getNotaris
	        var getNotaris = component.get('c.getNotaris');
	        getNotaris.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
	            component.set('v.fPDNotariesList',results);
	        })
	        $A.enqueueAction(getNotaris); 

	        //get source of asset
	        var getSourceOfAsset = component.get('c.getSourceOfAsset');
	        getSourceOfAsset.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
	            component.set('v.source',results);
	        })
	        $A.enqueueAction(getSourceOfAsset); 
	        

	        helper.loadLetters(component);
	    }
	},
	generateLetter : function(component, event, helper) {
		var selectedLetterTypeValue = component.get('v.selectedLetterType');
		if(selectedLetterTypeValue == null || selectedLetterTypeValue == ''){
			helper.showError($A.get("$Label.c.Invalid_Letter_Type"));
		}
		else{
			component.set('v.savingForm', true);
			var assetIdValue = component.get('v.recordId');
			var assetLetterValue = component.get('v.assetLetter');

			var generateAssetLetter = component.get('c.generateAssetLetter');
			generateAssetLetter.setParams({
		      "selectedLetterType": selectedLetterTypeValue,
		      "assetId": assetIdValue,
		      "assetLetter": assetLetterValue
		    });

			generateAssetLetter.setCallback(this, function(actionResult) {
				component.set('v.savingForm', false);
	            var results = actionResult.getReturnValue();
	            if(results.isSuccess){
	            	//reset credit letter to null
	            	component.set('v.selectedLetterType', null);
	            	component.set('v.assetLetter', {'sobjectType': 'SB_Asset_Letter__c'});

	            	//refresh credit letters list
	            	helper.loadLetters(component);

	            }
	            else{
	            	helper.showError(results.message);
	            }
	        })
	        $A.enqueueAction(generateAssetLetter);  
		}        
	},
	navigateToAsset : function(component, event, helper) {
		var assetId = component.get('v.recordId');
		var navEvt = $A.get("e.force:navigateToSObject");
	    navEvt.setParams({
	      "recordId": assetId      
	    });
	    navEvt.fire();		       
	},
	resetAssetLetter : function(component, event, helper) {
		component.set('v.assetLetter', {'sobjectType': 'SB_Asset_Letter__c'});		       
	}
	
})