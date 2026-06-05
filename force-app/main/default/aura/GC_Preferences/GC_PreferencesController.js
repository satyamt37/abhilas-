/**
 * @author  dbacher, salesforce.com
 * @date    8/14/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 8/14/18     dbacher          US298
 */
({
	doInit: function (component, event, helper) {
		var action = component.get("c.displayInventoryDeliveryOptions");
		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				component.set("v.displayInventoryDeliveryOption", response.getReturnValue());
			}
		});
		$A.enqueueAction(action);
	},

	navigateToUserMaintenance: function (component, event, helper) {
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({ "url" : "/gc-usermaintenance" });
		urlEvent.fire();
	},

	navigateToInvoiceDeliveryOptions: function (component, event, helper) {
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({ "url" : "/gc-invoice-delivery-options" });
		urlEvent.fire();
	},
})