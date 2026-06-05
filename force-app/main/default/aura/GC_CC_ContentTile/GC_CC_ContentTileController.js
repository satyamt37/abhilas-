/**
 * @author  dbacher, salesforce.com
 * @date    7/19/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 7/19/18     dbacher
 */
({
	navigate: function(component, event, helper) {
		var pageLink = event.getSource().get("v.value");
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({ "url" : pageLink });
		urlEvent.fire();
	},
})