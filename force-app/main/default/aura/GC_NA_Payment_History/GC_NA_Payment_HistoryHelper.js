({
    getDataContent: function(component, helper) {
        var contractId = component.get("v.contractId");
        var action = null;

		action = component.get('c.getPayments');
        action.setParams({
            contractId: contractId
        });

        // Set up the callback
        component.set('v.IsLoading', true);
        action.setCallback(this, function(actionResult) {
            component.set('v.IsLoading', false);

            var state = actionResult.getState();
            if (state === "SUCCESS") {
                var results = actionResult.getReturnValue();
                component.set("v.tableData", results !== null ? results : []);
                component.set("v.unfilteredItems", results !== null ? results : []);
            } else {
                helper.redirectToExceptionPage();
            }
        });
        $A.enqueueAction(action);
    },
    filterData: function(component, event, helper) {
        var startDate = component.get("v.dataStartDate");
        var endDate = component.get("v.dataEndDate");
        var searchStartDate = Date.parse(startDate + "T00:00:00Z");
        var searchEndDate = Date.parse(endDate + "T23:59:59Z");
        var settings = component.get("v.countrySetting");
        var openItems = component.get("v.tableData");
        var unfilteredItems = component.get("v.unfilteredItems");

        if (startDate != null && endDate != null) {
            var filtered = unfilteredItems.filter(function(oid) {
                var oidDate;
				oidDate = oid.dateReceivedX;
                return (oidDate >= searchStartDate && oidDate <= searchEndDate);
            });
            component.set("v.tableData", filtered !== null ? filtered : []);
            component.find("payhistorytable").resetSort(component.get('v.defaultSortbyColumn'), "desc");
        } else {
            component.set("v.tableData", unfilteredItems);
            component.find("payhistorytable").resetSort(component.get('v.defaultSortbyColumn'), "desc");
        }
    },
    redirectToExceptionPage: function() {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": "/error"
        });
        urlEvent.fire();
    }
})