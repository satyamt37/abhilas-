({
    init: function (component, event, helper) {
        var device = $A.get("$Browser.formFactor");
        if(device == 'PHONE')
            component.set("v.ocamobile", "yes");
        else
            component.set("v.ocamobile", "no");
        //console.log('in preliminary');
        var Business_TypesA = $A.get("$Label.c.GC_OCA_Preliminary_Questions_Business_Type_1");

        var Business_TypesB = $A.get("$Label.c.GC_OCA_Preliminary_Questions_Business_Type_2");
        component.set('v.Business_TypesA', (typeof Business_TypesA === 'object') ? Business_TypesA : JSON.parse(Business_TypesA.replace(/\r\n/gi,'').replace(/\s+/g, ' ')))
        component.set('v.Business_TypesB', (typeof Business_TypesB === 'object') ? Business_TypesB : JSON.parse(Business_TypesB.replace(/\r\n/gi,'').replace(/\s+/g, ' ')))
        var steps =  component.get('v.progressStepper');
        var currentIndex = component.get('v.SectionIndex');
        //console.log('step = ' + JSON.stringify(steps[currentIndex + 1]));
        //component.set('v.nextSectionLabel', steps[currentIndex + 1].name);
        var currentStep = steps[currentIndex].name;        
        component.set('v.ocaRegistration.Last_Saved_Step__c', currentStep);
        //component.set('', currentStep);
        //console.log('Display_Important_Message__c form settings  = ' + JSON.stringify(component.get('v.formSettings.Display_Important_Message__c')));
        //console.log('Next Step = ' + component.get('v.nextSectionLabel'));   
        //console.log('form settings  = ' + JSON.stringify(component.get('v.formSettings')));
        var ocaRegistration = JSON.parse(JSON.stringify(component.get('v.ocaRegistration')));
    
        
        if(component.get('v.DisableCustomerFields') == true) {
            helper.displayExistingCustomerMessage();
        }
         // console.log('Formsetting 31' + component.get('v.formSettings'));
         //helper.checkTranslationTabsLocale(component,event,helper);
         //adding for now need to comment once preliminary page is removed from catCard
        var isCatCard = component.get('v.isCatCard');
        if(isCatCard){
            component.set('v.selected', false);
           // component.set('v.displayPartnerModified', true);
            component.set('v.isPrincipal', false);
            component.set('v.displayDealerContact', true);
        }
        
    },
   
    disableCustomerFieldsChanged: function (component, event, helper) {
        if(component.get('v.DisableCustomerFields') == true) {
            helper.displayExistingCustomerMessage();
        }
    },
    businessTypeUpdate: function (component, event) {
        component.set('v.Type_of_Equipment__c', event.getSource().get('v.name'))
    },
    saveAndExit : function(component, event, helper) {
        component.set('v.ocaRegistration.Dealer_Name__c', component.get('v.dealerId'));
        if(component.get('v.ocaRegistration.Dealer_Salesperson__c') == null || component.get('v.ocaRegistration.Dealer_Salesperson__c') == ''){
            //console.log('dealer salesperson name is:'+component.get('v.ocaRegistration.Dealer_Salesperson__c'));
            component.set('v.ocaRegistration.Dealer_Salesperson__c' , '');
        }
        if(component.get('v.ocaRegistration.Account__r.DCN__c') == null || component.get('v.ocaRegistration.Account__r.DCN__c') == ''){
            //console.log('dealer customer number:'+component.get('v.ocaRegistration.Account__r.DCN__c'));
            component.set('v.ocaRegistration.Account__r.DCN__c' , '');
        }
        if(component.get('v.ocaRegistration.Account__r.DCN__c') == null || component.get('v.ocaRegistration.Account__r.DCN__c') == ''){
           
            component.set('v.ocaRegistration.Account__r.DCN__c' , '');
        }
        if(component.get('v.ocaRegistration.isJointApp__c')){
            //console.log('is joint app inside if:'+component.get('v.ocaRegistration.isJointApp__c'));
            component.set('v.ocaRegistration.isJointApp__c' , true);
        }else{
            component.set('v.ocaRegistration.isJointApp__c' , false);
        }
        component.set('v.ocaRegistration.OCA_Saved_State_Index_Number__c', component.get('v.SectionIndex'));
        //console.log('preliminary questions section index number is:'+component.get('v.SectionIndex'));
        var saveAndExit = component.getEvent("saveAndExit");
        saveAndExit.fire();
    },
    nextQuestion : function(component, event, helper) {
        var isCatCard = component.get('v.isCatCard')
        var businessType = event.getSource().get("v.value");
        var isPrincipal = event.getSource().get("v.name");
        //console.log('@@@ isPrincipal:: '+isPrincipal);
        var isCatCard = component.get('v.isCatCard');
        //console.log('@@@ isCatCard:: '+isCatCard);
        /*if(isPrincipal == false){
        	isPrincipal = event.getSource().get("v.ariaLabel");
        }*/
        var classification = event.getSource().get("v.title");
        
        var isBusinessMessage = event.getSource().get("v.ariaLabel");
        
        //console.log ('isBusinessMessage = ' + isBusinessMessage);
        //console.log ('classification = ' + classification);
        
        //console.log('Business Type: ' + businessType);
        //console.log('is principal? ' + isPrincipal);
        component.set('v.selected', true);
        component.set('v.ocaRegistration.Account__r.Customer_Classification__c',classification);
        if(isCatCard == false){
       component.set('v.ocaRegistration.Business_Type__c',businessType);
        }
        component.set('v.selectedBusinessType', businessType);
        //console.log('check princpal value ---'+isCatCard != null && (isCatCard == true && businessType == 'Partnership'));
        if(isCatCard != null && (isCatCard == true && businessType == 'Partnership')){
            component.set('v.displayPartnerModified', true);
            
        }
        else {
            component.set('v.displayPartnerModified', false);
        }
        
        if(isCatCard != null && (isCatCard == true && businessType == 'Limited Liability Corporation')){           
              //console.log('>>businessType'+businessType);
              component.set('v.displayLimitedliabilityModified',true);
              
        }else{
                component.set('v.displayLimitedliabilityModified', false);
            }
        
       
        if (isPrincipal){
            component.set('v.isPrincipal', true);
            component.set('v.ownerType', 'Principal');
        }
        else {
            component.set('v.isPrincipal', false);
            component.set('v.ownerType', 'Owner');
            //if(businessType == 'Partnership'){
            //    component.set('v.ownerType', 'Partner');
            //}//else{
            
            //}
        }
    },
    setOwner : function(component, event, helper) {
        //console.log('in setOwner');
        var isOwner = event.getSource().getLocalId();
        if (isOwner.startsWith('yes')){
            component.set('v.ocaRegistration.Are_you_oca_owner__c', true);
            if(isOwner == 'yes_principal'){
                component.set('v.ocaRegistration.Owner_Type__c', 'Principal');
            }else{
                component.set('v.ocaRegistration.Owner_Type__c', 'Owner');
            }
        }else{
            component.set('v.ocaRegistration.Are_you_oca_owner__c', false);
        }
        component.set('v.displayDealerContact', true);
        //console.log('display dealer? ' + component.get('v.ocaRegistration.Owner_Type__c'));
    },
    contactDealer : function (component, event, helper) {
        var isDealerContacted = event.getSource().getLocalId();
        
        ////console.log('isDealerContacted: '+isDealerContacted);
        if(isDealerContacted.startsWith('yes')){
            component.set('v.ocaRegistration.Dealer_Contact__c', true);            
            component.set('v.postalCode', '');
            component.set('v.contactedDealer', '2');
            component.set('v.displayJointApp', 'false');
            component.set('v.isComplete', 'false');
            component.set('v.isDisplaySalesPerson', 'false');
            component.set('v.isDisplayCustomerNumber', 'false');
            component.set('v.locatedDealer', false);
            component.set('v.displayJointApp', false);
            component.set('v.ocaRegistration.Dealer_Salesperson__c', '');
            component.set('v.ocaRegistration.Account__r.DCN__c', '');
            component.set('v.ocaRegistration.isJointApp__c', false);
            component.set('v.searchString', '');
            ////console.log('DealerContacted: '+component.get('v.contactedDealer'));
        }else if (isDealerContacted.startsWith('no')){
            ////console.log('isDealerContacted in block: '+isDealerContacted);
            component.set('v.ocaRegistration.Dealer_Contact__c', false);
            component.set('v.contactedDealer', '1');
            component.set('v.isComplete', 'false');
            component.set('v.locatedDealer', false);
            component.set('v.displayJointApp', false);
            component.set('v.searchString', '');
            component.set('v.ocaRegistration.Dealer_Salesperson__c', '');
            component.set('v.ocaRegistration.Account__r.DCN__c', '');
            component.set('v.ocaRegistration.isJointApp__c', false);
            ////console.log('Dealer not Contacted: '+component.get('v.contactedDealer'));
        }else {
            component.set('v.searchString', '');
            component.set('v.isComplete', 'false');
            component.set('v.contactedDealer', '3');
            component.set('v.displayJointApp', 'false');
            component.set('v.ocaRegistration.Dealer_Salesperson__c', '');
            component.set('v.ocaRegistration.Account__r.DCN__c', '');
            component.set('v.ocaRegistration.isJointApp__c', false);
            ////console.log('is complete = ' + component.get('v.isComplete'));
        }
        
    },
    findDealer: function (component, event, helper){
        var postalCode = component.get("v.postalCode");
        component.set('v.dealerAccount',null);
        component.set('v.locatedDealer', false);
        component.set('v.isComplete', false);
        var p = component.get("v.parentMethod");
        component.set('v.isSearching', true);
        p.locateDealer(postalCode, function(result){
            //console.log("callback for aura:method was executed");
            //console.log("result: " + result);
            //console.log("dealer name = " + JSON.stringify(result));
            if (result.dealerAccounts.length > 0){
                let infoEncoded = encodeURI(result.dealerAccounts);
                let infoDecode = decodeURI(infoEncoded);
               // component.set('v.dealerAccountList',infoDecode);
               component.set('v.dealerAccountList',result.dealerAccounts);
            }
            
            //console.log('Dealer account name is: '+JSON.stringify(component.get('v.dealerAccountList')));
            
            //component.set('v.dealerId', component.get('v.dealerAccount.Id'));
            //console.log('Dealer search result successful ? '+JSON.stringify(result.dealerAccountResult));
            if(result.dealerAccountResult){
                component.set('v.locatedDealer', true);
                component.set('v.isSearching', false);
            }else{
                component.set('v.locatedDealer', false);
                component.set('v.isSearching', false);
                var resultsToast = $A.get("e.force:showToast");
                resultsToast.setParams({
                    "type": "error",
                    "mode": "sticky",
                    "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                    "message": $A.get("$Label.c.GC_OCA_Invalid_Postal_Code")
                }); 
                resultsToast.fire();
                // Close the action panel
                var dismissActionPanel = $A.get("e.force:closeQuickAction");
                dismissActionPanel.fire();
            }
            
        });
        //var dealer = component.get("v.dealerAccount.name");
        ////console.log('dealer account = '+ dealer);
        //component.set('v.dealerAccount', p.locateDealer(postalCode));
        //component.set('v.displayJointApp', true);
        //component.set('v.isComplete', true);
        ////console.log('display joint app? ' + component.get('v.displayJointApp'));
    },
    /*findDealer : function (component, event, helper){
		//console.log('display Joint App? ' + component.get('v.displayJointApp'));
        //console.log('is contacted dealer in search ' + component.get('v.contactedDealer'));
      	component.set('v.displayJointApp', true); 
    },*/
    selectAsDealer: function(component, event, helper){
        var dealerId = event.getSource().get("v.value");
        var dealerAddress = event.getSource().get("v.name");
        component.set('v.selectedDealerAddressForButton', dealerAddress);
        component.set('v.dealerId', dealerId);
        component.set('v.displayJointApp', true);
        component.set('v.isComplete', true);
        component.set('v.contactedDealer', '1');
        component.set('v.isDisplaySalesPerson', false); 
        component.set('v.isDisplayCustomerNumber', false);
        
        for (var i=0; i < component.get('v.dealerAccountList').length; i++) {
            if(component.get('v.dealerAccountList')[i].dealer.Id == dealerId){
                
              
                component.set('v.selectedDealerAddress', component.get('v.dealerAccountList')[i].dealerSFDCAddress);
                let infoEncoded = encodeURI(component.get('v.dealerAccountList')[i].dealer.Name);
                let infoDecode = decodeURI(infoEncoded);
                component.set('v.selectedDealerName',infoDecode);
              //  component.set('v.selectedDealerName', component.get('v.dealerAccountList')[i].dealer.Name);

                // component.set('v.selectedDealerPhone', component.get('v.dealerAccountList')[i].phone);
                component.set('v.selectedDealerPhone', component.get('v.dealerAccountList')[i].dealer.Dealer_Main_Phone__c);
                component.set('v.selectedDealerEmail', component.get('v.dealerAccountList')[i].dealer.Dealer_Email__c);
                //component.set('v.selectedDealerEmail', component.get('v.dealerAccountList')[i].dealer.);
                helper.constructDealerInfo(component);
            }          
        }
        ////console.log('dealer name = ' + dealerName + ' and dealer id = ' + dealerId);
    },
    setDealer: function(component, event, helper){
        component.set('v.displayJointApp', true);
        component.set('v.isComplete', true);
        component.set('v.contactedDealer', '1');
        component.set('v.isDisplaySalesPerson', false);
        component.set('v.isDisplayCustomerNumber', false);
    },
    setJointApp : function(component, event, helper) {
        component.set('v.isComplete', true);
    },
    nextSection : function(component, event, helper) {
        var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
            inputCmp.showHelpMessageIfInvalid();
            return validSoFar && inputCmp.get('v.validity').valid;
        }, true);
        
         
        if (allValid ) {
            var indexNumber = component.get('v.SectionIndex');
            var steps =  component.get('v.progressStepper');
            
            indexNumber = indexNumber + 1;
            var currentStep = steps[indexNumber].name;
            component.set('v.ocaRegistration.OCA_Saved_State_Index_Number__c', indexNumber);
            component.set('v.ocaRegistration.Last_Saved_Step__c', currentStep);
            var nextSection = component.getEvent("nextSection");
            //console.log('next section = ' + nextSection);
            //San change adding for owner business type
            var BusinessType = component.get('v.ocaRegistration.Account__r.Customer_Classification__c');
            //console.log('is joint app before:'+component.get('v.ocaRegistration.isJointApp__c'));
            if(component.get('v.ocaRegistration.isJointApp__c')){
                //console.log('is joint app inside if:'+component.get('v.ocaRegistration.isJointApp__c'));
                component.set('v.ocaRegistration.isJointApp__c' , true);
            }else{
                component.set('v.ocaRegistration.isJointApp__c' , false);
            }
            //console.log('is joint app after:'+component.get('v.ocaRegistration.isJointApp__c'));
            if(component.get('v.ocaRegistration.Dealer_Salesperson__c') == null || component.get('v.ocaRegistration.Dealer_Salesperson__c') == ''){
                //console.log('dealer salesperson name is:'+component.get('v.ocaRegistration.Dealer_Salesperson__c'));
                component.set('v.ocaRegistration.Dealer_Salesperson__c' , '');
            }
            if(component.get('v.ocaRegistration.Account__r.DCN__c') == null || component.get('v.ocaRegistration.Account__r.DCN__c') == ''){
                //console.log('dealer customer number:'+component.get('v.ocaRegistration.Account__r.DCN__c'));
                component.set('v.ocaRegistration.Account__r.DCN__c' , '');
            }
            component.set('v.ocaRegistration.Owner_Type__c', component.get('v.ownerType'));
            //console.log('ownerr type322:'+component.get('v.ocaRegistration.Owner_Type__c'));
            //  addded to set default shipping country
            // console.log('ShippingCountry business'+component.get('v.ocaRegistration.Account__r.ShippingCountry'));
            // var isCatCard = component.get('v.isCatCard');
            // console.log('isCatCard business'+isCatCard);
            // console.log('Locale.country' + $A.get("$Locale.country"));
            // if (isCatCard == true) {
            //     if (typeof(component.get('v.ocaRegistration.Account__r.ShippingCountry')) =='undefined' || component.get('v.ocaRegistration.Account__r.ShippingCountry') == null || component.get('v.ocaRegistration.Account__r.ShippingCountry') ==''){
            //     console.log('business In if');
            //     component.set('v.ocaRegistration.Account__r.ShippingCountry',$A.get("$Locale.country"));
            //     console.log('ShippingCountry business'+component.get('v.ocaRegistration.Account__r.ShippingCountry'));
            //     }
            // }
        
            nextSection.setParams({
                "businessType": BusinessType
            })           
            //console.log('BusinessType' + JSON.stringify(BusinessType)); 
            //San change ends
            component.set('v.ocaRegistration.Dealer_Name__c', component.get('v.dealerId'));
            nextSection.fire();
            //console.log('next section of preliminary');
            
            //???
            //console.log('########');

            var appEvent = $A.get("e.c:dynamicMenu");
            appEvent.setParams({"businessType" :component.get('v.selectedBusinessType')  });
            appEvent.fire();
            //console.log('####APP EVENT####');
            
            
            
            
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
    searchDealer : function(component, event, helper) {
        ////console.log('Custom search string is:'+component.get('v.searchString'));
        helper.itemsChangeHelper(component, event, helper);
        component.set('v.ocaRegistration.Dealer_Salesperson__c', '');
        component.set('v.ocaRegistration.Account__r.DCN__c', '');
        component.set('v.ocaRegistration.isJointApp__c', false);
        var searchString = component.get('v.searchString');
        if(searchString.length > 0){
            const typedQuery = event.getSource().get('v.value');            
            try{
                helper.autoComplete(component, event, typedQuery);
            }
            catch(e){
                //console.log(e.message);
            }
        }else{
            component.set('v.dealerId', '');
            component.set('v.isComplete', false);
        }
        
    },
    handlesuggestionClick  : function(cmp, event, helper) {
        try{
            const qrySuggBox = cmp.find('query-suggest-box');
            const qryBox = cmp.find('query-box');
            $A.util.addClass(qrySuggBox, 'slds-hide');
            cmp.set('v.dealerId',event.currentTarget.id);
            
            var selectedItem = event.currentTarget;
            var recName = selectedItem.dataset.record;
            
            qryBox.set('v.value', recName);
            cmp.set('v.isDisplaySalesPerson', true);
            cmp.set('v.isDisplayCustomerNumber', true);
            // console.log('isDisplayCustomerNumber: ', cmp.get('v.isDisplayCustomerNumber') );
            // console.log('contactedDealer: ', cmp.get('v.contactedDealer') );
            cmp.set('v.displayJointApp', true);
            cmp.set('v.isComplete', true);
            if(recName != undefined && selectedItem != undefined && selectedItem.dataset.billingpostalcode != undefined && selectedItem.dataset.billingstreet != undefined && selectedItem.dataset.billingcity != undefined && selectedItem.dataset.billingstate != undefined){
                cmp.set('v.selectedDealerName',recName);
                let temp =  selectedItem.dataset.billingstreet + ', ' + selectedItem.dataset.billingcity + ', ' + selectedItem.dataset.billingstate + ', ' + selectedItem.dataset.billingpostalcode;
                temp = temp.replace('undefined, ','');
                
                cmp.set('v.selectedDealerAddress', temp);
           		// cmp.set('v.selectedDealerPhone', selectedItem.dataset.value.Dealer_Main_Phone__c);
                // cmp.set('v.selectedDealerEmail', selectedItem.dataset.value.Dealer_Email__c);
                
                cmp.set('v.selectedDealerPhone', selectedItem.dataset.dealermainphone);
                cmp.set('v.selectedDealerEmail', selectedItem.dataset.dealeremail);
                helper.constructDealerInfo(cmp);
            }
        }catch (e){
            //console.log('error is: '+e.message);
        }
        
    },
    
    translationTabsLocale: function (cmp, event, helper) {
        helper.checkTranslationTabsLocale(cmp,event,helper);
    },

    handleClick: function (cmp, event, helper) {
    var isFrenchTabClicked = event.getParam('isFrenchTabClicked');
    //console.log('isFrenchTabClicked 396 ='+isFrenchTabClicked);
    cmp.set("v.isFrenchTabClicked", isFrenchTabClicked);
    //console.log(' set value 398 ='+ cmp.get("v.isFrenchTabClicked"));
        helper.getLabelTranlations(cmp,event,helper);
          
    }, 

    showSpinner: function(component, event, helper) {
        // make Spinner attribute true for display loading spinner 
         component.set("v.Spinner", true); 
    },
   
    hideSpinner : function(component,event,helper){    
          component.set("v.Spinner", false);
       }, 


    itemsChange: function (component, event, helper){
        helper.itemsChangeHelper(component, event, helper);
    },
    showBusinessTypePopup: function (component, event, helper){
        component.set('v.openBusinessTypeModal', true);
    },
    closeBusinessTypeFunc: function (component, event, helper){
        component.set('v.openBusinessTypeModal', false);
    },
    handleContactMeClick: function (component, event, helper){
        helper.createCase(component, event);
    }
    
})