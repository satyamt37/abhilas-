({
	init: function(component, event, helper) {
        helper.userContractsShare(component, event, helper);
        helper.getCountrySettings(component, event, helper); 
        
        var action = component.get("c.getAccounts");
        action.setCallback(this, function(data) {
            var response = data.getReturnValue();
            var accId;
            var CCode;
            // Check if user has sharing to single account or more
            if (response.length != 1) {
                component.set('v.singleAccount', false);
            }
            else {
                component.set('v.singleAccount', true);
            }
            component.set('v.accounts', response);
            
            // Set customer number, account name, and account balance to first account in list on page load
                if(response.length < 1){
                    return; // actually fixes the gc_headerMenu from failing to load Contract
                }
            component.set('v.customerNumber', response[0].CCAN__c);
            component.set('v.accountName', response[0].Account__r.Name);
            //component.set('v.accountBalance', response[0].Total_Net_Investment_for_Account__c); // commented this line bocz we are stting this value using getTotalNetInvestmentAmount() method in helper
            component.set('v.currencyCode', response[0].CurrencyIsoCode);
            
            document.dispatchEvent(new CustomEvent
                                        ("fireAccountDetails", 
                                            { "detail" : 
                                                { event: "accountDetails", 
                                                    templateName: 'MCF_AccountSummary', 
                                                    customerID: response[0].Account__r.RR_CCID__c, 
                                                    companyName: response[0].Account__r.Name
                                                },
                                                bubbles: true, 
                                                composed: true
                                            } 
                                        )
                                    );
            
            accId = response[0].Account__c;  
            CCode = response[0].CurrencyIsoCode;            
		 
            // added condition to sum of all Balance Remaining fields for all contracts linked to the account for Account Balance By Amol Sep 9 US 9325
            if(component.get("v.accountBalanceFieldIsBalanceRemaining") == true){
                helper.getTotalBalanceRemainingAmount(component, event, helper,accId); 
            }
            if(component.get("v.isView11") == true){
                helper.getNrlaTotalPaymentDue(component, event, helper,accId); 
            }
            if(component.get("v.isView10") == true){
                helper.getSoCoTotalPaymentDue(component, event, helper,accId); 
            }
            // added condition to sum of all Net Investment fields for all contracts linked to the account for Account Balance By Amol Sep Sep 23 US 9470
            if(component.get("v.accountBalanceFieldIsNetInvestment") == true){
                helper.getTotalNetInvestmentAmount(component, event, helper,accId); 
            }
            // added condition for AccountCurrentPaymentDue of Account By Dipeeka April 10 US 
            if(component.get("v.accountCurrentPaymentDueEnabled") == true){
                helper.getTotalAccountCurrentPaymentDue(component, event, helper,accId); 
            }
          
          
            // Added by DP
            //Calling Child Component
            var accViewCmp = component.find('accCardView');
            accViewCmp.myMethod(accId,CCode);
            if (window.adobe && adobe.target) {
                adobe.target.triggerView('Account-summary');
            }
        });
        $A.enqueueAction(action);
      },
    
    onChange: function(component, event, helper) {
        // Get account user selected
        var selection = component.find('accountsId').get('v.value');
        
        //Start added sum of all Balance Remaining fields for all contracts linked to the account for Account Balance By Amol,Amit Sep 13 US 9325
            var accId = selection;
        if(component.get("v.accountBalanceFieldIsBalanceRemaining") == true){
                helper.getTotalBalanceRemainingAmount(component, event, helper,accId); 
            }
        if(component.get("v.isView11") == true){
            helper.getNrlaTotalPaymentDue(component, event, helper,accId); 
        }
        if(component.get("v.isView10") == true){
            helper.getSoCoTotalPaymentDue(component, event, helper,accId); 
        }  
        // added condition to sum of all Net Investment fields for all contracts linked to the account for Account Balance By Amol Sep Sep 23 US 9470
            if(component.get("v.accountBalanceFieldIsNetInvestment") == true){
                helper.getTotalNetInvestmentAmount(component, event, helper,accId); 
            }
            // added condition for AccountCurrentPaymentDue of Account By Dipeeka April 10 US 
            if(component.get("v.accountCurrentPaymentDueEnabled") == true){
                helper.getTotalAccountCurrentPaymentDue(component, event, helper,accId); 
            }
            
        
        // Get list of accounts
        var acctList = component.get('v.accounts');
        
        // Find customer number from list that matches the Account ID 
        // If not found, set as null
        var selectAcct = acctList.find(option => option.Account__r.Id === selection) || { CCAN__c: null };
        var custNum = selectAcct.CCAN__c;
        component.set('v.customerNumber', custNum);
        
        // Find account balance from list that matches the Account ID 
        // If not found, set as null
        var selectAcctBal = acctList.find(option => option.Account__r.Id === selection) || { Total_Net_Investment_for_Account__c: null };
        var accBal = selectAcctBal.Total_Net_Investment_for_Account__c;
        //component.set('v.accountBalance', accBal); // commented this line bocz we are stting this value using getTotalNetInvestmentAmount() method in helper
        
        // Find currency from list that matches the Account ID 
        // If not found, set as null
        var selectAcctCurr = acctList.find(option => option.Account__r.Id === selection) || { CurrencyIsoCode: null };
        var accCurr = selectAcctCurr.CurrencyIsoCode;
        component.set('v.currencyCode', accCurr);

        var selectAcctId = acctList.find(option => option.Account__r.Id === selection) || { selectAcctId: null };
        var selectAccId = selectAcctId.Account__r.RR_CCID__c;
        var selectAccName = selectAcctId.Account__r.Name;

        document.dispatchEvent(new CustomEvent
                                    ("fireAccountDetails", 
                                        { "detail" : 
                                            { event: "accountDetails", 
                                                templateName: 'MCF_AccountSummary', 
                                                customerID: selectAccId, 
                                                companyName: selectAccName
                                            },
                                            bubbles: true, 
                                            composed: true
                                        } 
                                    )
                                );
        
        //Added by DP 
        //Calling Child Component
        var accViewCmp = component.find('accCardView');
        accViewCmp.myMethod(selection,accCurr); 

    },
})