/**
 * @author  dbacher, salesforce.com
 * @date    8/6/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 8/6/18     dbacher
 */
({
	doInit: function (component, event, helper) {
        var urlLocale = _GCUtility.getURLParamValue('language');
		var cookieLocale = _GCUtility.getCookie('localeCookie');
		var currentLocale = _GCUtility.getLocale(urlLocale, null, cookieLocale);
        
        //check if in Login domain, if so need to update 
        //contact us to navigate up one directory
        var url = _GCUtility.getURLPathName();
        if(url.indexOf('/s/login') > 0) {
            component.set("v.isLoginDomain", true);
        }
        

		var initializeDataAction = component.get("c.initializeData");
		initializeDataAction.setParams({
			locale: currentLocale
		});
		initializeDataAction.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				component.set("v.isGuestUser", response.getReturnValue().isGuestUser);
				component.set("v.supportPhoneNumber", response.getReturnValue().supportPhone);
				//component.set("v.organizationId", response.getReturnValue().organizationId);
				//component.set("v.deploymentId", response.getReturnValue().liveChatDeploymentId);
				//component.set("v.chatButtonId", response.getReturnValue().chatButtonId);
				//component.set("v.endpointUrl", response.getReturnValue().endpointUrl);
				//component.set("v.deploymentUrl", response.getReturnValue().deploymentUrl);
				component.set('v.retailSupportPhone', response.getReturnValue().retailSupportPhone);
                component.set('v.cardSupportPhone', response.getReturnValue().cardSupportPhone);
				let retailSupportPhoneLink = encodeURI(response.getReturnValue().retailSupportPhone);
				let cardSupportPhoneLink = encodeURI(response.getReturnValue().cardSupportPhone);
				let CatVantageSupportPhoneLink = encodeURI(response.getReturnValue().CatVantageSupportPhone);

				component.set('v.retailSupportPhoneLink', retailSupportPhoneLink);
				component.set('v.cardSupportPhoneLink', cardSupportPhoneLink);
                component.set("v.hasCatCard", response.getReturnValue().hasCatCard);
                component.set("v.isInternalUser", response.getReturnValue().isInternalUser);

				component.set('v.CatVantageSupportPhoneLink', CatVantageSupportPhoneLink);
				component.set("v.CatVantageSupportPhone", response.getReturnValue().CatVantageSupportPhone);
                component.set("v.hascatvantageenabled", response.getReturnValue().hascatvantageenabled);

			}
		});
		$A.enqueueAction(initializeDataAction);
	},

	/* initChat: function (component, event, helper) {
		if(helper.validateComponent(component)) {
			helper.initChatButton(component, event, helper);
		}
	},

	startChat : function(component, event, helper) {
		liveagent.startChat(component.get("v.chatButtonId"));
	},
*/
	goToContactSupport: function(component, event, helper) {
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({ "url" : "/contactsupport" });
		urlEvent.fire();
	},
    navigateToDealerLocator : function(component, event, helper) {
		var dealerLocatorUrl = component.get('v.dealerLocatorURL');	

		var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
          "url": dealerLocatorUrl
        });
        urlEvent.fire();

	},
})