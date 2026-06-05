({
	updateState: function (component, steps, index, total) {
//		this.cleanUpEquipment(component);

		component.set('v.currentStep', steps[index].component);
		component.set('v.currentIndex', index);
		component.set('v.progressStepper', steps);
		component.set('v.totalSteps', total);
		component.set('v.progressPercentage', (index / total) * 100);
	},

	goToHome: function () {
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({"url": '/'});
		urlEvent.fire();
	},

	showTemplateModal: function (component, event, helper){
		var oppId = _GCUtility.getURLParamValue('id');
				this.doSetup(component, oppId, null);
		
	},

	
	doSetup: function (component, oppId, templateId) {
		var accountId = _GCUtility.getURLParamValue('accountId');
		var allSettings = {};
		var steps = [];
		var index = 0;
		var total = 0;
 		   var dummy = {
                    init: 0
                };
				// set the other vars
				
        component.set("v.CVAWrapper",dummy);
		var getQuoteConfigAction = component.get('c.getQuoteConfig');
		getQuoteConfigAction.setParams({
			oppId: oppId,
			quoteTemplateId: templateId
		});
		getQuoteConfigAction.setCallback(this, function (actionResult) {
			component.set("v.savingForm", false);
			var state = actionResult.getState();
			if (state === "SUCCESS") {
				var results = actionResult.getReturnValue();

				  
				// setup the progress stepper
				var formSettings = results.sectionSetting;
				component.set('v.formSettings', formSettings);
				if (formSettings.Quote_Details__c) {
					steps.push({
						name: 'Add CVA Options',
						component: "CVA_App_ModelDetails",
						completed: false
					});
				}
				if (formSettings.Equipment__c) {
					//Add logic for equipment page
					steps.push({
						name: 'Add Customer',
						component: "CVA_App_CustomerDetails",
						completed: false
					});
				}
          		total = steps.length - 1;

				this.updateState(component, steps, index, total);

				if(component.get("v.quoteWrapper.oppId") || component.get("v.quoteWrapper.quoteTemplateId")){
					for(var i = 0; i < steps.length - 3; i++){
						steps[i].completed = true;
					}
					this.updateState(component, steps, steps.length - 3, total);
					this.calculate(component);
				}
			}
			else {
				var errors = response.getError();
				if (errors) {
					component.find('notifLib').showToast({
						"message": errors[0].message,
						"variant": "error",
						"mode": "dismissable"
					});
				}
			}
		});
		component.set("v.savingForm", true);
		$A.enqueueAction(getQuoteConfigAction); 
	},

	
})