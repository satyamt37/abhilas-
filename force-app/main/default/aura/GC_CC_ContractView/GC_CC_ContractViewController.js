({
    init : function(component, event, helper) {
        helper.getInitializationData(component, event, helper);        
    },
    // MCF UI:  - When user enters/tabs out/loses focus on contract title field, save value to contract
    saveInput : function(component, event, helper) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        var auraID = target.get("v.id");
        
        //set method parameters
        var action = component.get("c.updateContractInfo");
        action.setParams({
            contractTitle: inputVal,
            contractId: auraID,
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var results = response.getReturnValue();
                helper.showSuccess(results.message);
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    for (var i = 0; i < errors.length; i++) {
                        if (errors[i] && errors[i].message) {
                            helper.showError(errors[i].message);
                        }
                    }
                }
                else {
                }
            }
        });
        $A.enqueueAction(action);
    },
    // Start added to show the Contract Summary Modification request hyperlink Story. 9471 by Amol 29 Sep 20221
    navigatToRequestPaymentModification: function(component, event, row){
        var target = event.getSource();
        var accountId = target.get("v.name");
        var contractId = target.get("v.value");
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": '/gc-modificationrequest?accountId='+accountId+'&contractId='+contractId
        });
        urlEvent.fire();
    },

})