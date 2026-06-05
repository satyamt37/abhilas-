/**
 * @author  dbacher, salesforce.com
 * @date    7/18/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 7/18/18     dbacher
 */
({
	scriptsLoaded: function(component, event, helper){
		var urlLocale = _GCUtility.getURLParamValue('language');
		var userLocale = $A.get("$Locale.langLocale");
		var currentLocale = _GCUtility.getLocale(urlLocale, userLocale);
		component.set("v.locale", currentLocale);

        // Capture the cartid parameter from the URL As part of userStory#58291
        var cartId = _GCUtility.getURLParamValue('cartId');
        if (cartId) {
            // Create a cookie to save the cartid in the browser session
            document.cookie = "cartId=" + cartId + "; path=/";
        }
	},
})