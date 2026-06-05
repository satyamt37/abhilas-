({
    init: function(component, event, helper) {
        var bankAccountColumns = [
            {label: $A.get("$Label.c.CP_WU_Name_on_Bank_Account"), fieldName: 'nickName', type: 'text', sortable: true},
            {label: $A.get("$Label.c.CP_WU_Routing_Numb"), fieldName: 'routingNumber', type: 'text', sortable: false},
            {label: $A.get("$Label.c.CP_WU_Account_Num"), fieldName: 'accountNumber', type: 'text', sortable: false},
            {type: 'action', typeAttributes: { rowActions: [{ label: $A.get("$Label.c.CP_WU_Delete"), name: 'delete' } ] } },
        ];
        component.set('v.bankAccountColumns', bankAccountColumns);

        var contractId = _GCUtility.getURLParamValue('contractId');
        if (contractId != null) {
            component.set("v.recordId", contractId);
        }

        var action = component.get("c.getWalletInfo");
        action.setParams({
            contractId: component.get("v.recordId")
        });

        component.set("v.serverAction",true);
        action.setCallback(this, function(response) {
            component.set("v.serverAction",false);
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                component.set('v.walletRecords',result);
            } else if (state === "ERROR") {
                var errors = response.getError();
                var errorMessage = '';
                if (errors) {
                    for(var i = 0; i < errors.length; i++){
                        if (errors[i] && errors[i].message) {
                            errorMessage += errors[i].message;
                        }
                    }
                }
                else {
                    console.log("Unknown error");
                }

                helper.redirectToExceptionPage(component, errorMessage, "Payoff or Disposed Contract");
            }
            else{
                helper.redirectToExceptionPage(component, null, "Payoff or Disposed Contract");
            }
        });
        $A.enqueueAction(action);

    },

    handleRowAction: function (component, event, helper) {
        var tableIdentifier =  event.getParam('tableIdentifier');
        var action = event.getParam('action');
        var row = event.getParam('row');

        if (tableIdentifier == 'bankAccounts') {
            switch (action.name) {
                case 'delete':
                    helper.openConfirmDeletePayment(component, event, helper, row)
                    break;
                case 'edit':
                    break;
            }
        }
    },


    closeConfirmDeletePayment : function(component, event, helper) {
        component.set("v.openConfirmationDialog", false);
    },

    deletePayment: function(component, event, helper) {
        var contractId = _GCUtility.getURLParamValue('contractId');
        if (contractId != null) {
            component.set("v.recordId", contractId);
        }
        var walletId = component.get('v.actionObject').walletId;
        var action = component.get("c.deleteWallet");
        action.setParams({
            contractId: component.get("v.recordId"),
            walletIdString: walletId
        });

        component.set("v.serverAction",true);
        action.setCallback(this, function(response) {
            component.set("v.serverAction",false);
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                if (result.isSuccess) {
                    var walletRecords = component.get('v.walletRecords');
                    walletRecords = walletRecords.filter(function(item) {  return item.walletId != walletId} );
                    component.set('v.walletRecords', walletRecords);
                }

                var variant = result.isSuccess ? 'success' : 'error';
                component.set('v.openConfirmationDialog',false);
                helper.postToast(component,variant, result.message, 'dismissable');
            } else if (state === "ERROR") {
                component.set('v.openConfirmationDialog',false);
                var errors = response.getError();
                var errorMessage = '';
                if (errors) {
                    for(var i = 0; i < errors.length; i++){
                        if (errors[i] && errors[i].message) {
                            errorMessage += errors[i].message;
                        }
                    }
                    helper.postToast(component, 'error', errorMessage, 'sticky');
                }
                else {
                    console.log("Unknown error");
                }

                helper.redirectToExceptionPage(component, errorMessage, "Payoff or Disposed Contract");
            }
            else{
                helper.redirectToExceptionPage(component, null, "Payoff or Disposed Contract");
            }
        });
        $A.enqueueAction(action);
    },

    openUrl: function (component, event, helper) {
        var baseUrl = event.currentTarget.dataset.url;
        var contractIdParam = "contractId=" + component.get("v.recordId");
        var url = "/" + baseUrl + "?" + contractIdParam;

        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url" : url
        });
        urlEvent.fire();
    },
	
   // Added by DP for MCF story #4531     
   navigateUrl: function (component, event, helper) {
        
        var url = "/gc-add-bank-account?contractId=" + component.get("v.recordId");
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url" : url
        });
        urlEvent.fire();      
    },
        
    openContractSummary: function (component, event, helper) {
        var url = "/contract-c/" + component.get("v.recordId");

        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url" : url
        });
        urlEvent.fire();
    },
})