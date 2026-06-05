({
	doInit : function(component, event, helper) {
		var assetId = component.get('v.recordId');
		var evt = $A.get("e.force:navigateToComponent");
        evt.setParams({
            componentDef: "c:LEX_SB_GenerateAssetLetter",
            componentAttributes :{ recordId: assetId}
        });
        evt.fire();
	}
})