({
    loadCountries : function(component, event, helper, callback) {
        var action = component.get("c.getCountryList");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                // Get a map of regions with an array of country information
                var map = (response.getReturnValue());

                // Extract a sorted list of regions
                var keysList = (Object.keys(map) || []).sort(function (a, b) {
                    if (a.toUpperCase() === "USA" || a.toLowerCase() === "north america") return -1;    
                    if (b.toUpperCase() === "USA" || b.toLowerCase() === "north america") return 1;
                    return a > b ? 1 : -1;
                });

                // Set the map attribute to the full map
                component.set("v.map", map);
                // Set the key list attribute to the list of keys
                component.set("v.keys", keysList);
                
                if (typeof callback === 'function') {
                    callback.call();
                }
            // Error handling
            } else if (state === "INCOMPLETE") {
            } else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        
                    }
                } else {
                }
            }
        });
        $A.enqueueAction(action);
    },
})