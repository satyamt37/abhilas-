({
    displayExistingCustomerMessage : function() {
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "warning",
            "mode": "dismissible",
            "title": $A.get("$Label.c.GC_OCA_Application_Title"),
            "message": $A.get("$Label.c.GC_OCA_Customer_Account_Type_Error")
        }); 
        resultsToast.fire();
    },
    
    querySuggest : function(component, event, inp) {
        return new Promise($A.getCallback(function(resolve, reject) {
		/*query endpoint for suggestion */
        ////console.log('query string: '+inp); 
        ////console.log('country code is ' + JSON.stringify(component.get('v.formSettings.Country_Code__c')));
        
        var searchString = component.get('v.searchString');
        var p = component.get("v.parentMethod");
            p.searchDealerAccount(searchString, component.get('v.formSettings.Credit_App_Setting__r.Country_Code__c'), function(result){
                /*
                var dealerAccounts = new Array ();
                console.debug('result  = ' +  result);
                
                dealerAccounts.push(result);
                component.set('v.searchDealerAccountsList',dealerAccounts);
                */
                ////console.log('Dealer account name is: '+JSON.stringify(component.get('v.searchDealerAccountsList')));
                
                //console.log('dealer account search result length is:'+result.length);
                
                if(result.length > 0){
                    component.set('v.locatedDealer', true);
                    
                    component.set('v.searchDealerResult', true);
                    ////console.log('dealer account length ' + result.length);
                    resolve(result);
                }else{
                    component.set('v.locatedDealer', false);                    
                    component.set('v.searchDealerResult', false);
                    /*var resultsToast = $A.get("e.force:showToast");
                    resultsToast.setParams({
                        "type": "error",
                        "mode": "sticky",
                        "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                        //"message": $A.get("$Label.c.GC_OCA_Invalid_Postal_Code")
                        "message": "We could not fnd any account. Please Use correct Dealer name."
                    }); 
                    resultsToast.fire();
                    // Close the action panel
                    var dismissActionPanel = $A.get("e.force:closeQuickAction");
                    dismissActionPanel.fire();*/
                    //reject("Rejected");
                    resolve(result);
                }
                
                
                
            });
    
      
    }));
        
    },
    
    autoComplete : function(component, event, inp){
        let activeSuggestionArray = [];
        const querySuggestBox = component.find('query-suggest-box');
        ////console.log('query suggest box element is:'+querySuggestBox);
        this.querySuggest(component, event, inp).then(function(suggestions){
    		////console.log('suggestions: '+  suggestions.length);
            ////console.log('dealer list = ' + JSON.stringify(suggestions));
            //console.log('suggestions length is:'+suggestions.length);
            if(suggestions.length > 0){
                component.set('v.searchDealerAccountsList', suggestions);
                component.set('v.searchDealerResult', true);
            }else{
                component.set('v.searchDealerAccountsList', []);
                component.set('v.searchDealerResult', false);
            }
            /*---class validation to hide/display suggestion box---*/
            if(suggestions.length > 0 && 
               $A.util.hasClass(querySuggestBox, "slds-hide")){
                ////console.log('displaying the suggestion box');
                $A.util.removeClass(querySuggestBox, 'slds-hide');
            }
            else if(suggestions.length == 0){
                //console.log('entering..');
                $A.util.addClass(component.find('query-suggest-box'), 'slds-hide');
                //console.log('has hide? ' + $A.util.hasClass(querySuggestBox, "slds-hide"));
            }
        });
        
    },
    itemsChangeHelper: function (component, event) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        var auraID = target.getLocalId();
        ////console.log('Input value = ' + inputVal);
        ////console.log('auraID = ' + auraID);
        // princmr - labels are never shown for search fields so no need to run through logic to show/hide labels
        if (auraID == "dealerSalesPerson" || auraID == "dealerCustomerNumber") {
            if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
                target.set("v.variant", "label-hidden");
                ////console.log("label hidden");
            }
            else {
                target.set("v.variant", "");
                ////console.log("label normal");
        	}
        }
        else {
             return;
        }

	},
    createCase: function (component, event) {
        var createCase = component.getEvent("createCase");
        createCase.setParams({
            
        })           
        createCase.fire();
        
        component.set('v.openBusinessTypeModal', false);
               
        var urlEvent = $A.get("e.force:navigateToURL");
        var ocaTabURL = component.get('v.baseURL');
        urlEvent.setParams({
            "url": ocaTabURL
        });
        urlEvent.fire();
    },

    constructDealerInfo: function(component) {

            let info  = '';
            let prefix = '';
            
            if(component.get('v.selectedDealerAddress')){
                info = info  + prefix + component.get('v.selectedDealerAddress');
                prefix = ', ';
            }
            
            if(component.get('v.selectedDealerPhone')){
                info = info  + prefix + component.get('v.selectedDealerPhone');
                prefix = ', ';
            }

            if(component.get('v.selectedDealerEmail')){
                info = info  + prefix + component.get('v.selectedDealerEmail');
                prefix = ', ';
            }  
            let infoEncoded = encodeURI(info);
            let infoDecode = decodeURI(infoEncoded);
           component.set('v.dealerInfo', infoDecode);   
         //  component.set('v.dealerInfo', info);                    
        },


        checkTranslationTabsLocale: function (component, event, helper) {
            let locale = component.get('v.ocaRegistration.OCA_Locale__c');
            let formSettingLocale = component.get('v.formSettings.Locale__c');
            //console.log('locale=~~~ '+JSON.stringify(component.get('v.ocaRegistration')));
            //console.log('locale 171= '+ component.get('v.formSettings.Locale__c'));
           // console.log('yehh 172' + component.get('v.formSettings.Locale__c').includes(locale));
   
           if(formSettingLocale && formSettingLocale.includes(locale)){
       
               component.set('v.countryLocale',true);
           }else{
               component.set('v.countryLocale',false);
           }
            },
          
      getLabelTranlations: function (cmp, event, helper) {
        // console.log('In getLabelTranlations helper');
        let allLabels =['GC_OCA_IsJointApp','GC_OCA_IsJoint_App_Part_1','GC_OCA_IsJoint_App_Part_3','GC_OCA_IsJointApp_Part_2'];
        // console.log('In getLabelTranlations helper allLabels ' + allLabels);
        var getLabelTranslation = cmp.get('c.getLabelTranslation');
        // console.log('In getLabelTranlations helper 180');
        // console.log('In getLabelTranlations 180 ' + JSON.stringify(getLabelTranslation));
        getLabelTranslation.setParams({
        sfdclabels:allLabels,
        locale: 'fr_CA'
             });
            // console.log('In getLabelTranlations helper 185');

            getLabelTranslation.setCallback(this, function(actionResult) {           
                    var state = actionResult.getState();
                    var results = actionResult.getReturnValue();
                    let translationResult = new Object;
                    for(let i=0;i<results.length;i++){
                        let labelN = results[i].labelName;
                        let leabelT = results[i].localeTranslation;
                       // console.log("~~ labelN"+labelN);
                        // console.log("~~ labelTT "+ leabelT);
                        translationResult[labelN] = leabelT;
                     }
                    // console.log("~~~ "+ JSON.stringify(translationResult));
                    cmp.set("v.frenchTranslation",translationResult);
                
            });
                 $A.enqueueAction(getLabelTranslation);
             }
                     

    })