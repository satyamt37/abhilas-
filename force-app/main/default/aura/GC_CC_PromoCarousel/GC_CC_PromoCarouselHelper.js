({
	loadBanner : function(component) {  
		var cbrowserLanguage = _GCUtility.getBrowserLanguageLocale();
		var clocaleCookie = _GCUtility.getCookie('localeCookie');

		var action = component.get('c.getBanners');
		action.setParams({ browserLanguage : cbrowserLanguage});
		action.setParams({ clocaleCookie : clocaleCookie });

		action.setCallback(this, function(response) {       
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set('v.bannerData', response.getReturnValue());
             }
             else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                    }
                } else {
                }
            }
        });
        $A.enqueueAction(action); 
	}
})