({
	 
	setColumns : function(component, event, helper) {
		component.set("v.columns", [
			{
				sortable: false,
				label: $A.get("$Label.c.TA_Model"),
				fieldName: 'model__c',
				type: 'string'
			},
			
			{
				type:  'button',
				sortable: false,
				typeAttributes: {
					label: $A.get("$Label.c.MQA_QApp_Select"),
					name: 'Select',
					disabled: false,
					title: $A.get("$Label.c.MQA_QApp_Select"),
					value:'Select',
					iconPosition:'right'
				}
			}

		]);
	},
  
})