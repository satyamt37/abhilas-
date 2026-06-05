({
	init: function(component, event, helper) {
		component.set('v.Columns', [
			{label:$A.get("$Label.c.GP_Name"), type: 'button', sortable: true, fieldName: "company",
				typeAttributes: {
					label: { fieldName: 'company' },
					name: 'viewRecord',
					title: { fieldName: 'company' },
					disabled: false,
					value: { fieldName: 'company' },
					variant: 'base'
				}
			},
			// for future
			//{label:$A.get("$Label.c.MQA_Number_Of_Active_Quotes"), fieldName:'numberOfActiveQuotes', type:'number', sortable: true, cellAttributes: { alignment: 'left' }},
			{label:$A.get("$Label.c.GP_Phone_Number"), fieldName:'phone', type:'string', sortable: false},
			{label:$A.get("$Label.c.MQA_Location"), fieldName:'address', type:'string', sortable: true},
            {label:$A.get("$Label.c.MQA_Last_Activity"), fieldName:'lastActivityDate', type:'date', typeAttributes: {timeZone : "GMT"}, sortable: true},
			//{label:$A.get("$Label.c.MQA_Last_Activity"), fieldName:'lastActivityDate', type:'date-local', typeAttributes: {  year:"numeric", month:"numeric", day:"numeric"}, sortable: true},
			{label:$A.get("$Label.c.MQA_Account_Type"), fieldName:'accountType', type:'string', sortable: true}]
		);

		component.set('v.additionalSearchColumns', [
			{fieldName:'firstName', type:'string'},
			{fieldName:'mobilePhone', type:'string'},
			{fieldName:'contactName', type:'string'},
			{fieldName:'contractNumber', type:'string'},
			{fieldName:'email', type:'string'}]
		);
		helper.getDataContent(component, event, helper, "User");
	},

	handleRowAction : function(component, event, helper) {
		var action = event.getParam("action").name;
		if(action == "viewRecord") {
			var row = event.getParam("row");
			helper.navigate(component, event, row);
		}
	},

	loadData: function(component, event, helper) {
		var section = event.currentTarget.dataset.section;

		component.set("v.activeLink", section);
		helper.getDataContent(component, event, helper, section);
	},

	getDataContent: function(component, event, helper) {
		var section = component.get('v.activeLink');
		helper.getDataContent(component, event, helper, section);
	},

})