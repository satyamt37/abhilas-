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
	scriptsLoaded: function(component, event, helper){
		var urlLocale = _GCUtility.getURLParamValue('language');
		var browserLanguage = _GCUtility.getBrowserLanguageLocale();
		var cookieLocale = _GCUtility.getCookie('localeCookie');

		var currentLocale = _GCUtility.getLocale(urlLocale, browserLanguage, cookieLocale);
		var currentLanguage = _GCUtility.getLanguage(currentLocale);


        // define getLoginURL controller action
        var actionGetURL = component.get("c.getLoginURL");
        actionGetURL.setParams({
            language: currentLanguage
        });
        actionGetURL.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var url = response.getReturnValue();
                component.set("v.loginURL", url);
            } else {
                console.log("Unknown error");
            }
        });
        $A.enqueueAction(actionGetURL);
	},

	navigate: function(component, event, helper) {
		var pageLink = event.getSource().get("v.value");
		helper.navigateToURL(component, pageLink);
	},

	navigateToLogin: function (component, event, helper) {
		window.location = component.get("v.loginURL");
	},
})