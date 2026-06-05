({
    getInitializationData : function(component, event, helper) {
        var action = component.get("c.getInitializationData");
        action.setParams({cId: component.get("v.recordId")});
        
        component.set('v.processing', true);
        action.setCallback(this, function(actionResult) {
            
            var results = actionResult.getReturnValue();
            
            if (results != null) {
                if (results.response.isSuccess) {
                    component.set("v.countrySettings", results.countrySetting);//Added  by Amit Behere on 11 NOV 2021 for user story 8591 
                   

                    component.set("v.iscontractview10", results.countrySetting.GP_ContractView10__c);
                    component.set("v.iscontractview9", results.countrySetting.GP_ContractView9__c);
                    component.set("v.iscontractview8", results.countrySetting.GP_ContractView8__c);
                    component.set("v.iscontractview7", results.countrySetting.GP_ContractView7__c);
                    component.set("v.iscontractview6", results.countrySetting.GP_ContractView6__c);
                    component.set("v.iscontractview5", results.countrySetting.GP_ContractView5__c);
                    component.set("v.iscontractview4", results.countrySetting.GP_ContractView4__c);
                    component.set("v.iscontractview3", results.countrySetting.GP_ContractView3__c);
                    component.set("v.iscontractview2", results.countrySetting.GP_ContractView2__c);
                    component.set("v.iscontractview1", results.countrySetting.GP_ContractView1__c);
                    component.set("v.iscontractview11", results.countrySetting.GP_ContractView11__c);
                    component.set("v.iscontractview12", results.countrySetting.GP_ContractView12__c);

                    //set dealer user identifier
                    component.set("v.isDealerUser", results.isDealerUser);
                    
                    //set country
                    component.set("v.country", results.country);
                    
                    //set contract data
                    
                    component.set("v.contract", results.contract);
                    if( !results.contract.MCF_Custom_Contract_Title__c ){
                        results.contract.MCF_Custom_Contract_Title__c = '';
                    }
                    //set isEvergreen
                    if (results.contract && results.contract.Contract_Status__c) {
                        if (results.contract.Contract_Status__c.indexOf('EVERGREEN') !== -1) {
                            component.set("v.isEvergreen", true);
                        }
                    }
                    
                    var isEvergreen = component.get("v.isEvergreen");
                    
                    
                    // set isOperatingLease for Canada
                    if (results.contract && results.contract.Product_Name__c) {
                        if (results.opLeaseList.indexOf(results.contract.Product_Name__c) !== -1 && !isEvergreen) {
                            component.set("v.isOperatingLease", true);
                        }
                    }
                    
                    
                    // set if we should display the contract balance for view 6
                    if(results.contract && results.contract.Active_Assets__c != 0 && results.contract.Book_Classification__c != 'Operating Lease'                    
                      )
                        
                    {                  
                        
                        component.set("v.displayContractBalanceView6", true);
                    }
                    
                    // set if past next due date
                    if(new Date(results.contract.Oldest_Reportable_Open_Billable_Date__c) < new Date()){
                        component.set("v.isPastNextDueDate", true);
                    }
                    //Start added to show the Contract Summary Modification request hyperlink Story. 9471 by Amol 4 oct 2021
                    component.set("v.isContractSummaryEnable", results.countrySetting.GC_EnableModificationReqContractSummary__c);
                   var fortyFiveDays = component.get("v.fortyFiveDays");
                    if(results.contract.Days__c >= fortyFiveDays){
                        component.set("v.isDaysPassDue", true);
                    }
                    //End added to show the Contract Summary Modification request hyperlink Story. 9471 by Amol 4 oct 2021
                }
                else {
                    component.find('notifLib').showToast({
                        "message": results.response.message,
                        "variant": "error",
                        "mode": "dismissable"
                    });
                    var urlEvent = $A.get("e.force:navigateToURL");
                    urlEvent.setParams({
                        "url": '/gc-contracts'
                    });
                    urlEvent.fire();
                    
                }
            }
            component.set('v.dataLoaded', true);
            component.set('v.processing', false);
            
        });
        $A.enqueueAction(action);
    },
    showError: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Error",
            "mode": "sticky",
            "title": $A.get("$Label.c.GC_Update_Contract_Info"),
            "message": message
        });
        resultsToast.fire();    
    },
    showSuccess: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Success",
            "mode": "dismissible",
            "title": $A.get("$Label.c.GC_Update_Contract_Info"),
            "duration": "5000",
            "message": message
        });
        resultsToast.fire();    
    },
    
})