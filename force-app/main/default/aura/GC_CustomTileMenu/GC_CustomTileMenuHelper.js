({
	// $Label.c.GC_TileTitle_AccountSummary
	// $Label.c.GC_TileTitle_InvoiceDeliveryOpt
	// $Label.c.GC_TileTitle_LinkContract
	// $Label.c.GC_TileTitle_MngDirectPay
	// $Label.c.GC_TileTitle_CreditApp
	// $Label.c.GC_TileTitle_Preference_Center_customer
    // $Label.c.GC_TileTitle_Preference_Center_Dealer
    // $Label.c.GC_CA_POCSummary
	// $Label.c.MQA_CreateQuote
	// $Label.c.MQA_ExistingAccounts
	// $Label.c.MQA_ExistingQuotes
	// $Label.c.MQA_QuoteApp
	// $Label.c.MQA_Templates
	// $Label.c.CVA_Home
	// $Label.c.CVA_Create
	// $Label.c.CVA_Existing
	// $Label.c.CVA_Recent
	
	// $Label.c.CPC_Cat_Prepaid_Credit
	// $Label.c.CPC_Process_Sale
	// $Label.c.CPC_Transaction_Report
	// $Label.c.CPC_View_Programs
	// $Label.c.CPC_View_Order_History
	// $Label.c.CPC_Submit_New_Order
	// $Label.c.GC_CVA_Customer_Value_Agreements
	// $Label.c.GC_CVA_Manage_Contracts_Tile
	// $Label.c.GC_CVA_Open_Service_Intervals_Tile
	// $Label.c.GC_CVA_Quote_Tile
	// $Label.c.GC_CVA_Existing_Quote_Tile	
	// $Label.c.GC_CVA_Create_Quote_Tile
	// $Label.c.GC_CVA_Reports	
	// $Label.c.GC_PhysicalDamageInsurance
	// $Label.c.CPC_Point_Of_Sale
	// $Label.c.Reports

	getMenuItemsHelper: function (component) {
		var urlLocale = _GCUtility.getURLParamValue('language');
		var cookieLocale = _GCUtility.getCookie('localeCookie');
		var currentLocale = _GCUtility.getLocale(urlLocale, null, cookieLocale);
		
		var action = component.get("c.getMenuItems");
        action.setParams({
			locale: currentLocale,
			pageName: component.get("v.pageName")
        });
		action.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var data = response.getReturnValue();
               var menu = (data || []).map(function (section) {                 
					component.set("v.tempLabelAttr", $A.get('$Label.c.' + section.Label));
					var displayLabel = component.get("v.tempLabelAttr");
					section.displayLabel = displayLabel || section.displayLabel || section.Label;
					return section;
				});
				component.set('v.tileItems', menu);
			}
			else if (state === "INCOMPLETE") {
			}
			else if (state === "ERROR") {
				var errors = response.getError();
				if (errors) {
					if (errors[0] && errors[0].message) {
						
					}
				}
				else {
				}
			}
		});
		$A.enqueueAction(action);
	},
})