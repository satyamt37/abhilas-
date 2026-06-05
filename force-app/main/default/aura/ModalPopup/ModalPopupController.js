({
    doInit: function(component, event, helper) 
    {
       
       component.set("v.isOpen", true);
                
    },
    openModel: function(component, event, helper) {
        // Set isModalOpen attribute to true
        component.set("v.isOpen", true);
    },
    
    Decline: function(component, event, helper, datalayer) {
        //var consentCookie = _GCUtility.setCookie('cookie-consent-status', 'declined');
        document.cookie = "cookie-consent-status" + "=" +  'declined' + ";path=/; ";
        //console.log('!!!!!!!!!!!!!!!!');
        //console.log(document.cookie);
        component.set("v.isOpen", false);
        dataLayer.push({'event': 'cookieConsent', 'cookieConsentStatus': 'deny'   });
        var action = component.get("c.updateCookieConsent");
        action.setParams({
            "status" : "declined"
        })
        //helper.gtmhelper(window,document,'script','dataLayer','GTM-WPHQGXD');
        $A.enqueueAction(action);
    },
    
    Accept: function(component, event, helper, datalayer) {
        //var consentCookie = _GCUtility.setCookie('cookie-consent-status', 'accepted');
        document.cookie = "cookie-consent-status" + "=" +  'accepted' + ";path=/; ";
        component.set("v.isOpen", false);
        dataLayer.push({'event': 'cookieConsent', 'cookieConsentStatus': 'allow'   });
        //helper.gtmhelper(window,document,'script','dataLayer','GTM-WPHQGXD');
        var action = component.get("c.updateCookieConsent");
        action.setParams({
            "status" : "accepted"
        })
        $A.enqueueAction(action);
    },
    
    /*Implied: function(component, event, helper, datalayer) {
        //var consentCookie = _GCUtility.setCookie('cookie-consent-status', 'implied');
        document.cookie = "cookie-consent-status" + "=" +  'implied' + ";path=/; ";
        component.set("v.isOpen", false);
        dataLayer.push({'event': 'cookieConsent', 'cookieConsentStatus': 'implied'   });
        //helper.gtmhelper(window,document,'script','dataLayer','GTM-WPHQGXD');
        var action = component.get("c.updateCookieConsent");
        action.setParams({
            "status" : "implied"
        })
        $A.enqueueAction(action);
    },*/
    
    
})