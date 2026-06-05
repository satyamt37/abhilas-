/**
 * @author  dbacher, salesforce.com
 * @date    1/2/19
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 1/2/19     dbacher
 */
({
	postToast: function (component, variant, message){
		if (!variant) variant = "error";
		var notlib = component.find('notifLib');
		component.find('notifLib').showToast({
			"message": message,
			"variant": variant,
			"mode": "sticky"
		});
	},

	checkValidity: function(component){
		var allValid = (component.find('requiredInput') || []).reduce(function (validSoFar, inputCmp) {
			inputCmp.showHelpMessageIfInvalid();
			return validSoFar && inputCmp.get('v.validity').valid;
		}, true);

		var wallets = component.get("v.walletOptions");
		if(wallets == null || wallets.length <= 0){
			allValid = false;
			this.postToast(component, "error", $A.get("$Label.c.CP_WU_Bank_account_information_required"));
		}

		return allValid;
	},

	redirectToExceptionPage: function(component, errMsg, purpose) {
		var errMsgParam = "errMsg="+encodeURI(errMsg);
		var purposeParam = "purpose="+encodeURI(purpose);

		var customerServiceMessage = $A.get("$Label.c.GP_Contract_Number") + ": " + component.get("v.contract").Name + "\r\n"
			+ $A.get("$Label.c.GP_Payoffgoodthroughdate") + ": " + new Date(component.get("v.throughDate")).toLocaleDateString() + "\r\n"
			+ $A.get("$Label.c.GP_Payoffreason") + ": " + component.get("v.payoffReason");

		var url = "/error?" + errMsgParam + "&" + purposeParam + "&csMsg=" + encodeURI(customerServiceMessage);

		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({
			"url" : url
		});
		urlEvent.fire();
	},

	redirectToMakeAPaymentPage: function(component) {
		var contractIdParam = "contractId=" + component.get("v.contract").Id;
		var url = "/gc-makeapayment?" + contractIdParam;

		var urlEvent = $A.get("e.force:navigateToURL");
		urlEvent.setParams({
			"url" : url
		});
		urlEvent.fire();
	},

	checkRowItems: function(component, event, helper) {
		var dataTable = component.find('invoiceDetails');
		var dateOffset = new Date().getTimezoneOffset() * 60 * 1000;
		var currentDate = new Date( Date().valueOf()  + dateOffset);
        var targetDate = currentDate.setDate(currentDate.getDate() + 2);

		dataTable.selectRowItems(function(item){
            // princmr - ALM.US.55204 - updating to dueDate instead of chargeDueDate (old IL reference)
			var dueDate = new Date(new Date(item.dueDate).valueOf() + dateOffset);
			var dueMonth = dueDate.getMonth();
			var dueYear = dueDate.getFullYear();
			return dueDate < targetDate;
		});
	},

	setTotalAmount: function(component, event, helper) {
		var currencyCode = component.get('v.currencyCode');
		var selectedAmount = component.get('v.selectedAmount');
		var prAmount = component.get('v.prAmount');
		var additionalAmount = component.find("additionalAmount").get("v.value");
		additionalAmount = parseFloat(additionalAmount) > 0 ? parseFloat(additionalAmount) : 0.0;

		var totalAmount =  selectedAmount + additionalAmount + prAmount;
        var amountToPay = component.get('v.amountToPay');
        component.set('v.amountToPay',parseFloat(totalAmount.toFixed(2)));
        component.set('v.totalAmountToPay',parseFloat(totalAmount.toFixed(2)));
	},
})