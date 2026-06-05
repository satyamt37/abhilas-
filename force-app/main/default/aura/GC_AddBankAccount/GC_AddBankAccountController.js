({
    init: function(component, event, helper) {
        var contractId = _GCUtility.getURLParamValue('contractId');
        if (contractId != null) {
            component.set("v.recordId", contractId);
        }

        var urlLocale = _GCUtility.getURLParamValue('language');
        var browserLanguage = _GCUtility.getBrowserLanguageLocale();
        var cookieLocale = _GCUtility.getCookie('localeCookie');
        var currentLocale = _GCUtility.getLocale(urlLocale, browserLanguage, cookieLocale);

        component.set('v.userLocale', currentLocale);
    },

    addBankInfo : function(component, helper) {
        var childCmp = component.find("checkingDetails");
        
        // Ensure encryption happens before validation
        childCmp.ensureEncryption(function() {
            var allValid = childCmp.checkValidity(); 
            if(allValid) {
                var action = component.get("c.updateWallet");
                action.setParams({
                    contractId: component.get("v.recordId"),
                    debitAccount: component.get("v.payorAccountNumberEncrypted"),
                    debitAccountConfirm: component.get("v.payorConfirmAccountNumberEncrypted"),
                    debitRouting: component.get("v.payorTransitRoutingNumber"),
                    accountNickName: component.get("v.payorName"),
                    // accountNumber: component.get("v.payorAccountNumber"),
                });

                component.set("v.serverAction", true);
                action.setCallback(this, function (response) {
                    component.set("v.serverAction", false);
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        var result = response.getReturnValue();
                        if (result.isSuccess) {
                            // Show toast directly
                            component.find('notifLib').showToast({
                                "message": $A.get("$Label.c.CP_WU_Bank_Acc_Saved"),
                                "variant": "success"
                            });
                            // Redirect directly
                            var contractIdParam = "contractId=" + component.get("v.recordId");
                            var url = "/gc-manage-bank-accounts?" + contractIdParam;
                            var urlEvent = $A.get("e.force:navigateToURL");
                            urlEvent.setParams({"url" : url});
                            urlEvent.fire();
                        } else {
                            if (result.message) {
                                component.find('notifLib').showToast({
                                    "message": result.message,
                                    "variant": "error",
                                    "mode": "sticky"
                                });
                            }
                        }
                    } else if (state === "ERROR") {
                        var errors = response.getError();
                        var errorMessage = '';
                        if (errors) {
                            for (var i = 0; i < errors.length; i++) {
                                if (errors[i] && errors[i].message) {
                                    errorMessage += errors[i].message;
                                }
                            }
                        }
                        // Redirect to exception page directly
                        var exUrl = "/gc-exception?caseQueue=Payoff or Disposed Contract&errorMessage=" + encodeURIComponent(errorMessage);
                        var exUrlEvent = $A.get("e.force:navigateToURL");
                        exUrlEvent.setParams({"url" : exUrl});
                        exUrlEvent.fire();
                    } else {
                        // Redirect to exception page directly
                        var exUrl = "/gc-exception?caseQueue=Payoff or Disposed Contract";
                        var exUrlEvent = $A.get("e.force:navigateToURL");
                        exUrlEvent.setParams({"url" : exUrl});
                        exUrlEvent.fire();
                    }
                });
                $A.enqueueAction(action);
            }
        });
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
    
     cancelRequest: function (component, event, helper) {
        
        var url = "/gc-manage-bank-accounts?contractId=" + component.get("v.recordId");
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url" : url
        });
        urlEvent.fire();      
    },
    handleEncryptReady: function (component, event, helper) {
        var isSuccess = event.getParam("success");
        console.log("i am here",  isSuccess);
        if (isSuccess){
            component.set("v.disableSubmit", false);
        }else{
            component.set("v.disableSubmit", true);
        }
    }

})