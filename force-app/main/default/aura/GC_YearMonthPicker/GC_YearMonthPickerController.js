({
    /*
     * $Label.c.GP_January
     * $Label.c.GP_February
     * $Label.c.GP_March
     * $Label.c.GP_April
     * $Label.c.GP_May
     * $Label.c.GP_June
     * $Label.c.GP_July
     * $Label.c.GP_August
     * $Label.c.GP_September
     * $Label.c.GP_October
     * $Label.c.GP_November
     * $Label.c.GP_December
     *
     */
    doInit: function(component, event, helper) {
        component.set("v.monthOptions", [
            { label: $A.get("$Label.c.GP_January"), value: "1"},
            { label: $A.get("$Label.c.GP_February"), value: "2"},
            { label: $A.get("$Label.c.GP_March"), value: "3"},
            { label: $A.get("$Label.c.GP_April"), value: "4"},
            { label: $A.get("$Label.c.GP_May"), value: "5"},
            { label: $A.get("$Label.c.GP_June"), value: "6"},
            { label: $A.get("$Label.c.GP_July"), value: "7"},
            { label: $A.get("$Label.c.GP_August"), value: "8"},
            { label: $A.get("$Label.c.GP_September"), value: "9"},
            { label: $A.get("$Label.c.GP_October"), value: "10"},
            { label: $A.get("$Label.c.GP_November"), value: "11"},
            { label: $A.get("$Label.c.GP_December"), value: "12"},
        ]);

        var startYear = component.get("v.startYear");
        var endYear = component.get("v.endYear");
        var yearOptions = [];

        for (var year = endYear; year >= startYear ; year-- ) {
            yearOptions.push({ label: year, value: String(year)});
        }
        component.set("v.yearOptions", yearOptions);
    },

    handleChange: function (component, event, helper) {
        console.log('effectiveYear picker ' + component.get("v.year"));
        console.log('effectiveYear picker' + component.get("v.month"));
        var target = event.getSource();
        var inputVal = target.get("v.value");
        var auraID = target.get("v.id");
        console.log('target: ', target);
        console.log('inputVal: ', inputVal);
        //console.log('auraID: ', auraID);
        // princmr - labels are never shown for search fields so no need to run through logic to show/hide labels
        if(inputVal){
            $A.util.addClass(target,'value-added');
        }
        var year = component.get("v.year");
        var month = component.get("v.month");
        var event = component.getEvent("yearMonthEvent");
        event.setParams({
            month: month,
            year: year
        }).fire();
    },

    handleValidation: function (component, event, helper) {
		var allValid = (component.find('requiredInput') || []).reduce(function (validSoFar, inputCmp) {
			inputCmp.showHelpMessageIfInvalid();
			return validSoFar && inputCmp.get('v.validity').valid;
		}, true);
		return allValid;
	}
})