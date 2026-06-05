({
	init: function(component, event, helper) {
        //S.P 3/31
        helper.getCountryConfigs(component, event, helper).then(
            function (countrySettings){
                var columns = [
                            {label:$A.get("$Label.c.GP_Contract"), type: 'button', sortable: true, fieldName: "Name",
                                typeAttributes: {
                                    label: { fieldName: 'Name' },
                                    name: 'viewRecord',
                                    title: { fieldName: 'Name' },
                                    disabled: false,
                                    value: { fieldName: 'Name' },
                                    variant: 'base'
                                }
                            },
                            {label:$A.get("$Label.c.GP_Assets"), fieldName:'Active_Assets', type:'number', sortable: true, cellAttributes: { alignment: 'left' }},
                    		{label:$A.get("$Label.c.GP_Next_Invoice_Date"), fieldName:'Next_Invoice_Date', type:'date', typeAttributes: { timeZone: "GMT"}, sortable: true},
                            {label:$A.get("$Label.c.GP_Commencement_Date"), fieldName:'Commencement_Date', type:'date', typeAttributes: { timeZone: "GMT"}, sortable: true},
                            {label:$A.get("$Label.c.GP_Term_in_Months"), fieldName:'Term', type:'number', sortable: true, cellAttributes: { alignment: 'left' }}
                ];
                
                columns.forEach(function(columnObj, index) {
                    if(countrySettings.Hide_Due_Date_Column__c && columnObj.fieldName === 'Next_Invoice_Date'){
                		columns.splice(index,1);
                    }
                });
                component.set('v.Columns', columns);
                helper.getDataContent(component, helper, component.get("v.isActive"));
            }
        ).catch(function (error){
        });
		//S.P 3/31
        var action = component.get('c.getUserInfo');
        action.setCallback(this, function(actionResult) {
            var result = actionResult.getReturnValue();
            if (result.isDealer){
                document.dispatchEvent(new CustomEvent
                                    ("fireDealerDetails", 
                                        { "detail" : 
                                            { event: "dealerDetails", 
                                                templateName: 'MCF_Contracts_Dealer', 
                                                dealerCustomerId: result.dealerCustomerId, 
                                                dealerCode: result.dealerCode,
                                                dealerName: result.dealerName
                                            },
                                            bubbles: true, 
                                            composed: true
                                        } 
                                    )
                                );
            }
        });
        $A.enqueueAction(action);
	},
	loadActiveData: function(component, event, helper) {
		component.set("v.isActive", true);
		component.set("v.activeLink", "active");
		helper.getDataContent(component, helper, true);
	},
	loadInactiveData : function(component, event, helper) {
		component.set("v.isActive", false);
		component.set("v.activeLink", "inactive");
		helper.getDataContent(component, helper, false);
	},
	handleRowAction : function(component, event, helper) {
		var action = event.getParam("action").name;
		var row = event.getParam("row");

		if(action == "viewRecord") {
            helper.navigate(component, event, row);
		}
	}
})