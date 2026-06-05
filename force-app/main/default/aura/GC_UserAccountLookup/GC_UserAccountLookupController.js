/**
 * @author  dbacher, salesforce.com
 * @date    8/15/18
 * @group
 *
 * @description
 *
 * @log 
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 8/15/18     dbacher
 */
({
	doInit: function (component, event, helper) {
		var actionSearchOptions = component.get("c.getSearchOptions");

		actionSearchOptions.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var options = response.getReturnValue();
				component.set("v.searchOptions", options);
				component.set("v.searchOption", options[0].value);
			}
		});
		$A.enqueueAction(actionSearchOptions);

		helper.generateColumns(component, helper);
	},

	doSearch: function (component, event, helper) {
		helper.doSearch(component, event, helper);
	},

	handleRowAction: function (component, event, helper) {
		var action = event.getParam("action").name;
		var row = event.getParam("row");

		if(action == "delete") {
			var actionRemoveAccount = component.get("c.removeAccount");
			actionRemoveAccount.setParams({
				removeAcctId: row.Id,
				searchUserId: component.get("v.searchUserId")
			});
			actionRemoveAccount.setCallback(this, function (response) {
				var state = response.getState();
				if (state === "SUCCESS") {
					helper.doSearch(component, event, helper);
				}
				else {
					component.find('notifLib').showToast({
						"message": response.getError()[0].message,
						"variant": "error",
						"mode": "dismissable"
					});
				}
			});
			$A.enqueueAction(actionRemoveAccount);
		}
	},
    
    /* MCF UI: princmr - Check if input field has changed, if so then remove label */
    itemsChange: function (component, event) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        var auraID = target.get("v.id");
        
       

        // princmr - labels are never shown for search fields so no need to run through logic to show/hide labels
        if (auraID != "enter-search") {
            if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
                target.set("v.variant", "label-hidden");
                console.log('label is hidden - mp');
            }
            else {
                target.set("v.variant", "");
                console.log('label is NOT hidden - mp');
        	}
        }
        else {
             return;
        }
	}
})