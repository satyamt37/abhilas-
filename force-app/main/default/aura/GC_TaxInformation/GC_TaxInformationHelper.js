({
    // Generate the letter on the platform
    generateLetter: function (component, event, helper) {
        var action = component.get("c.getTaxInformation");

        var contractId = component.get("v.recordId");
        var selectedYear = component.get("v.year");
        var selectedMonth = component.get("v.month");
        var selectedaccount = component.get("v.acccount");
        action.setParams({
            vContractId: contractId,
            selectedYear: selectedYear,
            selectedMonth: selectedMonth,
            selectedaccount: selectedaccount
        });

        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var returnValue = response.getReturnValue();
                //console.log('return value = ' + JSON.stringify(returnValue));
                window.open(returnValue.downloadUrl, "_self");	
                // <=== Do something with url here
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.postErrorToast(component, errors[0].message);
                    }
                }
                else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },

    // Create list of options for the accounts dropdown
    loadAccounts: function (component, event, helper) {
        var action = component.get("c.getAccnts");

        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var returnValue = response.getReturnValue();
                // Translate the account object to list of options for select list
                var options = returnValue.map( account => {return {label: account.Name, value: account.CCAN__c}} );

                component.set("v.accounts", options);
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.postErrorToast(component, errors[0].message);
                    }
                }
                else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },

    postErrorToast: function (component, message){
        component.find('notifLib').showToast({
            "message": message,
            "variant": "error",
            "mode": "sticky"
        });
    },
    getContractInfo: function (component, event, helper) {
        var cId = component.get("v.recordId");
        var action = component.get("c.getContractInfo");
		action.setParams({
            contractId: cId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var returnValue = response.getReturnValue();
                component.set("v.contract", returnValue);
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.postErrorToast(component, errors[0].message);
                    }
                }
                else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    }
})