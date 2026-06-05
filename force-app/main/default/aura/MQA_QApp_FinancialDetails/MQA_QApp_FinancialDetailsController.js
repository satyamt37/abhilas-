/**
 * @author  dbacher, salesforce.com
 * @date    1/17/19
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 1/17/19     dbacher
 */
({
  init: function (component, event, helper) {
    console.log("In MQA_QApp_FinancialDetails page:");
    console.log(component.get("v.quoteWrapper"));
  },

  nextSection: function (component, event, helper) {
    try {
      helper.UpdatePercentAndAmountFields(component);
      if (helper.isValid(component)) {
        var nextSection = component.getEvent("calculateQuoteResult");
        nextSection.fire();
      }
    } catch (error) {
      console.logError(error);
    }
  },

  cancelSection: function (component, event, helper) {
    var cancelSection = component.getEvent("cancelSection");
    cancelSection.fire();
  },

  handleSectionToggle: function (cmp, event) {
    var openSections = event.getParam("openSections");

    if (openSections.length === 0) {
      cmp.set("v.activeSectionsMessage", "All sections are closed");
    } else {
      cmp.set(
        "v.activeSectionsMessage",
        "Open sections: " + openSections.join(", ")
      );
    }
  },

  scrollTop: function (component, helper, event) {
    window.scroll({
      top: 0,
      left: 0,
      behavior: "smooth"
    });
  },

  previousSection: function (component, event, helper) {
    var previousSection = component.getEvent("previousSection");
    previousSection.fire();
  }

  // ========================  code ends here ========================
});