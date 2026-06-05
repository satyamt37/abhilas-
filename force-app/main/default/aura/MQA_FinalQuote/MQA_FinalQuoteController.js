({
	init: function(component, event, helper){
		var oppId = _GCUtility.getURLParamValue('id');
		if(oppId){
			component.set("v.recordId", oppId);
			component.find('forceRecord').reloadRecord(true);
		}

	},

    doInit: function(component, event, helper) {
       //console.log("v.opportunity:" + component.get("v.opportunity"));
       //console.log("currencyIsCode:" + component.get("v.opportunity.CurrencyIsoCode"));
        var curCode = component.get("v.opportunity.CurrencyIsoCode");
        //console.log("curCode, " + curCode);

		// define Final Quote Modal table
		component.set('v.pqColumns', [
			{label:$A.get("$Label.c.TA_Term"), fieldName:'IST__Term__c', type:'number', sortable: false},
			{label:$A.get("$Label.c.MQA_Finance_type"), fieldName: "IST__FinanceType__c", type: 'text', sortable: false},
			{label:$A.get("$Label.c.Payment") + " (" + curCode + ")", fieldName:'IST__Payment__c', type:'currency', sortable: false,
				typeAttributes: {
                    currencyCode: curCode,
                    currencyDisplayAs : "symbol"				} 
			},
            
			{label: '', type: 'button',
				typeAttributes: {
					label: $A.get("$Label.c.MQA_Final_Quote"),
					name: 'runFinialize',
					disabled: false,
					title: $A.get("$Label.c.MQA_Final_Quote"),
					value: $A.get("$Label.c.MQA_Final_Quote")
				}
			}
		]);

		helper.getDataContentFQ(component, helper, component.get("v.recordId"));
    },

	handleRowAction : function(component, event, helper) {
		var action = event.getParam("action").name;
		var row = event.getParam("row");
		switch (action) {
			case 'runFinialize':
				component.set('v.selectedPricingQuoteId', row.Id);
				component.set('v.showConfirmationModal', true);
				break;
		}
	},
})