({
	scriptsLoaded : function(component, event, helper) {
		helper.loadBanner(component);
	},
	openUrl: function(component, event, helper) {
		var url = event.getSource().get('v.id')
		var encodedurl = encodeURI(url);
		window.open(encodedurl,'_blank');
		return false;
	}
})