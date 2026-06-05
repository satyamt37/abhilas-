({
    showError: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Error",
            "mode": "sticky",
            "title": $A.get("$Label.c.Enroll_Manage_DirectPay"),
            "message": message
        });
        resultsToast.fire();    
    },
    getContractIds: function(contractList){
        var contractIds = '';
        var selectedContractsLength = contractList.length;
        
        for (var y = 0; y < selectedContractsLength; y++) { 
            if(y == 0){
                contractIds = contractList[y].contractName;
            }
            else{
                contractIds = contractIds + ',' + contractList[y].contractName;
            }
        }  
        return contractIds;
    }, //Start added to show Account list for user story 9728 by Amol on 11-Nov 2021
    getAccountList: function(component,event,helper){
        var action = component.get("c.getAccounts");
        action.setCallback(this, function(data) {
            var response = data.getReturnValue();
            var accId;
            if(response !=null && response !== undefined && response !=''){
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
                component.set('v.accountName', response[0].Account__r.Name);
                component.set('v.accountSelectedId', response[0].Account__c);
                
                accId = response[0].Account__c;  
                helper.getInitializationDataList(component, event, helper,accId);
            }
        });
        $A.enqueueAction(action);
    },
    //End added to show Account list for user story 9728 by Amol on 11-Nov 2021
    //Start added to show Table data for user story 9728 by Amol on 11-Nov 2021
    getInitializationDataList: function(component,event,helper,accId){
        var getInitializationData = component.get("c.getInitializationData");
        getInitializationData.setParams({
            accId : accId
        });
        getInitializationData.setCallback(this, function(response) {
            component.set("v.processing", false);
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                if(result.isSuccess){
                    component.set("v.enrollList", result.enrollList);
                    component.set("v.denrollList", result.denrollList);
                }
                else{
                    helper.showError(result.message);
                }
            }
        });
        $A.enqueueAction(getInitializationData);
    },
    //Code Change Starts for 45516
    findExistingCaseForContract:function(component,event,helper,contractIds,caseSubject,caseDesc){
        return new Promise(function(resolve, reject) {
        var action = component.get("c.findExistingCaseForContract");
            if (contractIds != "") {
                action.setParams({ 
                    contractNames: contractIds,
                    caseSubject: caseSubject,
                    caseDesc: caseDesc
                  });
                action.setCallback(this, function (response) {
                    var state = response.getState();
                    if (state === "SUCCESS") {
                         var results= response.getReturnValue();
                        component.set("v.isCaseOpen",results);
                         resolve(results);
                    } 
                });
                $A.enqueueAction(action);
            }
             });
        },
        displayError: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Error",
            "mode": "pester",
            "title": $A.get("$Label.c.GC_AutoPay_Duplicate_PrimaryMessage"),
            "message": message
        });
        resultsToast.fire();    
    },
    //Code Change Ends for 45516
    //Start added to show Table data for user story 9728 by Amol on 11-Nov 2021

    // ({
        getLocalemethod: function (component, event, helper) {
            var action = component.get("c.getLocale");
            action.setCallback(this, function(response){
                var state = response.getState();
                if(state == 'SUCCESS') {
                   
                var result = response.getReturnValue();
                component.set("v.localeresult",result);
                }
            });
            $A.enqueueAction(action);
        },
        getContractsemethod: function (component, event, helper) {
            var action = component.get("c.getContracts");
            action.setCallback(this, function(response){
                component.set("v.processing", false);
                var state = response.getState();
                if(state == 'SUCCESS') {
                   
                var result = response.getReturnValue();
                component.set("v.Contractresult",result);
                }
            });
            $A.enqueueAction(action);
        }
    // });
})