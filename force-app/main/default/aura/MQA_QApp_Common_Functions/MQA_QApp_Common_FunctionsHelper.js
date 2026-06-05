({
    /* ==================== Start of code ========================= */

    showToast : function(title,message,type,mode) {
    let resultsToast = $A.get("e.force:showToast");
    if(!mode) mode = "dismissible";            
    let params = { "title": title, "message": message , "mode": mode, "type" : type};
    //console.log('AuraUtils showToast params', params);
    resultsToast.setParams(params);
    resultsToast.fire();
},
    
    showErrorToast : function(component) {
    var params = component.showErrorToast.arguments;
        
    if (params) {
        var title = params[0];
        var message = params[1];
        var type = params[2] || "error";
        var mode = params[3] || "dismissible";
        component.helper.showToast(title,message,type,mode);
    }
 },

    showSuccessToast : function(component) {
    var params = component.showSuccessToast.arguments;
        
    if (params) {
        var title = params[0];
        var message = params[1];
        var type = params[2] || "success";
        var mode = params[3] || "dismissible";
        component.helper.showToast(title,message,type,mode);
    }
 },

     /* ==================== End of code ========================= */
    
})