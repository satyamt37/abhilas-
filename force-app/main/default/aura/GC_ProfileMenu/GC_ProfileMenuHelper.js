/**
 * @author  dbacher, salesforce.com
 * @date    8/21/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 8/21/18     dbacher          US499
 */
({
	navigateToURL: function(component, url) {
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({ "url" : url });
		urlEvent.fire();
	}
})