({
	validate: function(value){
        return value != null && value != '';
    },
    showErrorToast: function(component, message){
       // console.log("In showErrorToast");
		component.find('notifLib').showToast({
			"message": message,
			"variant": "error",
			"mode": "dismissable"
		});
	},
     gotoURL : function (url) {
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({
			"url": url
		});
		urlEvent.fire();
	},

})