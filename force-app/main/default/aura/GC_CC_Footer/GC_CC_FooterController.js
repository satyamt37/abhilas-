({
  doInit: function (component, event, helper) {
    helper.checkConsoleLog(component, event, helper);
    helper.loadFooterData(component, event, helper);
    helper.getMarketingPreferences(component, event, helper);
    helper.getCountrySettings(component, event, helper);
    helper.getManagePersonalInformation(component, event, helper);
    helper.getGiveFeedbackLink(component, event, helper);
    helper.getPrivacyLink(component, event, helper);
    
    function endChat() {
      const manager = window.manager;
      const { channelSid } = manager.store.getState().flex.session;
      if (channelSid) {
        var action = component.get("c.customerEndChat");
        action.setParams({ chatSid: channelSid.toString() });
        action.setCallback(this, function (response) {
          var state = response.getState();
          if (state === "SUCCESS") {
            endchatData = response.getReturnValue();
          }
        });
        $A.getCallback(function () {
          $A.enqueueAction(action);
        })();
      }
    }
    function isIOS() {
			const regex = /(iPhone)/i;
      const regex2 = /(Macintosh)/i;
      const regex3 = /(Mobile)/i;            
      var cond1 = regex.test(navigator.userAgent);
      var cond2 = regex2.test(navigator.userAgent);
      var cond3 = regex3.test(navigator.userAgent);
			return (cond1 || (cond2 && cond3));
    }
        console.log('is ios? ', isIOS())
    if (isIOS()){
      component.set("v.isIOS", true);
      component.set("v.trackingToolTip", true);
    }
    window.addEventListener("trackingToolTip", (e) => {
      if(e.detail == 'disabled')
        component.set("v.trackingToolTip", false);
    });
    // Added year by DP for userstory 3557
    var current_date = new Date();
    var year = current_date.getFullYear();
    component.set("v.todayYear", year + " ");

    //  helper.checkCookieStatus(component, event, helper);
  },
  
  backToForm: function (component, event, helper) {
   const entryPointButton = document.getElementsByClassName('css-nbntra')[0];
   setTimeout(() => {
      entryPointButton.click();
      setTimeout(() => {
         entryPointButton.click();
         setTimeout(() => {
            entryPointButton.click();
            setTimeout(() => {
               entryPointButton.click();
            }, 0)
         }, 0)
      }, 0);
   }, 0)
  },
   
  minimizeChatWindow: function (component, event, helper) {
    const entryPointButton = document.getElementsByClassName('css-nbntra')[0];
    entryPointButton.click();
  },
  initializeTwilioWebchat: function (component, event, helper) {
    
    var action = component.get("c.getWebchatData");
    var webchatData={metaConfig:{}};
    action.setCallback(this, function (response) {
      var state = response.getState();
      if (state === "SUCCESS") {
        //var startTime = 0;
        //var endTime = 23;
        webchatData = response.getReturnValue();
        console.log('webchat data ', webchatData);
        if (helper.isWebchatAllowed(component, event, helper, webchatData)) {
          console.log('calling helper ');
          helper.startWebchat(component, event, helper, webchatData);
        }
        
      } else {
      }
    });
    $A.getCallback(function () {
      $A.enqueueAction(action);
    })();
  
  },
  sanitizeUrl: function (cmp, event, helper) {
    var el = document.createElement("a");
    el.href =
      "getParam" in event
        ? event.getParam("value")
        : cmp.get("v.privacyStatementLink");
    if (el.protocol !== "https:") {
      cmp.set("v.privacyStatementLink", " ");
    }
    el.href =
      "getParam" in event
        ? event.getParam("value")
        : cmp.get("v.dataPrivacyURL");
    if (el.protocol !== "https:") {
      cmp.set("v.dataPrivacyURL", " ");
    }
  }
});