({
    checkValidity: function (component, event, helper) {        
        var EncryptEvent = component.getEvent('encryptReady');
        var allValid = (component.find('directdebitdata') || []).reduce(function (validSoFar, inputCmp) {
            //inputCmp.showHelpMessageIfInvalid();
            return validSoFar && inputCmp.get('v.validity').valid;
        }, true);
        console.log('allValid', allValid);
        if (allValid){
            EncryptEvent.setParams({'success' : true });
            EncryptEvent.fire();
        }else{
            EncryptEvent.setParams({'success' : false });
            EncryptEvent.fire();}
        return allValid;
    }
})