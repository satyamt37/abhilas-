window._GCUtility = (function() {
    return {
        getBrowserLanguageLocale: function() {
            return navigator.language;
        },
		getURLParamValue: function(paramName){
			var paramValue = null;
			var pageURL = decodeURIComponent(window.location.search.substring(1));
			
			var queryParameterPairs = pageURL.split('&');
			var queryParameterPair;
			var i;
			
			if(queryParameterPairs.length){
				for (i = 0; i < queryParameterPairs.length; i++) {
					queryParameterPair = queryParameterPairs[i].split('=');
					if (queryParameterPair[0] === paramName) {
						paramValue = queryParameterPair[1] === undefined ? null : queryParameterPair[1];
						break;
					}
				}
			}
			return paramValue;
		},
		getURLParams: function(){
        	return decodeURIComponent(window.location.search.substring(1));
		},
		getURLPathName: function(){
        	return decodeURIComponent(window.location.pathname);
		},
		getCurrentPage: function(){
        	var currentPage = null;
        	var previousPart = null;
        	var currentPath = decodeURIComponent(window.location.pathname);

        	var pathParts = currentPath.split('/');
        	if(pathParts.length && pathParts.length > 0){
				for (var key in pathParts){
					// the page name is the path part right after the s in a community
					if(previousPart == 's'){
						currentPage = pathParts[key];
						break;
					}
					previousPart = pathParts[key];
				}
			}

			return currentPage;
		},
		setCookie: function (name,value,days) {
			var expires = "";
			if (days) {
				var date = new Date();
				date.setTime(date.getTime() + (days*24*60*60*1000));
				expires = "; expires=" + date.toUTCString();
			}
			document.cookie = name + "=" + (value || "")  + expires + "; path=/";
		},
		getCookie: function (name) {
			var nameEQ = name + "=";
			var ca = document.cookie.split(';');
			for(var i=0;i < ca.length;i++) {
				var c = ca[i];
				while (c.charAt(0)==' ') c = c.substring(1,c.length);
				if (c.indexOf(nameEQ) == 0) return c.substring(nameEQ.length,c.length);
			}
			return null;
		},
		eraseCookie: function (name) {   
			document.cookie = name+'=; Max-Age=-99999999;';  
		},
		getLocale: function(urlLocale, browserLocale, cookieLocale){
        	console.log(urlLocale + browserLocale + cookieLocale);
        	if(urlLocale){
        		return urlLocale.replace('-', '_');
			}
			else if(cookieLocale){
				return cookieLocale.replace('-', '_');
			}
			else if(browserLocale){
        		return browserLocale.replace('-', '_');
			}
			return null;
		},
		getLocale: function(urlLocale, userLocale){
			if(urlLocale){
				return urlLocale.replace('-', '_');
			}
			else if(userLocale){
				return userLocale.replace('-', '_');
			}
			return null;
		},
		getLanguage: function(locale){
			var languageCode = '';
			if (locale.includes('_')) {
				var locale1 = locale.split('_');
				languageCode = locale1[0].toLowerCase();
			}
			else {
				languageCode = locale.toLowerCase();
			}
			return languageCode;
		},
		getCountry: function(locale){
			var countryCode = '';
			if (locale.includes('_')) {
				var locale1 = locale.split('_');
				countryCode = locale1[1].toUpperCase();
			}
			else {
				countryCode = locale.toUpperCase();
			}
			return countryCode;
		},
    };
}());