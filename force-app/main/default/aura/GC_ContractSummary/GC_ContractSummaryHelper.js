({
    loadEquipment : function(component, event, helper) {
		var contractId = component.get("v.recordId");
		var action = component.get("c.getEquipmentList");    

        action.setParams({
            contractId: contractId
		});

        component.set('v.IsLoading', true);
        action.setCallback(this, function(actionResult) {
            component.set('v.IsLoading', false);
            var results = actionResult.getReturnValue();
            var serialString = '';
            var modelString = '';
            var accountName = '';
            var customerId = '';
            component.set('v.tableData', results ? results : []);
            
            if (results.length > 0){
                accountName = results[0].Account__r.Name;
                customerId = results[0].Account__r.RR_CCID__c;
            }
            results.forEach(item => {
                serialString = serialString + item.SerialNumber__c + ',';
                modelString = modelString + item.Model__c + ',';
            });
            document.dispatchEvent(new CustomEvent
                                    ("fireAccountDetails", 
                                        { "detail" : 
                                            { event: "accountDetails", 
                                                templateName: 'MCF_ContractSummary', 
                                                customerID: customerId, 
                                                companyName: accountName,
                                                relatedModel: modelString,
                                                serialNumber: serialString
                                            },
                                            bubbles: true, 
                                            composed: true
                                        } 
                                    )
                                );
        });
        $A.enqueueAction(action);
	}
})