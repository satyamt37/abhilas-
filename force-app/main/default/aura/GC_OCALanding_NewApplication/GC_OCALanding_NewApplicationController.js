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
		var pageLink = component.get('v.buttonURL');     	
		var currentLocale = _GCUtility.getLocale(urlLocale, userLocale);
		component.set("v.locale", currentLocale);
	},

	doInit: function (component, event, helper) {
		var urlLocale = _GCUtility.getURLParamValue('language');
		var userLocale = $A.get("$Locale.langLocale");
		var pageLink = component.get('v.buttonURL');     	
		var currentLocale = _GCUtility.getLocale(urlLocale, userLocale);
		component.set("v.locale", currentLocale);		
		
		var getHasCoApp = component.get('c.hasCoApp');
	
		getHasCoApp.setParams({
			locale: currentLocale
		});
		
		getHasCoApp.setCallback(this, function(actionResult) {	
			var state = actionResult.getState();
			if (state === "SUCCESS") {
				var hasCoApp = actionResult.getReturnValue();
				var tile1 = {
					svgIcon: "utility:note",
					title: $A.get("$Label.c.GC_OCALanding_ContentTileTitle1"),
					tagline: $A.get("$Label.c.GC_OCALanding_ContentTileTag1")
				};

				var tile2 = {
					svgIcon: "utility:groups",
					title: $A.get("$Label.c.GC_OCALanding_ContentTileTitle2"),
					tagline: $A.get("$Label.c.GC_OCALanding_ContentTileTag2")
				};

				var tile3 = {
					svgIcon: "utility:email",
					title: $A.get("$Label.c.GC_OCALanding_ContentTileTitle3"),
					tagline: $A.get("$Label.c.GC_OCALanding_ContentTileTag3")
				};

				if (hasCoApp){
					var tileList = [tile1, tile2, tile3];
				}else{
					var tileList = [tile1, tile3];
				}
				
				component.set("v.contentTileData", tileList);
			}
		});
		$A.enqueueAction(getHasCoApp);
	},

	navigate: function(component, event, helper) {
		var pageLink = component.get('v.buttonURL');
		window.open(pageLink, '_self');
        //var urlEvent = $A.get("e.force:navigateToURL");
		//urlEvent.setParams({ "url" : pageLink });
		//urlEvent.fire();
	},

	openModal: function(component, event, helper) {
		component.set('v.closeModal', true);
	},

	closeModal: function(component, event, helper) {
		component.set('v.closeModal', false);
	}
})