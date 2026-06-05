/**
 * @author  dbacher, salesforce.com
 * @date    8/29/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 8/29/18     dbacher
 */
({
	init: function(component, event, helper) {
		helper.defineColumns(component);

		var action = component.get("c.getAssetLists");
		action.setParams({
			contractId: component.get("v.recordId")
		});
		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var returnValues = response.getReturnValue();

				component.set("v.activeAssets", returnValues.activeAssets);
				component.set("v.inactiveAssets", returnValues.inactiveAssets);
				component.set("v.manualAssets", returnValues.manualAssets);
			}
			else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					if (errors[0] && errors[0].message) {
						helper.postToast(component, error, errors[0].message);
					}
				}
				else {
					//console.log("Unknown error");
				}
			}
		});
		$A.enqueueAction(action);
	},

	handleRowSelection: function(component, event, helper) {
		var activeRows = component.find("activeAssetTable").getSelectedRows();
		var inactiveRows = component.find("inactiveAssetTable").getSelectedRows();

		var selectedRows = activeRows.concat(inactiveRows);
		component.set("v.selectedAssets", selectedRows);
	},

	retrieveCollateral: function(component, event, helper) {
		component.set("v.showMessage", false);
		var selectedAssets = component.get("v.selectedAssets");

		if(! selectedAssets || selectedAssets.length == 0){
			helper.postToast(component, 'info', 'No Assets Selected. Please select an asset.');
		}
		else{
			var action = component.get("c.getCollateralValues");
			action.setParams({
				selectedAssets: component.get("v.selectedAssets"),
				contract: component.get("v.contractSimpleRecord")
			});
			action.setCallback(this, function(response) {
				var state = response.getState();
				if (state === "SUCCESS") {
					var returnValues = response.getReturnValue();
					component.set("v.collateralRetrieved", returnValues.collateralRetrieved);
					component.set("v.autoResultAssets", returnValues.autoResultAssets);
					component.set("v.manualResultAssets", returnValues.manualResultAssets);

					$A.get('e.force:refreshView').fire();
				}
				else if (state === "ERROR") {
					var errors = response.getError();
					if (errors) {
						if (errors[0] && errors[0].message) {
							helper.postToast(component, 'error', errors[0].message);
						}
					}
					else {
						//console.log("Unknown error");
					}
				}
			});
			$A.enqueueAction(action);
		}
	},

	closeQuickAction: function(component, event, helper) {
		$A.get("e.force:closeQuickAction").fire();
	},

	showSpinner: function(component, event, helper) {
		component.set("v.isSpinner",true);
	},

	hideSpinner: function(component, event, helper) {
		component.set("v.isSpinner",false);
	},
    //SP ALM3026
        
    	downloadCSV : function(component,event,helper){
        
        // get the Records [contact] list from 'ListOfContact' attribute 
        var Data = component.get("v.activeAssets");
        
        // call the helper function which "return" the CSV data as a String   
        var csv = helper.convertArrayOfObjectsToCSV(component,helper,Data);   
        if (csv == null){return;} 
        
        // ####--code for create a temp. <a> html tag [link tag] for download the CSV file--####     
        var hiddenElement = document.createElement('a');
        hiddenElement.href = 'data:text/csv;charset=utf-8,' + encodeURI(csv);
        hiddenElement.target = '_self'; // 
        hiddenElement.download = 'ActiveAssets.csv';  // CSV file Name* you can change it.[only name not .csv] 
        document.body.appendChild(hiddenElement); // Required for FireFox browser
        hiddenElement.click(); // using click() js function to download csv file
    }
})