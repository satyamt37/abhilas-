({
	goToPrevPage : function(component, event, helper) {
		var page = component.get("v.Page");
		var current = page - 1;
		component.set("v.Page", current);

		var CurrentPage = component.getEvent("CurrentPage");
		CurrentPage.setParams({"CurrentPage":current});
		CurrentPage.fire();

		var UpdateData = component.getEvent("UpdateData");
		UpdateData.fire();
	},
	goToNextPage : function(component, event, helper) {
		var page = component.get("v.Page");
		var current = page + 1;
		component.set("v.Page", current);
	
		var CurrentPage = component.getEvent("CurrentPage");
		CurrentPage.setParams({"CurrentPage":current});
		CurrentPage.fire();

		var UpdateData = component.getEvent("UpdateData");
		UpdateData.fire();
	},
	goToPage : function(component, event, helper) {
		var page = event.getSource().get("v.name");
		var current = page;

		var CurrentPage = component.getEvent("CurrentPage");
		CurrentPage.setParams({"CurrentPage":current});
		CurrentPage.fire();

		var UpdateData = component.getEvent("UpdateData");
		UpdateData.fire();
	}
})