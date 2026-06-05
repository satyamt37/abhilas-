({
	scriptsLoaded: function(component, event, helper){
		var urlLocale = _GCUtility.getURLParamValue('language');
		var userLocale = $A.get("$Locale.langLocale");		
		var currentLocale = _GCUtility.getLocale(urlLocale, userLocale);
		component.set("v.locale", currentLocale);
        
        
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
        
        var tileList = [tile1, tile2, tile3];
        component.set("v.contentTileData", tileList);

         // Fetch B2C Login URL -- START
        var fetchB2CLoginURLAction = component.get('c.fetchB2CLoginURL');
		fetchB2CLoginURLAction.setCallback(this, function(actionResult) {	
			var state = actionResult.getState();
			// console.log ('state = ' + state);
			if (state === "SUCCESS") {
                component.set('v.B2C_loginURL', actionResult.getReturnValue());
            }
        });
        $A.enqueueAction(fetchB2CLoginURLAction);
		// Fetch B2C Login URL -- END
		
		// Fetch B2C Open Register URL -- START
        var fetchB2CopenregisterURLAction = component.get('c.fetchB2CopenregisterURL');
		fetchB2CopenregisterURLAction.setCallback(this, function(actionResult) {	
			var state = actionResult.getState();
			// console.log ('state = ' + state);
            // console.log ('state = ' + state);
			if (state === "SUCCESS") {
                component.set('v.B2C_registerURL', actionResult.getReturnValue());
            }
        });
        $A.enqueueAction(fetchB2CopenregisterURLAction);   
        // Fetch B2C Open Register URL -- END
	},

     openlogin: function(component, event, helper) {
		//var getloginurl = 'https://mcfagile-catfinancialna.cs16.force.com/mycatfinancial/services/auth/sso/MyCatfinancial_B2C_non_prod';
        var getloginurl = component.get('v.B2C_loginURL');
        // console.log('getloginurl link = ' + getloginurl);       
		window.open(getloginurl, '_self');
	},
    
    openregister: function(component, event, helper) {
		//var getregisterurl = 'https://mcfagile-catfinancialna.cs16.force.com/mycatfinancial/GC_Login?isSignUpVisible=true';
		var getregisterurl = component.get('v.B2C_registerURL');
        // console.log('getregisterurl link = ' + getregisterurl);       
		window.open(getregisterurl, '_self');
        var action = component.get('c.createCookie');
        action.setParams({cookieType: 'createaccount'}); 
        $A.enqueueAction(action);
	}   
    
    
	})