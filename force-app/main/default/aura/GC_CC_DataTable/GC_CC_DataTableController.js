({
	PerPageUpdate: function(component, event, helper) {
		var perPage = component.find('search-lookup').get('v.value')
		component.set("v.PerPageUpdate", parseInt(perPage));

		var page = component.get("v.Page");
		var current = 1;
		component.set("v.Page", current);
	
		var CurrentPage = component.getEvent("CurrentPage");
		CurrentPage.setParams({"CurrentPage":current});
		CurrentPage.fire();

		var CurrentPage = component.getEvent("CurrentPerPage");
		CurrentPage.setParams({"CurrentPerPage":perPage});
		CurrentPage.fire();

		var UpdateData = component.getEvent("UpdateData");
		UpdateData.fire();
	},
	SetCurrentPage: function(component, event, helper) {
		var CurrentPage= event.getParam("CurrentPage");
		component.set("v.Page", CurrentPage);
	},
	updateColumnSorting: function(component, event, helper) {
		component.set("v.Page", 1);
		var sortedBy = event.getParam('fieldName');
		var sortDirection = event.getParam('sortDirection');

		component.set("v.sortedBy", sortedBy);
		var CurrentSortedBy = component.getEvent("CurrentSortedBy");
		CurrentSortedBy.setParams({"CurrentSortedBy":sortedBy});
		CurrentSortedBy.fire();

		component.set("v.sortedDirection", sortDirection);
		var CurrentSortedDirection = component.getEvent("CurrentSortedDirection");
		CurrentSortedDirection.setParams({"CurrentSortedDirection":sortDirection});
		CurrentSortedDirection.fire();

		var UpdateData = component.getEvent("UpdateData");
		UpdateData.fire();
	},
	goToLink: function(component, event, helper) {
		var page = event.getSource().get("v.name");
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({ "url" : page });
		urlEvent.fire();
	}
})