({
    doInit: function(component, event, helper) {
        // Name of the current region
        var region = component.get("v.region");
        var map = component.get("v.map");
        // Get an array of the contries from the map using the region as the key
        var countries = (map[region] || []).sort(function (a, b) {
            return a.countryName > b.countryName ? 1 : -1;
        });
        component.set("v.countries", countries);
    },

    setLocaleCookie: function(component, event, helper) {
        var selectedItem = event.currentTarget;

        // set the locale cookie
        var lang = selectedItem.dataset.record;
        var clocaleCookie = _GCUtility.setCookie('localeCookie', lang, 9999999);

        // set the country code cookie
        var countryCode = selectedItem.dataset.countrycode;
		var cCountryCookie = _GCUtility.setCookie('countryCookie', countryCode, 9999999);

        // get all the current url params
        var urlParams = decodeURIComponent(_GCUtility.getURLParams()).split('&');
        var additionalParams = '';
        for(var i = 0; i < urlParams.length; i++){
            // pull all but the language parameter to append to the new url
            if(urlParams[i].indexOf('language') === -1){
                additionalParams = additionalParams.concat('&'+urlParams[i]);
            }
        }

        // navigate using window.location since there's no way to pass url params to forceCommunity:setActiveLanguage
        var url = window.location.origin + window.location.pathname + '?language='+lang + additionalParams;
        var finalUrl = encodeURI(url);
        window.location = finalUrl;

        /*$A.get("e.forceCommunity:setActiveLanguage").setParams({
            language: lang
        }).fire();*/
    },
})