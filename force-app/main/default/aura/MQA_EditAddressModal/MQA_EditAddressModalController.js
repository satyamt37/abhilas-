({
    init: function(component, event, helper) {
    
    },

    //Added by Michael B for #8044
    clearModal: function(component, event, helper) {
       // console.log("in clearModal");
        var formCmp = component.find("AddressEditFormId");
        formCmp.clearAddressModal();
    },
    
    updateAccount: function(component, event, helper){
        var newAccount = component.get('v.accountRecord');
       // console.log("newAccount: ", newAccount);
        if (newAccount.Id != null) {
			//console.log("newaccount Id isn't null");
        } else {
            //console.log("newAccount Id is null");
            newAccount.Id = component.get("v.accountId");
        }
        //console.log("in updateAccount");
		
        var isComplete = (
            helper.validate(newAccount.BillingCountry) &&
            helper.validate(newAccount.BillingStreet) &&
            helper.validate(newAccount.BillingCity) &&
            helper.validate(newAccount.BillingState) || !component.get("v.Show_State") &&
            helper.validate(newAccount.BillingPostalCode)
        );
       // console.log("after validate");
        if(isComplete){
            //console.log("isComplete = true");
            newAccount.Customer_Contact_Name__c = newAccount.FirstName + ' ' + newAccount.LastName;
           // console.log("before set action");
            var action = component.get('c.updateAccountRecord');
			//console.log("after set action");
            action.setParams({
                acc: newAccount
            });
            //console.log('after set params');

            action.setCallback(this, function (response) {
                //console.log("inside callback");
                var state = response.getState();
                //console.log("state: ", state);
                if (state === "SUCCESS") {
                    //console.log("Success");
                    component.set('v.showModal', false);
                   // console.log("v.opportunityId: ", component.get("v.opportunityId"));
         			var opportunityId = component.get("v.opportunityId");
       				var modalCloseEvent = component.getEvent('addressModalClose');
        			modalCloseEvent.setParams({opportunityId: opportunityId});
                    //console.log("firing modal close event");
        			modalCloseEvent.fire();
                }
            });
           // console.log("before enqueue");
            $A.enqueueAction(action);
            //console.log('after enqueue');
                    } else {
            helper.showErrorToast(component, $A.get('$Label.c.Please_enter_in_all_fields'));
        }
    },
    validate: function(value){
        return value != null && value != '';
    },

})