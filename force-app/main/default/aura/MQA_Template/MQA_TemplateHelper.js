({
	getDataContent: function(component, event, helper) {
		var action = component.get("c.getTemplate");
		 // Set up the callback
		component.set('v.IsLoading', true);
		action.setCallback(this, function(actionResult) {
			component.set('v.IsLoading', false);
			var state = actionResult.getState();
			if (state === "SUCCESS") {
				var results = actionResult.getReturnValue();
				var userType = results.userType;
                var qTemplate = results.quoteTemplate;
                component.set("v.userType",userType);
				component.set("v.tableData", qTemplate);
				component.set("v.unfilteredItems", accounts);
			} else {
				component.set("v.tableData", []);
				component.set("v.unfilteredItems", []);
				helper.showExceptionToast(component);
			}
		});
		$A.enqueueAction(action);
	},
	
    
    setColumns: function (component, event, helper) {
 
 		var columns = [];
		columns.push({label:$A.get("$Label.c.MQA_Template_Name"),  fieldName:'Name', type:'string', sortable: true});
		columns.push({label:$A.get("$Label.c.MQA_Creation_Date"), fieldName:'CreatedDate', type:'date', sortable: true});
		columns.push({label:$A.get("$Label.c.MQA_Created_By"), fieldName:'OwnerName__c', type:'string', sortable: true});
		columns.push({label:$A.get("$Label.c.MQA_Template_Expiration_Date"), fieldName:'Expiration_Date__c', type:'date', typeAttributes: { timeZone: "GMT"}, sortable: true});
		columns.push({label:$A.get("$Label.c.MQA_Total_Price"), fieldName:'Total_Price__c', type:'string', sortable: true});
        columns.push({label:$A.get("$Label.c.MQA_Equipment_Model"), fieldName:'ModelName__c', type:'string', sortable: true});
 
 			var actions = helper.getRowActions.bind(helper, component);
			columns.push({type: 'action', typeAttributes: {rowActions: actions}});

			component.set('v.Columns', columns);
	},

	 

	getRowActions: function(cmp, row, doneCallback) {
		var actions = [];
		var DeleteTemplate = {
			'label': $A.get("$Label.c.MQA_DeleteTemplate"),
			'name': 'DeleteTemplate'
		};
		var EditTemplate = {
			'label': $A.get("$Label.c.MQA_EditTemplate"),
			'name': 'EditTemplate'
		};
		var UseTemplate = {
			'label': $A.get("$Label.c.MQA_UseTemplate"),
			'name': 'UseTemplate'
		};
        
        
        var userType = cmp.get("v.userType");
        
        if (userType=='DealerAdmin') {
		    actions.push(UseTemplate);
            actions.push(EditTemplate);
            actions.push(DeleteTemplate);
           
        }
        
        else {
               actions.push(UseTemplate);
        }
		doneCallback(actions);
	},
gotoURL : function (url) {
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({
			"url": url
		});
		urlEvent.fire();
	},

	showExceptionToast: function(component) {
		component.find('notifLib').showToast({
			"message": $A.get("$Label.c.Error_occured_processing_request"),
			"variant": "error",
			"mode": "dismissable"
		});
	},

	navigate : function(component, event, row){
		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({
			"url": '/account/' + row.id
		});
		urlEvent.fire();
	},
})