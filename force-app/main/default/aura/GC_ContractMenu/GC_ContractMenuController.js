({
  loadMenuItems: function(component, event, helper) {
      var contractId = _GCUtility.getURLParamValue('contractId');
      if (contractId != null) {
          component.set("v.recordId",contractId);
      }
      helper.loadMenuItems(component, event, helper);
  },
  onClick : function(component, event, helper) {
    var pageLink = event.currentTarget.getAttribute("data-menu-item-link");
    var urlEvent = $A.get("e.force:navigateToURL");

   	urlEvent.setParams({ "url" : pageLink });
    urlEvent.fire();
  },
  goToLink: function(component, event, helper) {
    var pageLink = component.find('contractMobileMenu').get('v.value');
    var urlEvent = $A.get("e.force:navigateToURL");
   	urlEvent.setParams({ "url" : pageLink });
    urlEvent.fire();
  }
})