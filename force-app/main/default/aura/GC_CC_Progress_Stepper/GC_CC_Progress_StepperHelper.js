({
    jumpToSection : function(component, stepIndexToJumpTo) {
        var jumpToSectionEvent = component.getEvent("jumpToSection");
        jumpToSectionEvent.setParams({
            "currentStep": stepIndexToJumpTo
        });
        jumpToSectionEvent.fire();
    },

})