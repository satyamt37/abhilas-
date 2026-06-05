/**
 * @author  dbacher, salesforce.com
 * @date    1/17/19
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 1/17/19     dbacher
 */
({
	isValid: function (component) {

		
		//console.log("QuoteWrapper:" + component.get("v.quoteWrapper"));

		// get all the basic and advanced generic inputs
		var dynamicInputs = [];
		var allDynamicInputs = component.find('inputField');
		if(Array.isArray(allDynamicInputs)){
			dynamicInputs = allDynamicInputs;
		}
		else{
			dynamicInputs.push(allDynamicInputs);
		}

		// validate all the inputs are valid
		var allValid = true;
		for(var i=0; i<dynamicInputs.length;i++)
		{
				var control = dynamicInputs[i];
				//console.log("Control Name:" + control.get('v.inputSettings.fieldLabel'));
                //console.log("Control Value:" + control.get('v.inputValue'));
                
                // SKHAN - 5836
                // no need to validate for SkipPayment
                let inputSettings = control.get("v.inputSettings");
                if (inputSettings.databaseField == 'SkipPayment') {
                    continue;
                }

				var isValid = control.runValidation();
				//console.log("Control isValid:" + isValid);
				allValid = allValid && isValid;
		}
		return allValid
	},

	UpdatePercentAndAmountFields: function (component) {
		
		//console.log(component.get("v.quoteWrapper"));

		// get all the basic and advanced generic inputs
		var dynamicInputs = [];
		var allDynamicInputs = component.find('inputField');
		if(Array.isArray(allDynamicInputs)){
			dynamicInputs = allDynamicInputs;
		}
		else{
			dynamicInputs.push(allDynamicInputs);
		}

		// replace value for Amount and percent to 0 if it is blank i.e."" 
		for(var i=0; i<dynamicInputs.length;i++)
		{
			try {
                        var control = dynamicInputs[i];

						//console.log("Control Name:" + control.get('v.inputSettings.fieldLabel') +
						           //   ", Control Value:" + control.get('v.inputValue'));
                        
                        // SKHAN - 5836
                        // no need to set values for SkipPayment
                        let inputSettings = control.get("v.inputSettings");
                        if (inputSettings.databaseField == 'SkipPayment') {
                            continue;
                        }

						var fieldType = control.get('v.inputSettings.fieldType');
						if(fieldType!==undefined && 
							              (fieldType.includes('Amount') || fieldType.includes('percent'))){
															 if(control.get('v.inputValue')===""){
																control.set('v.inputValue',0);
															 }
														}
			 }	
			 catch (error) {
				 //console.log('an error has occurred');
				 //console.log(error);
			}
		}
		//console.log(component.get("v.quoteWrapper"));
	},
})