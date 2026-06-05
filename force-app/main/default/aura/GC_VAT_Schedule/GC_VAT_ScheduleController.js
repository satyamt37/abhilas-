({
    init : function(component, event, helper) {
        var device = $A.get("$Browser.formFactor");
		if (device == "PHONE") component.set("v.isMobile", true);
		else component.set("v.isMobile", false);
       
        var contractId = _GCUtility.getURLParamValue('contractId');
        console.log('**contractId*'+contractId);
        component.set
        if(contractId){
            component.set("v.contractId", contractId);
        }
        helper.loadContract(component, event, helper);
        console.log('**load contract 2nd**');
        var action = component.get('c.getAccountInfo');
        action.setParams({
            'contractId': component.get('v.contractId')
        });
        action.setCallback(this, function(actionResult) {
            var result = actionResult.getReturnValue();
            if (result.isDealer){
                document.dispatchEvent(new CustomEvent
                                    ("fireDealerDetails", 
                                        { "detail" : 
                                            { event: "dealerDetails", 
                                                templateName: 'MCF_VAT_Dealer', 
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
                                                templateName: 'MCF_VAT', 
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
        
    },
    submitRequest: function(component, event, helper){
        helper.createVATSchedule(component, event, helper);
    }
})