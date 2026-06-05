({
	doInit : function(component, event, helper) {
		var OpportunityId = component.get('v.recordId');
		var evt = $A.get("e.force:navigateToComponent");
        evt.setParams({
            componentDef: "c:GenerateOppLetter",
            componentAttributes :{ recordId: OpportunityId}
        });
        evt.fire();
	}
})