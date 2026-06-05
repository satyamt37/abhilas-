({
	doInit : function(component, event, helper) {
		helper.getMenuItemsHelper(component);
	},

	onClick: function (component, event, helper) {
		var pageLink = event.currentTarget.getAttribute("data-menu-item-link");
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({"url": pageLink});
		urlEvent.fire();
	}
})