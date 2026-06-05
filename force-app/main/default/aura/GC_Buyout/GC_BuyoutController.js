/**
 * @author  dbacher, salesforce.com
 * @date    8/23/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 8/23/18     dbacher
 */
({
    init : function(component, event, helper) {
        var device = $A.get("$Browser.formFactor");
		if (device == "PHONE") component.set("v.isMobile", true);
		else component.set("v.isMobile", false);

        var contractId = _GCUtility.getURLParamValue('contractId');
        var recordId = component.get("v.recordId");
        if(contractId){
            component.set("v.contractId", contractId);
            component.set("v.recordId", contractId);
        }
        else{
            component.set("v.contractId", recordId);
        }
        
        helper.loadContract(component, event, helper);
        helper.getCountrySettings(component, event, helper);
        var allValid = (component.find('requiredInput') || []).reduce(function (validSoFar, inputCmp) {
            var fieldName = inputCmp.get('v.name');
            
            if ( !inputCmp.get('v.name').includes("Phone") && !inputCmp.get('v.name').includes("DOB_Requied__c")){
                if (inputCmp.get('v.value') == null || inputCmp.get('v.value') == '' || inputCmp.get('v.value') == 'undefined' || inputCmp.get('v.value') === undefined){
                    inputCmp.set('v.variant', "label-hidden");
                }else{
                    inputCmp.set('v.variant', "");
                }
            }
        });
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
                                                templateName: 'MCF_Payoff_Dealer', 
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
                                                templateName: 'MCF_Payoff', 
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
    
    submitRequest : function(component, event, helper) {
        var allValid = (component.find('requiredInput') || []).reduce(function (validSoFar, inputCmp) {
            inputCmp.showHelpMessageIfInvalid();
            return validSoFar && inputCmp.get('v.validity').valid;
        }, true);
        
        if (allValid) {
            var action = component.get("c.sendRequest");
            //sendRequest(String throughDateString, String payoffReason, Contract_c__c contDetails)
            action.setParams({
                throughDateString: component.get("v.throughDate"),
                payoffReason: component.get("v.payoffReason"),
                contDetails: component.get("v.contractSimpleRecord"),
                isMobile: component.get("v.isMobile")
            });
            //rmeda ALM 2592 setting serveraction to hide spinner symbol after the page is loaded completely.
            component.set("v.serverAction",true);
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var result = response.getReturnValue();
                    if (result.isSuccess) {
                        component.set("v.dataWrapper", result);
                    } else {
                        if (result.message) {
                            // US 61766
                            // For UK, Ireland and Netherlands, check if the error coming back from EBS matches 
                            // a substring of the labels below and, if so, display the label since EBS only returns English   
                            if (component.get('v.isNEURCountry')) {
                                var action2 = component.get("c.getErrorText");
                                action2.setParams({
                                    ebsError: result.message,
                                });
                                component.set("v.serverAction",true);
                                action2.setCallback(this, function(response2) {
                                    var state2 = response2.getState();
                                    if (state2 === "SUCCESS") {
                                        helper.postErrorToast(component, response2.getReturnValue());
                                    }
                                    else {                            
                                        helper.redirectToExceptionPage($A.get("$Label.c.GP_Buyout_Not_Available"), $A.get("$Label.c.GP_Buyout_Not_Available"));
                                    }
                                    component.set("v.serverAction",false);    
                                });
                                $A.enqueueAction(action2);
                            } else {
                                // Post Error Toast for other countries not just UK, Ireland or Netherlands
                                //helper.postErrorToast(component, result.message.replace('EBS :', ''));
                                helper.redirectToExceptionPage($A.get("$Label.c.GP_Buyout_Not_Available"), $A.get("$Label.c.GP_Buyout_Not_Available"));
                            }
                        }
                    }
                }
                else if (state === "ERROR") {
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
                    
                    if (errorMessage) {
                        helper.postErrorToast(component, errorMessage);
                    }
                }
                    else{
                        helper.redirectToExceptionPage(null, "Payoff or Disposed Contract");
                    }
                //rmeda ALM 2592 setting serveraction to hide spinner symbol after the page is loaded completely.
                component.set("v.serverAction",false);
            });
            $A.enqueueAction(action);
        }
    },
    
    showSpinner: function(component, event, helper) {
        component.set("v.isSpinner",true);
    },
    
    hideSpinner: function(component, event, helper) {
        component.set("v.isSpinner",false);
    },
    /* 3547 starts date label */
    onChange: function(component, event, helper) {
        var target = event.getSource();
        var inputVal = target.get("v.value"); 
        
        if(inputVal){
            if(! ($A.util.hasClass(target,'value-added'))){
                $A.util.addClass(target,'value-added');
            }
            
            if($A.util.hasClass(target,'null-value')){
                $A.util.removeClass(target,'null-value');
            }
            
        }else{
            if(! ($A.util.hasClass(target,'null-value'))){
                $A.util.addClass(target,'null-value');
            }
            if($A.util.hasClass(target,'value-added')){
                $A.util.removeClass(target,'value-added');
            }            
        }
    },
    
    onPickListChange:function(component, event, helper) {

        helper.itemsChangeHelper (component, event);
        //helper.validateAllFieldsHelper(component, event, helper);
    },
    
    onfocus:function(component, event, helper) {
        var elements = document.getElementsByName('select1');
        var element= elements[0];
        for(var i=0;i<element.length; i++){
            if(element.options[i].value == ""){
                element.remove(i);
            }
        }
        
        var target = event.getSource();
        if(! ($A.util.hasClass(target,'value-added'))){
            $A.util.addClass(target,'value-added');
        }
    },
    mobilePrintVersion: function(component, event, helper) {
        // Retrieve the PDF URL from the dataWrapper attribute
        var pdfUrl = component.get("v.dataWrapper.pdfurl");
        console.log('mobilePrintVersion called', pdfUrl);
        // Check if the URL exists
        if (pdfUrl) {
            // Open the PDF URL
            //window.open(pdfUrl, "_self");
            var dataUrl = pdfUrl; 
            dataUrl = "data:application/pdf;base64," + dataUrl; 
            dataUrl =  dataUrl;
            console.log('dataUrl --> ', dataUrl);
            const a = document.createElement('a');
            a.href = dataUrl;
            a.target = '_blank';
            a.rel = 'noopener noreferrer';
            document.body.appendChild(a);
            a.click();
            document.body.removeChild(a);

        } else {
            // Show an error toast if the URL is not available
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                title: "Error",
                message: "PDF URL is not available.",
                type: "error"
            });
            toastEvent.fire();
        }
    },
    mobilePrintVersionLanguageB: function(component, event, helper) {
        // Retrieve the PDF URL from the dataWrapper attribute
        var pdfUrl = component.get("v.dataWrapper.pdfurl1");
        // Check if the URL exists
        if (pdfUrl) {
           // window.open(pdfUrl, "_self");
            var dataUrl = pdfUrl; 
            dataUrl = "data:application/pdf;base64," + dataUrl; 
            dataUrl =  dataUrl;
            console.log('dataUrl --> ', dataUrl);
            const a = document.createElement('a');
            a.href = dataUrl;
            a.target = '_blank';
            a.rel = 'noopener noreferrer';
            document.body.appendChild(a);
            a.click();
            document.body.removeChild(a);
            
        } else {
            // Show an error toast if the URL is not available
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                title: "Error",
                message: "PDF URL is not available.",
                type: "error"
            });
            toastEvent.fire();
        }
    }
})