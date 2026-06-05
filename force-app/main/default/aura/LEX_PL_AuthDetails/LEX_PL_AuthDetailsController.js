({  
    /*
     * function onRecordLoaded
     * 		Handles setting the cookie with the auth token value now that
     * 		we have access to it. Need to wait to call the update function
     * 		until the force:hasRecord has completed loading. That's why 
     * 		this is when recordUpdated instead of in an onInit handler.
     */
    onRecordLoaded : function(component, event, helper) {
        var authToken = helper.getCookie('authToken');
        //alert('authToken value '  + authToken);
        if(authToken != null){
            if(authToken == "grabtoken."){
                // already did the call; now set the cookie
                var redirectURL = helper.handleAuthCookie(window.location); 
                //alert("the asset is" +  component.get("v.assetRecord"));
                helper.updateStatusFunc(component, event, helper, redirectURL);                
            }else{
                // nothing to do
            }
        }
    },
})