/**
 * @author  dbacher, salesforce.com
 * @date    8/23/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 8/23/18     dbacher
 */
({
	loadContract : function(component, event, helper) {
		var contractId = component.get("v.recordId");
		var action = component.get("c.getContract");
		action.setParams({
			contractId: contractId
		});
		//rmeda ALM 2592 setting serveraction to show spinner symbol while the page is loading.        
		component.set("v.serverAction",true);
		action.setCallback(this, function(actionResult) {
			var results = actionResult.getReturnValue();
			component.set('v.contractSimpleRecord', results);
            //rmeda ALM 2592 setting serveraction to hide spinner symbol after the page is loaded completely.
            component.set("v.serverAction",false);
		});
		$A.enqueueAction(action);
	},

	postErrorToast: function (component, message){
		component.find('notifLib').showToast({
			"message": message,
			"variant": "error",
			"mode": "sticky"
		});
	},

	redirectToExceptionPage: function(component, errMsg, purpose) {
		var throughDate = component.get("v.throughDate");
		var dateComponents = throughDate.split("-");
		var convertedDate = new Date(dateComponents[0], (dateComponents[1] - 1), dateComponents[2], 0, 0, 0, 0);

		var errMsgParam = "errMsg="+encodeURI(errMsg);
		var purposeParam = "purpose="+encodeURI(purpose);
		var customerServiceMessage = $A.get("$Label.c.GP_Contract_Number") + ": " + component.get("v.contractSimpleRecord").Name + "\r\n"
			+ $A.get("$Label.c.GP_Payoffgoodthroughdate") + ": " + convertedDate.toLocaleDateString() + "\r\n"
			+ $A.get("$Label.c.GP_Payoffreason") + ": " + component.get("v.payoffReason");

		var url = "/error?" + errMsgParam + "&" + purposeParam + "&csMsg=" + encodeURI(customerServiceMessage);

		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({
			"url" : url
		});
		urlEvent.fire();
	},

	resetAttributes: function(component){
		component.set("v.dataWrapper", null);
		component.set("v.pdfUrlSpanish", null);
		component.set("v.pdfUrlEnglish", null);
	}
})