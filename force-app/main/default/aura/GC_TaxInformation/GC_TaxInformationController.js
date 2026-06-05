({
    afterScriptsLoaded: function (component, event, helper) {
        var contractId = _GCUtility.getURLParamValue('contractId');
        //console.log('contract id = ' + contractId);
        if (contractId != null) {
            component.set("v.recordId", contractId);
        }

        // Set the year range to be this year and four previous years
        var currentYear = new Date().getFullYear();
        component.set("v.startYear", (currentYear - 3).toString() );
        component.set("v.endYear", currentYear.toString() );
        helper.getContractInfo(component, event, helper);
        //helper.loadAccounts(component, event, helper);
    },
    // Events from month/year picker
    handleDateChange: function (component, event, helper) {
        component.set("v.year",event.getParam("year"));
        component.set("v.month",event.getParam("month"));
    },
    // Event from account dropdown
    selectAccount: function(component, event, helper) {
        component.set("v.account",component.find("account").get("v.value"));
    },
    // Generate letter button pressed
    generateLetter: function (component, event, helper) {
        helper.generateLetter(component, event, helper);
    }
})