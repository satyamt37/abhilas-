({
    getCountrySettings : function(component, event, helper) {
        var action = component.get("c.getInitializationData");
        action.setCallback(this, function(data) {
            var response = data.getReturnValue();
            
            // Set fields that are enabled by country
            if (response != null) {
                component.set("v.accountBalTootltipEnabled",response.countrySetting.GC_Enable_Account_Balance_Tooltip__c);// Added by Amit Behere for enableing Tootip for Account Balance in user story 9394
                component.set("v.accountCurrentPaymentDueEnabled", response.countrySetting.GC_Enable_Account_Current_Payment_Due__c);// added AccountCurrentPaymentDue field for Account By Dipeeka
                component.set("v.accountCurrentPaymentTooltipDueEnable", response.countrySetting.GC_Enable_CurrentPaymentDueTooltip__c);// added AccountCurrentPaymentDue field for Account By Dipeeka    \
                component.set("v.isView11", response.countrySetting.GP_ContractView11__c);
                component.set("v.isView10", response.countrySetting.GP_ContractView10__c);
                if(response.countrySetting.Preferred_Account_Balance_Field__c == 'Net Investment'){
                    component.set("v.accountBalanceFieldIsNetInvestment", true);
                } else if(response.countrySetting.Preferred_Account_Balance_Field__c == 'Balance Remaining'){
                    component.set("v.accountBalanceFieldIsBalanceRemaining", true);
                }
            }
            
        });
        $A.enqueueAction(action);
    },
    
    userContractsShare : function(component, event, helper) {
        //calling the apex method.
        var action = component.get('c.shareContracts');
        
        // Set up the callback
        component.set('v.IsLoading', true);
        action.setCallback(this, function(actionResult) {
            component.set('v.IsLoading', false);
            var state = actionResult.getState();
            if(state == 'SUCCESS'){
                var results = actionResult.getReturnValue();
            }else{
            }
        });
        $A.enqueueAction(action);
    },
    //Start added sum of all Balance Remaining fields for all contracts linked to the account for Account Balance By Amol Sep 9 US 9325
    getTotalBalanceRemainingAmount : function(component, event, helper,accountID) {
        var action = component.get("c.sumOfBalanceRemaining");
        action.setParams({
            accID: accountID
        });
        action.setCallback(this, function(data) {
            var response = data.getReturnValue();
            if (response != null) {
                component.set("v.accountBalanceRemaining", response);
            }
            
        });
        $A.enqueueAction(action);
    },
    //End added sum of all Balance Remaining fields for all contracts linked to the account for Account Balance By Amol Sep 9 US 9325                       
    getNrlaTotalPaymentDue : function(component, event, helper,accountID) {
        var action = component.get("c.nrlaTotalPaymentDue");
        action.setParams({
            accID: accountID
        });
        action.setCallback(this, function(data) {
            var response = data.getReturnValue();
            if (response != null) {
                component.set("v.nrlaTotalDue", response);
            }
            
        });
        $A.enqueueAction(action);
    },
    getSoCoTotalPaymentDue : function(component, event, helper,accountID) {
        var action = component.get("c.socoTotalPaymentDue");
        action.setParams({
            accID: accountID
        });
        action.setCallback(this, function(data) {
            var response = data.getReturnValue();
            if (response != null) {
                component.set("v.paymentDues", response);
            }
            
        });
        $A.enqueueAction(action);
    },
    //Start added sum of all Net Investment fields for all contracts linked to the account for Account Balance By Amol Sep 23 US 9470
    getTotalNetInvestmentAmount : function(component, event, helper,accountID) {
        var action = component.get("c.sumOfNetInvestment");
        action.setParams({
            accID: accountID
        });
        action.setCallback(this, function(data) {
            var response = data.getReturnValue();
             if (response != null) {
                component.set("v.accountBalance", response);
            }
            
        });
        $A.enqueueAction(action);
    },
    //End added sum of all Net Investment fields for all contracts linked to the account for Account Balance By Amol Sep 23 US 9470 
   
    //Start added AccountCurrentPaymentDue for Account Balance By Dipeeka April 10 US 
    getTotalAccountCurrentPaymentDue : function(component, event, helper,accountID) {
        var action = component.get("c.getAccountCurrentPaymentDue");
        action.setParams({
            accID: accountID
        });
        action.setCallback(this, function(data) {
            var response = data.getReturnValue();
            if (response != null) {
                var paymentDueList = [];
                for (var key in response) {
                    paymentDueList.push({value:response[key], key:key});
                }
                component.set("v.accountCurrentPaymentDueList", paymentDueList);
            }
            
        });
        $A.enqueueAction(action);
    },
    //End added AccountCurrentPaymentDue for Account Balance By Dipeeka April 10 US       
})