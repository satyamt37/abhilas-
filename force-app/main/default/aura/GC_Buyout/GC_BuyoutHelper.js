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
    loadContract : function(component, event, helper) {
        var contractId = component.get("v.recordId");
        var action = component.get("c.getContract");
        action.setParams({
            contractId: contractId
        });
        
        //rmeda ALM 2592 setting serveraction to show spinner symbol while the page is loading.        
        component.set("v.serverAction",true);
        action.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            component.set('v.contractSimpleRecord', results);
            var countrycode = results.SOURCE__c.substring(0,2);
            if (countrycode == 'UK'){
                countrycode = 'GB';                         
            }
            else
            {
                countrycode = countrycode;
            }
            component.set('v.countrycode',countrycode);
            helper.isNEURCountry(component);	
            helper.getIsNL(component);
            //rmeda ALM 2592 setting serveraction to hide spinner symbol after the page is loaded completely.
            component.set("v.serverAction",false);
        });
        $A.enqueueAction(action);
    },
    getIsNL : function(component) {
        if (component.get('v.countrycode') == 'NL'){
            component.set('v.isNL', true);
        }
    },
    //Checking if the country is NEUR
    isNEURCountry : function(component) {
        if (component.get('v.countrycode') == 'GB' || component.get('v.countrycode') == 'IE' || component.get('v.countrycode') == 'NL'){
            component.set('v.isNEURCountry', true);
        }
    },
    getCountrySettings : function(component, event, helper) {
        var action = component.get('c.getCountrySettings'); 
        let countrySettionObject = {};
        let enabledInstructions = [];
        action.setCallback(this, function(response){
            var state = response.getState(); // get the response state
            if(state == 'SUCCESS') {
                component.set("v.countrySettings", response.getReturnValue());
                component.set("v.enablepayoffquote", response.getReturnValue().GC_Enable_Payoff_Quote_Details__c);
                if(response.getReturnValue().GC_PayOffView__c != '' && response.getReturnValue().GC_PayOffView__c != null && response.getReturnValue().GC_PayOffView__c != undefined ){
                    component.set("v.ispayoffView", true);
                    console.log('payoffview:' + component.get("v.ispayoffView"));

                }
                countrySettionObject = response.getReturnValue();
                component.set("v.isloaded", true);
            }
        });
        $A.enqueueAction(action);
    },
    
    postErrorToast: function (component, message){
        component.find('notifLib').showToast({
            "message": message,
            "variant": "error",
            "mode": "sticky"
        });
    },
    
    redirectToExceptionPage: function(errMsg, purpose) {
        var errMsgParam = "errMsg="+errMsg;
        var purposeParam = "purpose="+purpose;
        var url = "/error?" + errMsgParam + "&" + purposeParam;
        
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url" : url
        });
        urlEvent.fire();
    },
    
    itemsChangeHelper: function(component, event){
        var target = event.getSource();
        var inputVal = target.get("v.value");
       
        
        if (inputVal == null || inputVal == '' || inputVal == 'undefined') {                         
            target.set("v.variant", "label-hidden");                
        }else{
            target.set("v.variant", ""); 
            if(!$A.util.hasClass(target,'value-added')){
                $A.util.addClass(target,'value-added');
            }
        }
    }
})