({
	doInit : function(component, event, helper) {
		//set asset columns
		component.set('v.assetColumns', [
	      	{label:"Asset Number", fieldName: 'assetUrl', type: 'url', typeAttributes: { label: { fieldName: 'assetNumber' }, target: '_blank' }, sortable: true},
	      	{label:"Contract Number", fieldName:'contractUrl', type:'url', typeAttributes: { label: { fieldName: 'contractNumber' }, target: '_blank' }, sortable: true},
	      	{label:"Asset Type", fieldName:'assetType', type:'text', sortable: true, cellAttributes: { alignment: 'left' }},
	      	{label:"Serial Number", fieldName:'serialNumber', type:'text', sortable: true, cellAttributes: { alignment: 'left' }},
	      	{label:"Asset Model", fieldName:'assetModel', type:'text', sortable: true, cellAttributes: { alignment: 'left' }}
      	]);

		//set contract columns
    	component.set('v.contractColumns', [
	      	{label:"Contract Name", fieldName: 'contractName', type: 'text', sortable: true},
	      	{label:"Record Type", fieldName:'recordTypeName', type:'text', sortable: true},
	      	{label:"Contract Type", fieldName:'contractType', type:'text', sortable: true},
	      	{label:"Default Flag", fieldName:'defaultFlag', type:'boolean', sortable: true},
	      	{label:"Next Due Date", fieldName:'nextDueDate', type:'date', sortable: true},
	      	{label:"Balance Remaining", fieldName:'balanceRemaining', type:'currency', sortable: true},
	      	{label:"Active Assets", fieldName:'activeAssets', type:'number', sortable: true},
	      	{label:"Repo Flag", fieldName:'repoFlag', type:'boolean', sortable: true},
	      	{label:"Total Past Due", fieldName:'totalPastDue', type:'currency', sortable: true},
	      	{label:"Modification Flag", fieldName:'modificationFlag', type:'boolean', sortable: true},
	      	{label:"Contract Status", fieldName:'contractStatus', type:'text', sortable: true}
      	]);    	
    	

		var accountIdValue = component.get('v.recordId');
		if(accountIdValue != null){
			//get letter types
	        var getLetterTypes = component.get('c.getLetterTypes');
	        getLetterTypes.setParams({
		      "accountId": accountIdValue
		    });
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
	        
	        //get repo types
	        var getRepoTypes = component.get('c.getRepoTypes');
	        getRepoTypes.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
	            component.set('v.repoTypes',results);
	        })
	        $A.enqueueAction(getRepoTypes); 

	        //get repo types
	        var getActionTakenTypes = component.get('c.getActionTakenTypes');
	        getActionTakenTypes.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();
	            component.set('v.actionTakenTypes',results);
	        })
	        $A.enqueueAction(getActionTakenTypes); 


	        helper.loadLetters(component);
	    }
	},
	navigateToAccount : function(component, event, helper) {
		var accountId = component.get('v.recordId');
		var navEvt = $A.get("e.force:navigateToSObject");
	    navEvt.setParams({
	      "recordId": accountId      
	    });
	    navEvt.fire();		       
	},
	selectedLetterTypeChanged : function(component, event, helper) {

		helper.resetPageData(component);

		var selectedLetterTypeValue = component.get('v.selectedLetterType');
		var accountIdValue = component.get('v.recordId');
		
		if(selectedLetterTypeValue == null || selectedLetterTypeValue == ''){
			component.set('v.refClass', null);
		}
		else{
			component.set('v.processing', true);
			var getRefClass = component.get('c.getRefClass');
			getRefClass.setParams({
		      "selectedLetterType": selectedLetterTypeValue,
		      "accountId": accountIdValue		      
		    });
			getRefClass.setCallback(this, function(actionResult) {
				component.set('v.processing', false);
	            var results = actionResult.getReturnValue();
	            
	            if(results.isSuccess){
					//console.log('ref class = ' + results.refClass.Class__c);
	            	component.set('v.refClass', results.refClass);
	            	component.set('v.assetList', results.assets);
	            	component.set('v.activeContractList', results.activeContractList);
	            	component.set('v.inactiveContractList', results.inactiveContractList); 	            	
	            }
	            else{
	            	helper.showError(results.message);
	            	component.set('v.refClass', null);
	            	component.set('v.selectedLetterType', null);
	            }
	        })
	        $A.enqueueAction(getRefClass);
	    }

	},
	handleRowSelection: function(component, event, helper) {
		var tableIdentifier = event.getParam("tableIdentifier");
		if(tableIdentifier == 'assets'){
			component.set("v.selectedAssets", event.getParam("selectedRows"));
		}
		else if(tableIdentifier == 'activeContracts'){
			component.set("v.selectedActiveContracts", event.getParam("selectedRows"));
		}	
		else if(tableIdentifier == 'inactiveContracts'){
			component.set("v.selectedInactiveContracts", event.getParam("selectedRows"));
		}	
	},
	generateLetter: function(component, event, helper) {
		var selectedLetterTypeValue = component.get('v.selectedLetterType');
		if(selectedLetterTypeValue == null || selectedLetterTypeValue == ''){
			helper.showError($A.get("$Label.c.Invalid_Letter_Type"));
		}
		else{
			//get selected assets and contracts
			var selectedAssets = component.get("v.selectedAssets");		
			var selectedActiveContracts = component.get("v.selectedActiveContracts");	
			var selectedInactiveContracts = component.get("v.selectedInactiveContracts");	
			var refCalss = component.get("v.refClass");	

			//validate if assets are selected
			if(refCalss.Class__c == '2' && (selectedAssets == null || selectedAssets.length == 0))
            {
                helper.showError($A.get("$Label.c.Asset_Error"));
                return;
            }
            //validate contracts are selected
            if(refCalss.Letter_Code__c =='USACCREPOSLTR'  && selectedActiveContracts.length == 0 && selectedInactiveContracts.length == 0)
            {
                helper.showError($A.get("$Label.c.Please_select_at_least_one_contract"));
                return;
            }

            //validate all for entrees are valid
            var formElements = component.find('accountLetterData');
			var allValid = true;

			if(Array.isArray(formElements)){
			
				allValid = formElements.reduce(function (validSoFar, inputCmp) {
	            inputCmp.showHelpMessageIfInvalid();
	            return validSoFar && inputCmp.get('v.validity').valid;
	        	}, true);
			}
    
        	if (allValid) {

				component.set('v.processing', true);

				var AccountIdValue = component.get('v.recordId');
				var accountLetterValue = component.get('v.accountLetter');

				var generateAccountLetter = component.get('c.generateAccountLetter');
				generateAccountLetter.setParams({
			      "selectedLetterType": selectedLetterTypeValue,
			      "accountId": AccountIdValue,
			      "accountLetter": accountLetterValue,
			      "selectedAssetsJSON": JSON.stringify(selectedAssets),
			      "selectedActiveContractListJSON": JSON.stringify(selectedActiveContracts),
			      "selectedInactiveContractListJSON": JSON.stringify(selectedInactiveContracts),
			      "refClass":refCalss
			    });

				generateAccountLetter.setCallback(this, function(actionResult) {
					component.set('v.processing', false);
		            var results = actionResult.getReturnValue();
		            if(results.isSuccess){
		   				//reset data for a new entry
		            	component.set('v.selectedLetterType', null);
		            	component.set('v.refClass', null);
		            	helper.resetPageData(component);

		            	//refresh Account letters list
		            	helper.loadLetters(component);

		            }
		            else{
		            	helper.showError(results.message);
		            }
		        })
		        $A.enqueueAction(generateAccountLetter);  
		    }
		}        
	}
})