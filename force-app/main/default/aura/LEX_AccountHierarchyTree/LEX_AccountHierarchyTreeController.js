({
    init: function (component) {
        var action = component.get("c.getHierarcy");
        var currentId = component.get("v.recordId");
        
        action.setParams({
            currentId : currentId
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {  
                component.set('v.ObjectStructure', response.getReturnValue());
            } else if (state === "INCOMPLETE") {
                //console.log("Incomplete");
            } else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        //console.log("Error message: " +
                                    //errors[0].message);
                    }
                } else {
                    //console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    goToAccount: function (component, event) {
        event.preventDefault();
        var pageLink = '/lightning/r/Account/'+event.getParam('name')+'/view';
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({ "url" : pageLink });
        urlEvent.fire();
    }

})