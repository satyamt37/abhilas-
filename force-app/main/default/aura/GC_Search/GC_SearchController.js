({
	doInit : function(component, event, helper) {		
		//update user data	
		var updateUserDataAction = component.get('c.getUserInfo');	        

        //var updateUserDataAction = component.get('c.updateUserData');	        
        updateUserDataAction.setCallback(this, function(response) {        
        var state = response.getState();
            if (state === "SUCCESS") {
                component.set('v.isDealerUser', response.getReturnValue().isDealerUser);
                component.set('v.isInternalUser', response.getReturnValue().isInternalUser);
            }

        });
        $A.enqueueAction(updateUserDataAction);
        
         var action = component.get('c.getCountrySettings');
         let countrySettingObject = {};
         action.setCallback(this, function (response) {
                var state = response.getState(); 
                if (state == 'SUCCESS') {
                component.set('v.countrySettings', response.getReturnValue());
                    countrySettingObject = response.getReturnValue();
                    if (countrySettingObject && countrySettingObject.GC_Enable_CVA_Contract_Search__c == true) {
                        component.set('v.isCVASearch', true);
                    }
                    if (countrySettingObject && countrySettingObject.GC_CP_CatCredits_Intl__c == true) {
                        component.set('v.isCatCreditsSearch', true);
                    }
            }
         });
        $A.enqueueAction(action); 
	},
	searchContract : function(component, event, helper) {		
		//update user data	
        var contractNumber = component.get('v.contNum');
        //helper.getsignedEncryption(component, event, helper, contractNumber).then(function(token){
        //    console.log('afater promise');
            var searchContractAction = component.get('c.searchContracts');	
            searchContractAction.setParams({
                  "contNum": contractNumber
            });
            
            //start spinner
            component.set('v.processing', true);
    
            searchContractAction.setCallback(this, function(actionResult) {
                //stop spinner
                component.set('v.processing', false);
    
                var results = actionResult.getReturnValue();
                if(results.isSuccess){
                    component.set('v.ccan', results.ccan);
    
                    if(results.sendToContractResults){
                        //redirect user to contract page  
                        helper.navigateToContract(results.searchContractId); 
                    }
                    else{
                        //show error message about contract 
                        if(results.invalidCont){
                            helper.showError($A.get("$Label.c.GP_Contract_not_found"));
                        }
                        else{
                            component.set('v.contractList', results.conts);
                        }
                    }
                }else{
                    helper.showError(results.message);
                }
            })
            $A.enqueueAction(searchContractAction); 	   
        //}).catch(function (error){
        //    console.log('token Error: '+error);
        //});
        
	},
    
    searchCatCard : function(component, event, helper) {		
		//update user data	
        var catCardNumber = component.get('v.catcardNum');
        var unformatcatCardNumber = catCardNumber.replaceAll('-','');
        //helper.getsignedEncryption(component, event, helper, catCardNumber).then(function(token){
            var searchCatCardAction = component.get('c.searchCatcard');	
            searchCatCardAction.setParams({
                  "catcardNum": unformatcatCardNumber
            });
            //start spinner
            component.set('v.processing', true);
    
            searchCatCardAction.setCallback(this, function(actionResult) {
                //stop spinner
                component.set('v.processing', false);
    
                var results = actionResult.getReturnValue();
                if(results.isSuccess){
                    //component.set('v.ccan', results.ccan);
    
                    if(results.sendToAccountResults){
                        //redirect user to contract page  
                        helper.navigateToCatCardAccount(results.searchAccountId,catCardNumber.substring(12,16)); 
                    }
                    else{
                        //show error message about contract 
                        if(results.invalidAccount){
                            helper.showError($A.get("$Label.c.GP_CAT_Contract_not_found"));
                        }
                        else{
                            component.set('v.catcardList', results.accountList);
                        }
                    }
                }else{
                    helper.showError(results.message);
                }
            })
            $A.enqueueAction(searchCatCardAction);
        //}).catch(function (error){
        //    console.log('token Error: '+error);
        //});
         	   
	},

    searchCatVanatage : function(component, event, helper) {		

		//update user data	
        var catVanatageNumber = component.get('v.catVantageNum');
        //helper.getsignedEncryption(component, event, helper, catVanatageNumber).then(function(token){
            var searchCatVanatageAction = component.get('c.searchCatcard2');	

      
            searchCatVanatageAction.setParams({
                  "catcardNum": catVanatageNumber
            });
    
            //start spinner
            component.set('v.processing', true);
    
            searchCatVanatageAction.setCallback(this, function(actionResult) {
                //stop spinner
                component.set('v.processing', false);
    
                var results = actionResult.getReturnValue();
                if(results.isSuccess){
    
                    if(results.sendToAccountResults){
                        //redirect user to contract page  
                        helper.navigateToCatVanatageAccount(results.searchAccountId,results.searchAccNo); 
                    }
                    else{
                        //show error message about contract 
                        if(results.invalidAccount){
                            helper.showError($A.get("$Label.c.GC_RR_Loyalty_Not_Found"));
                        }else if(results.inactiveloyaltyaccount){
                            helper.showError($A.get("$Label.c.GC_RR_AccountNotEligible"));
                        }
                    }
                }else{
                    helper.showError($A.get("$Label.c.GC_RR_Loyalty_Not_Found"));
                }
            })
            $A.enqueueAction(searchCatVanatageAction); 	   
        //}).catch(function (error){
        //    console.log('token Error: '+error);
        //});
        
	},
    
    searchCatCreditAcc : function(component, event, helper) {
        //update user data	
        var catCreditNumber = component.get('v.catCredAccNum');
        //helper.getsignedEncryption(component, event, helper, catCreditNumber).then(function(token){
            var searchCatCreditAction = component.get('c.searchCatCredit');	
      
            searchCatCreditAction.setParams({
                  "catcreditNum": catCreditNumber
            });
            
            //start spinner
            component.set('v.processing', true);
    
            searchCatCreditAction.setCallback(this, function(actionResult) {
                //stop spinner
                component.set('v.processing', false);
                
                var results = actionResult.getReturnValue();
                if(results.isSuccess){
                    if(results.isCatCreditAccount){
                        //redirect user to cat credit page  
                        helper.navigateToCatCreditAccount(results.searchAccountId,results.searchAccNo); 
                    }
                    else{
                        //redirect user to loyalty page
                        helper.navigateToCatVanatageAccount(results.searchAccountId,results.searchAccNo); 
                    }
                }else{
                    helper.showError(results.message); 
                }
            })
            $A.enqueueAction(searchCatCreditAction); 
        //}).catch(function (error){
        //    console.log('token Error: '+error);
        //});
        
    },	
    
	contractSelected : function(component, event, helper) {	
		var selectedRow = event.currentTarget;
        var selectedContractId = selectedRow.dataset.contractid;
        helper.navigateToContract(selectedContractId); 
	},
    
    showHelp : function(component, event, helper) {
        var showText = component.find("htext");
        $A.util.addClass(showText, "showText");
    },
    
    hideHelp : function(component, event, helper) {
        var hideText = component.find("htext");
        $A.util.removeClass(hideText, "showText");
    },
    
    searchCVAContract : function(component, event, helper) {		
        var contractNumber = component.get('v.cvaContNum');
        //helper.getsignedEncryption(component, event, helper, contractNumber).then(function(token){
            var searchContractAction = component.get('c.searchCVAContracts');	
            searchContractAction.setParams({
                  "cvaContNum": contractNumber
            });
            component.set('v.processing', true);
            searchContractAction.setCallback(this, function(actionResult) {
                component.set('v.processing', false);
                var results = actionResult.getReturnValue();
                if(results.isSuccess){
                    component.set('v.ccan', results.ccan);
                    if(results.sendToAssetResults){  
                        helper.navigateToCVASummary(results.searchAssetId); 
                    }
                    else{
                        if(results.invalidCont){
                            helper.showError($A.get("$Label.c.GP_Contract_not_found"));
                        }
                        else{
                            component.set('v.contractList', results.conts);
                        }
                    }
                }else{
                    helper.showError(results.message);
                }
            })
            $A.enqueueAction(searchContractAction); 	
        //}).catch(function (error){
        //    console.log('token Error: '+error);
        //});
           		  
	},
        
    /* MCF UI: princmr - Check if input field has changed, if so then remove label */
    itemsChange: function (component, event) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        var auraID = target.get("v.id");
          
        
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

	},
    /* MCF UI: princmr - Check if input field has changed, if so then remove label */
    itemscatChange: function (component, event) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        var auraID = target.get("v.id");
          
        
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
	},    
    
})