({
  /* ==================== start your code here ==================== */

  doInitialisation: function (component, event, helper) {
    //debugger;
    var accountType = component.get("v.quoteWrapper.selectedAccountForm");
    if (
      accountType === undefined ||
      accountType === null ||
      accountType === ""
    ) {
      component.set("v.quoteWrapper.selectedAccountForm", "existing");
    }

    component.set(
      "v.quoteWrapper.account",
      helper.createAccount(component, event, helper)
    );

    if ($A.get("$SObjectType.CurrentUser.Email").includes("dinesh")) {
      //helper.setDefaultValues(component, event, helper);
    }
  },

  fillupValues: function (component, event, helper) {
    var account = component.get("v.quoteWrapper.account");
      
    component.set(
      "v.quoteWrapper.account",
      helper.createAccount(component, event, helper)
    );
    component.set("v.quoteWrapper.account.Name", account.Name);
    component.set(
      "v.quoteWrapper.account.BillingAddress",
      account.BillingAddress
    );
      component.set(
      "v.quoteWrapper.account.Federation_Id__c",
      account.Federation_Id__c
    );
  },

  setDefaultValues: function (component, event, helper) {
    //debugger;
    let quoteWrapper = component.get("v.quoteWrapper");
    quoteWrapper.selectedAccountForm = "new";
    quoteWrapper.account.Name = "new account";
    quoteWrapper.contactName = "new Contact";
    component.set("v.quoteWrapper", quoteWrapper);
  },

  allFieldsValid: function (component, event, helper) {
    var formInputs = [];
    var allFormInputs = component.find("createNewQuote");
    if (Array.isArray(allFormInputs)) {
      formInputs = allFormInputs;
    } else {
      formInputs.push(allFormInputs);
    }
    var currentState = component.get("v.disableModelInput");
    var disableModel = true;
    if (currentState) {
      component.set("v.disableModelInput", false);
    } else {
      disableModel = false;
    }

    var allValid = formInputs.reduce(function (validSoFar, inputCmp) {
      inputCmp.showHelpMessageIfInvalid();
      return validSoFar && inputCmp.get("v.validity").valid;
    }, true);
    if (disableModel) {
      component.set("v.disableModelInput", true);
    }

    return allValid;
  },

  isSearchTextValid: function (component, event, helper) {
    var searchValue = component.get("v.searchValue");
    if (
      searchValue === undefined ||
      searchValue === null ||
      searchValue.trim() === ""
    ) {
      return false;
    }
    if (searchValue.length < 2) {
      return false;
    }

    return true;
  },

  showErrorToast: function (component, title, message) {
    var toastFunction = component.get("v.quoteWrapper.showToast");
    if (toastFunction) {
      toastFunction(component, title, message);
    }
  },

  showAccountPopup: function (component, searchText) {
    var searchPopup = component.find("accountSearchModalComponent");
    searchPopup.showSearchAccountPopup(component, searchText);
  },

  createAccount: function (component, event, helper) {
    var account = {
      sobjectType: "account",
      Name: "",
      BillingAddress: "",
        Federation_Id__c:""
    };

    return account;
  },

  getControlByName: function (component, controlName) {
    var formInputs = [];
    var allFormInputs = component.find("fieldId");
    if (Array.isArray(allFormInputs)) {
      formInputs = allFormInputs;
    } else {
      formInputs.push(allFormInputs);
    }

    for (var i = 0; i < formInputs.length; i++) {
      var control = formInputs[i];
      if (control.get("v.name") === controlName) {
        return control;
      }
    }
    return null;
  }

  /* ==================== end your code here ==================== */
});