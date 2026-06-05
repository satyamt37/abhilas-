({	
    nextSectionHelper : function(component, event, signSubmitValid) {
        //console.log('in helper next section reveiw', component.get('v.ocaRegistration.isReviewed__c'));
        // For Next Section
        var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
            inputCmp.showHelpMessageIfInvalid();
            return validSoFar && inputCmp.get('v.validity').valid;
        }, true);
    
        if (allValid) {  
        
        if(signSubmitValid == true){
            component.set('v.isSubmitButtonPressed',true);
        }
            var nextSection = component.getEvent("nextSection");
            nextSection.fire();
        } else {
            var resultsToast = $A.get("e.force:showToast");
            resultsToast.setParams({
                "type": "error",
                "mode": "sticky",
                "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                "message": $A.get("$Label.c.GC_OCA_Invalid_Form_Error_Message")
            }); 
            resultsToast.fire();
            // Close the action panel
            var dismissActionPanel = $A.get("e.force:closeQuickAction");
            dismissActionPanel.fire();
        }
    },
    getShippingStreetAddressForMX: function(component,event,helper){
       // console.log('im in getshipping sddress for mx');
        var streetAddress = component.get('v.ocaRegistration.Account__r.ShippingStreet');
        if(component.get('v.ocaRegistration.Account__r.ShippingStreet') == undefined){
            component.set("v.shippingStreetAddress", '');
            component.set("v.shippinghouseNumberExternal",'');
            component.set("v.shippinghouseNumberInternal", '');
            component.set("v.shippingNeighborhoodVal",'');
        }else{
        var splitValues = streetAddress.split(';');
       // console.log('im in getshipping sddress for mx'+splitValues[3]);

        if(splitValues[0]!= undefined || splitValues[0]!= ''|| splitValues[0]!= null)
        {
            component.set("v.shippingStreetAddress", splitValues[0]);  
        }
        else{
            component.set("v.shippingStreetAddress", ''); 
        }
        if(splitValues[1]!= undefined || splitValues[1]!= ''|| splitValues[1]!= null)
        {
            component.set("v.shippinghouseNumberExternal", splitValues[1]);  
        }
        else{
            component.set("v.shippinghouseNumberExternal", ''); 
        }
        if(splitValues[2]!= undefined || splitValues[2]!= ''|| splitValues[2]!= null ||  splitValues[2]!= '#NA')
        {
            component.set("v.shippinghouseNumberInternal",  splitValues[2] == '#NA' ? '' : splitValues[2]);  
        }
        else{
            component.set("v.shippinghouseNumberInternal", ''); 
        }
        if(splitValues[3]!= undefined && splitValues[3]!= ''&& splitValues[3]!= null)
        {
            component.set("v.shippingNeighborhoodVal", splitValues[3]);  
        }
        else{
           // component.set("v.shippingNeighborhoodVal", ''); 
          // console.log('im in getshipping sddress for mx 68');

           component.set("v.shippingNeighborhoodVal", splitValues[2]);  
           component.set("v.shippinghouseNumberInternal", ''); 
        }
        }
    },
    getBillingStreetAddressForMX: function(component,event,helper){
        //console.log('im in getbilling sddress for mx');
        var streetAddress = component.get('v.ocaRegistration.Account__r.BillingStreet');
        if(component.get('v.ocaRegistration.Account__r.BillingStreet') == undefined){
            component.set("v.billingStreetAddress", '');
            component.set("v.billinghouseNumberExternal",'');
            component.set("v.billinghouseNumberInternal", '');
            component.set("v.billingNeighborhoodVal",'');
        }else{
        var splitValues = streetAddress.split(';');
        console.log('im in getbilling sddress for mx'+splitValues);
        if(splitValues[0]!= undefined || splitValues[0]!= ''|| splitValues[0]!= null)
        {
            component.set("v.billingStreetAddress", splitValues[0]);  
        }
        else{
            component.set("v.billingStreetAddress", ''); 
        }
        if(splitValues[1]!= undefined || splitValues[1]!= ''|| splitValues[1]!= null)
        {
            component.set("v.billinghouseNumberExternal", splitValues[1]);  
        }
        else{
            component.set("v.billinghouseNumberExternal", ''); 
        }
        if(splitValues[2]!= undefined || splitValues[2]!= ''|| splitValues[2]!= null  || splitValues[2]!= '#NA')
        {
            component.set("v.billinghouseNumberInternal", splitValues[2] == '#NA' ? '' : splitValues[2]);  
        }
        else{
            component.set("v.billinghouseNumberInternal", ''); 
        }
        if(splitValues[3]!= undefined && splitValues[3]!= ''&& splitValues[3]!= null)
        {
            component.set("v.billingNeighborhoodVal", splitValues[3]);  
            
        }
        else{

            component.set("v.billingNeighborhoodVal", splitValues[3]); 
          //  component.set("v.billinghouseNumberInternal", ''); 

        }
        }

    },
    getStreetAddress: function(component,event,helper){
        //console.log('im in getshipping sddress');
        if(component.get('v.ocaRegistration.Account__r.ShippingStreet') == undefined)
        {
            component.set("v.shippingStreetAddress", '');
        }
        else
        {
            component.set("v.shippingStreetAddress",component.get('v.ocaRegistration.Account__r.ShippingStreet'));
        }
        if(component.get('v.ocaRegistration.Account__r.BillingStreet') == undefined)
        {
            component.set("v.billingStreetAddress", '');
        }
        else
        {
            component.set("v.billingStreetAddress",component.get('v.ocaRegistration.Account__r.BillingStreet'));
        }
    },
    getStateList: function(component, event, helper, countryName){
        return new Promise($A.getCallback(function (resolve, reject) {
            var getStates = component.get("c.getCountrySettings");
            getStates.setParams({
                countryName: countryName
            }); 
            getStates.setCallback(this, function (actionResult) {
                var results = actionResult.getReturnValue();
                //console.log(`~~~ resuts ${JSON.stringify(results)}`);
            	//var steList = results.states.map(item => ({ label: item.Name, value: item.Abbreviation__c }));
                resolve(results);
            });
            $A.enqueueAction(getStates);
        }));
        
        //Country_of_Birth__c
    }
})