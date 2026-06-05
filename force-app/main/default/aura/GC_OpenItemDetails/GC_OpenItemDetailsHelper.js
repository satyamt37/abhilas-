({
    getContractData : function(component, event, helper) {
        var action = component.get("c.getContractDetails");
        var contractId = component.get("v.recordId");
        if (contractId != "") {
            action.setParams({contractId: contractId});
            action.setCallback(this, function (response) {
                var state = response.getState();
                if (state === "SUCCESS") {

                    var results = response.getReturnValue();
                    component.set("v.contract", results);
                } else {
                    var toast = component.find('notifLib');
                    if (toast != null) {
                        toast.showToast({
                            "message": response.getError()[0].message,
                            "variant": "error",
                            "mode": "dismissable"
                        });
                    }
                }
            });
            $A.enqueueAction(action);
        }
    },

    getIsTH : function(component, currentUserCountry) {
        if (currentUserCountry == 'TH') {
            component.set('v.isTH', true);
        }
    },

    getItemData: function(component, event, helper) {
        //this.clearData(component);
        var contractId = component.get("v.recordId");
        if (contractId != "") {

            var actionSearch;
            var type = component.get("v.type").toLowerCase();
            console.log('getItemData:::type:::',type);
            switch (type) {
                case "offsystem":
                    actionSearch = component.get("c.getOpenItemsHistoryOffsystem");
                    break;
                case "lc":
                    actionSearch = component.get("c.getOpenItemsHistory");
                    break;
                default:
                    actionSearch = component.get("c.getOpenItemsHistory");
                    break;
            }

            actionSearch.setParams({
                contractId: contractId
            });

            component.set('v.IsLoading', true);
            actionSearch.setCallback(this, function (response) {
                var state = response.getState();
                console.log('response:::',response);
                component.set('v.IsLoading', false);
                if (state === "SUCCESS") {
                    var openItems = response.getReturnValue();
                    console.log('getItemData:::openItems:::',openItems);
                    component.set("v.openItems", openItems !== null ? openItems : []);
                    component.set("v.unfilteredItems", openItems !== null ? openItems : []);
                }
                else {
                    helper.redirectToExceptionPage();
                }
            });
            $A.enqueueAction(actionSearch);
        }
    },
    
    /*
    Commented out as part of Story 72660
    getOpenItemVerbiage: function(component, event, helper) {
    	var action = component.get("c.getOpenItemVerbiage");
    	action.setCallback(this, function (response) {
    		var state = response.getState();
    		if (state === "SUCCESS") {
                component.set("v.OpenItemsVerbage", response.getReturnValue());
            }
		});
    	$A.enqueueAction(action);
	}, 
    */

    filterData: function (component, event, helper) {
        var startDate = component.get("v.dataStartDate");
        var endDate = component.get("v.dataEndDate");
		var searchStartDate = Date.parse(startDate+"T00:00:00Z");
		var searchEndDate = Date.parse(endDate+"T23:59:59Z");
        var openItems = component.get("v.openItems");
        var unfilteredItems = component.get("v.unfilteredItems");
        if (startDate != null && endDate != null) {
            var filtered = unfilteredItems.filter(function(item) {
                var iDueDate = item.dueDate;
                return iDueDate >= searchStartDate && iDueDate <= searchEndDate;
            });
            component.set("v.openItems", filtered !== null ? filtered : []);
			component.find("openItemsTable").resetSort(component.get('v.defaultSortbyColumn'), "asc");
        }
        else {
            component.set("v.openItems", unfilteredItems);
            component.find("openItemsTable").resetSort(component.get('v.defaultSortbyColumn'), "asc");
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
        urlEvent.setParams({ "url" : "/error" });
        urlEvent.fire();*/
    }
})