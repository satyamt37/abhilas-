({
	showError: function(message){
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "Error",
            "mode": "sticky",
            "title": "",
            "message": message
        });
        resultsToast.fire();    
    },
    navigateToContract: function(contractId){
        var contractPageUrl = '/contract-c/' +  contractId;               
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({ "url" : contractPageUrl });
        urlEvent.fire(); 
    },
    
    navigateToCatCardAccount: function(searchAccountId,searchAccNo){  
      var CatcardaccountPageUrl = '/gc-ca-ccasummary?show=GC_CA_CCASummary&id='+searchAccountId+'&accNo='+searchAccNo;  // Displaying Account Number after search for internal seach - ALM 3351 - SM             
         
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({ "url" : CatcardaccountPageUrl });
        urlEvent.fire(); 
    },

    navigateToCatVanatageAccount: function(searchAccountId,searchAccNo){      
        var CatvantageaccountPageUrl = '/gc-RR-Rewards?show=GC_RR_Rewards&id='+searchAccountId+'&accNo='+searchAccNo;  // Displaying Account Number after search for internal seach - ALM 3351 - SM             
        var urlEvent = $A.get("e.force:navigateToURL");
         urlEvent.setParams({ "url" : CatvantageaccountPageUrl });
         urlEvent.fire(); 
     },
    
    navigateToCatCreditAccount: function(searchAccountId,searchAccNo){
        var CatcreditaccountPageUrl;
        if(searchAccNo != null || searchAccNo != undefined){
            //This will trigger for Cat Credit International
            CatcreditaccountPageUrl = '/gc-cp-catcreditsdetails?show=GC_CP_CatCreditsDetails&id='+searchAccountId+'&accNo='+searchAccNo;
        }
        else{
            //This will trigger for Cat Credit NA since we do not have AccountNumber
            CatcreditaccountPageUrl = '/gc-cp-catcreditsdetails?show=GC_CP_CatCreditsDetails&id='+searchAccountId;
        }
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({ "url" : CatcreditaccountPageUrl });
        urlEvent.fire();
    },
    
     navigateToCVASummary: function(searchAssetId){
        var assetPageUrl = '/gc-cva-summary?show=gc-cva-summary&Id='+searchAssetId;               
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({ "url" : assetPageUrl });
        urlEvent.fire(); 
    },
    getsignedEncryption: function(component, event, helper, searchString){
        return new Promise($A.getCallback(function(resolve, reject){
            const searchData = {
                searchString: searchString
            };
            this.searchData = btoa(JSON.stringify(searchData));
            //console.log('Search Data---->',this.searchData);
            var getsignedEncryption = component.get('c.getsignedEncryption');
            getsignedEncryption.setParams({
                "token": this.searchData
            });
            getsignedEncryption.setCallback (this, function(actionResult){
                var state = actionResult.getState();
                    if(state == 'SUCCESS'){
                        var token = actionResult.getReturnValue();
                        resolve(token);          
                    }else{
                        reject('Rejected');
                    }
            })
            $A.enqueueAction(getsignedEncryption);
        }));
    }
    
    
})