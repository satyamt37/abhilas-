({
     doInit: function (component, event, helper) {                 
        var action = component.get('c.getUserInfo');
       
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set('v.isDealerUser', response.getReturnValue().isDealerUser);
                component.set('v.isInternalUser', response.getReturnValue().isInternalUser);
                component.set('v.isCustomerUser', response.getReturnValue().isCustomerUser);
            }
            else {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
     },   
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
					
                	results.supportRequest.Description = message ? message : msgParam;
	                component.set('v.supportPhone', results.supportPhone);
	                //component.set('v.purposeList', results.purposeList);
	                component.set('v.retailPurposeList', results.retailPurposeList);
	                component.set('v.catCardPurposeList', results.catCardPurposeList);
					component.set('v.cvaPurposeList', results.cvaPurposeList);
					component.set('v.catVantagePurposeList', results.catVantagePurposeList);
                    component.set('v.inqTypeList', results.inquiryTypeList);
                    component.set('v.retailAccountList', results.retailAccountList);
                    component.set('v.catcardAccountList', results.catcardAccountList);
					component.set('v.catVantageAccountList', results.catVantageAccountList);
	                component.set('v.dealerLocatorURL', results.dealerLocatorURL);
	                component.set('v.supportRequest', results.supportRequest);
	                component.set('v.country', results.country);
                    component.set('v.RETAIL_INQTYPE', results.RETAIL_INQTYPE);
                    component.set('v.CATCARD_INQTYPE', results.CATCARD_INQTYPE);
					component.set('v.CVA_INQTYPE', results.CVA_INQTYPE);
					component.set('v.CATVANTAGE_INQTYPE', results.CATVANTAGE_INQTYPE);
                    component.set('v.hasContract', results.hasContract);
					component.set('v.hasCatCard', results.hasCatCard);
					component.set('v.hasCatVantage', results.hasCatVantage);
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
        //onSelectChange();
	},
	/* CA 7205 
	 * navigateToDealerLocator : function(component, event, helper) {
		var dealerLocatorUrl = component.get('v.dealerLocatorURL');	

		var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
          "url": dealerLocatorUrl
        });
        urlEvent.fire();

	},*/
	submitSR : function(component, event, helper) {	
        	component.set('v.savingForm', true);
			var createSupportCase = component.get('c.createSupportCase');
			var supportCase = component.get('v.supportRequest');
			var userCountry = component.get('v.country');
            var selectedInqType = component.get('v.selectedInqType');
            var selectedAcc = component.get('v.selectedAccount');
         
			//alert(JSON.stringify(supportCase));
			createSupportCase.setParams({ 
				sr : supportCase,
				country : userCountry,
                selectedInqType : selectedInqType,
                selectedAcc: selectedAcc
            });

			createSupportCase.setCallback(this, function(response) {
				component.set('v.savingForm', false);
	        	var state = response.getState();
	            if(state === "SUCCESS") {
	                var results = response.getReturnValue();  
	                if(results.isSuccess){	 
	                    helper.fireGAEvent(component, state);                       
		                helper.showSuccess(results.message);
		                
		                var urlEvent = $A.get("e.force:navigateToURL");
				        urlEvent.setParams({
				          "url": "/contactsupport"
				        });
				        urlEvent.fire();
				    }					            
		            else{
	                    helper.fireGAEvent(component, 'failed'); 
		            	helper.showError(results.message);
		            }
	            } 
	            else{
	                helper.fireGAEvent(component, state); 
	            	helper.showError($A.get("$Label.c.GP_Unable_to_process"));
	            }
	        })
	        $A.enqueueAction(createSupportCase); 
	},
    
     /* MCF UI: princmr - Check if input field has changed, if so then remove label */
    itemsChange: function (component, event, helper) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        var auraID = target.get("v.id");
        
        // princmr - labels are never shown for search fields so no need to run through logic to show/hide labels
        if (auraID != "enter-search") {
            if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
                target.set("v.variant", "label-hidden");
            }
            else {
                target.set("v.variant", "");
        	}
        }
        else {
             return;
        }
		helper.validateInputs(component, event);
	}, 
        
    onSelectchange: function(component, event, helper) {
        var value = component.find("inqTypeSelect").get("v.value")
        component.set('v.selectedInqType', value);
		helper.validateInputs(component, event);        
	},
    
    onAccountSelectchange: function(component, event, helper) {
        var value = component.find("accountSelect").get("v.value")
        component.set('v.selectedAccount', value);
		helper.validateInputs(component, event);
	},
	onPurposechange: function(component, event, helper) {
		helper.validateInputs(component, event);
	}
    
})