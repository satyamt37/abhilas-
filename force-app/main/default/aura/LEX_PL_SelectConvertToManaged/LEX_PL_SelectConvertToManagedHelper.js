/**
 * @author  dbacher, salesforce.com
 * @date    9/10/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date     Developer       Description
 * -----------------------------------------------------------------------------
 * 9/10/18  dbacher
 * 5/24/19	fusteeb			ALM2519
 * 8/14/19  fusteeb         ALM2563
 */
({   
	refresh: function(component){
		$A.get('e.force:refreshView').fire();
		component.find('forceRecord').reloadRecord(true);
	},

	postToast: function (component, message, variant, mode){
		component.find('notifLib').showToast({
			"message": message,
			"variant": variant,
			"mode": mode
		});
	},

	showSpinner: function(component, spinner) {
		component.set(spinner,true);
	},

	hideSpinner: function(component, spinner) {
		component.set(spinner,false);
	},
})