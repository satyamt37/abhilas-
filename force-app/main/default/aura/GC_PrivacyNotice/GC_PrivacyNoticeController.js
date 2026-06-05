({
	/*init : function(component, event, helper) {
        var paramsStr = window.location.search;
        var paramsArr;
        var param;
        var country;
        if(paramsStr != null){
            if(paramsStr.includes('language=')){
                           paramsArr = window.location.search.split('=');
                if(paramsArr.length > 1){
        			param = paramsArr[1];
                    console.log('param: ' + param);
                }
            }
        }
     
		var getInitializationData = component.get('c.getPrivacyNoticeData');
        getInitializationData.setParams({ languageParam : param });
        getInitializationData.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            if(results.isSuccess){
                component.set('v.privacynotice', results.privacynotice);                         
            }
            else{
                helper.showError(results.errorMessage);
            }
        })
        $A.enqueueAction(getInitializationData);
	},*/
    
    
})