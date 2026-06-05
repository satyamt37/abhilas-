/**
 * @author  dbacher, salesforce.com
 * @date    7/13/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 7/13/18     dbacher          US327
 */
({
	navigateToURL: function(component, url) {
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({ "url" : url });
		urlEvent.fire();
	}
})