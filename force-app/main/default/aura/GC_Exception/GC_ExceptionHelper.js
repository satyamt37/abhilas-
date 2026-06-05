({
	sendEmail: function(component){
		if(component.get("v.silenceEmail") == false) {
			var action = component.get("c.sendEmail");
			action.setParams({referrer: document.referrer});
			action.setCallback(this, function (actionResult) {
				var results = actionResult.getReturnValue();
			});
			$A.enqueueAction(action);
		}
    },

    navigateToContactUs : function(component) {
		this.sendEmail(component);

		// if not an internal user, go to the community contact support page
		if(! component.get("v.isInternalUser")) {
		    var url = "/contactsupport";
		    if(component.get("v.purpose") || component.get("v.csMessage")){
		    	url += '?'
					+ (component.get("v.purpose") ? 'purpose=' + encodeURI(component.get("v.purpose")) : '')
					+ (component.get("v.csMessage") && component.get("v.purpose") ? '&' : '')
					+ (component.get("v.csMessage") ? 'csMsg=' + encodeURI(component.get("v.csMessage")) : '');
			}
			var urlEvent = $A.get("e.force:navigateToURL");
			urlEvent.setParams({
				"url": url
			});
			urlEvent.fire();
		}
		// else navigate to the contact us component as a standalone page
		else{
			var navService = component.find("navService");
			var pageReference = component.get("v.pageReference");
			navService.navigate(pageReference);
        }
	},

    navigateToReferrer : function(component) {
		this.sendEmail(component);
  		window.history.back();
        
        var action = component.get("c.getUrlToRedirect");
        action.setCallback(this, function(actionResult) {
            var url = actionResult.getReturnValue();
            var urlEvent = $A.get("e.force:navigateToURL");
            urlEvent.setParams({
                'url': url
            });
            urlEvent.fire();
        });
        $A.enqueueAction(action);
    },

    getTelephoneNumber : function(component) {
        var action = component.get("c.getTelephoneNumber");
        action.setCallback(this, function(actionResult) {
            component.set("v.telephoneNumber", actionResult.getReturnValue());
        });
        $A.enqueueAction(action);
    },

    getIsInternalUser : function(component){
	    var action = component.get("c.isInternalUser");
		action.setCallback(this, function(actionResult) {
			component.set("v.isInternalUser", actionResult.getReturnValue());
		});
		$A.enqueueAction(action);
    }
})