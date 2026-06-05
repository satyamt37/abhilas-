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
                
                component.set("v.Officename", response.getReturnValue().Officename);
                component.set("v.FPDOfficeAddress1", response.getReturnValue().FPDOfficeAddress1);
                component.set("v.FPDOfficeAddress2", response.getReturnValue().FPDOfficeAddress2);
                component.set("v.FPDOfficeAddress3", response.getReturnValue().FPDOfficeAddress3);
                component.set("v.CompanyRegNumber", response.getReturnValue().CompanyRegNumber);
				
			}
		});
		$A.enqueueAction(initializeDataAction);
	},
})