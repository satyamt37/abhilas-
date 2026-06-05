/**
 * @author  dbacher, salesforce.com
 * @date    9/6/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 9/6/18     dbacher           US554
 */
({
	defineColumns: function(component){
		component.set("v.accountColumns", [
			{label: 'CAT Dealer', fieldName: 'Name', type: 'text'},
			{label: 'Account Country', fieldName: 'Account_Country__c', type: 'text'},
			{label: 'Dealer Code', fieldName: 'Dealer_Code_del__c', type: 'text'},
			{label: 'Source Database', fieldName: 'SOURCE__c', type: 'text'}
		]);
	},

	postToast: function (component, message, variant, mode){
		component.find('notifLib').showToast({
			"message": message,
			"variant": variant,
			"mode": mode
		});
	},
})