/**
 * @author  dbacher, salesforce.com
 * @date    8/7/18
 * @group
 *
 * @description Modification from: https://help.salesforce.com/articleView?id=000247349&type=1
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 8/7/18     dbacher           Initial creation (US385)
 */
({
	init : function(component, event, helper) {
		if(component.get("v.paramURL")) {
			// <ltng:require scripts="{!v.urls}"/>
			$A.createComponent("ltng:require", {
				scripts: [component.get("v.paramURL")]
			}, function (ltngRequire) {
				component.set("v.body", [ltngRequire]);

				//fire a script loaded event
				var scriptLoadedEvent = component.getEvent("scriptLoaded");
				scriptLoadedEvent.fire();
			});
		}
	}
})