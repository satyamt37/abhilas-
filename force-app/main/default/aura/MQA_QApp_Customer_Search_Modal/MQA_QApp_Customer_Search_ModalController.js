({
  init: function (component, event, helper) {
    helper.resetValues(component, event, helper);
    helper.setColumns(component, event, helper);
  },

  showSearchAccountPopup: function (component, event, helper) {
    //fetch the accounts be displayed
     //SP 
    var accountListAction = component.get("c.getAccounts");
       //SP - END
    accountListAction.setParams({
      searchTerm: component.get("v.searchValue")
    });
    accountListAction.setCallback(this, function (response) {
      var state = response.getState();
      if (state === "SUCCESS") {
        var result = response.getReturnValue();
        if (result) {
          component.set("v.accountList", helper.buildData(result));
          component.set("v.showSearchModal", true);
        } else {
          var raiseToast = component.get("v.quoteWrapper.showToast");
          raiseToast(
            $A.get("$Label.c.GP_Error"),
            response.getReturnValue().message
          );
        }
      }
    });
    //component.set("v.savingForm", true);
    $A.enqueueAction(accountListAction);
    helper.setColumns(component, event, helper);
  },

  handleRowAction: function (component, event, helper) {
    var action = event.getParam("action").name;
    if (action != "Select") {
      return;
    }

    var parentComponent = component.getComponentValueProvider();
    var account = parentComponent.get("v.quoteWrapper.account");
    if (!account) {
      account = helper.createAccount(component, event, helper);
      parentComponent.set("v.quoteWrapper.account", account);
    }
    var row = event.getParam("row");
      //SP 
    parentComponent.set("v.quoteWrapper.account.Id", row.id__c);
    parentComponent.set("v.quoteWrapper.account.Name", row.AccountName__c);
    parentComponent.set(
      "v.quoteWrapper.account.BillingAddress",
      row.Address__c
    );
      //SP - END

    component.set("v.showSearchModal", false);
    component.set("v.disableModelInput", true);
    component.set("v.searchValue", "");
  },

  closeModal: function (component, event, helper) {
    component.set("v.showSearchModal", false);
    component.set("v.searchValue", "");
    //component.getComponentValueProvider().find('searchInput').set("v.variant", "label-hidden");
    var parentComponent = component.getComponentValueProvider();
    var account = parentComponent.get("v.quoteWrapper.account");
    if (!account) {
      account = helper.createAccount(component, event, helper);
      parentComponent.set("v.quoteWrapper.account", account);
    }
    parentComponent.set("v.quoteWrapper.account.Name", "");
    parentComponent.set("v.quoteWrapper.account.BillingAddress", null);
  },

});