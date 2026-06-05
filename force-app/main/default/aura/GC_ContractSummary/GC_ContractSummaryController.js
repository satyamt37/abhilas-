({
    /*
     * https://developer.salesforce.com/docs/atlas.en-us.lightning.meta/lightning/labels_dynamic.htm
     * hints to ensure labels are preloaded
     * $Label.c.GP_Serial_Number
     * $Label.c.GP_Model
     * $Label.c.Description
     */

    // Set the columns and call helper to fetch the data
    init: function(component, event, helper) {
        component.set('v.Columns', [
            {label:$A.get("$Label.c.GP_Serial_Number"), fieldName:'SerialNumber__c', type:'text', sortable: true, cellAttributes: { alignment: 'left' }},
            {label:$A.get("$Label.c.GP_Model"), fieldName:'Model__c', type:'text', sortable: true, cellAttributes: { alignment: 'left' }},
            {label:$A.get("$Label.c.Description"), fieldName:'Description__c', type:'text', sortable: false, cellAttributes: { alignment: 'left' }}
        ]);
        helper.loadEquipment(component, event, helper);
        var action = component.get('c.getUserInfo');
        action.setCallback(this, function(actionResult) {
            var result = actionResult.getReturnValue();
            if (result.isDealer){
                document.dispatchEvent(new CustomEvent
                                    ("fireDealerDetails", 
                                        { "detail" : 
                                            { event: "dealerDetails", 
                                                templateName: 'MCF_ContractSummary_Dealer', 
                                                dealerCustomerId: result.dealerCustomerId, 
                                                dealerCode: result.dealerCode,
                                                dealerName: result.dealerName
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