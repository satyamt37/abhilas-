/**
 * @author  dbacher, salesforce.com
 * @date    8/23/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 8/23/18     dbacher          US280
 */
({
	doInit: function (component, event, helper) {
		component.set("v.contactCountryColumns", [
			{label: $A.get("$Label.c.GP_Country"), fieldName: 'countryName', type: 'text', sortable: false},
			{label: $A.get("$Label.c.GP_Phone"), fieldName: 'phoneNumber', type: 'text', sortable: false},
			{label: $A.get("$Label.c.GP_Email"), fieldName: 'emailAddress', type: 'email', sortable: false}
		]);

		var action = component.get("c.getContactInfo");
		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				component.set("v.contactCountries", response.getReturnValue());
			}
		});
		$A.enqueueAction(action);
	},
})