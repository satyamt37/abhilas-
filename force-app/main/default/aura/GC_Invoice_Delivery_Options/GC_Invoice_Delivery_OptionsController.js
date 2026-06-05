({
	init : function(component, event, helper) {
        component.set("v.accountColumns", [
			{label: $A.get("$Label.c.account"), fieldName: 'AccountName', type: 'string', sortable: true}
		]);
	    var actionInit = component.get("c.getInit");
		actionInit.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				component.set("v.dataWrapper", response.getReturnValue());
			}
		});
		$A.enqueueAction(actionInit);

        var action = component.get('c.getAccounts');
        action.setCallback(this, function(actionResult) {
            /*var results = actionResult.getReturnValue().map(function(account){
                return {
                    label: account.Name,
                    value: account.CCAN__c
                }
            });

            if(results.length > 0){
            	component.set("v.Select_Account", results[0].value);
            }*/
            var results = actionResult.getReturnValue();
            component.set("v.accounts", results);            
        });
        $A.enqueueAction(action);
        helper.setPickList(component);
	},
    handleChange : function(component, event, helper) {
        var changeValue = event.getParam("value");
        component.set("v.Invoice_Delivery", changeValue);
    },
    handleTypeChange : function(component, event, helper) {
        //debugger;
        var changeValue = event.getParam("value");
        var invoiceDeliveryType = component.get("v.Invoice_Delivery_Type");
        if (invoiceDeliveryType.length === 0 || invoiceDeliveryType == 'Paper') {
            component.set("v.email",'');
            component.set("v.confirmEmail",'');
            //component.find('email').each(function (item) { item.value = ''});
        }
        component.set("v.Invoice_Delivery_Type", changeValue);
    },
    showSample: function(component, event, helper) {
        $A.get("e.force:navigateToURL").setParams({ 
       		"url": "../gc-invoice-email-sample" 
    	}).fire();
    },
    resetOptions: function(component, event, helper){
        helper.resetOptionsHelper(component);
    },
    saveOptions: function(component, event, helper) {
	    var components = [];
        components.push(component.find('invoiceDeliveryOptions' || []));
        components.concat(component.find('email') || []);
        var allValid = (components).reduce(function (validSoFar, inputCmp) {
          inputCmp.showHelpMessageIfInvalid();
          return validSoFar && inputCmp.get('v.validity').valid;
        }, true);
        var selectedItems = component.get("v.selectedItems");
        if (allValid && selectedItems.length>0) {
           helper.saveOptions(component);
           helper.resetOptionsHelper(component);
        } else {
          	var resultsToast = $A.get("e.force:showToast");
            resultsToast.setParams({
                "type": "error",
                "mode": "sticky",
                "title": $A.get("$Label.c.GP_Invoice_Delivery_Options"),
                "message": $A.get("$Label.c.GP_Enter_Valid_Email_ID")
            }); 
            resultsToast.fire();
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
            }
            else {
                target.set("v.variant", "");
        	}
        }
        else {
             return;
        }

	},
    handleRowSelected: function (component, event, helper) {
		var action = event.getParam("selectedRows");
        component.set("v.selectedItems", action);
	},
})