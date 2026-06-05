({
	doInit : function(component, event, helper) {
		var accountId = component.get('v.recordId');
		var evt = $A.get("e.force:navigateToComponent");
        evt.setParams({
            componentDef: "c:LEX_SB_GenerateAcctLetter",
            componentAttributes :{ recordId: accountId}
        });
        evt.fire();
	}
})