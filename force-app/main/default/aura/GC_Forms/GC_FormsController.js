({
	init : function(component, event, helper) {
		helper.getAttachments(component);
        helper.getCatCardAttachments(component, event);
        helper.getDocOptions(component);
        helper.getLocale(component);
        helper.getGtmInfo(component);
	},
    onChange : function(component, event, helper) {
        helper.getAttachments(component, event);
        helper.getCatCardAttachments(component, event);
    }
    
})