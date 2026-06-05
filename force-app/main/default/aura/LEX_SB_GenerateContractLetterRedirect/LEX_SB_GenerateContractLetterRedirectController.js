({
	doInit : function(component, event, helper) {
		var caseId = component.get('v.recordId');
		var evt = $A.get("e.force:navigateToComponent");
        evt.setParams({
            componentDef: "c:LEX_SB_GenerateContractLetter",
            componentAttributes :{ recordId: caseId}
        });
        evt.fire();
	}
})