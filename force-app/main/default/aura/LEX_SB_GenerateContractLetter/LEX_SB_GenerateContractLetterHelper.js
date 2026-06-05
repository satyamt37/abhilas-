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
    showWarning: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "warning",
            "mode": "dismissible",
            "title": "",
            "message": message,
            "duration": "10000"
        });
        resultsToast.fire();    
    },
    loadLetters: function(component){
    	var contractIdValue = component.get('v.recordId');
    	if(contractIdValue != null){
	        //get letter types
	        var getLetterList = component.get('c.getLetterList');

	        getLetterList.setParams({
			      "contractId": contractIdValue  
			    });

	        getLetterList.setCallback(this, function(actionResult) {
	            var results = actionResult.getReturnValue();          
		        component.set('v.letterList',results);
	        })
	        $A.enqueueAction(getLetterList);
	    }
    },
    setBuyoutColumns: function(component, refClass){
        var buyOutColumns = [];
        buyOutColumns.push({label:"Buyout Name", fieldName: 'buyoutURL', type: 'url', typeAttributes: { label: { fieldName: 'buyoutName' }, target: '_blank' }, sortable: true});
        buyOutColumns.push({label:"Buyout Type", fieldName:'buyoutType', type:'text', sortable: true, cellAttributes: { alignment: 'left' }});
        if(refClass.Buyout_Type__c == 'M'){
            buyOutColumns.push({label:"Buyout Total (Manual)", fieldName:'buyoutTotalManual', type:'currency', sortable: true, cellAttributes: { alignment: 'right' }});
        }
        if(refClass.Buyout_Type__c == 'T'){
            buyOutColumns.push({label:"Buyout Total (Tax Lease)", fieldName:'buyoutTotalTaxLease', type:'currency', sortable: true, cellAttributes: { alignment: 'right' }});
        }
        if(refClass.Buyout_Type__c == 'S'){
            buyOutColumns.push({label:"Buyout Total (SA Manual)", fieldName:'buyoutTotalSAManual', type:'currency', sortable: true, cellAttributes: { alignment: 'right' }});
        }
        if(refClass.Buyout_Type__c == 'ST'){
            buyOutColumns.push({label:"Buyout Total (SA Tax Lease)", fieldName:'buyoutTotalSATaxLease', type:'currency', sortable: true, cellAttributes: { alignment: 'right' }});
        }
        buyOutColumns.push({label:"Created Date", fieldName:'createdDate', type:'date', sortable: true, cellAttributes: { alignment: 'left' }, typeAttributes:{year : "numeric", month :"numeric" ,day:"numeric", hour:"2-digit",minute:"2-digit", timeZoneName:"short", hour12:"true"}});
        buyOutColumns.push({label:"Created By", fieldName:'createdByName', type:'text', sortable: true, cellAttributes: { alignment: 'left' }});
        component.set('v.buyOutColumns', buyOutColumns);
    },
    resetPageData: function(component){        
        component.set('v.selectedAtiveAssetsList', []);
        component.set('v.selectedInactiveAssetsList', []);
        component.set('v.selectedBuyoutList', []);
        component.set('v.selectedInsuranceList', []);
        component.set('v.buyoutList', []);
        component.set('v.insuranceList', []);
        component.set('v.activeAssetsList', []);
        component.set('v.inactiveAssetsList', []);
        component.set('v.warningPresened', false);       
    }
    
})