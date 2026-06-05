({
	setPickList : function(component) {
		component.set('v.Invoice_Delivery_Options_List', [
            {label:$A.get("$Label.c.GP_Choose_different_delivery"), value: 'different'},
            {label:$A.get("$Label.c.GP_Deliver_all_of_my_invoices_the_same_way"), value:'same'}]
        );
       	component.set('v.Invoice_Delivery_Type_List', [
            {label:$A.get("$Label.c.GP_Mail_paper_invoice"), value: 'Paper'},
            {label:$A.get("$Label.c.GP_Email_invoice"), value:'Email'},
        	{label:$A.get("$Label.c.GP_Mail_and_e_mail_invoices"), value:'Both'}]
        );
	},
    resetOptionsHelper: function(component) {
        component.set("v.Select_Account", null);
        component.set("v.Invoice_Delivery", '');
        component.set("v.Invoice_Delivery_Type", '');
        component.set("v.email", '');
        component.set("v.confirmEmail", '');
        component.find('acctTable').resetRows();
        component.set("v.selectedItems", null);
    },
    saveOptions : function(component) {
     	var action = component.get("c.saveInvoiceDeliveryOptions");
        var deliveryType = component.get("v.Invoice_Delivery_Type");
        var invoiceDelivery = component.get("v.Invoice_Delivery");
        var selectAccount = component.get("v.Select_Account");
        var email = component.get("v.email"); 
        var confirmEmail = component.get("v.confirmEmail");
        var selectedItems = component.get("v.selectedItems");
        if(email != confirmEmail) {
            var errorToast = $A.get("e.force:showToast");
                errorToast.setParams({
                    "type": "error",
                    "mode": "sticky",
                    "message": $A.get("$Label.c.Email_addresses_do_not_match")
                });
                errorToast.fire();
        }
        else {
            component.set('v.processing', true);
            /*var accounts = JSON.parse(JSON.stringify(component.get("v.accounts")));
            
            if(invoiceDelivery === 'same') {
                selectAccount = accounts.map(function(account) {
                    return account.value
                })
            }*/
            var selectedAccountNumbers = [];
            selectedItems.forEach((a) => {
                selectedAccountNumbers.push(a.CCAN);
            });
            action.setParams({
                accountNumbers: selectedAccountNumbers,
                choice: deliveryType,
                email : email
            });
            

            action.setCallback(this, function(actionResult) {
                component.set('v.processing', false);
                var state = actionResult.getState();
				if (state === "SUCCESS") {
					var response = actionResult.getReturnValue();
					var resultsToast = $A.get("e.force:showToast");
					resultsToast.setParams({
						"type": response.isSuccess ? "success" : "error",
 						duration:' 500',
						"mode": "pester",						
                        "title": $A.get("$Label.c.GP_Invoice_Delivery_Options"),
						"message": response.message
					});
					resultsToast.fire();
				}
            });
            $A.enqueueAction(action);
        }
    }
})