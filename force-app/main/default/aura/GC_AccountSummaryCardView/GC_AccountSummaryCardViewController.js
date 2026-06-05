({
	init : function(component, event, helper) {
        var action = component.get("c.getUserCountryCode");
        action.setCallback(this, function(response){
            var countrycode = response.getReturnValue();
            console.log('countrycode###'+ countrycode);
            component.set("v.countrycode", countrycode);
        });
        $A.enqueueAction(action);
        
        helper.getTooltipForContractBalance(component, event, helper);
	},
        
    executeMyMethod : function (component, event, helper) {
        var params = event.getParam('arguments');
        console.log('selectedaccountId##: '+ params.accId);
        component.set("v.selectedaccountId", params.accId);
        component.set("v.selectedcurrencyCode", params.CCode);
        
        console.log('selectedcurrencyCode###'+ params.CCode);
          $A.enqueueAction(component.get('c.loadInActive'));
        $A.enqueueAction(component.get('c.loadActive'));      
    },
    
   
 // Added by DP for MCF UI     
    loadActive : function(component, event, helper) {
        //added for buttons
       // alert('loadActive');
        component.set("v.inactContractsDisplay", false);
        component.set("v.actContractsDisplay", true);
        
        
        console.log('loadActive###');
	    var accountId = component.get("v.selectedaccountId");
        var action = component.get("c.getContracts");
        action.setParams({
            isActive: true,
            accountId: accountId
        });
        action.setCallback(this, function(response){
            var data = response.getReturnValue();
            console.log('data###'+ data);
            console.log('data###'+ JSON.stringify(data));
            var actCount = data.length;
            var strVal = "    "+actCount+"   ";
           // component.set("v.actContractList", data);
            component.set("v.filteredData", data);
            component.set("v.activeData", data);
            component.set("v.ActContracts", strVal);
            
             if(actCount>5) {
                component.set("v.ShowPagination",true);
				helper.paginate(component);
			}
            else{
                 component.set("v.ShowPagination",false);
                 helper.paginate(component);
            }
        });
        $A.enqueueAction(action);
	},
    
    loadInActive : function(component, event, helper) { 
      //  alert('loadInActive');
        //added for buttons
        component.set("v.actContractsDisplay", false);
        component.set("v.inactContractsDisplay", true);
        
	    console.log('loadInActive###');
        var accountId = component.get("v.selectedaccountId");
        var action = component.get("c.getContracts");
        action.setParams({
            isActive: false,
            accountId: accountId
        });
        action.setCallback(this, function(response){
            var data = response.getReturnValue();
            console.log('data###'+ data);
            console.log('data###'+ JSON.stringify(data));
            var inActCount = data.length;
            console.log('inActCount###'+ inActCount);
            var strVal = "    "+inActCount+"   ";
            //component.set("v.inActContractList", data);
            component.set("v.filteredData", data);
            component.set("v.inActiveData", data);
            component.set("v.InActContracts", strVal);
                        
            if(inActCount>5) {
                component.set("v.ShowPagination",true);
				helper.paginate(component);
			}
            else{
                 component.set("v.ShowPagination",false);
                helper.paginate(component);
            }
        });
        $A.enqueueAction(action);
	},
    
    
	/*
	* Method called when the pagination previous button is clicked
	*/
	goToPrevPage : function(component, event, helper) {
        console.log('In goToPrevPage Page###');
		helper.previous(component, event);
	},

	/*
	* Method called when the pagination next button is clicked
	*/
	goToNextPage : function(component, event, helper) {
        console.log('In next Page###');
		helper.next(component, event);
	},

	/*
	* Method called when the pagination numbered button is clicked
	*/
	goToPage : function(component, event, helper) {
        console.log('In go to Page###');
		var page = event.getSource().get("v.name");
        console.log('Page###'+ page);
		helper.goToPage(component, page);
	},
	
	    // MCF UI: princmr - When user enters/tabs out/loses focus on contract title field, save value to contract
    saveInput : function(component, event, helper) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        var auraID = target.get("v.id");

        //set method parameters
        var action = component.get("c.updateContractInfo");
                    action.setParams({
                        contractTitle: inputVal,
                        contractId: auraID,
                    });
    				console.log('here');
                    action.setCallback(this, function (response) {
                        var state = response.getState();
                        if (state === "SUCCESS") {
                            var results = response.getReturnValue();
                            helper.showSuccess(results.message);
                        }
                        else if (state === "ERROR") {
                            var errors = response.getError();
                            if (errors) {
                                for (var i = 0; i < errors.length; i++) {
                                    if (errors[i] && errors[i].message) {
                                        helper.showError(errors[i].message);
                                    }
                                }
                            }
                            else {
                                console.log("Unknown error");
                            }
                        }
                    });
                    $A.enqueueAction(action);
    },
    
    onClick : function(component, event, helper) {
        var target = event.getSource();
        var pageLink = target.get("v.value");
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({ "url" : pageLink });
        urlEvent.fire();
     },
    
    navigate : function(component, event, row){
        var target = event.getSource();
        var contractId = target.get("v.name");
        
		var action = component.get('c.checkNavigate');
        
		action.setParams({
			contractId : contractId,
		});

		// Set up the callback
		component.set('v.IsLoading', true);
		action.setCallback(this, function(actionResult) {
			var state = actionResult.getState();
			if(state == 'SUCCESS'){
				var results = actionResult.getReturnValue();
				if(results.isSuccess){
					var urlEvent = $A.get("e.force:navigateToURL");
					urlEvent.setParams({
						"url": '/contract-c/' + contractId
					});
					urlEvent.fire();
                }
                else{
					component.find('notifLib').showToast({
						"message": results.message,
						"variant": "error",
						"mode": "dismissable"
					});
                }
            }
		});
		$A.enqueueAction(action);
    },
    
     navigateenroll: function(component, event, row){
        var target = event.getSource();
        var contractId = target.get("v.name");
        
		var action = component.get('c.checkNavigate');
        
		action.setParams({
			contractId : contractId,
		});

		// Set up the callback
		component.set('v.IsLoading', true);
		action.setCallback(this, function(actionResult) {
			var state = actionResult.getState();
			if(state == 'SUCCESS'){
				var results = actionResult.getReturnValue();
				if(results.isSuccess){
					var urlEvent = $A.get("e.force:navigateToURL");
					urlEvent.setParams({
						"url": '/gc-enroll-direct-debit?' /* + contractId*/
					});
					urlEvent.fire();
                }
                else{
					component.find('notifLib').showToast({
						"message": results.message,
						"variant": "error",
						"mode": "dismissable"
					});
                }
            }
		});
		$A.enqueueAction(action);
    },
    // Start added to show the Account Summary Modification request hyperlink Story. 9270 by Amol 29 Sep 20221
    navigatToRequestPaymentModification: function(component, event, row){
        var target = event.getSource();
        var accountId = target.get("v.name");
        var contractId = target.get("v.value");
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": '/gc-modificationrequest?accountId='+accountId+'&contractId='+contractId
        });
        urlEvent.fire();
    }
   // end added to show the Account Summary Modification request hyperlink Story. 9270 by Amol 29 Sep 20221 
})