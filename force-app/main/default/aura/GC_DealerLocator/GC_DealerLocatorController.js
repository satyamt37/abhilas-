({
	scriptsLoaded : function(component, event, helper) {
		var cbrowserLanguage = _GCUtility.getBrowserLanguageLocale();
		var clocaleCookie = _GCUtility.getCookie('localeCookie');
		var purposeParamValue = _GCUtility.getURLParamValue('purpose');
		var message = _GCUtility.getURLParamValue('csMsg');

		var myPageRef = component.get("v.pageReference");
		var purposeParam = myPageRef ? myPageRef.state.c__purpose : '';
		var msgParam = myPageRef ? myPageRef.state.c__csMsg : '';

        //get setup data
        var getInitializationData = component.get('c.getInitializationData');
        getInitializationData.setParams({ 
        	browserLanguage : cbrowserLanguage,
        	localeCookie : clocaleCookie,
        	purpose : purposeParamValue ? purposeParamValue : purposeParam
        });

        getInitializationData.setCallback(this, function(response) {
        	var state = response.getState();
            if(state === "SUCCESS") {
                var results = response.getReturnValue(); 
                if(results.isSuccess){
	                component.set('v.retailSupportPhone', results.retailSupportPhone);
                    component.set('v.cardSupportPhone', results.cardSupportPhone);
					component.set('v.cvaSupportPhone', results.cvaSupportPhone);
	                component.set('v.dealerLocatorURL', results.dealerLocatorURL);
                    component.set("v.hasCatCard", results.hasCatCard);
                    component.set("v.isInternalUser", results.isInternalUser);
					component.set("v.isDealerPortalUser", results.isDealerPortalUser);
					component.set("v.isCvaUser", results.isCvaUser && results.cvaSupportPhone);
	                component.set('v.country', results.country);

					component.set("v.CatVantageSupportPhone", results.CatVantageSupportPhone);
                    component.set("v.GC_RR_Cat_Vantage", results.GC_RR_Cat_Vantage);
                    component.set("v.hascatvantageenabled", results.hascatvantageenabled);
                    component.set("v.catInsuranceInquiresPhone", results.catInsuranceInquiresPhone);
                    component.set("v.hasCatInsuranceEnabled", results.hasCatInsuranceEnabled);
					
	            }
	            else{
	            	helper.showError(results.message);
	            }
            } 
            else{
            	helper.showError($A.get("$Label.c.GP_Unable_to_process"));
            }
        })
        $A.enqueueAction(getInitializationData); 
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