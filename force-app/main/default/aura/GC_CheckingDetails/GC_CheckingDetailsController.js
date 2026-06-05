({
    encryptAccountNumber : function(component, event, helper) {
        var accountNumber = component.get('v.payorAccountNumber');
        if(accountNumber == null || accountNumber == ''){
            component.set('v.payorAccountNumberEncrypted', null);
        }
        else{
            var encrypt = component.get('c.encrypt');
            encrypt.setParams({
                payorAccountNumber : accountNumber
            });

            encrypt.setCallback(this, function(response) {
                var state = response.getState();
                if(state === "SUCCESS") {
                    var results = response.getReturnValue();
                    component.set('v.payorAccountNumber', results.maskedAccountNumber);
                    component.set('v.payorAccountNumberEncrypted', results.encryptedAccountNumber);
                    helper.checkValidity(component, event, helper);
                }
                else{
                    helper.showError($A.get("$Label.c.GP_Unable_to_process"));
                }
            })
            $A.enqueueAction(encrypt);
        }
    },
    encryptConfirmAccountNumber : function(component, event, helper) {
        var accountNumber = component.get('v.payorConfirmAccountNumber');
        if(accountNumber == null || accountNumber == ''){
            component.set('v.payorConfirmAccountNumberEncrypted', null);
        }
        else{
            var encrypt = component.get('c.encrypt');
            encrypt.setParams({
                payorAccountNumber : accountNumber
            });

            encrypt.setCallback(this, function(response) {
                var state = response.getState();
                if(state === "SUCCESS") {
                    var results = response.getReturnValue();
                    component.set('v.payorConfirmAccountNumber', results.maskedAccountNumber);
                    component.set('v.payorConfirmAccountNumberEncrypted', results.encryptedAccountNumber);
                    helper.checkValidity(component, event, helper);
                }
                else{
                    helper.showError($A.get("$Label.c.GP_Unable_to_process"));
                }
            })
            $A.enqueueAction(encrypt);
        }
    },
    resetForm : function(component, event, helper) {
        component.set('v.payorAccountNumber', null);
        component.set('v.payorConfirmAccountNumber', null);
        component.set('v.payorAccountNumberEncrypted', null);
        component.set('v.payorConfirmAccountNumberEncrypted', null);
        component.set('v.payorBankName', null);
        component.set('v.payorTransitRoutingNumber', null);
        component.set('v.payorName', null);
    },
    
    //Restrict to Paste in ConfirmAccountNumber ALM 2609 //Chetts1
    handlePaste: function(component, event, helper) {
        event.preventDefault(); 
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "message": $A.get("$Label.c.GP_Copy_and_paste"),
            "type":"Error"
        });
        toastEvent.fire();
    },
    //Reset Values in ConfirmAccountNumber ALM 2609 //Chetts1    
    ResetAcctNumber: function(component, event, helper){   
         component.set('v.payorAccountNumber', null);
         var EncryptEvent = component.getEvent('encryptReady');
         EncryptEvent.setParams({'success' : false });
         EncryptEvent.fire();
         // MCF UI: princmr - set label to hide on click
         component.set('v.labelVariantAcctNum', 'label-hidden');
         
    },
    //Reset Values in Account Number ALM 2609 //Chetts1    
    ResetConfirmAcctNumber: function(component, event, helper){
        component.set('v.payorConfirmAccountNumber', null);
        var EncryptEvent = component.getEvent('encryptReady');
            EncryptEvent.setParams({'success' : false });
            EncryptEvent.fire();
        // MCF UI: princmr - set label to hide on click
        component.set('v.labelVariantAcctNumConfirm', 'label-hidden');
    }, 
    
    TabPress: function(component, event, helper) {        
        if (event.keyCode === 9) {
            component.set('v.payorAccountNumber', null);
        } 
    },
    TabPressConfirm: function(component, event, helper) {        
        if (event.keyCode === 9) {
            component.set('v.payorConfirmAccountNumber', null);
        } 
    },
    
    ensureEncryption: function(component, event, helper) {
        var params = event.getParam('arguments');
        var callback = params.callback;
        
        var accountNumber = component.get('v.payorAccountNumber');
        var confirmAccountNumber = component.get('v.payorConfirmAccountNumber');
        var accountNumberEncrypted = component.get('v.payorAccountNumberEncrypted');
        var confirmAccountNumberEncrypted = component.get('v.payorConfirmAccountNumberEncrypted');
        
        var needsEncryption = false;
        var encryptionsPending = 0;
        
        // Check if account number needs encryption
        if (accountNumber && !accountNumberEncrypted) {
            needsEncryption = true;
            encryptionsPending++;
        }
        
        // Check if confirm account number needs encryption
        if (confirmAccountNumber && !confirmAccountNumberEncrypted) {
            needsEncryption = true;
            encryptionsPending++;
        }
        
        if (!needsEncryption) {
            // Already encrypted, call callback immediately
            if (callback) {
                callback();
            }
            return;
        }
        
        // Set up completion tracking
        var encryptionsComplete = 0;
        var checkComplete = function() {
            encryptionsComplete++;
            if (encryptionsComplete >= encryptionsPending && callback) {
                callback();
            }
        };
        
        // Encrypt account number if needed
        if (accountNumber && !accountNumberEncrypted) {
            var encrypt1 = component.get('c.encrypt');
            encrypt1.setParams({
                payorAccountNumber : accountNumber
            });
            encrypt1.setCallback(this, function(response) {
                var state = response.getState();
                if(state === "SUCCESS") {
                    var results = response.getReturnValue();
                    component.set('v.payorAccountNumber', results.maskedAccountNumber);
                    component.set('v.payorAccountNumberEncrypted', results.encryptedAccountNumber);
                    checkComplete();
                } else {
                    helper.showError($A.get("$Label.c.GP_Unable_to_process"));
                    checkComplete();
                }
            });
            $A.enqueueAction(encrypt1);
        }
        
        // Encrypt confirm account number if needed
        if (confirmAccountNumber && !confirmAccountNumberEncrypted) {
            var encrypt2 = component.get('c.encrypt');
            encrypt2.setParams({
                payorAccountNumber : confirmAccountNumber
            });
            encrypt2.setCallback(this, function(response) {
                var state = response.getState();
                if(state === "SUCCESS") {
                    var results = response.getReturnValue();
                    component.set('v.payorConfirmAccountNumber', results.maskedAccountNumber);
                    component.set('v.payorConfirmAccountNumberEncrypted', results.encryptedAccountNumber);
                    checkComplete();
                } else {
                    helper.showError($A.get("$Label.c.GP_Unable_to_process"));
                    checkComplete();
                }
            });
            $A.enqueueAction(encrypt2);
        }
    },
    
    // end of Chetts1 Changes

    checkValidity: function (component, event, helper) {
        var allValid = (component.find('directdebitdata') || []).reduce(function (validSoFar, inputCmp) {
            inputCmp.showHelpMessageIfInvalid();
            return validSoFar && inputCmp.get('v.validity').valid;
        }, true);
        return allValid;
    },
    
    /* MCF UI: princmr - Check if input field has changed, if so then remove label */
    itemsChange: function (component, event, helper) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        var auraID = target.get("v.id");
        helper.checkValidity(component, event, helper);
        // princmr - labels are never shown for search fields so no need to run through logic to show/hide labels
        if (auraID != "enter-search") {
            if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
                target.set("v.variant", "label-hidden");
            }
            else {
                target.set("v.variant", "");
        	}
        }
        else {
             return;
        }

	}

})