({
    handleNext: function(component, event, helper){
        var isNew = (component.get('v.selectedAccountForm') == 'new');
        if(isNew == true) {
            var newAccount = component.get('v.newAccount');
            var isComplete = (
                helper.validate(newAccount.Name) &&
                helper.validate(newAccount.FirstName) &&
                helper.validate(newAccount.LastName) &&
                helper.validate(newAccount.BillingCountry) &&
                helper.validate(newAccount.BillingStreet) &&
                helper.validate(newAccount.BillingCity) &&
                helper.validate(newAccount.BillingState) &&
                helper.validate(newAccount.BillingPostalCode)
            );
            if(isComplete){
                newAccount.Customer_Contact_Name__c = newAccount.FirstName + ' ' + newAccount.LastName;

                var action = component.get('c.insertAccount');
                action.setParams({
                    wrapper: component.get("v.CVAWrapper"),
                    acc: newAccount
                    
                  
                });
                action.setCallback(this, function (response) {
                    component.set('v.savingForm', false);
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        var results = response.getReturnValue();
                        //console.log(results);
                        component.set('v.existingAccountId', results);
                        helper.sendAccountIdToParent(component, event, helper);
                    }
                    else {
                        helper.showErrorToast(component, response.getError().reduce((accumulator, currentValue) => accumulator + currentValue.message));
                    }
                });
                component.set('v.savingForm', true);
                $A.enqueueAction(action);
            }
            else {
                helper.showErrorToast(component, $A.get('$Label.c.Please_enter_in_all_fields'));
            }
        }
        else {
            if(component.get('v.existingAccount') == null){
                helper.showErrorToast(component, $A.get('$Label.c.MQA_QApp_Please_Select_Account'));
            }
            else {
                helper.sendAccountIdToParent(component, event, helper);
            }
        }
    },
	goToLink: function (component,event) {
		if (true) {
			var urlEvent = $A.get("e.force:navigateToURL");
			urlEvent.setParams({"url": '/cva-quotes'});
			urlEvent.fire();
		}
	},
      
    
    validate: function(value){
        return value != null && value != '';
    },
	
    concatAddressFields: function(accounts){
        accounts.forEach(function(acc){
            if(acc.BillingAddress != null){
                acc.address =
                    acc.BillingAddress.street + ', ' +
                    acc.BillingAddress.city + ', ' +
                    acc.BillingAddress.state;
            }
        });
        return accounts;
    },

    sendAccountIdToParent: function(component, event, helper){
        var accountId = component.get('v.existingAccountId');
        if(accountId == undefined || accountId == null){
            accountId = component.get('v.existingAccount').Id;
        }
        var getAccountId = component.getEvent('getAccountId');
        getAccountId.setParams({
            accountId: accountId
        });
        getAccountId.fire();
    },

    /*saveTemplate: function(component, event, helper){
        var templateDetails = component.get('v.templateDetails');
        var saveToTemplate = component.getEvent('saveToTemplate');
        saveToTemplate.setParams({
            templateDetails: templateDetails
        });
        saveToTemplate.fire(); 
    }, */

    showErrorToast: function(component, message){
        component.find('notifLib').showToast({
            "message": message,
            "variant": "error",
            "mode": "dismissable"
        });
    },
    
    
    checkValidation:function (component, event, helper) {
        var isNew = (component.get('v.selectedAccountForm') == 'new');
        console.log('newaccounttrigger@@@@' + isNew); 
             
      if (isNew){
             var newAccount = component.get('v.newAccount');
             var wrapper = component.get('v.CVAWrapper');
             
             console.log('account Name### '+ newAccount.Name);   
          
            if(newAccount.Name == undefined || newAccount.Name == ''
               || wrapper.FirstName == undefined || wrapper.FirstName == ''
               || wrapper.LastName == undefined || wrapper.LastName == ''
               || newAccount.Contact_Email__c == undefined || newAccount.Contact_Email__c == ''
               || newAccount.Phone == undefined || newAccount.Phone == ''
               || newAccount.BillingStreet == undefined || newAccount.BillingStreet == ''
               || newAccount.BillingCity == undefined || newAccount.BillingCity == ''
               || newAccount.BillingState == undefined || newAccount.BillingState == ''
               || newAccount.BillingPostalCode == undefined || newAccount.BillingPostalCode == ''
               || newAccount.CVA_State_Tax__c == undefined || newAccount.CVA_State_Tax__c == ''
               // Removing county & city tax as they are not required
               //|| newAccount.CVA_County_Tax__c == undefined || newAccount.CVA_County_Tax__c == ''
               //|| newAccount.CVA_City_Tax__c == undefined || newAccount.CVA_City_Tax__c == ''
              )
            {
                console.log('insideIf### ');
                var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": $A.get("$Label.c.GP_Error"),
                        "message": $A.get("$Label.c.cva_mandatory"),
                        "type": "error"
                    });
                    toastEvent.fire();
                    return false;
            }

            else
            {
                 return true;
             }
        }
        
        var isExisting = (component.get('v.existingAccount') != 'new');
        console.log('existingaccounttrigger@@@@' + JSON.stringify(component.get('v.existingAccount'))); 
        
      if(isExisting){
             var existingAccount = component.get('v.existingAccount');
         console.log('existingaccount Name### '+ existingAccount.Name);
      return true;
      }
        else
        {
            return false;
        }
        
        
	}    
})