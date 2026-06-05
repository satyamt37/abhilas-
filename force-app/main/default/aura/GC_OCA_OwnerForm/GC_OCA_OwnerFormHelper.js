/**
 * @author  dbacher, salesforce.com
 * @date    10/30/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 10/30/18     dbacher
 */({
	stateCheck: function (component, country, stateList, inputFieldId, enableState, required) {
		var getCountrySettings = component.get('c.getCountrySettings');
		var inputField = component.find(inputFieldId);
		getCountrySettings.setParams({
			countryName: (country === 'United States'? 'US' : country).toUpperCase()
		});
		getCountrySettings.setCallback(this, function(actionResult) {
			var state = actionResult.getState();

			if(state == 'SUCCESS') {
				var getSettings = actionResult.getReturnValue();
				var status = getSettings.Has_States_or_Territories__c;

				component.set(stateList, getSettings.State_or_Territory__r);
				component.set(enableState, status);

				if(inputField){
					var inputFieldValue = inputField.get("v.value");
					// check to see if the current input value exists in the state list
					var currentValueExists = getSettings.State_or_Territory__r.filter(state => (state.Abbreviation__c === inputFieldValue));

					// invalidate the input field if we have states, the current value doesn't exist in the list, and the field is required
					if (status && currentValueExists.length <= 0 && required) {
						inputField.set("v.validity", {valid: false}); 
					} else {
						inputField.set("v.validity", {valid: true});
					}
					inputField.showHelpMessageIfInvalid();
				}
			}
			else{
				component.set(stateList, []);
				component.set(enableState, false);
				if(inputField) {
					inputField.set("v.validity", {valid: true});
				}
			}
		});
		$A.enqueueAction(getCountrySettings);
	},

    removeOwnerExtra : function(ocaOwner, formSettings) {
		if(formSettings.Owner_Date_of_Birth_Display__c)
			delete ocaOwner.Date_of_Birth__c;
		if(formSettings.Owner_Social_Security_Number_Display__c)
			delete ocaOwner.Social_Security_Number__c;
		if(formSettings.Owner_Drivers_Licence_Number_Display__c)
			delete ocaOwner.Drivers_Licence_Number__c;
		if(formSettings.Owner_Drivers_License_State_Display__c) {
			delete ocaOwner.Drivers_License_Country__c;
			delete ocaOwner.Drivers_License_State__c;
		}
		if(formSettings.Owner_of_Ownership_Display__c)
			delete ocaOwner.of_Ownership__c;
		if(formSettings.Owner_Years_as_Owner_Display__c)
			delete ocaOwner.Contact__r.Years_As_Owner__c;
		if(formSettings.Owner_Total_Net_Personal_Assets_Display__c)
			delete ocaOwner.Total_Net_Personal_Assets__c;
		if(formSettings.Owner_Total_Net_Liabilities_Display__c)
			delete ocaOwner.Total_Net_Personal_Liabilities__c;
		if(formSettings.Owner_Net_Worth_Display__c)
			delete ocaOwner.Net_Worth__c;
		if(formSettings.Owner_Annual_Income_Display__c)
			delete ocaOwner.Annual_Income__c;
        // san add other countries
        if(formSettings.Owner_Country_Of_Birth_Display__c)
			delete ocaOwner.Country_of_Birth__c;
        if(formSettings.Owner_Gender_Display__c)
			delete ocaOwner.Gender__c;
        if(formSettings.Owner_Mortgage_Display__c)
			delete ocaOwner.Mortgage__c;
        if(formSettings.Owner_Nationality_Display__c)
			delete ocaOwner.Nationality__c;
        if(formSettings.Owner_Position_of_occupation_Display__c)
			delete ocaOwner.Position_of_Occupation__c;
        if(formSettings.Owner_Property_Value_Display__c)
			delete ocaOwner.Property_Value__c;
        if(formSettings.Owner_Home_Owner_Display__c){
            delete ocaOwner.Home_Owner__c;
            delete ocaOwner.Property_Value__c;
        }
			
        if(formSettings.Owner_Previous_Home_address_display__c) {
			delete ocaOwner.Previous_Home_City__c;
			delete ocaOwner.Previous_Home_Country__c;
            delete ocaOwner.Previous_Home_Postal_Code__c;
        	delete ocaOwner.Previous_Home_State__c;
			delete ocaOwner.Previous_Home_Street__c;
		 }
        // San end other countries

		if(formSettings.Owner_State_Province_Display__c) {
			delete ocaOwner.Contact__r.MailingCountry;
			delete ocaOwner.Contact__r.MailingState;
		}
		if(formSettings.Owner_Address_Display__c)
			delete ocaOwner.Contact__r.MailingStreet;
		if(formSettings.Owner_City_Display__c)
			delete ocaOwner.Contact__r.MailingCity;
		if(formSettings.Owner_Zip_Postal_Code_Display__c)
			delete ocaOwner.Contact__r.MailingPostalCode;

        return ocaOwner;
    },

})