/**
 * @author  dbacher, salesforce.com
 * @date    8/24/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 8/24/18     dbacher
 */
({
    doInit : function(component, event, helper) {
        
        var action = component.get("c.init");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.dataWrapper", response.getReturnValue());
                helper.generateTableColumns(component);
                
                var action_2 = component.get("c.isSandbox");
                action_2.setCallback(this, function(response) {
                    var state = response.getState();
                    
                    if (state === "SUCCESS") 
                    {
                        component.set("v.isSandbox",response.getReturnValue());
                    }
                });
                $A.enqueueAction(action_2);
                
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    for(var i = 0; i < errors.length; i++){
                        if (errors[i] && errors[i].message) {
                            helper.postErrorToast(component, errors[i].message);
                        }
                    }
                }
                else {
                }
            }
        });
        $A.enqueueAction(action);
    },
    
    saveChangeAddress: function (component, event, helper) {
        component.set("v.isSpinner", true);
        var allValid = helper.allValid(component);
        // Chetts1 ALM 2535 // Check AddressType Checkbox Value
        var AddressType = component.get("v.addressOption");
        if (allValid && AddressType.length >=1) { 
            // Chetts1 ALM 2535 // end changes
            var address ={
                addressOption : '',
                firstName : component.get("v.firstName"),
                lastName : component.get("v.lastName"),
                emailAddr : component.get("v.emailAddr"),
                emailAddrConfirm : component.get("v.emailAddrConfirm"),
                phone : component.get("v.phone"),
                street1 : component.get("v.street1"),
                street2 : component.get("v.street2"),
                city : component.get("v.city"),
                state : component.get("v.state"),
                postalCode : component.get("v.postalCode")
            };
            
            var activeContracts = component.get("v.showActiveContracts");
            var activeAccounts = component.get("v.showActiveAccounts");
            var selectedAddressOptions = component.get("v.addressOption");
            var contractOptions = [];
            var accountOptions = [];
            
            for(var i=0; i < selectedAddressOptions.length; i++){
                var value = selectedAddressOptions[i];
                if(value == 'Business' || value =='Billing' || value == 'Equipment Location'){                    
                    contractOptions.push(value);
                }
                if(value =='Cat Card Business' || value == 'Cat card Billing'){                     
                    accountOptions.push(value);
                }
            }
            
            if(activeContracts){
                address.addressOption = contractOptions;                
                helper.createCaseForContracts(component,event, helper, address );
            }
            if(activeAccounts){
                address.addressOption = accountOptions;
                helper.createCaseForAccount(component, event, helper, address );
            }
        }
        
        // chetts1 ALM 2535 //
        else if(AddressType.length <1){
            helper.postErrorToast(component, $A.get("$Label.c.Address_Type_Required"));
        }
        component.set("v.isSpinner", false);
        // Chetts ALM 2535 //
    },
    
    handleRowSelection: function (component, event, helper) {
        var tableIdentifier = event.getParam("tableIdentifier");
        if(tableIdentifier == 'activeContractTable'){
            component.set("v.selectedActiveContract", event.getParam("selectedRows"));
        }
        else if(tableIdentifier == 'inactiveContractTable'){
            component.set("v.selectedInActiveContract", event.getParam("selectedRows"));
        }
            else if(tableIdentifier == 'activeAccountTable'){
                component.set("v.selectedAccounts", event.getParam("selectedRows"));
            }
    },
    
    allContractsChange: function (component, event) {
        var newVal = event.getSource().get('v.value');
        component.set("v.allContracts", newVal == 'true' ? true : false);
    },
    
    allAccountsChange: function (component, event) {
        var newVal = event.getSource().get('v.value');
        component.set("v.allAccounts", newVal == 'true' ? true : false);
    },
    
    
    confirmEmailCheck: function(component, event, helper){
        helper.checkEmailAddresses(component);
    },
    
    showSpinner: function(component, event, helper) {
        component.set("v.isSpinner",true);
    },
    
    hideSpinner: function(component, event, helper) {
        component.set("v.isSpinner",false);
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
    
    // Accounr CAT CARD Chanages
    addressTypeOnchange : function(component, event, helper){
        let selectedVal = event.getParam("value");
        helper.handleActiveContactsAndAccounts(component, selectedVal);
    }
})