({
	  showSuccessToast : function(component, event, helper,msg) {
        var toastEvent = $A.get("e.force:showToast");
        
        toastEvent.setParams({
            title : 'Success Toast Message',
            message: msg,
            duration:' 15000',
            key: 'info_alt',
            type: 'success'
        });
        toastEvent.fire();
    },
    showErrorToast : function(component, event, helper,msg) {
//        alert('show toast=='+msg);
        debugger;
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Error',
            message:msg,
            duration:'15000',
            key: 'info_alt',
            type: 'error',
            mode:'dismissible'
        });
        toastEvent.fire();
    }
})