({
    doInit: function(component, event, helper) {
        component.set('v.accountFormOptions', [
            {label: $A.get('$Label.c.MQA_Select_Existing_Account'), value: 'existing'},
            {label: $A.get('$Label.c.MQA_Create_New_Account'), value: 'new'}
        ]);

        component.set('v.accountTableColumns', [
            {
                label:      $A.get('$Label.c.Name'),
                fieldName:  'Name',
                type:       'text'
            },
            {
                label:      $A.get('$Label.c.Address'),
                fieldName:  'address',
                type:       'text'
            }
        ]);

        if(component.get('v.existingAccountId')){
            component.set('v.hasAccount', true);
        }

        component.set('v.newAccount', {
            Business_Type__c: 'Business'
        });

        var today = new Date();
        component.set('v.todaysDate', today.toISOString().split('T')[0]);

        var action = component.get('c.getUserInfo');
        action.setParams({
            existingAccountId: component.get('v.existingAccountId')
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var results = response.getReturnValue();
                //console.log(results);

                results.recentAccounts = helper.concatAddressFields(results.recentAccounts);

                component.set('v.isDealer', results.isDealer);
                component.set('v.templateDetails', {
                    startDate: results.startDate,
                    expirationDate: results.expDate
                });
                component.set('v.recentAccounts', results.recentAccounts);
                component.set('v.existingAccount', results.existingAccount);

                var newAccount = component.get('v.newAccount');
                if(results.dealerAccount != null){
                    newAccount.Dealer_Account__c = results.dealerAccount.Id;
                    component.set('v.dealerAccountName', results.dealerAccount.Name);
                }
                component.set('v.newAccount', newAccount);
            } else {
                component.find('notifLib').showToast({
                    "message": response.getError().reduce((accumulator, currentValue) => accumulator + currentValue.message),
                    "variant": "error",
                    "mode": "dismissable"
                });
            }
        });

        $A.enqueueAction(action);
    },

    detectSearchBegin: function(component, event, helper){
        var isEnterKey = (event.keyCode === 13);
        if(isEnterKey){
            var searchTerm = component.find('existingSearch').get('v.value');
            if(searchTerm.length < 2){
                helper.showErrorToast(component, $A.get('$Label.c.MQA_QApp_Search_Minimum_Message'));
            } else {
                component.set('v.searchIsUnderway', true);
                var action = component.get('c.performAccountSearch');
                action.setParams({
                   searchTerm: searchTerm
                });
                action.setCallback(this, function (response) {
                    var state = response.getState();
                    if (state === "SUCCESS") {
                       // console.log('Search Account@@@');
                        var results = response.getReturnValue();
                       // console.log('results@@@'+ results);
                        results = helper.concatAddressFields(results);
                       // console.log('results1111@@@'+ results);
                        component.set('v.searchAccounts', results);
                    } else {
                        component.find('notifLib').showToast({
                            "message": response.getError().reduce((accumulator, currentValue) => accumulator + currentValue.message),
                            "variant": "error",
                            "mode": "dismissable"
                        });
                    }
                    component.set('v.searchIsUnderway', false);
                });

                $A.enqueueAction(action);
            }
        }
    },

    detectSearchClear: function(component, event, helper){
        var searchTerm = component.find('existingSearch').get('v.value');
        if(searchTerm.length === 0){
            component.set('v.searchAccounts', null);
        }
    },

    accountRowSelected: function(component, event, helper){
        var selectedRows = event.getParam('selectedRows');
        var tableIdentifier = event.getParam('tableIdentifier');
        component.set('v.hasAccount',true);
        //console.log(selectedRows);
        //console.log(tableIdentifier);

        component.set('v.existingAccount', selectedRows[0]);
       // console.log('ExistingAccount@@@@@'+ v.existingAccount);
        
        if(tableIdentifier == 'searchAccountTable'){
            component.find('recentAccountTable').set('v.selectedRows', null);
        } else {
            component.find('searchAccountTable').set('v.selectedRows', null);
        }
    },
    
    nextSection : function(component, event, helper) {
		 	var nextSection = component.getEvent("nextSection");
			nextSection.fire();
    },

    cancelSection : function(component, event, helper) {
        var cancelSection = component.getEvent("cancelSection");
        cancelSection.fire();
    },
    
     checkboxSelect: function(component, event, helper) {
    /* console.log("eventtriggered@@");
         console.log(event.getSource().get('v.checkbox1'));
         console.log(event.getSource().get('v.value')); */
},

    
    
    
	 onCheck: function(cmp, evt) {
		 console.log("eventtriggered2@@");
         var checkCmp = cmp.find("checkboxtest");
		 resultCmp = cmp.find("checkResult");
		 resultCmp.set("v.value", ""+checkCmp.get("v.value"));
        // console.log('UIBOX@@@@@@' + checkCmp.get("v.value"));

	 },


    saveQuote:  function (component, event, helper) {
     
     // Validate user has selected checkboxes, if not throw error
     var checkboxes = document.querySelectorAll("input[type='checkbox']");
		for (var i = 0; i < checkboxes.length; i++) {
			if (checkboxes[i].checked == false) {
				helper.showErrorToast(component, $A.get('$Label.c.CVA_Checkbox_Error'));
                return;
			}
		}
        
        component.set('v.openTCDialog', false);
       //console.log('Yess@@@@@@');
        
        var wrapper = component.get('v.CVAWrapper');
       //console.log('wrapper@@@@@@'+ JSON.stringify(wrapper));
        
        var existingAccId;
        var newAccountInfo;
        var isValid =helper.checkValidation(component, event, helper);
        
       //console.log('isValid@@@@@@'+ isValid);
        
        if(isValid){            
            if(component.get('v.hasAccount')){
                existingAccId = component.get('v.existingAccount').Id;        
               //console.log('existingAccId@@@@@@'+ existingAccId);            
            }
            else{
                newAccountInfo = component.get('v.newAccount');
               //console.log('newaccount@@@@@@'+ JSON.stringify(newAccountInfo));        
            }       
          //console.log('is Existing Account@@@@@@'+ component.get('v.hasAccount'));        
            
            var action = component.get("c.saveOpportunity");
            action.setParams({ "wrapper" : wrapper , "accID" :existingAccId ,"accountInfo" : newAccountInfo});
            action.setCallback(this, function(response) {
               var state = response.getState();
                if (state === "SUCCESS") {
                    //check success message 
                               var res = response.getReturnValue(); 
                    //console.log(res);
                    if(res != null){
                                      component.set('v.savedQuoteId',res);
                        
                    component.find('notifLib').showToast({
                        "message": $A.get('$Label.c.MQA_QApp_Quote_Saved'),
                        "variant": "success",
                        //"Duration": 4000,
                        "mode": "sticky"
                    });
                    }
                    else
                    {
                        
                    }
                    
                    component.set('v.openTCDialog', true);
                }
                else if (state === "ERROR") {
                    var errors = response.getError();
                   /* if (errors) {
                        if (errors[0] && errors[0].message) {
                            console.log("Error message: " + 
                                        errors[0].message);
                        }
                    } 
                    else {
                        console.log("Unknown Error");
                    } */
                }
            });
            $A.enqueueAction(action);
        }
	},
    
    Generatepdf : function(component, event, helper) {
		var action = component.get("c.generateCVALetter");
		var quoteId = component.get('v.savedQuoteId');
		component.set('v.openTCDialog', false);
                               
        action.setParams({ qid : quoteId });
        action.setCallback(this, function(response) {
		   var state = response.getState();
            if (state === "SUCCESS") {
                
              var document = response.getReturnValue();
                if(document.docPublicUrl !=null ) {
                    //console.log('before timeout');
                    helper.goToLink(component);
                   // console.log('timeout');
             		window.open(document.docPublicUrl, "_blank");
                    
                }
                else
                    {
                    	//console.log('PDF generation error'); 
                        
                         var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            title : 'Error Message',
                            message:'Failed to Generate PDF, please try after sometime',
                            type: 'error',
                            mode: 'pester'
                        });
                        toastEvent.fire();
                    }

               /*    console.log(res);
                    component.set('v.pdfURL',res);
                    helper.goToLink(component);
                    //var url = 'https://quoteapp-catfinancialna.cs66.force.com/CVA_QuoteGenerate';
                    window.open(res);*/
                    
               }
           	else if (state === "ERROR") {
                var errors = response.getError();
               /* if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + 
                                   errors[0].message);
                    }
                } 
                else {
                    console.log("Unknown Error");
                } */
            }
        });
        $A.enqueueAction(action);
        //var urlEvent = $A.get("e.force:navigateToURL");
			//urlEvent.setParams({"url": '/CVA_QuoteGenerate'});      
			//window.open(urlEvent,'_blank')
			//urlEvent.fire();
	},

    // this function automatic call by aura:waiting event  
    showSpinner: function(component, event, helper) {
       // make Spinner attribute true for display loading spinner 
        component.set("v.Spinner", true); 
   },
    
 // this function automatic call by aura:doneWaiting event 
    hideSpinner : function(component,event,helper){
     // make Spinner attribute to false for hide loading spinner    
       component.set("v.Spinner", false);
    },
    
     modalCanceled: function(component, event, helper) {
        component.set('v.openTCDialog', false);
        helper.goToLink(component);
     },

    modalConfirmed: function(component, event, helper) {
        component.set('v.openTCDialog', false);
        
	    //console.log('Yes@@@');
        
        var action = component.get("c.saveQuote");
		action.$meth$();       
       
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

	}
})