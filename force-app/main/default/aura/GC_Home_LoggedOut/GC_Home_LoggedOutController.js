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
	scriptsLoaded: function(component, event, helper){
		var urlLocale = _GCUtility.getURLParamValue('language');
		var browserLanguage = _GCUtility.getBrowserLanguageLocale();
		var cookieLocale = _GCUtility.getCookie('localeCookie');

		var currentLocale = _GCUtility.getLocale(urlLocale, browserLanguage, cookieLocale);
		var currentLanguage = _GCUtility.getLanguage(currentLocale);

		var cookieCountry = _GCUtility.getCookie('countryCookie');
		var currentCountry = cookieCountry ? cookieCountry : _GCUtility.getCountry(currentLocale);

		currentLocale = currentLanguage + '_' + currentCountry;

		// define getLoginURL controller action
		var action = component.get("c.getLoggedOutTiles");
		action.setParams({
			countryCode: currentCountry
		});
		action.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var settings = response.getReturnValue();
				component.set("v.dynamicTileSettings", settings);

				var tileList = helper.createTileData(component, helper, settings);
				component.set("v.contentTileData", tileList);
			}
			else {
				console.log("Unknown error");
			}
		});
		$A.enqueueAction(action);
	},
})