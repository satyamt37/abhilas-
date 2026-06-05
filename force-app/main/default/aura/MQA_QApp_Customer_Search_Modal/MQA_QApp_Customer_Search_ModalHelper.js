({
    setColumns: function (component, event, helper) {
        var countryCode = component.get("v.userCountryCode");
        if(countryCode !=null && countryCode != 'FR' ){
            
            component.set("v.columns", [
                {
                    sortable: false,
                    label: "account id",
                    fieldName: "id__c",
                    type: "ID",
                    typeAttributes: {
                        class: "slds-hidden"
                    },
                    
                    sortable: false,
                    label: $A.get("$Label.c.GC_OCA_Dealer_Email_Business_Name"),
                    fieldName: "AccountName__c",
                    type: "string"
                },
                //Userstory11061 SP
                {
                    sortable: false,
                    label: "Account Type",
                    fieldName: "accountType__c",
                    type: "String",
                    typeAttributes: {
                        class: "slds-hidden"
                    },
                    
                    sortable: false,
                    label: $A.get("$Label.c.GC_OCA_Account_Type"),
                    fieldName: "accountType__c",
                    type: "string"
                },
                //Userstory11061 SP changes end
                {
                    sortable: false,
                    label: "BillingAddress",
                    fieldName: "Address__c",
                    type: "String",
                    typeAttributes: {
                        class: "slds-hidden"
                    },
                    
                    sortable: false,
                    label: $A.get("$Label.c.GC_OCA_Previous_Street"),
                    fieldName: "Address__c",
                    type: "string"
                },
                {
                    type: "button",
                    sortable: false,
                    typeAttributes: {
                        label: $A.get("$Label.c.MQA_QApp_Select"),
                        name: "Select",
                        disabled: false,
                        title: $A.get("$Label.c.MQA_QApp_Select"),
                        value: "Select",
                        iconPosition: "right",
                        class: "slds-align_absolute-center"
                    }
                }
                //SP - end
            ]);
        }
        else
        {
            component.set("v.columns", [
                {
                    sortable: false,
                    label: "account id",
                    fieldName: "id__c",
                    type: "ID",
                    typeAttributes: {
                        class: "slds-hidden"
                    },
                    
                    sortable: false,
                    label: $A.get("$Label.c.GC_OCA_Dealer_Email_Business_Name"),
                    fieldName: "AccountName__c",
                    type: "string"
                },
                //Userstory11061 SP
                {
                    sortable: false,
                    label: "Account Type",
                    fieldName: "accountType__c",
                    type: "String",
                    typeAttributes: {
                        class: "slds-hidden"
                    },
                    
                    sortable: false,
                    label: $A.get("$Label.c.GC_OCA_Account_Type"),
                    fieldName: "accountType__c",
                    type: "string"
                },
                //Userstory11061 SP changes end
                {
                    sortable: false,
                    label: "BillingAddress",
                    fieldName: "Address__c",
                    type: "String",
                    typeAttributes: {
                        class: "slds-hidden"
                    },
                    
                    sortable: false,
                    label: $A.get("$Label.c.GC_OCA_Previous_Street"),
                    fieldName: "Address__c",
                    type: "string"
                },
                {
                    
                    typeAttributes: {
                        class: "slds-hidden"
                    },
                    
                    sortable: false,
                    label: $A.get("$Label.c.MQA_Siren"),
                    fieldName: "FederationID__c",
                    type: "string"
                },
                {
                    type: "button",
                    sortable: false,
                    typeAttributes: {
                        label: $A.get("$Label.c.MQA_QApp_Select"),
                        name: "Select",
                        disabled: false,
                        title: $A.get("$Label.c.MQA_QApp_Select"),
                        value: "Select",
                        iconPosition: "right",
                        class: "slds-align_absolute-center"
                    }
                }
                //SP - end
            ]);  
        }
    },
    
    resetValues: function (component, event, helper) {
        var account = component.get("v.quoteWrapper.account");
        if (!account) {
            component.set(
                "v.quoteWrapper.account",
                helper.createAccount(component, event, helper)
            );
        }
        component.set("v.searchValue", null);
        component.set("v.disableModelInput", true);
    },
    
    createAccount: function (component, event, helper) {
        return {
            sobjectType: "account",
            Name: "",
            BillingAddress: ""
        };
    },
    
    
    buildData: function(result) {
        //debugger;
        //console.log(result);
        try {
            //Userstory 11446 SP
            for (var i = 0; i < result.length; i++) {
                let accountType = result[i].accountType__c;
                if(accountType == 'Prospect Account Type' ){
                    result[i].accountType__c = 'Prospect Account';
                }
                else if(accountType == 'Unison Customer Account Type' || accountType == 'Customer Account Type'){
                    result[i].accountType__c = 'Customer Account';
                }
                    else if(accountType == 'Commercial Account Type' ){
                        result[i].accountType__c = 'Commercial Account';                
                    }
            }
           
    } catch (ex) {
        alert(ex);
    }
      return result;
  },
    
});