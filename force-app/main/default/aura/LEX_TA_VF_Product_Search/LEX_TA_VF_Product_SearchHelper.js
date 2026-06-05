/*
 * $Label.c.LEX_TA_VF_Success
 */

({
    // Get the list of products that match the search query
    getProductsList: function (component, event, helper) {
        component.set("v.serverAction",true);
        helper.reset(component, event, helper);

        var getProductsOfSelectedFamily = component.get('c.getProductsOfSelectedFamily');
        var searchString = component.get('v.searchTerm');
        var merchandiseProgramId = component.get('v.recordId');

        getProductsOfSelectedFamily.setParams({
            searchString: searchString,
            merchandiseProgramId: merchandiseProgramId
        });
        getProductsOfSelectedFamily.setCallback(this, function(response) {
            component.set("v.serverAction",false);
            var state = response.getState();
            if (state === "SUCCESS") {
                var returnValue = response.getReturnValue();
                if (returnValue != null) {
                    component.set("v.products",returnValue);
                } else {
                    helper.showError("No products found")
                }
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showError(errors[0].message);
                    }
                }
                else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(getProductsOfSelectedFamily);
    },
    // Save the list of products that have been selected in the data table
    saveProducts: function (component, event, helper) {
        component.set("v.serverAction",true);
        var saveProducts = component.get('c.save');
        var selectedProducts = component.get('v.selectedProducts');
        var merchandiseProgramId = component.get('v.recordId');

        saveProducts.setParams({
            selectedProductList: selectedProducts,
            merchandiseProgramId: merchandiseProgramId
        });
        saveProducts.setCallback(this, function(response) {
            component.set("v.serverAction",false);
            var state = response.getState();
            if (state === "SUCCESS") {
                var returnValue = response.getReturnValue();
                if (returnValue.isSuccess) {
                    helper.reset(component, event, helper);
                    helper.getProductsList(component, event, helper);
                    helper.showSuccess($A.get("$Label.c.LEX_TA_VF_Success"));
                } else {
                    helper.showError(response.message);
                }
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showError(errors[0].message);
                    }
                }
                else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(saveProducts);
    },
    // Clear out products and selection
    reset: function(component, event, helper) {
        component.set("v.selectedProducts",[]);
        component.set("v.products",[]);
    },
    // Show error toast
    showError: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Error",
            "mode": "sticky",
            "title": "",
            "message": message
        });
        resultsToast.fire();
    },
    // Show green success toast
    showSuccess: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "success",
            "mode": "dismissible",
            "title": "",
            "message": message,
            "duration" :"5000"
        });
        resultsToast.fire();
    }
})