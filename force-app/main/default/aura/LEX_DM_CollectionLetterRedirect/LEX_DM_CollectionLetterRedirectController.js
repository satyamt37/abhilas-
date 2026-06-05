({
	doInit : function(component, event, helper) {
		var assetId = component.get('v.recordId');
		var evt = $A.get("e.force:navigateToComponent");
        evt.setParams({
            componentDef: "c:LEX_DM_CollectionLetter",
            componentAttributes :{ recordId: assetId}
        });
        evt.fire();
	}
})