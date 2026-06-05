({
	getAttachments : function(component) {
		var action = component.get("c.getAttachments");
        var locale = component.find('select').get('v.value');
        action.setParams({locale: locale});
        action.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            component.set("v.attachments", results);
        });
        $A.enqueueAction(action);
	},
    getCatCardAttachments : function(component) {
		var action = component.get("c.getCatCardAttachments");
        var locale = component.find('select').get('v.value');
        var hasAtt;
        action.setParams({locale: locale});
        action.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            component.set("v.catCardAttachments", results);
            if(results.length > 0){
                component.set("v.hasCatCardAtt", true);
            } else {
                component.set("v.hasCatCardAtt", false);
            }
        });
        $A.enqueueAction(action);
	},
    getDocOptions : function(component) {
        var action = component.get("c.getDocOptions");
        action.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            component.set("v.docOptions", results);
        });
        $A.enqueueAction(action);
    },
    getLocale : function(component) {
        var action = component.get("c.getLocale");
        action.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            component.set("v.locale", results);
        });
        $A.enqueueAction(action);
    },
    getGtmInfo : function (component){
        var action = component.get('c.getAccountInfo');
        action.setCallback(this, function(actionResult) {
            var result = actionResult.getReturnValue();
            if (result.isDealer){
                document.dispatchEvent(new CustomEvent
                                    ("fireDealerDetails", 
                                        { "detail" : 
                                            { event: "dealerDetails", 
                                                templateName: 'MCF_Forms_Dealer', 
                                                dealerCustomerId: result.dealerInfo.dealerCustomerId, 
                                                dealerCode: result.dealerInfo.dealerCode,
                                                dealerName: result.dealerInfo.dealerName
                                            },
                                            bubbles: true, 
                                            composed: true
                                        } 
                                    )
                                );
            }else{
                document.dispatchEvent(new CustomEvent
                                    ("fireAccountDetails", 
                                        { "detail" : 
                                            { event: "accountDetails", 
                                                templateName: 'MCF_Forms', 
                                                customerID: result.customerID, 
                                                companyName: result.companyName
                                            },
                                            bubbles: true, 
                                            composed: true
                                        } 
                                    )
                                );
            }
            
        });
        $A.enqueueAction(action);
    }
})