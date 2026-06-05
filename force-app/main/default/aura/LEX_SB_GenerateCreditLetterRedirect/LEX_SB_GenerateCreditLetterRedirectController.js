({
	doInit : function(component, event, helper) {
		var creditAppId = component.get('v.recordId');
		var evt = $A.get("e.force:navigateToComponent");
        evt.setParams({
            componentDef: "c:LEX_SB_GenerateCreditLetter",
            componentAttributes :{ recordId: creditAppId}
        });
        evt.fire();
	}
})