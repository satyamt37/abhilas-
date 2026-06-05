({
	init: function (component, event, helper) {
		component.set('v.progressTitle', $A.get("$Label.c.MQA_CreateNewQuote"));
		//console.log('C0'+JSON.stringify(component.get('v.CVAWrapper')));
        //console.log('C0000'+JSON.stringify(component.get('v.quoteWrapper')));
        helper.showTemplateModal(component, event, helper);
	},

	cancelSection: function (component, event, helper) {
		helper.goToHome();
	},

	nextSection: function (component, event, helper) {
		var currentIndex = component.get('v.currentIndex');
		var totalSteps = component.get('v.totalSteps');
		var steps = component.get('v.progressStepper');
		steps[currentIndex].completed = true;
		if (currentIndex < totalSteps) {
			window.scroll({
				top: 0,
				left: 0,
				behavior: "smooth"
			});
			currentIndex = currentIndex + 1;
			helper.updateState(component, steps, currentIndex, totalSteps);
		}
		else {

		}
	},

	jumpToSection: function (component, event, helper) {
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

		helper.updateState(component, steps, jumpToIndex, totalSteps);
	},



})