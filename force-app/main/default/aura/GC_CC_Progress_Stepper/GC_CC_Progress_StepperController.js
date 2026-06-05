({
	jumpToStep : function(component, event, helper) {
        var stepIndexToJumpTo = event.currentTarget.dataset.index;
        var currentIndex = component.get('v.currentIndex');
        var steps = component.get('v.progressStepper');
        if(stepIndexToJumpTo < currentIndex) {
            for(let i = stepIndexToJumpTo; i < steps.length; i++) {
                steps[i].completed = false;
            }
        }
        helper.jumpToSection(component, stepIndexToJumpTo);
	},
    jumpToStepMobile: function(component, event, helper) {
        var stepIndexToJumpTo = component.find('progressStepperMobileMenu').get('v.value');
        var steps = component.get('v.progressStepper');
        component.set('v.currentStep', steps[stepIndexToJumpTo].component);
        helper.jumpToSection(component, stepIndexToJumpTo);
    },
    isDynamicMenu: function(component, event, helper) {
        
        var bType = event.getParam("businessType");
        component.set("v.businessTypeFromEvent", bType);
        //$A.enqueueAction(action);

    }
})