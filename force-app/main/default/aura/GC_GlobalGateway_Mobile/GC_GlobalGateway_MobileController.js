({
    loadCountries: function(component, event, helper) {
        helper.loadCountries(component, event, helper, function () {
            var clocaleCookie = _GCUtility.getCookie('localeCookie');
            if(!clocaleCookie) {
                //component.set("v.isOpen", true);
            }
        });
    },
    
    /* MODAL FUNCTIONS */
  /*  openLanguageModal: function(component, event, helper) {
        component.set("v.isOpen", true);
    },
    closeLanguageModal: function(component, event, helper) {
        component.set("v.isOpen", false);
    },*/
})