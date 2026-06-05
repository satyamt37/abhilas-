({
    doAction: function(component, event, helper) {
        var event = component.getEvent('doAction');
        event.fire();
    },
    
    hideModal: function(component, event, helper) {
        if(component.get('v.isCancelAction')){
            var event = component.getEvent('cancelAction');
            event.fire();
        }
        component.set('v.showModal',false)
    }
})