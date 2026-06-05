({
    getDataContent: function(component, helper, offSystem) {
        var contractId = component.get("v.contractId");
        var action = null;

        if (offSystem) {
            action = component.get('c.getRelatedRecieptsOffSystem');
        } else {
            action = component.get('c.getRelatedReciepts');
        }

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
                helper.convertUnixTimeStampToDate(results);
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
                if (settings.GP_ContractView5__c) {
                    oidDate = oid.daterecievedBR;
                } else if (settings.GP_Is_Receipt_date_required__c) {
                    oidDate = oid.dueDatex;
                } else {
                    oidDate = oid.receiptDatex;
                }
                oidDate = Date.parse(oidDate);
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
        /*var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": "/error"
        });
        urlEvent.fire();*/
    },
    convertUnixTimeStampToDate: function(results) {
        results.forEach(function(result) {
            if (result.hasOwnProperty("dueDatex")) {
                var d = new Date(result.dueDatex);
                // Format the Date to get the following format "2024-04-26" 
                // var formattedDate = d.toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
          		// Convert to Date obj to remove js Warnings about date format
          		// dueDateX is a unix timestamp set to midnight on the due date 
          		// so we don't want to get the locale time because it could be the previous day
                result.dueDatex = (new Date(d)).toISOString();
            }
			if (result.hasOwnProperty("receiptDatex")) {
                var d = new Date(result.receiptDatex);
                // receiptDatex is a unix timestamp set to midnight on the due date
                // so we don't want to get the locale time because it could be the previous day
                result.receiptDatex = (new Date(d)).toISOString();
            }
        });
    }    
})