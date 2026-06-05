({
	init: function(component, event, helper) {
      	helper.setColumns(component, event, helper);
		helper.getDataContent(component, event, helper);
	},

	handleRowAction : function(component, event, helper) {
		var action = event.getParam("action").name;
        var row = event.getParam("row");
        var templateId = row.Id;
        //console.log(oppId);
		//helper.navigate(component, event, row);
		if(action == "UseTemplate") {
			helper.gotoURL('/mqa-create-quote?templateId='+templateId+'&template=use');
		}
        if(action == "EditTemplate") {
			helper.gotoURL('/mqa-create-quote?templateId='+templateId+'&template=edit');
		}
        if(action == "DeleteTemplate") {
            component.set("v.delTemplate",templateId);
            component.set("v.openDialog",true);
      }
	},
	modalConfirmed: function(component, event, helper) {
        component.set('v.IsLoading', true);
        component.set('v.openDialog', false);
        var tempid = component.get("v.delTemplate");
        var action = component.get("c.deleteTemplate");
            action.setParams({
                templateParam:  tempid
            });
		 	action.setCallback(this, function(actionResult) {
			
			var state = actionResult.getState();
                
			if (state === "SUCCESS") {
                var hostComponent = component.find("templateTable");
    			hostComponent.reInit();
                helper.getDataContent(component, event, helper);
            }
                else
                {
                    component.find("notifLib").showToast({
                      message: 'Error deleting the template',
                      variant: "error",
                      mode: "dismissable"
                    });
                }
              component.set('v.IsLoading', false);		  
		});
		$A.enqueueAction(action);
    },

    modalCanceled: function(component, event, helper) {
        component.set('v.openDialog', false);
        var cancelSection = component.getEvent("cancelSection");
        cancelSection.fire();
    },
     
    newTemplate : function(component, event, helper) {
		helper.gotoURL('/mqa-create-quote?template=create');
	},

	loadData: function(component, event, helper) {
		var section = event.currentTarget.dataset.section;

		component.set("v.activeLink", section);
		helper.getDataContent(component, event, helper, section);
	},

	getDataContent: function(component, event, helper) {
		var section = component.get('v.activeLink');
		helper.getDataContent(component, event, helper);
	},

})