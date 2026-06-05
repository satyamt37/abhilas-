/*
 * $Label.c.Description
 * $Label.c.Due_Date
 * $Label.c.Amount_Due
 */

({
    init: function(component, event, helper) {
        var contractId = _GCUtility.getURLParamValue('contractId');
        if (contractId != null) {
            component.set("v.recordId",contractId);
        }
       	helper.loadScheduledPayments(component, event, helper);
        helper.getCountrySettings(component, event, helper);
        var curCode = component.get('v.currencyCode');

        component.set("v.openItemsColumns", [
            {label: $A.get("$Label.c.CP_WU_Payment_Date"), fieldName: 'scheduleDate', type: 'date', sortable: true, typeAttributes: { timeZone: "GMT"}},
            {label: $A.get("$Label.c.CP_WU_Date_Entered"), fieldName: 'entreyDate', type: 'date', sortable: true, typeAttributes: { timeZone: "GMT"}},
            {label: $A.get("$Label.c.CP_WU_Payment_Amount"), fieldName: 'PaymentAmount', type: 'currency', sortable: true, typeAttributes: { currencyCode: curCode, currencyDisplayAs: 'code'}},
            {label: $A.get("$Label.c.Conf_num"), fieldName: 'paymentId', type: 'text', sortable: true},
            {type: 'action', typeAttributes: { rowActions: [{ label: $A.get("$Label.c.CP_WU_Delete"), name: 'delete' }] } }
        ]);

        var action = component.get('c.getAccountInfo');
        action.setParams({
            'contractId': component.get('v.recordId')
        });
        action.setCallback(this, function(actionResult) {
            var result = actionResult.getReturnValue();
            if (result.isDealer){
                document.dispatchEvent(new CustomEvent
                                    ("fireDealerDetails", 
                                        { "detail" : 
                                            { event: "dealerDetails", 
                                                templateName: 'MCF_MakeAPayment_Dealer', 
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
                                                templateName: 'MCF_MakeAPayment', 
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
    //afterScriptsLoaded: function(component, event, helper) {
    //},
    
   
    handleRowAction: function (component, event, helper) {
        var tableIdentifier =  event.getParam('tableIdentifier');
        var action = event.getParam('action');
        var row = event.getParam('row');

        if (tableIdentifier == 'openItemsTable') {
            switch (action.name) {
                case 'delete':
                    helper.deletePayment(component, event, helper, row)
                    break;
            }
        }
    },

    showAdditionalOptions: function(component, event, helper) {
        var showAdditionalPaymentOptions = component.get('v.showAdditionalPaymentOptions')
        component.set('v.showAdditionalPaymentOptions', !showAdditionalPaymentOptions);
    },

    openUrl: function (component, event, helper) {
        var baseUrl = event.currentTarget.dataset.url;
        var contractIdParam = "contractId=" + component.get("v.contract").Id;
        var url = "/" + baseUrl + "?" + contractIdParam;
        
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url" : url
        });
        urlEvent.fire();
    },
})