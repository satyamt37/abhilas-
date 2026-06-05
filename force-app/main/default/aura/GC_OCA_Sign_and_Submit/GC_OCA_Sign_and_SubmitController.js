({	
    init : function(component, event, helper) {
        var device = $A.get("$Browser.formFactor");
        var radioOption = $A.get("$Label.c.GC_OCA_is_mobile");
        component.set('v.userActingOwnNameOption', (typeof radioOption === 'object') ? radioOption : JSON.parse(radioOption.replace(/\r\n/gi,'').replace(/\s+/g, ' '))); 
        component.set('v.haveOneOrMoreCreditOption', (typeof radioOption === 'object') ? radioOption : JSON.parse(radioOption.replace(/\r\n/gi,'').replace(/\s+/g, ' ')));   
        component.set('v.politicalExposedOption', (typeof radioOption === 'object') ? radioOption : JSON.parse(radioOption.replace(/\r\n/gi,'').replace(/\s+/g, ' ')));   
        component.set('v.mortageLoanOption', (typeof radioOption === 'object') ? radioOption : JSON.parse(radioOption.replace(/\r\n/gi,'').replace(/\s+/g, ' ')));      
        component.set('v.autoLoanOption', (typeof radioOption === 'object') ? radioOption : JSON.parse(radioOption.replace(/\r\n/gi,'').replace(/\s+/g, ' ')));      
        //console.log('userActingOwnNameOption' + component.get('v.userActingOwnNameOption'));
        component.set('v.isJointApp', component.get('v.ocaRegistration.isJointApp__c'));       
        
        if(device == 'PHONE')
            component.set("v.ocamobile", "yes");
        else
            component.set("v.ocamobile", "no");
        var oca = component.get('v.ocaRegistration');
       
         var isFrenchTabClicked = false;
        // helper.checkRequiredFieldsHelper (component, event, helper);
        let isCatCard = component.get('v.isCatCard');
		var getInitializationData = component.get('c.getInitializationDataFromSignAndSubmit');
		getInitializationData.setParams({
            dealerId: oca.Dealer_Name__c,
            locale: '',
            isCatCard: isCatCard
        });
        getInitializationData.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            //console.log('init result 55 = ' + JSON.stringify(results));
            if(results.isSuccess){
                component.set('v.TcsInformation', results.tcs); 
                component.set('v.catAgreementId', results.catAgreementId);
                var formList = component.find('ocaRegistration');
                if(formList !== undefined){
                    formList.forEach(function(inputCmp) {
                        //console.log('input name = ' + inputCmp.get('v.name'));
                        //console.log('input value = ' + inputCmp.get('v.value'));
                        if(inputCmp.get('v.name') == 'SignName' ){
                            inputCmp.set("v.variant", "label-hidden");
                        }
                    });
                }
                helper.checkRequiredFieldsHelper (component, event, helper);
                // if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true)
                // {
                //     helper.handleChangeCheckbox(component, event, helper);
                // }
                if (results.isDealerTermSuccess == true){
                    component.set('v.selectedDealerName', results.dealerTermName);
                    component.set('v.selectedDealerPhone', results.dealerTermPhone);
                    component.set('v.selectedDealerEmail', results.dealerTermEmail);
                    component.set('v.selectedDealerAddress', results.dealerTermAddress);
                    helper.constructDealerInfo(component);
                }
                if (results.isDealerSuccess == true){
                    component.set('v.dealerTcs', results.dealerTcs);
                    component.set('v.isDealerTcs', true);
                    component.set('v.dealerName', results.dealerName);
                    component.set('v.dealerAgreementId', results.dealerAgreementId);
                }else{
                    component.set('v.isDealerTcs', false);
                }

                 var ocaData = component.get('v.ocaRegistration');
                // console.log('ocaRegistration 5 = ' + JSON.stringify(component.get('v.ocaRegistration')));
                //          console.log('MailingState = ' + ocaData.Business_Contact__r.MailingState);
                //          console.log('ShippingState = ' + ocaData.Account__r.ShippingState);
              //  console.log('BillingState = ' + ocaData.Financial_Disclosure_label__c);

                if (ocaData.CA_BillingState__c == true) {
                    component.set('v.containsCalifornia',true);
                }else{
                    component.set('v.containsCalifornia', false);
                }
             
            }
        });
        $A.enqueueAction(getInitializationData);
        
        helper.checkCADisclosureLinksHelper(component, event, helper);
        if(isCatCard == true ){
            // console.log('in cat card condition');
        helper.displayTranslationTab(component, event, helper);
        helper.getLabelTranslations(component, event, helper); 
        // var userActingOwnNameOption = $A.get("$Label.c.GC_OCA_is_mobile");
        // component.set('v.userActingOwnNameOption', (typeof userActingOwnNameOption === 'object') ? userActingOwnNameOption : JSON.parse(userActingOwnNameOption.replace(/\r\n/gi,'').replace(/\s+/g, ' ')));  
        }
	},
    handleChange: function (component, event, helper) {
        //console.log('in if');
         var signDisclosureVal = component.get('v.financialDisclosureSignature');
         
         // console.log('signDisclosureVal 218 '+ signDisclosureVal);
             if(typeof signDisclosureVal !=null || typeof signDisclosureVal !=''){
            //  console.log('in if',signDisclosureVal);
             component.set('v.CADisclosureSignAdded',true);
         }
        if (signDisclosureVal.length == 0){
            // console.log('in if length',signDisclosureVal);
            component.set('v.CADisclosureSignAdded', false);
        }   

        //console.log('Handlechange-->' );
        helper.checkRequiredFieldsHelper(component, event, helper);
        helper.itemsChangeHelper (component, event);
    },

       

    saveAndExit : function(component, event, helper) {
		var saveAndExit = component.getEvent("saveAndExit");
        var indexNumber = component.get('v.SectionIndex');
        var steps =  component.get('v.progressStepper');
        
        indexNumber = indexNumber + 1;
        var currentStep = steps[indexNumber].name;
        var isJointApp = component.get('v.isJointApp');
        var financialDisclosure = component.get('v.financialDisclosure');
       // console.log('financialDisclosure  '+financialDisclosure);
        component.set('v.ocaRegistration.isJointApp__c', isJointApp);
        component.set('v.ocaRegistration.OCA_Saved_State_Index_Number__c', indexNumber);
        component.set('v.ocaRegistration.Last_Saved_Step__c', currentStep);
        component.set('v.ocaRegistration.Financial_Disclosure__c', financialDisclosure);
		saveAndExit.fire();
	},
nextSection : function(component, event, helper) {
    //added by ankita for merge story validation 
    let triggerNextValidation = component.get('v.triggerNextValidation');
    let isAllValid = component.get("v.DisableNextSection") ? false : true;
    var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
        inputCmp.showHelpMessageIfInvalid();
        return validSoFar && inputCmp.get('v.validity').valid;
        }, true);
    // For Validation Story
        if (triggerNextValidation) {
                //console.log('in triggerNextValidation');
                var catTitle = "Cat TCS";
                var catTCS = component.get('v.TcsInformation');
                var daid = component.get('v.dealerAgreementId');
                var caid = component.get('v.catAgreementId');   
                var signedName = component.get('v.SignName');
                var isJointApp = component.get('v.isJointApp');
                var financialDisclosure = component.get('v.financialDisclosure');
                var marketingAuthorization = component.get('v.marketingAuthorization'); //US:50214
                component.set('v.ocaRegistration.isJointApp__c', isJointApp);
                component.set('v.ocaRegistration.Financial_Disclosure__c', financialDisclosure);
                component.set('v.ocaRegistration.Marketing_Authorization__c', marketingAuthorization);
                //console.log('cat tcs ' + catTCS + ' agreement id ' + caid);
                helper.updateSubmitFlagHelper(component, event, helper);
                if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true)
                {
                    helper.updateSubmitFieldsHelper(component, event, helper);
                }
                helper.createAttachmentHelper(component, event, helper, catTitle, catTCS, caid, signedName);
                if (component.get('v.isDealerTcs') == true){
                    var dealTitle = component.get('v.dealerName') +" TCS";
                    var dealTCS = component.get("v.dealerTcs");
                    helper.createAttachmentHelper(component, event, helper, dealTitle, dealTCS, daid, signedName);
                }
                component.set('v.isSubmitButtonPressed', true);
                var signAndSubmit = $A.get("e.c:OCA_CatCard_Evt");
                signAndSubmit.setParams({ "isAllValid": isAllValid });
                signAndSubmit.setParams({"description":"signSubmit"});
                signAndSubmit.setParams({"buttonDesc":"NextSection"});
                signAndSubmit.fire();

            }
	
        else   if(allValid) {
        //console.log('inside all valid');
        var catTitle = "Cat TCS";
        var catTCS = component.get('v.TcsInformation');
        var daid = component.get('v.dealerAgreementId');
        var caid = component.get('v.catAgreementId');   
        var signedName = component.get('v.SignName');
        var isJointApp = component.get('v.isJointApp');
        var financialDisclosure = component.get('v.financialDisclosure');
        var marketingAuthorization = component.get('v.marketingAuthorization'); //US:50214
        component.set('v.ocaRegistration.isJointApp__c', isJointApp);
        component.set('v.ocaRegistration.Financial_Disclosure__c', financialDisclosure);
        component.set('v.ocaRegistration.Marketing_Authorization__c', marketingAuthorization); //US:50214
        //console.log('marketingAuthorization 185:' + marketingAuthorization);
        //console.log('cat tcs ' + catTCS + ' agreement id ' + caid);
        helper.updateSubmitFlagHelper(component, event, helper);
        helper.createAttachmentHelper(component, event, helper, catTitle, catTCS, caid, signedName);
        if (component.get('v.isDealerTcs') == true){
            var dealTitle = component.get('v.dealerName') +" TCS";
            var dealTCS = component.get("v.dealerTcs");
            helper.createAttachmentHelper(component, event, helper, dealTitle, dealTCS, daid, signedName);
        }
        var nextSection = component.getEvent("nextSection");
        nextSection.fire();
    } else {
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type": "error",
            "mode": "sticky",
            "title": "Online Application",
            "message": $A.get("$Label.c.GC_OCA_Invalid_Form_Error_Message")
        });  
        resultsToast.fire();
        
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
    }
    $A.enqueueAction(createAttachment); //Chetts1
},
gotoPrevious : function(component) {
    try{            
        var isJointApp = component.get('v.isJointApp');
        component.set('v.ocaRegistration.isJointApp__c', isJointApp);
        var financialDisclosure = component.get('v.financialDisclosure');
        var marketingAuthorization = component.get('v.marketingAuthorization');
        component.set('v.ocaRegistration.Financial_Disclosure__c', financialDisclosure);
        component.set('v.ocaRegistration.Marketing_Authorization__c', marketingAuthorization); //US:50214
        var sectionIndex = component.get('v.SectionIndex');
        var previousSection = String(sectionIndex-1);           
        var jumpToSectionEvent = component.getEvent("goBack");
        jumpToSectionEvent.setParams({
            "currentStep": previousSection
        });
        jumpToSectionEvent.fire();
    }catch (e)
    {     
    }
    
    },
    openFirstModel : function(component, event, helper) {   
       // console.log('get openFirstModel'); 
        var first = 'First';
        component.set('v.methodName',first);
        component.set('v.CADisclosureLink1Clicked',true);
        helper.openPDF(component, event, helper);
        
   
    },
    openSecondModel : function(component, event, helper) { 
      //  console.log('get openSecondModel');     
        var Second = 'Second';
        component.set('v.methodName',Second); 
        component.set('v.CADisclosureLink2Clicked',true);
        helper.openPDF(component, event, helper);
            
    },
    showSpinner: function(component, event, helper) {
        // make Spinner attribute true for display loading spinner 
        // component.set("v.Spinner", true); 
        helper.showSpinnerHelper(component, event, helper);
    },
    hideSpinner : function(component,event,helper){
        // make Spinner attribute to false for hide loading spinner 
        helper.hideSpinnerHelper(component, event, helper);   
         // component.set("v.Spinner", false);
       },
       //added by ankita for calling edoc on sign disclosure button 
    updateSignDisclosureVal : function(component,event,helper){
     
        var oca = component.get('v.ocaRegistration');
        var signDisclosureVal = component.get('v.financialDisclosureSignature');
        //console.log('signDisclosureVal1'+signDisclosureVal);
       
		var getData = component.get('c.getSignedDisclosureDoc');
        //console.log('signDisclosureVal2'+signDisclosureVal);
		getData.setParams({
            ocaId : oca.Id,
            signedValue : signDisclosureVal
        });
        
        getData.setCallback(this, function(actionResult) {
           // console.log('signDisclosureVal248'+signDisclosureVal);
            var state = actionResult.getState();
       //     console.log('this is the state ' + state);  
           // var document = actionResult.getReturnValue();
        //   console.log('heree1' + component.get('v.signButtonClicked'));
            if (state== "SUCCESS"){
               
            //    console.log('heree2' + component.get('v.signButtonClicked'));
                //console.log('signDisclosureVal4'+JSON.stringify(document));
               
               // if (document.docPublicUrl != null){
                   // console.log('this is the state ' + state); 
                 //   window.open(document.docPublicUrl, "myUniqueWindow");
                 helper.callSignDisclosurePdf(component,event,helper);
          //  }
        }
      
    });
    
    $A.enqueueAction(getData);
    
   
    },
    
    handleClick: function (cmp, event, helper) {
      //  console.log('call lwc');
        var isFrenchTabClicked = event.getParam('isFrenchTabClicked');
    //   console.log('is val='+isFrenchTabClicked);
        cmp.set("v.isFrenchTabClicked", isFrenchTabClicked);
         // console.log(' set value ='+cmp.get("v.isFrenchTabClicked"));
          //var isCatCard = component.get('v.isCatCard');
        //  console.log(' set value1 =');
       //  helper.CallApexMethod(cmp,event,helper);
        }, 
        handleChangeCheckboxPart2: function(component, event, helper) {
            helper.checkRequiredFieldsHelper(component, event, helper);
            helper.itemsChangeHelper (component, event);
        },
        handleChangeCheckboxPart3: function(component, event, helper) {
            helper.checkRequiredFieldsHelper(component, event, helper);
            helper.itemsChangeHelper (component, event);
        },
        handleChangeCheckboxPart4: function(component, event, helper) {
            helper.checkRequiredFieldsHelper(component, event, helper);
            helper.itemsChangeHelper (component, event);
        },
  // onchange method of useraction Own Name field US:40953
  onChangeUserActingOwnName: function(component, event, helper) {
    var target = event.getSource();
    var inputVal = target.get("v.value");
    component.set('v.userActingOwnNameValue',inputVal);
    component.set('v.ocaRegistration.User_acting_in_own_name__c', component.get('v.userActingOwnNameValue'));
            //console.log('userActingOwnNameValue' + component.get('v.userActingOwnNameValue'));
            var useracting = component.get('v.ocaRegistration.User_acting_in_own_name__c');         
            if (useracting == 'Yes' || useracting == undefined){
                component.set('v.displayThirdPartyName', false);
                component.set('v.ocaRegistration.Third_Party_Name__c','');
            }else{
                component.set('v.displayThirdPartyName', true);
                
            }
            helper.checkRequiredFieldsHelper(component, event, helper);
},

onChangeHaveOneOrMoreCredit: function(component, event, helper) {
    var target = event.getSource();
    var inputVal = target.get("v.value");
    component.set('v.haveOneOrMoreCreditValue',inputVal);
    component.set('v.ocaRegistration.Have_one_or_more_credit_cards__c', component.get('v.haveOneOrMoreCreditValue'));
            //console.log('haveOneOrMoreCreditValue' + component.get('v.haveOneOrMoreCreditValue'));
            var morecredit = component.get('v.ocaRegistration.Have_one_or_more_credit_cards__c');         
            if (morecredit == 'No' || morecredit == undefined){
                component.set('v.displaylastFourDigits', false);
                component.set('v.ocaRegistration.Last_Four_Digits__c','');
            }else{
                component.set('v.displaylastFourDigits', true);
                
            }
            helper.checkRequiredFieldsHelper(component, event, helper);
},

onChangePoliticalExposed: function(component, event, helper) {
    var target = event.getSource();
    var inputVal = target.get("v.value");
    component.set('v.politicalExposedValue',inputVal);
    component.set('v.ocaRegistration.Politically_Exposed__c', component.get('v.politicalExposedValue'));
    //console.log('politicalExposedValue' + component.get('v.politicalExposedValue'));
    helper.checkRequiredFieldsHelper(component, event, helper);
},

//onchange of conditional fields US: 40593
onChangeConditionalField: function(component, event, helper) {
    helper.checkRequiredFieldsHelper(component, event, helper);
    helper.itemsChangeHelper(component, event, helper);
},

onChangeMortageLoan: function(component, event, helper) {
    var target = event.getSource();
    var inputVal = target.get("v.value");
    component.set('v.mortageLoanValue',inputVal);
    component.set('v.ocaRegistration.Mortgage_Loan__c', component.get('v.mortageLoanValue'));
    //console.log('mortageLoanValue' + component.get('v.mortageLoanValue'));
    helper.checkRequiredFieldsHelper(component, event, helper);
},

onChangeAutoLoan: function(component, event, helper) {
    var target = event.getSource();
    var inputVal = target.get("v.value");
    component.set('v.autoLoanValue',inputVal);
    component.set('v.ocaRegistration.Auto_loan_in_the_last_two_years__c', component.get('v.autoLoanValue'));
    //console.log('autoLoanValue' + component.get('v.autoLoanValue'));
    helper.checkRequiredFieldsHelper(component, event, helper);
},
})