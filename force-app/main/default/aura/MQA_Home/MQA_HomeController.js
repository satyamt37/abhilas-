/**
 * @author  dbacher, salesforce.com
 * @date    1/24/19
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 1/24/19     dbacher
 */
({
	init: function(component, event, helper) {
		var actions = helper.getRowActions.bind(helper, component);
		var curCode = component.get("v.currencyCode");

		component.set('v.Columns', [
			{label:$A.get("$Label.c.MQA_QuoteName"), fieldName:'quoteName', type:'text', sortable: false},
			{label:$A.get("$Label.c.AccountName"), type: 'button', sortable: false,
				typeAttributes: {
					label: { fieldName: 'companyName' },
					name: 'viewAccount',
					title: { fieldName: 'companyName' },   
					disabled: false,
					value: { fieldName: 'companyName' },
					variant: 'base'
				}
			},
			{label:$A.get("$Label.c.Created_Date"), fieldName:'createdDate', type:'date', typeAttributes: { type:"shortDate", timeZone: "GMT"}, sortable: true},
			{label:$A.get("$Label.c.MQA_Last_Activity"), fieldName:'lastActivityDate', type:'date', typeAttributes: { timeZone: "GMT"}, sortable: true},

			// {label:$A.get("$Label.c.MQA_FinancialProduct"), fieldName:'financialProduct', type:'text', sortable: false},
			// {label:$A.get("$Label.c.MQA_ExpirationDate"), fieldName:'Expirationdate', type:'date', typeAttributes: { timeZone: "GMT"}, sortable: false},
			// {label:$A.get("$Label.c.TA_Term"), fieldName:'termInMonths', type:'number', sortable: false, cellAttributes: { alignment: 'left' }},
			// {label:$A.get("$Label.c.Equipment"), fieldName:'products', type:'text', sortable: false},

			{label:$A.get("$Label.c.MQA_TotalPrice"), fieldName:'amount', type:'currency', 
			typeAttributes: { currencyCode: curCode, currencyDisplayAs : "code"},
			sortable: true,cellAttributes: { alignment: 'right' }		
		  },
			{label:$A.get("$Label.c.MQA_QuoteStatus"), fieldName:'quoteStage', type:'Text', sortable: false},
			// {label:$A.get("$Label.c.MQA_TransactionNum"), fieldName:'transactionId', type:'Text', sortable: false},
			// {label:$A.get("$Label.c.MQA_ProcessingStatus"), fieldName:'transactionStatus', type:'Text', sortable: false},
			// { type: 'action', typeAttributes: { rowActions: actions }}
	]);
		//console.log("columns",component.get('v.Columns'));

		helper.loadData(component, event, helper);
	},

	handleRowAction : function(component, event, helper) {
		var urlEvent = $A.get("e.force:navigateToURL");
		var action = event.getParam("action").name;
		var row = event.getParam("row");
		if(action == "viewAccount") {
			urlEvent.setParams({
				"url": '/account/' + row.accountId
			});
			urlEvent.fire();
		}
	}
})