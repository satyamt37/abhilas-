({
	init : function(component, event, helper) {
		var today = new Date();
		var dd = today.getDate();
		//January is month 0
		var mm = today.getMonth()+1; 
		var yyyy = today.getFullYear();

		component.set('v.formattedDate',  (mm + '/' + dd + '/' + yyyy));

	}
})