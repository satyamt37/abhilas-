({
    loadScheduledPayments: function(component, event, helper) {
        // var urlLocale = _GCUtility.getURLParamValue('language');
        var browserLanguage = _GCUtility.getBrowserLanguageLocale();
        var cookieLocale = _GCUtility.getCookie('localeCookie');

        var contractId = component.get("v.recordId");
        if (contractId != null) {

           // var action = component.get("c.getInitialData");
            var action = component.get("c.getInitialAllData");  // added by Amit Behere on July 30, 2021
            console.log('browserLanguage >>>'+browserLanguage);
            console.log('cookieLocale >>>'+cookieLocale);
            
            action.setParams({
                contractId: contractId,
                speedPay: true,
                browserLanguage: browserLanguage,
                localeCookie: cookieLocale
            });
                            

            component.set("v.serverAction",true);
            
            action.setCallback(this, function (response) {
                var state = response.getState();
                if (state === "SUCCESS") {

                    var returnResponseValue = response.getReturnValue();// added by Amit Behere on July 30, 2021
                    //var returnValue=response.getReturnValue();
                    var returnValue=returnResponseValue.openItemsDataObj; // added by Amit Behere on July 30, 2021
                    var payHistoryItems = returnValue.payHistoryItemsWrapper;
                    
                    var walletOptionsData=returnResponseValue.initPayObj.walletOptions;
                    component.set("v.walletOptions",walletOptionsData);
                    
                    if (payHistoryItems.isSuccess) {
                                                                                          

                        var openItemsResponse = returnValue.openItemResponse;                           
                        var decimalOpenItems = payHistoryItems.phItems;
                        var contract = payHistoryItems.contract;
                        console.log('contract.Product_Name__c'+contract.Product_Name__c);
						if(openItemsResponse != undefined){
                           var quickpaytotal = returnValue.openItemResponse[0].quickpayamount;
                        component.set('v.quickpaytotalamount', JSON.stringify(quickpaytotal));    
 
                        }                        
                        
                        component.set('v.contract',contract);                                                           
                        component.set('v.decimalOpenItemsList', decimalOpenItems);
                        component.set('v.openItems', openItemsResponse);
                        console.log('**contract***'+contract);

                       // var curCode = openItemsResponse.currencyCode;
                       //component.set('v.currencyCode',curCode);

                    }
                    else {
                        component.find('notifLib').showToast({
                            "message": payHistoryItems.message,
                            "variant": "error",
                            "mode": "dismissable"
                        });
                    }
                }
                else {
                    component.find('notifLib').showToast({
                        "message": response.getError()[0].message,
                        "variant": "error",
                        "mode": "dismissable"
                    });
                }
                component.set("v.serverAction",false);
            });
            $A.enqueueAction(action);
        }
    },

    deletePayment: function(component, event, helper, row) {
        var paymentId = row.paymentId;
        var contractId = component.get("v.recordId");
      // alert('contarctid@@@:'+contractId);
      // alert('paymentId@@@:'+paymentId);

        if (contractId != null) {
            component.set("v.serverAction",true);
		   // alert('In Method');
            var action = component.get("c.deletePayment");
            action.setParams({
                paymentId_del: paymentId,
                contractId: contractId
            });
             //alert(action);
            
            action.setCallback(this, function (response) {
                component.set("v.serverAction",false);
                var state = response.getState();
               // alert('state@@@:'+state);
                if (state === "SUCCESS") {
                    var returnValue = response.getReturnValue();
                    if (returnValue.isSuccess) {

                        var decimalOpenItems = component.get('v.decimalOpenItemsList')
                        decimalOpenItems = decimalOpenItems.filter(function(item) {  return item.paymentId != paymentId} );
                        component.set('v.decimalOpenItemsList', decimalOpenItems);

                        component.find('notifLib').showToast({
                            "message": returnValue.message,
                            "variant": "success",
                            "mode": "dismissable"
                        });
                    }
                    else {
                        component.find('notifLib').showToast({
                            "message": returnValue.message,
                            "variant": "error",
                            "mode": "dismissable"
                        });
                    }
                }
                else {
                    component.find('notifLib').showToast({
                        "message": response.getError()[0].message,
                        "variant": "error",
                        "mode": "dismissable"
                    });
                } 
            });
            
          
        }
         $A.enqueueAction(action);
    },
    
    
    //to get country setting of login user
    getCountrySettings : function(component, event, helper) {
        var action = component.get('c.getCountrySettings'); 
        let countrySettionObject = {};
        let enabledInstructions = [];
        action.setCallback(this, function(response){
            var state = response.getState(); // get the response state
            if(state == 'SUCCESS') {
                component.set('v.countrySettings', response.getReturnValue());
                countrySettionObject = response.getReturnValue();
                if(countrySettionObject && countrySettionObject.GC_Enabled_Wire_Instruction_s__c){
                    enabledInstructions = countrySettionObject.GC_Enabled_Wire_Instruction_s__c.split(';');
                }
                if(enabledInstructions.length){
                    for(let option of enabledInstructions){
                        if(option === 'Make a Payment'){
                            component.set('v.Show_MakeAPayment_Wire_Instructions',true);
                        }
                    }
                }
            }
        });
        $A.enqueueAction(action);
    }
})