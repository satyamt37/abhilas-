/**
 * @author  dbacher, salesforce.com
 * @date    8/21/18
 * @group
 *
 * @description
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date        Developer        Description
 * -----------------------------------------------------------------------------
 * 8/21/18     dbacher          US499
 */
({
  doInit: function (component, event, helper) {
    var urlLocale = _GCUtility.getURLParamValue("language");
    var cookieLocale = _GCUtility.getCookie("localeCookie");

    var currentLocale = _GCUtility.getLocale(urlLocale, null, cookieLocale);
    var action = component.get("c.init");
    action.setParams({
      language: currentLocale
    });
    action.setCallback(this, function (response) {
      var state = response.getState();
      if (state === "SUCCESS") {
        var returnVal = response.getReturnValue();
        component.set("v.currentSettings", returnVal.currentSettings);
        component.set("v.currentUser", returnVal.currentUser);
        component.set("v.menuData", returnVal);
        component.set("v.catURL", returnVal.catURL);

        if (
          returnVal.currentSettings.GC_Disable_Dealer_Notifications__c ==
            true &&
          returnVal.isDealerUser == true
        ) {
          component.set("v.disableNotifications", true);
        }
      }
      /*console.log(
        "currentSettings checkbox: " +
          returnVal.currentSettings.GC_Disable_Dealer_Notifications__c
      );
      console.log("isDealer: " + JSON.stringify(returnVal.isDealerUser));
      console.log(
        "currentSettings customer access disabled: " +
          returnVal.currentSettings.GC_Disable_Customer_Access__c
      );*/
    });
    $A.enqueueAction(action);

    // MCF UI: princmr - remove dropdownPlacement styling for tablet devices
    var device = $A.get("$Browser.isTablet");
    if (device) {
      var cmpActionMenu = component.find("actionMenu");
      $A.util.removeClass(cmpActionMenu, "dropdownPlacement");
    }

    var element = document.querySelector(".selfServiceProfileMenuTrigger");
    element.addEventListener("focus", addClass);
    element.addEventListener("blur", removeClass);
    function addClass() {
      var element = document.querySelector("span#userIcon");
      //console.log("Elements:", element);
      if (element.classList.contains("active")) {
        //console.log("Applying class");
        element.classList.add("tab-focused");
      }
    }
    function removeClass() {
      var element = document.querySelector("span#userIcon");
      //console.log("Elements:", element);
      if (element.classList.contains("tab-focused")) {
        //console.log("remove class");
        element.classList.remove("tab-focused");
      }
    }
  },

  handleSelect: function (component, event, helper) {
    var selectedMenuItemValue = event.getSource().getLocalId();

    helper.navigateToURL(component, selectedMenuItemValue);
  },

  logoutSelect: function (component, event, helper) {
    const manager = window.manager;
    window.location = component.get("v.menuData.logoutURL");
    var log12 = component.get("v.menuData.logoutURL");

    if (manager) {
      const flexSession = manager.store.getState().flex.session;
      let channelSid;
      if (flexSession) {
        channelSid = flexSession.channelSid;
      }

      var action = component.get("c.customerEndChat");
      action.setParams({ chatSid: channelSid });
      action.setCallback(this, function (response) {
        var state = response.getState();
        if (state === "SUCCESS") {
          endchatData = response.getReturnValue();
        }
      });
    }
    $A.getCallback(function () {
      $A.enqueueAction(action);
    })();

    // DE190 - navigateToURL was opening logout in a new tab -- switch to window.location
    //helper.navigateToURL(component,  component.get("v.menuData.logoutURL"));
  },
  internallogoutSelect: function (component, event, helper) {
    window.location = component.get("v.menuData.internallogoutURL");
  },

  loginSelect: function (component, event, helper) {
    window.location = component.get("v.menuData.loginURL");
  },

  dealerSecurityURL: function (component, event, helper) {
    var securityURL = component.get("v.menuData.dealerSecurityURL");
    helper.navigateToURL(component, securityURL);
  },

  navigate: function (component, event, helper) {
    var pageLink = event.currentTarget.getAttribute("data-page-link");
    helper.navigateToURL(component, pageLink);
  },

  caturl: function (component, event, helper) {
    //var GC_Cat_comURL = $A.get("$Label.c.GC_Cat_comURL");
    var GC_Cat_comURL = component.get("v.catURL");
    //console.log("GC_Cat_comURL@@@" + GC_Cat_comURL);

    helper.navigateToURL(component, GC_Cat_comURL);
    //console.log("caturl");
  }

  /*focused : function(component, event, helper){
        var element = document.querySelector("span#userIcon");
        console.log('Elements:', elements);
        if(element.classList.contains('active')){
            console.log('Applying class');
            element.classList.add('tab-focused');            
        }        
    },
    /*lostfocus :function(component, event, helper){
        var element = document.querySelector("span#userIcon");
        console.log('Elements:', elements);
        if(element.classList.contains('tab-focused')){
            console.log('remove class');
            element.classList.remove('tab-focused');            
        }        
    }*/
});