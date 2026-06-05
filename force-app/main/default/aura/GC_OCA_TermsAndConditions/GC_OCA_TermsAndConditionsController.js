({
    init: function (component, event, helper) {
        var oca = component.get('v.ocaRegistration');
		var getInitializationData = component.get('c.getInitializationDataFromTermsAndCond');		
        //console.log('oca is joint App = ' + oca.isJointApp__c);
        if (oca.isJointApp__c == true){
            component.set('v.displayDealerTcs', true);
        }
        //console.log('display jointapp ' + component.get('v.displayDealerTcs'));
        let isCatCard = component.get('v.isCatCard');
        var getFrenchTabVal = component.get('v.isFrenchTabClicked1');
        if(getFrenchTabVal == true){
            var locale = 'fr_CA';
        }
        else {
            var locale = '';
        }
        ////console.log(oca.Id,oca.id);
        getInitializationData.setParams({
            dealerId: null,
            locale: locale,
            isCatCard: isCatCard,
            OcAId: oca.Id
        });
        
        getInitializationData.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            //console.log('after call');
            if(results.isSuccess){    
                           
                component.set('v.tcs', results.tcs);
                if (results.isDealerSuccess == true){
                    component.set('v.dealerTcs', results.dealerTcs);
                    component.set('v.displayDealerTcs', true);
                }else{
                    component.set('v.displayDealerTcs', false);
                }
                
            }
            else{
                helper.showError(results.errorMessage);
            }
        })
        $A.enqueueAction(getInitializationData);
	},
   
})