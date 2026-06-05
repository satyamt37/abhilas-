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
	loadData : function(component, event, helper) {
		var action = component.get('c.searchQuotes');

		// Set up the callback
		component.set('v.IsLoading', true);
		action.setCallback(this, function(actionResult) {
			component.set('v.IsLoading', false);
			var results = actionResult.getReturnValue();
			//console.log("Results: ") ;
			//console.log(results);
			var activeQuoteList = results.activeQuoteList.sort( function(a,b) {return a.lastActivityDate < b.lastActivityDate }).slice(0,10);
			component.set('v.tableData', activeQuoteList);
		});
		$A.enqueueAction(action);
	},

	navigate : function(component, event, row){
		var action = component.get('c.checkNavigate');
		action.setParams({
			contractId : row.Id,
		});

		// Set up the callback
		component.set('v.IsLoading', true);
		action.setCallback(this, function(actionResult) {
			component.set('v.IsLoading', false);
			var state = actionResult.getState();
			if(state == 'SUCCESS'){
				var results = actionResult.getReturnValue();
				if(results.isSuccess){
					var urlEvent = $A.get("e.force:navigateToURL");
					urlEvent.setParams({
						"url": '/contract-c/' + row.Id
					});
					urlEvent.fire();
				}
				else{
					component.find('notifLib').showToast({
						"message": results.message,
						"variant": "error",
						"mode": "dismissable"
					});
				}
			}
		});
		$A.enqueueAction(action);
	},

	getRowActions: function(cmp, row, doneCallback) {
		var actions = [];
		var quoteLetterAction = {
			'label': $A.get("$Label.c.MQA_Send_Quote_Letter"),
			'name': 'send_quote_letter'
		};
		var editAction = {
			'label': $A.get("$Label.c.MQA_EditQuote"),
			'name': 'edit'
		};
		var finalQuoteAction = {
			'label': $A.get("$Label.c.MQA_Final_Quote"),
			'name': 'final_quote'
		};
		if (row.quoteStage == 'Approved') {
			quoteLetterAction['disabled'] = 'true';
			editAction['disabled'] = 'true';
			finalQuoteAction['disabled'] = 'true';
		}
		actions.push(quoteLetterAction);
		actions.push(editAction);
		actions.push(finalQuoteAction);
		doneCallback(actions);
	},
})