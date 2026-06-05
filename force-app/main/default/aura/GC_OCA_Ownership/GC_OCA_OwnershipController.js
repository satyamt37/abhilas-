({
	init: function (component, event, helper) {
		var ocaRegistration = component.get('v.ocaRegistration');
		var ocaOwners = component.get('v.ocaOwners');
         //San change adding for owner business type
         
 		var getOwnershipSetting = component.get('c.getOwnershipSetting');
 		var ocaRegistration = component.get('v.ocaRegistration');
 		var businessType = ocaRegistration.Account__r.Customer_Classification__c;
 		getOwnershipSetting.setParams({
 			businessType: businessType
 		});
 		getOwnershipSetting.setCallback(this, function(response) {
 			var settingResults = response.getReturnValue();
 			//allSettings = Object.assign(allSettings, settingResults);
 			component.set('v.OwnerformSettings', settingResults);
 		});
 		$A.enqueueAction(getOwnershipSetting);
 
          //San change ends
	},
	saveAndExit : function(component, event, helper) {
		var saveAndExit = component.getEvent("saveAndExit");
		saveAndExit.fire();
	},
	nextSection : function(component, event, helper) {
		var ocaRegistration = component.get("v.ocaRegistration");
		var owners = component.get("v.ocaOwners");
		var resultsToast = $A.get("e.force:showToast");

		var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
			inputCmp.showHelpMessageIfInvalid();
			return validSoFar && inputCmp.get('v.validity').valid;
		}, true);

		// at least one owner is needed to continue
		if(owners.length < 1){
			resultsToast.setParams({
				"type": "error",
				"mode": "sticky",
				"title": $A.get("$Label.c.GC_OCA_Application_Title"),
				"message": $A.get("$Label.c.GC_OCA_OwnerForm_AtLeastOneOwner"),
			});
			resultsToast.fire();
			return;
		}

		// get all the owner forms
		var ownerForms = [];
		var allOwnerForms = component.find('ownerForm');
		if(Array.isArray(allOwnerForms)){
			ownerForms = allOwnerForms;
		}
		else{
			ownerForms.push(allOwnerForms);
		}

		// validate all the owner forms
		var ownersValid = ownerForms.reduce(function(validSoFar, inputCmp) {
			var currentValidation = inputCmp.runValidation();
			return validSoFar && currentValidation;
		}, true);

		var businessType = ocaRegistration.Account__r.Customer_Classification__c.toUpperCase();
		if((businessType == 'SOLE TRADER' || businessType == 'SOLE PROPRIETOR') && owners.length > 1){
			resultsToast.setParams({
				"type": "error",
				"mode": "sticky",
				"title": $A.get("$Label.c.GC_OCA_Application_Title"),
				"message": $A.get("$Label.c.GC_OCA_OwnerForm_SoleTraderTooManyOwnersRemove"),
			});
			resultsToast.fire();
			return;
		}

		if (allValid && ownersValid) {
			var nextSection = component.getEvent("nextSection");

			var total = (owners || []).reduce(function(totalSoFar, owner){
				return totalSoFar + parseInt(owner.of_Ownership__c);
			}, 0);

			if (total > 100) {
				resultsToast.setParams({
					"type": "error",
					"mode": "sticky",
					"title": $A.get("$Label.c.GC_OCA_Application_Title"),
					"message": $A.get("$Label.c.GC_OCA_Ownership_Total_Error")
				});
				resultsToast.fire();
			}
			else {
				if (total < 51) {
					resultsToast.setParams({
						"type": "warning",
						"mode": "sticky",
						"title": $A.get("$Label.c.GC_OCA_Application_Title"),
						"message": $A.get("$Label.c.GC_OCA_Ownership_Total_Warning")
					});
					resultsToast.fire();
				}
				else {
					nextSection.fire();
				}
			}
		}
		else {
			resultsToast.setParams({
				"type": "error",
				"mode": "sticky",
				"title": $A.get("$Label.c.GC_OCA_Application_Title"),
				"message": $A.get("$Label.c.GC_OCA_Invalid_Form_Error_Message")
			});
			resultsToast.fire();
		}
	},
	ownershipChange: function (component, event) {
		var ownershipOption = event.getSource().get('v.value');
		var ocaData = component.get("v.ocaRegistration");
		ocaData.Submitter_is_Owner__c = ownershipOption == 'true' ? true : false;
		component.set("v.ocaRegistration", ocaData);

		if(!ocaData.Submitter_is_Owner__c){
			var ocaOwners = component.get("v.ocaOwners");
			var ocaInitialOwners = component.get("v.ocaInitialOwners");

			// when switching from "Yes I am the Owner" to "No, I am authorized"
			// if we created the owner from a prior owner,
			// clear the contract ids to force a lookup to not accidentally override the other contact
			if(ocaOwners.length > 0 && ocaInitialOwners.length > 0){
				delete ocaOwners[0].Contact__c;
				delete ocaOwners[0].Contact__r.Id;
				component.set("v.ocaOwners", ocaOwners);
			}
		}
	},
	addOwner: function (component, event, helper) {
		var ocaRegistration = component.get('v.ocaRegistration');
		var ocaOwners = component.get("v.ocaOwners");
		var newOwner = {
			sobjectType : 'Online_Credit_Application_Owner__c'
		};

		// if no owners, copy info from the business contact or the first owner from the last oca
		if(ocaOwners.length <= 0){
			var ocaInitialOwners = component.get("v.ocaInitialOwners");
			// if there are owners from the last oca, copy the info from the first one
			if(ocaInitialOwners.length > 0){
				// deep copy the initial owner
				newOwner = JSON.parse(JSON.stringify(ocaInitialOwners[0]));
			}
			// else copy info from the business contact
			else if (ocaRegistration.Submitter_is_Owner__c == true) {
				// deep copy the business contact
				newOwner.Contact__r = JSON.parse(JSON.stringify(ocaRegistration.Business_Contact__r));
				//newOwner = JSON.parse(JSON.stringify(ocaInitialOwners[0]));

				// clear the contract ids to force a lookup to not accidentally override the other contact
				delete newOwner.Contact__c;
				delete newOwner.Contact__r.Id;
			}

			if(ocaRegistration.Submitter_is_Owner__c){
				newOwner.Submitter_has_Owner_Information__c = true;
			}
		}
          
        var limitoneowner = component.get('v.OwnerformSettings');
		var businessType = ocaRegistration.Account__r.Customer_Classification__c.toUpperCase();
		if(((businessType == 'SOLE TRADER' || businessType == 'SOLE PROPRIETOR') && ocaOwners.length >= 1) || ((limitoneowner.Display_Add_an_Owner_Section__c == true && ocaOwners.length >= 1))){
			var resultsToast = $A.get("e.force:showToast");
			resultsToast.setParams({
				"type": "error",
				"mode": "sticky",
				"title": $A.get("$Label.c.GC_OCA_Application_Title"),
				"message": $A.get("$Label.c.GC_OCA_OwnerForm_SoleTraderTooManyOwners"),
			});
			resultsToast.fire();
		}
		else{
			ocaOwners.push(newOwner);
			component.set("v.ocaOwners", ocaOwners);
		}
	},
	removeOwner: function(component, event, helper) {
		var removeIndex = event.getParam('OwnerNumberAction');
		var ocaOwners = component.get("v.ocaOwners");
		ocaOwners.splice(removeIndex - 1, 1);
		component.set("v.ocaOwners", ocaOwners);
	}
})