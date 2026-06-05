({
  
    updateStatusFunc : function (component, event, helper, redirectUrl) { 
        // this is the auto-update function not the on-page one.
		var authToken = helper.getCookie('authToken');
        var currentAssetValue = component.get("v.assetRecord");

		var action = component.get("c.updateStatus");
		action.setParams({
			access_token: authToken,
			asset: currentAssetValue
		});
		action.setCallback(this, function(response) {
			helper.hideSpinner(component, "v.isSpinner");
			var state = response.getState();
			if (state === "SUCCESS") {
				helper.refresh(component);
			}
			else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					for(var i = 0; i < errors.length; i++){
						helper.postToast(component, errors[i].message, "error", "dismissable");
					}
				}
				else {
					//console.log("Unknown error");
				}
			}
		});
		helper.showSpinner(component, "v.isSpinner");
		$A.enqueueAction(action);
        //alert('go here after update ' + redirectUrl);
        window.location = redirectUrl;
	},
    
    handleAuthCookie : function(urlValue) {
		//alert('working with this when we come back ' + urlValue);
        var urlArr = urlValue.toString().split("#");
        var tokenArr = urlArr[1].split("=");
        var tokenVal = tokenArr[1].split("&");
        //alert('So what about this val? ' + tokenVal[[0]]);
        this.setCookie('authToken', tokenVal[0]);
        return urlArr[0];
    },
    
    getCookie : function(cname) {
        var name = cname + "=";
        var decodedCookie = decodeURIComponent(document.cookie);
        var ca = decodedCookie.split(";");
        for(var i = 0; i <ca.length; i++) {
            var c = ca[i];
            while (c.charAt(0) == ' ') {
                c = c.substring(1);
            }
             if (c.indexOf(name) == 0) {
                //alert('working with this cookie ' + c.substring(name.length, c.length));
                return c.substring(name.length, c.length);
            }
        }
        
    	return null;
    },
    
    
    setCookie : function(cname, cvalue) {
		var d = new Date();
      	d.setTime(d.getTime() + (1*60*60*1000)); // expire in one hour
      	var expires = "expires="+ d.toUTCString();
      	document.cookie = cname + "=" + cvalue + ";" + expires + ";path=/";
    },
	
    
    refresh: function(component){
		$A.get('e.force:refreshView').fire();
		component.find('forceRecord').reloadRecord(true);
	},

	postToast: function (component, message, variant, mode){
		component.find('notifLib').showToast({
			"message": message,
			"variant": variant,
			"mode": mode
		});
	},

	showSpinner: function(component, spinner) {
		component.set(spinner,true);
	},

	hideSpinner: function(component, spinner) {
		component.set(spinner,false);
	},
})