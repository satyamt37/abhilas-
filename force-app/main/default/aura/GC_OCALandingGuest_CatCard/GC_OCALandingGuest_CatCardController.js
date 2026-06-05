({
	scriptsLoaded: function(component, event, helper){
		var urlLocale = _GCUtility.getURLParamValue('language');
		var userLocale = $A.get("$Locale.langLocale");
		var currentLocale = _GCUtility.getLocale(urlLocale, userLocale);
        
		component.set("v.locale", currentLocale);
        
         // Fetch B2C Login URL -- START
        var fetchB2CLoginURLAction = component.get('c.fetchB2CLoginURL');
		fetchB2CLoginURLAction.setCallback(this, function(actionResult) {	
			var state = actionResult.getState();
			if (state === "SUCCESS") {
                component.set('v.B2C_loginURL', actionResult.getReturnValue());
            }
        });
        $A.enqueueAction(fetchB2CLoginURLAction);
        
       // Fetch B2C Open Register URL -- START
        var fetchB2CopenregisterURLAction = component.get('c.fetchB2CopenregisterURL');
		fetchB2CopenregisterURLAction.setCallback(this, function(actionResult) {	
			var state = actionResult.getState();
			if (state === "SUCCESS") {
                component.set('v.B2C_registerURL', actionResult.getReturnValue());
            }
        });
        $A.enqueueAction(fetchB2CopenregisterURLAction);   
        // Fetch B2C Open Register URL -- END 
   	},
    

     openlogin: function(component, event, helper) {
        var getloginurl = component.get('v.B2C_loginURL');     
		window.open(getloginurl, '_self');
	},
    
    openregister: function(component, event, helper) {
        var getregisterurl = component.get('v.B2C_registerURL');    
		window.open(getregisterurl, '_self');
        var action = component.get('c.createCookie');
        action.setParams({cookieType: 'createaccount'}); 
        $A.enqueueAction(action);
	}
    
    
})