({
	scriptsLoaded : function(component, event, helper) {

		var contractIdParamValue = _GCUtility.getURLParamValue('contractid');
		var contractIdsParamValue = _GCUtility.getURLParamValue('contrids');
		var changeBankParamValue = _GCUtility.getURLParamValue('changebank');
		var getInitializationData = component.get('c.getInitializationData');

        var contractidsvalue = component.get('v.contractidsvalue');
		var contractsnameval = contractidsvalue.split(",").join("<br />");
		component.set('v.contractsnameval',contractsnameval);
        var contractidslistvalue = component.get('v.contractidslistvalue');     
        var changeBankValue = component.get('v.changebankvalue');
        if(changeBankValue == true){
			component.set('v.isBankPopup',true);
        } else {
            component.set('v.isBankPopup',false);
        }
        var contridsvalue = component.get('v.contridsvalue');

		getInitializationData.setParams({
			"contractId" : contractidslistvalue,
			"contractIds" : contractidsvalue,
			"changeBank" : changeBankValue
		});
		getInitializationData.setCallback(this, function(response) {
			var state = response.getState();
			if(state === "SUCCESS") {
				var results = response.getReturnValue();
              
				if(results.isSuccess){
					component.set('v.userLocale', results.userLocale);
					component.set('v.changeBank', results.changeBank);
					component.set('v.contractIds', results.contractIds);
					component.set('v.contract', results.contract);
					if(results.contract){
						component.set('v.contractaccname', results.contract.Account__r.Name);
					} else {
						component.set('v.contractaccname', results.currentUser.Contact.Account.Name);                                                        
					}
					component.set('v.currentUser', results.currentUser);
				}
				else{
					helper.showError(results.message);
				}
			}
			else{
				helper.showError($A.get("$Label.c.GP_Unable_to_process"));
			}
		})
		$A.enqueueAction(getInitializationData);

	},
	submitForm : function(component, event, helper) {
		var childCmp = component.find("checkingDetails");

		var allValid = (component.find('directdebitdata') || []).reduce(function (validSoFar, inputCmp) {
			inputCmp.showHelpMessageIfInvalid();
			return validSoFar && inputCmp.get('v.validity').valid;
		}, childCmp.checkValidity());

		if(allValid){
			var accountNumber = component.get('v.payorAccountNumber');
			var confirmAccountNumber = component.get('v.payorConfirmAccountNumber');
			var accountNumberEncrypted = component.get('v.payorAccountNumberEncrypted');
			var confirmAccountNumberEncyrypted = component.get('v.payorConfirmAccountNumberEncrypted');

			if(accountNumber != confirmAccountNumber){
				helper.showError($A.get("$Label.c.Account_number_mismatch_checking"));
			}
			else{
				//call server to create case

				component.set('v.savingForm', true);
				var submitRequest = component.get('c.submit');
				var contract = component.get('v.contract');
				submitRequest.setParams({
					payorAccountNumberEncrypted : accountNumberEncrypted,
					payorConfirmAccountNumberEncrypted : confirmAccountNumberEncyrypted,
					payorName : component.get('v.payorName'),
					payorBankName : component.get('v.payorBankName'),
					payorTransitRoutingNumber : component.get('v.payorTransitRoutingNumber'),
					contractName : component.get('v.contract.Name'),
					contractAccountId : component.get('v.contract.Account__c'),
					contractIds : component.get('v.contractIds'),
					changebank : component.get('v.changeBank'),
					specialInstructions : component.get('v.specialInstructions')
				});

				submitRequest.setCallback(this, function(response) {
					component.set('v.savingForm', false);
					var state = response.getState();
					if(state === "SUCCESS") {
						var results = response.getReturnValue();
						if(results.isSuccess){
                            
  						//show success dialog
							//component.set('v.dialogOpen', true);
							var compEvent = component.getEvent("GC_EnrollSubmitEvent");
                                compEvent.setParams({
                                    "accountname" : component.get('v.contractaccname')
                                });
                                compEvent.fire();
						}
						else{
							helper.showError(results.message);
						}
					}
					else{
						helper.showError($A.get("$Label.c.GP_Unable_to_process"));
					}
				})
				$A.enqueueAction(submitRequest);
			}
		}

	},
	resetForm : function(component, event, helper) {
		component.set('v.payorAccountNumber', null);
		component.set('v.payorConfirmAccountNumber', null);
		component.set('v.payorAccountNumberEncrypted', null);
		component.set('v.payorConfirmAccountNumberEncrypted', null);
		component.set('v.payorBankName', null);
		component.set('v.payorTransitRoutingNumber', null);
		component.set('v.specialInstructions', null);
		component.set('v.payorName', null);
	},
    
    /* MCF UI: princmr - Check if input field has changed, if so then remove label */
    itemsChange: function (component, event) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        var auraID = target.get("v.id");
        
        // princmr - labels are never shown for search fields so no need to run through logic to show/hide labels
        if (auraID != "enter-search") {
            if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
                target.set("v.variant", "label-hidden");
            }
            else {
                target.set("v.variant", "");
        	}
        }
        else {
             return;
        }

	}
    
})