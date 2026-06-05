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
	init: function(component, event, helper) {
		var ocaOwner = component.get("v.ocaOwner");

		if(ocaOwner && ocaOwner.Contact__r && ocaOwner.Contact__r.MailingCountry) {
			helper.stateCheck(component, ocaOwner.Contact__r.MailingCountry, 'v.stateList', 'ownerState', 'v.enableState', component.get('v.formSettings').Owner_State_Province_Required__c);
		}
		if (ocaOwner && ocaOwner.Drivers_License_Country__c) {
			helper.stateCheck(component, ocaOwner.Drivers_License_Country__c, 'v.driverStateList', 'ownerDriverState', 'v.driverEnableState', component.get('v.formSettings').Owner_Drivers_License_State_Required__c);
		}
       
        if (ocaOwner && ocaOwner.Previous_Home_Country__c) {
			helper.stateCheck(component, ocaOwner.Previous_Home_Country__c, 'v.PreviousStateList', 'previousState', 'v.PreviousEnableState', component.get('v.formSettings'));
		}
         if (ocaOwner && ocaOwner.Country_of_Birth__c) {
			helper.stateCheck(component, ocaOwner.Country_of_Birth__c, 'v.BirthStateList', 'ownerBirthState', 'v.BirthEnableState', component.get('v.formSettings').Owner_State_Of_Birth_Required__c);
		}
	},

	updateIsRunningUser: function(component, event, helper) {
		var ocaOwner = component.get("v.ocaOwner");
		if(component.get("v.isRunningUserOwner")){
			ocaOwner.Submitter_has_Owner_Information__c = true;
		}
		else{
			ocaOwner.Submitter_has_Owner_Information__c = false;
			ocaOwner = helper.removeOwnerExtra(ocaOwner, component.get("v.formSettings"));
		}
		component.set("v.ocaOwner", ocaOwner);
	},

	checkCountry: function(component, event, helper) {
		var country = event.getSource().get('v.value');
		helper.stateCheck(component, country, "v.stateList", "ownerState", "v.enableState", component.get('v.formSettings').Owner_State_Province_Required__c);
	},

	checkDriverCountry: function(component, event, helper) {
		var country = event.getSource().get('v.value');
		helper.stateCheck(component, country, "v.driverStateList", "ownerDriverState", "v.driverEnableState", component.get('v.formSettings').Owner_Drivers_License_State_Required__c);
	},
     //san change for other countries
     checkBirthCountry: function(component, event, helper){
        var country = event.getSource().get('v.value');
		helper.stateCheck(component, country, "v.BirthStateList", "ownerBirthState", "v.BirthEnableState", component.get('v.formSettings').Owner_State_Of_Birth_Required__c);
     },
       //san change for other countries
     checkpreviousCountry: function(component, event, helper){
        var country = event.getSource().get('v.value');
		helper.stateCheck(component, country, "v.PreviousStateList", "previousState", "v.PreviousEnableState", component.get('v.formSettings'));
     },

	handleValidation: function (component, event, helper) {
		var formInputs = [];
		var allFormInputs = component.find('ocaRegistration');
		var BirthStateInput = component.find('ownerBirthState');
        var driverStateInput = component.find('ownerDriverState');
        var previouStateInput = component.find('previousState');

		var stateInput = component.find('ownerState');
		if(Array.isArray(allFormInputs)){
			formInputs = allFormInputs;
		}
		else{
			formInputs.put(allFormInputs);
		}

		if(driverStateInput){
			formInputs.push(driverStateInput);
		}
        if(BirthStateInput){
			formInputs.push(BirthStateInput);
		}
        if(previouStateInput){
			formInputs.push(previouStateInput);
		}

		if(stateInput){
			formInputs.push(stateInput);
		}

		var allValid = formInputs.reduce(function (validSoFar, inputCmp) {
			inputCmp.showHelpMessageIfInvalid();
			return validSoFar && inputCmp.get('v.validity').valid;
		}, true);
		return allValid;
	},

    removeOwner : function(component, event, helper) {
		var removeOwnerEvent = component.getEvent('removeOwner');
		var ownerIndex = component.get('v.ownerIndex');
		removeOwnerEvent.setParams({OwnerNumberAction: ownerIndex});
		removeOwnerEvent.fire();
    },

     
     //san add
      birthvalidation : function(component, event, helper) {
          var today = new Date();  
          var dd = today.getDate();  
          var mm = today.getMonth() + 1; //January is 0!
          var yyyy = today.getFullYear();
          // if date is less then 10, then append 0 before date   
        if(dd < 10){
            dd = '0' + dd;
        } 
        // if month is less then 10, then append 0 before date    
        if(mm < 10){
            mm = '0' + mm;
        }
       var todayFormattedDate = yyyy+'-'+mm+'-'+dd;
       var currentbirthselect = component.get("v.ocaOwner.Date_of_Birth__c");   

       var resultsToast = $A.get("e.force:showToast");

        
          if ((currentbirthselect !=  todayFormattedDate) && (currentbirthselect > todayFormattedDate) ) {
				resultsToast.setParams({
					"type": "error",
					"mode": "sticky",
					"title": $A.get("$Label.c.GC_OCA_Application_Title"),
					"message": $A.get("$Label.c.GC_DATE_VALIDATION")
				});
				resultsToast.fire();
			}
          
    },
     
	selectChange : function(component, event, helper) {
        // first get the div element. by using aura:id
      var changeElement = component.find("DivID");
        // by using $A.util.toggleClass add-remove slds-hide class
      $A.util.toggleClass(changeElement, "slds-hide");
	  },
     
     	selectChange2 : function(component, event, helper) {
        // first get the div element. by using aura:id
      var changeElement = component.find("DivID2");
        // by using $A.util.toggleClass add-remove slds-hide class
      $A.util.toggleClass(changeElement, "slds-hide");
	  },

	onChangeSubmitterHasOwnerInfo: function (component, event, helper) {
		var toggle = event.getSource().get('v.value');
		var ocaOwner = component.get("v.ocaOwner");
        if(!toggle){
			ocaOwner = helper.removeOwnerExtra(ocaOwner, component.get("v.formSettings"));
			component.set("v.ocaOwner", ocaOwner);
        }
    },
})