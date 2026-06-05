/**
 * @author  dbacher, salesforce.com
 * @date    8/8/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 8/8/18     dbacher
 */
({
	afterRender: function (component, helper) {
		var ret = this.superAfterRender();
		var isValid = helper.validateComponent(component);

		if (isValid) {
			var onlineBtn = document.getElementById('btONline');//component.find("btONline");
			var offlineBtn = document.getElementById('btOFFline');//component.find("btOFFline");

			if (component.get("v.previousIsLiveAgentOnline") != null &&
				component.get("v.previousIsLiveAgentOnline") == true && onlineBtn && offlineBtn) {
				$A.util.removeClass(onlineBtn, "toggle");
				$A.util.addClass(offlineBtn, "toggle");
			}
		}

		return ret;
	}
})