({
	init : function(component, event, helper) {
        
		debugger;     
		var allSettings = {};
		var steps = [
			{name: $A.get("$Label.c.GC_OCA_Additional_Owner_Progress_Step_Instructions"), completed: false, component:"GC_OCA_Additional_Owner_Intro"}
		];
		var index = 0;
		var total = steps.length - 1;
		helper.updateState(component, steps, index, total);
		component.set('v.progressTitle', $A.get("$Label.c.GC_OCA_Additional_Owner_Progress_Stepper_Title"));

		//get Basic credit application settings
		var getCreditApplicationSetting = component.get('c.getCreditApplicationSetting');
		getCreditApplicationSetting.setCallback(this, function(actionResult) {
			var state = actionResult.getState();
			if (state === "SUCCESS") {
				var results = actionResult.getReturnValue();
				allSettings = Object.assign(allSettings, results);
				component.set('v.formSettings', allSettings);

				if(results.Display_Ownership__c){
					var getOwnershipSetting = component.get('c.getOwnershipSetting');
					getOwnershipSetting.setParams({
						creditAppSettingId: results.Id
					});
					getOwnershipSetting.setCallback(this, function(response) {
						var settingResults = response.getReturnValue();
						allSettings = Object.assign(allSettings, settingResults);
						component.set('v.formSettings', allSettings);
					});
					$A.enqueueAction(getOwnershipSetting);
					steps.push({name: $A.get("$Label.c.GC_OCA_Additional_Owner_Progress_Step_Owner_Details"), completed: false, component:"GC_OCA_Additional_Owner_Owner_Detail"});
				}
				if(results.Display_Sign_and_Submit__c){
					var getSignSubmitSetting = component.get('c.getSignSubmitSetting');
					// princmr - removing as getSignSubmitSetting does not accept parameters
                    /* getSignSubmitSetting.setParams({
						creditAppSettingId: results.Id
					}); */
					getSignSubmitSetting.setCallback(this, function(response) {
						var settingResults = response.getReturnValue();
						allSettings = Object.assign(allSettings, settingResults);
						component.set('v.formSettings', allSettings);
					});
					$A.enqueueAction(getSignSubmitSetting);
					steps.push({name: $A.get("$Label.c.GC_OCA_Additional_Owner_Progress_Step_Review_And_Approve"), completed: false, component:"GC_OCA_Additional_Owner_Review"});
				}

				total = steps.length - 1;
				helper.updateState(component, steps, index, total);
			}
		});
		$A.enqueueAction(getCreditApplicationSetting);

		//get list of countries
		var getCountryList = component.get('c.getCountryList');
		getCountryList.setCallback(this, function(actionResult) {
			var results = actionResult.getReturnValue();
			component.set('v.countryList',results);
		});
		$A.enqueueAction(getCountryList);

		//get list of states
		var getStateList = component.get('c.getStateList');
		getStateList.setCallback(this, function(actionResult) {
			var results = actionResult.getReturnValue();
			component.set('v.stateList',results);
		});
		$A.enqueueAction(getStateList);

	},
	scriptsLoaded: function(component, event, helper) {
		//get the OCA Id from the URL and call the getApplications
        var currentOCAId = _GCUtility.getURLParamValue('id');

		var getApplication = component.get('c.getApplication');
		getApplication.setParams({ ocaSFDCId : currentOCAId});

		getApplication.setCallback(this, function(actionResult) {
			var results = actionResult.getReturnValue();
			if(results.isSuccess){
				component.set('v.userCanEditForm', true);
				component.set('v.ocaRegistration', results.oca);
				component.set('v.ownerContactInfo', results.ownerContactInfo);
				component.set('v.ocaOwnerName', results.ocaOwnerName);
			}
			else{
				helper.showError(results.errorMessage);
			}
		});
		$A.enqueueAction(getApplication);
	},
	nextSection: function(component, event, helper) {
		var currentIndex = component.get('v.currentIndex');
		var totalSteps = component.get('v.totalSteps');
		var steps = component.get('v.progressStepper');

		if(currentIndex < totalSteps) {
			window.scroll({
				top: 0,
				left: 0,
				behavior: "smooth"
			});
			//intro screen, just move to the next screen
			if(currentIndex == 0){
				steps[currentIndex].completed = true;
				currentIndex = currentIndex + 1;
				component.set('v.currentIndex', currentIndex);
				helper.updateState(component, steps, currentIndex, totalSteps);
			}
			else if(currentIndex == 1){
				helper.saveApplication(component, event, helper, function() {
					steps[currentIndex].completed = true;
					currentIndex = currentIndex + 1;
					component.set('v.currentIndex', currentIndex);
					helper.updateState(component, steps, currentIndex, totalSteps);
				});
			}
		}
		//submit screen
		else {
			helper.submitApplication(component, event, helper, function() {
				helper.goToOCAHome();
			});
		}
	},
	jumpToSection: function(component, event, helper) {
		var jumpToIndex = event.getParam("currentStep") * 1;
		var totalSteps = component.get('v.totalSteps');
		var steps = component.get('v.progressStepper');
		var currentIndex = component.get('v.currentIndex');
		var currentStepIsCompleted = steps[currentIndex].completed;

		window.scroll({
			top: 0,
			left: 0,
			behavior: "smooth"
		});
		//save ongoing work if the jump is from a completed step
		if(currentStepIsCompleted && currentIndex == 1){
			helper.saveApplication(component, event, helper, function() {
				component.set('v.currentIndex', jumpToIndex);
				helper.updateState(component, steps, jumpToIndex, totalSteps);
			});
		}
		else{
			component.set('v.currentIndex', jumpToIndex);
			helper.updateState(component, steps, jumpToIndex, totalSteps);
		}
	},
	saveAndExit: function(component, event, helper) {
		component.set('v.closeModal', true);
	},
	saveModal: function(component, event, helper) {
		helper.saveApplication(component, event, helper, function() {
			helper.goToHome();
		});
	},
	closeModal: function(component, event, helper) {
		component.set('v.closeModal', false);
	}
})