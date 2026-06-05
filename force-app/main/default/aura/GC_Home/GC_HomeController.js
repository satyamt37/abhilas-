({
    init: function(component, event, helper) {

		helper.userContractsShare(component, event, helper);
		/* MCF UI: princmr - commenting out below code as not needed, cmp is only for contract sharing */
        /*component.set('v.Columns', [
			{label:$A.get("$Label.c.GP_Contract"), type: 'button', sortable: false,
				typeAttributes: {
					label: { fieldName: 'Name' },
					name: 'viewRecord',
					title: { fieldName: 'Name' },
					disabled: false,
					value: { fieldName: 'Name' },
					variant: 'base'
				}
			},
			{label:$A.get("$Label.c.GP_Assets"), fieldName:'Active_Assets', type:'number', sortable: false, cellAttributes: { alignment: 'left' }},
			{label:$A.get("$Label.c.GP_Next_Invoice_Date"), fieldName:'Next_Invoice_Date', type:'date', typeAttributes: { timeZone: "GMT"}, sortable: false},
			{label:$A.get("$Label.c.GP_Commencement_Date"), fieldName:'Commencement_Date', type:'date', typeAttributes: { timeZone: "GMT"}, sortable: false},
			{label:$A.get("$Label.c.GP_Term_in_Months"), fieldName:'Term', type:'number', sortable: false, cellAttributes: { alignment: 'left' }}]
		);
        helper.userContractsShare(component, event, helper);//shashi P ALM2565
		helper.loadData(component);*/
        //S.P 3/31 
        /*helper.getCountryConfigs(component, event, helper).then(
            function (countrySettings){
                var columns = [
                    {label:$A.get("$Label.c.GP_Contract"), type: 'button', sortable: false,
                     typeAttributes: {
                         label: { fieldName: 'Name' },
                         name: 'viewRecord',
                         title: { fieldName: 'Name' },
                         disabled: false,
                         value: { fieldName: 'Name' },
                         variant: 'base'
                     }
                    },
                    {label:$A.get("$Label.c.GP_Assets"), fieldName:'Active_Assets', type:'number', sortable: false, cellAttributes: { alignment: 'left' }},
                    {label:$A.get("$Label.c.GP_Next_Invoice_Date"), fieldName:'Next_Invoice_Date', type:'date', typeAttributes: { timeZone: "GMT"}, sortable: false},
                    {label:$A.get("$Label.c.GP_Commencement_Date"), fieldName:'Commencement_Date', type:'date', typeAttributes: { timeZone: "GMT"}, sortable: false},
                    {label:$A.get("$Label.c.GP_Term_in_Months"), fieldName:'Term', type:'number', sortable: false, cellAttributes: { alignment: 'left' }}
                ]
                //Next_Invoice_Date logic is in gc_utility class line 846
                columns.forEach(function(columnObj, index) {
                    if(countrySettings.Hide_Due_Date_Column__c && columnObj.fieldName === 'Next_Invoice_Date'){
                        columns.splice(index,1);
                    }
                });
                component.set('v.Columns', columns); 
                helper.userContractsShare(component, event, helper);//shashi P ALM2565
				helper.loadData(component);
            }
        ).catch(function (error){
        });
        //S.P 3/31 */
    },
	
	/*loadData : function(component, event, helper) {
        //queue up apex function and set parameters
        helper.loadData(component);
    },
    handleRowAction : function(component, event, helper) {
        var action = event.getParam("action").name;
        var row = event.getParam("row");
        
        if(action == "viewRecord") {
            helper.navigate(component, event, row);
        }
    } */
})