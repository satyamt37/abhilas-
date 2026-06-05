({
	doInit : function(component, event, helper) {
		var currRecordId = component.get('v.recordId');
		var evt = $A.get("e.force:navigateToComponent");
		evt.setParams({
			componentDef: "c:LEX_PCL_RefreshCollateralValues",
			componentAttributes :{ recordId: currRecordId}
		});
		evt.fire();
	}
})