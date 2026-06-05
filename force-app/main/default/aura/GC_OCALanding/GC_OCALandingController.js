/**
 * @author  dbacher, salesforce.com
 * @date    7/30/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 7/30/18     dbacher
 */
({
	doInit: function (component, event, helper) {
		// for a guest user we display the GC_OCALanding_NewApplication component with a register button
		// for logged in users, they only see the GC_OCALanding_NewApplication if they do not have an active OCA
		
		helper.getApplicationAccess(component, event, helper); // Added By Santoshi
		var isGuestUserAction = component.get("c.getRunningUser");
		//console.log('in parent init');
		isGuestUserAction.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var user = response.getReturnValue();
				component.set("v.user", user.returnedUser);	
                
				var isGuest = user.returnedUser.UserType == "Guest";
				component.set("v.isGuest", isGuest);
				var sublink = user.sublink;

				if(!isGuest){
					component.set("v.buttonLabel", $A.get("$Label.c.GC_Apply_Now"));
					component.set("v.buttonURL", window.location.origin + sublink);              
				}
				else{
                    var ocaName = _GCUtility.getURLParamValue('oca');
					component.set("v.buttonLabel", $A.get("$Label.c.GC_Register_to_Apply_Now"));
                    if(ocaName)
						component.set("v.buttonURL", user.loginURL + "register");
                    else
						component.set("v.buttonURL", user.loginURL + "register");
					
					component.set("v.isLoaded", true);
					
                    
        			//console.log('is loaded =' + component.get("v.isLoaded"));
				}
			}
		});
		$A.enqueueAction(isGuestUserAction);

		// fetch the active OCA for the running user
		var getApplicationAction = component.get("c.getApplication");
		getApplicationAction.setCallback(this, function(response) {
			var state = response.getState();
	
			if (state === "SUCCESS") {
				var returnVal = response.getReturnValue();

				component.set("v.onlineCreditApp", returnVal.oca);
			//	console.log('Im here landing else'+component.get("v.onlineCreditApp.Dual_Design_OCA__c"));
				component.set("v.dualDesignTrue", component.get("v.onlineCreditApp.Dual_Design_OCA__c"));

				component.set("v.owners", returnVal.ocaOwners);
				var AutoDecision = component.get("v.onlineCreditApp.Auto_Decision__c");
				var AppStatus = component.get("v.onlineCreditApp.Status__c");
				var ConditionalApprovalAccepted = component.get("v.onlineCreditApp.Conditional_Approval_Accepted__c");
		       // console.log('AutoDecision ' + AutoDecision);
				//Added by harshdeep to display conditional approval confirmation page 
			  if(AutoDecision == 'Approved with Conditions' && AppStatus == 'Submitted' && ConditionalApprovalAccepted == undefined){
			    window.open("gc-oca-confirmation", "_self");
			 	component.set("v.isLoaded", false);
				}
				else
				{
					component.set("v.isLoaded", true);
				}
			}
				//console.log('is loaded =' + component.get("v.isLoaded"));
			//}
			
		});
		$A.enqueueAction(getApplicationAction);
       	// this.scriptsLoaded(component, event, helper);
		helper.checkSubmittedApplication(component, event, helper);
		helper.getUrlParameter(component, event, helper);

	},
    continueDealerPilot: function (component, event, helper) {
        //console.log(`Pilot Dealer aura~~~ ${ event.getParam('dealerPilotConfirmation'), typeof(event.getParam('dealerPilotConfirmation')) }`);
    	let dealerPilotConfirmation = JSON.parse(event.getParam('dealerPilotConfirmation'));
   // console.log(`~~~ 1 ${typeof(dealerPilotConfirmation)} , ${dealerPilotConfirmation}`);
    	if(dealerPilotConfirmation){
    		component.set("v.pilotDealerDual", false);
		}
        else{
 			console.log(`~~~ dual enabled false`);
         	component.set("v.dualEnabled", false);
        }
 	},
	 // Added as part of UserStory#63157
	 scriptsLoaded: function(component, event, helper){
		//console.log('cartId: Check');
		//var urlLocale = _GCUtility.getURLParamValue('language');
		//var userLocale = $A.get("$Locale.langLocale");
		//var currentLocale = _GCUtility.getLocale(urlLocale, userLocale);
		//component.set("v.locale", currentLocale);

        // Capture the cartid parameter from the URL As part of userStory#58291
        var cartId = _GCUtility.getCookie('cartId');
		console.log('cartId: Check'+cartId);
        if (cartId) {
			component.set("v.ShowMessage", "true");

            // Create a cookie to save the cartid in the browser session
            document.cookie = "cartId=" + cartId + "; path=/";
        }
	},
})