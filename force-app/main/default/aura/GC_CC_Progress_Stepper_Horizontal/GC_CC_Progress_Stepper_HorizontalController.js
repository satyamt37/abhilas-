({
    init: function (component, event, helper) {
		var device = $A.get("$Browser.formFactor");
        if(device == 'PHONE')
            component.set("v.ocamobile", "yes");
        else
            component.set("v.ocamobile", "no");
    },
        
                
    // 
	jumpToStep : function(component, event, helper) {
        var stepIndexToJumpTo = event.currentTarget.dataset.index;
        helper.jumpToSection(component, stepIndexToJumpTo);
	},
    jumpToStepMobile: function(component, event, helper) {
        var stepIndexToJumpTo = component.find('progressStepperMobileMenu').get('v.value');
        helper.jumpToSection(component, stepIndexToJumpTo);
    }
})