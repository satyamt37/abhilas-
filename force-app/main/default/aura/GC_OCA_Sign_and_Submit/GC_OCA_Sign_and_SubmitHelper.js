({
	createAttachmentHelper : function(component, event, helper, title, tcs, daid, signedName) {
        var createAttachment = component.get('c.CreateAttachmentOnOCA');
        createAttachment.setParams({
            "OcAId" : component.get("v.ocaRegistration.Id"),
            "TCSInformation":tcs,
            "title": title,
            "daId": daid,
            "signedName": signedName,
            "blnSharebasicInfo": component.get("v.isShareBasicInfo")
        });
        createAttachment.setCallback(this,function(response){
            var resultFromAttachmentCreation = response.getReturnValue();
            //console.log('response = ' + resultFromAttachmentCreation);
            //console.log('response = ' + JSON.stringify(resultFromAttachmentCreation));
        });
        $A.enqueueAction(createAttachment);
    },
    checkRequiredFieldsHelper : function (component, event, helper){
        var requiredFields = new Map ();
        component.set('v.requiredFields', requiredFields);
        var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
            if(inputCmp.get('v.required') ){
                var fieldName = inputCmp.get('v.name');
                
                if (!inputCmp.get('v.name').includes("Country") && !inputCmp.get('v.name').includes("State") && !inputCmp.get('v.name').includes("signFormCheck") 
                && !inputCmp.get('v.name').includes("financialDisclosure") && !inputCmp.get('v.name').includes("agree_checkbox_part2") && !inputCmp.get('v.name').includes("agree_checkbox_part3") && !inputCmp.get('v.name').includes("agree_checkbox_part4")){
                    if (inputCmp.get('v.value') == null || inputCmp.get('v.value') == '' || inputCmp.get('v.value') == 'undefined' || inputCmp.get('v.value') === undefined){
                        inputCmp.set('v.variant', "label-hidden");          
                    }
                    else{ 
                        inputCmp.set('v.variant', "");
                    }
                }  
                // console.log(inputCmp.get('v.name')+':::::::::::'+inputCmp.get('v.value'));
                // console.log('input cmp = ' + inputCmp.get('v.name'));
                if(inputCmp.get('v.name') == 'signFormCheck'){
                    requiredFields[inputCmp.get('v.name')] = component.get('v.SignFormCheck');
                 
                }else  if(inputCmp.get('v.name') == 'shareBasicInfoConfirm'){
                    requiredFields[inputCmp.get('v.name')] = component.get('v.isShareBasicInfo');
                }else  if(inputCmp.get('v.name') == 'financialDisclosure'){
                    requiredFields[inputCmp.get('v.name')] = component.get('v.financialDisclosure');
                }
                else  if(inputCmp.get('v.name') == 'financialDisclosureSignature'){
                    requiredFields[inputCmp.get('v.name')] = component.get('v.financialDisclosureSignature');
                }
                else  if(inputCmp.get('v.name') == 'agree_checkbox_part2'){
                    requiredFields[inputCmp.get('v.name')] = component.get('v.agree_checkbox_part2');
                }
                else  if(inputCmp.get('v.name') == 'agree_checkbox_part3'){
                    requiredFields[inputCmp.get('v.name')] = component.get('v.agree_checkbox_part3');
                }
                else  if(inputCmp.get('v.name') == 'agree_checkbox_part4'){
                    requiredFields[inputCmp.get('v.name')] = component.get('v.agree_checkbox_part4');
                }
                else if(!$A.util.isEmpty(inputCmp.get('v.value'))){
                    requiredFields[inputCmp.get('v.name')] = inputCmp.get('v.value');
                }else{
                    requiredFields[inputCmp.get('v.name')] = '';
                 
                } 
            }
        }, true);
        component.set('v.requiredFields', requiredFields);
        //console.log('required fields is:'+ JSON.stringify(component.get('v.requiredFields')));
        
        requiredFields = component.get('v.requiredFields');
        var fieldValues = Object.values(requiredFields);
        
        for(var i=0; i< fieldValues.length; i++){
             //console.log('field value = ' + fieldValues[i]); 
            if((fieldValues[i] == null || fieldValues[i] == '')){
                component.set('v.DisableNextSection', true);
               //console.log('In  true');
                break;
            }        
            else {
               //console.log('In  false ');
                component.set('v.DisableNextSection', false);
            }        
        }        
          //console.log('map size = ' + fieldValues.length);
          if (fieldValues.length == 0)
          {
              component.set('v.DisableNextSection', false);
          } 
       // console.log('required fields value is:'+JSON.stringify(component.get('v.requiredFields')));
        // console.log('signButtonClicked' + signButtonClicked);
        
    },
    itemsChangeHelper: function (component, event) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        //console.log('target name = ' + target.get("v.name"));
        if (!target.get("v.name").includes("signFormCheck") && !target.get("v.name").includes("shareBasicInfoConfirm")
        && !target.get("v.name").includes("financialDisclosureSignature") && !target.get("v.name").includes("agree_checkbox_part2")  
        && !target.get("v.name").includes("agree_checkbox_part3") && !target.get("v.name").includes("agree_checkbox_part4")){
            if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
                target.set("v.variant", "label-hidden");
            }
            else {
                target.set("v.variant", "");
            }
        }

      
    },
   
    constructDealerInfo: function(component) {
        //debugger;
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

           component.set('v.dealerInfo', info);                    
    },
    
    updateSubmitFlagHelper: function(component) {
        var ocaId = component.get("v.ocaRegistration.Id");
        // console.log('ocaId 0',ocaId);
        var isSubmitPressed = component.get('v.isSubmitPressed');
        var submitFlag = component.get("c.submitFlagDatabaseUpdate");
        submitFlag.setParams({
            "ocaId" : ocaId
        });
        
        submitFlag.setCallback(this,function(response){
            var resultFromSubmitFlag = response.getReturnValue();
            // console.log('response = ' + resultFromSubmitFlag);
            // console.log('response = ' + JSON.stringify(resultFromSubmitFlag));
        });
        $A.enqueueAction(submitFlag);
        //  console.log('submitFlag= ',submitFlag);
        component.set('v.ocaRegistration.Submit_Button_Pressed__c', isSubmitPressed);
        
    },
    SetMethodName: function (component, event, helper) {
        var methodName = component.get('v.methodName');
       //console.log('methodName= ',methodName);
        helper.openPDF();
    },

    openPDF: function (component, event, helper) {
        
        var methodName = component.get('v.methodName');
        //console.log('methodName 157 ',methodName);
        var oca = component.get('v.ocaRegistration');  
        var printAppAction = component.get("c.generatePdfFromSignAndSubmit");
        
        // component.set("v.isSpinner",true);
        // console.log("spinner166");
        printAppAction.setParams({
            ocaID: oca.Id,
            methodName:methodName
            
        });
        
        printAppAction.setCallback(this, function (response) {
            
            var state = response.getState();
            // component.set("v.isSpinner",true);
            if (state === "SUCCESS") {
                
                var document = response.getReturnValue();
                //console.log("document =" + JSON.stringify(document));
                if (document.docPublicUrl != null){
                    
                    window.open(document.docPublicUrl, "myUniqueWindow");
                    //   window.open(document.docPublicUrl, "_blank");
                    //   component.set("v.isSpinner",false);
                    helper.hideSpinnerHelper(component, event, helper);
                    ///    console.log("spinner1"+component.get("v.isSpinner"));
                    //     }
                    
                }
                else if (state === "ERROR") {
                    //  component.set("v.isSpinner",false);
                    helper.hideSpinnerHelper(component, event, helper);
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            // console.log("Error message: " +errors[0].message);
                        }
                    } 
                }
            }
        });
        $A.enqueueAction(printAppAction);
    },
    
    showSpinnerHelper: function(component, event, helper) {
        // make Spinner attribute true for display loading spinner 
        component.set("v.spinner", true); 
        // console.log("spinner1"+component.get("v.spinner"));
        //   helper.showSpinnerHelper(component, event, helper);
    },
    hideSpinnerHelper : function(component,event,helper){
        // make Spinner attribute to false for hide loading spinner 
        // helper.hideSpinnerHelper(component, event, helper);   
        component.set("v.spinner", false);
        //console.log("spinner2"+component.get("v.spinner"));
        
    },

    checkCADisclosureLinksHelper: function(component) {
        var ocaId = component.get("v.ocaRegistration.Id");

        var resAttachment = component.get("c.getSignAgreementRecord");
        resAttachment.setParams({
            "ocaId" : ocaId
        });
        
        resAttachment.setCallback(this,function(response){
            var resultFromResAttachment = response.getReturnValue();
            // console.log('response = ' + resultFromResAttachment);
            // console.log('response = ' + JSON.stringify(resultFromResAttachment));
                if (resultFromResAttachment == true) {
                // console.log('in if resultFromResAttachment= ',resAttachment);
                component.set('v.CADisclosureLink1Clicked',true);
                component.set('v.CADisclosureLink2Clicked',true);
                // component.set('v.CADisclosureSignAdded',true);
                }
        });
        $A.enqueueAction(resAttachment);
        
    
    },

    
 callSignDisclosurePdf : function(component,event,helper){

  var oca = component.get('v.ocaRegistration');
 ;
  var getData = component.get('c.getSignDisclosurePdf');
//  console.log('inside helpwe 1');
  getData.setParams({
    "ocaId" : oca.Id
   });
  getData.setCallback(this, function(actionResult) {
    //console.log('inside helpwe 1');
  var state = actionResult.getState();
  var document = actionResult.getReturnValue();
  if (state== "SUCCESS"){
  if (document.docPublicUrl != null){
  //console.log('this is the state ' + state);
 
  component.set('v.signButtonClicked',true);
  
  window.open(document.docPublicUrl, "myUniqueWindow");
  }
  }
  });
  $A.enqueueAction(getData);
 },

    getLabelTranslations: function (component, event, helper) {
        // console.log("~~~ ");
        let allLabels =['GC_OCA_Label_Agree_to_Terms','GC_OCA_Required_Fields','GC_OCA_Cat_Terms_Of_Use_Title','GC_OCA_IsJoint_App_Part_1','GC_OCA_IsJointApp_Part_2','GC_OCA_IsJoint_App_Part_3','GC_OCA_Field_Label_SnS_Joint_App'];
        var getLabelTranslation = component.get('c.getLabelTranslation');
        getLabelTranslation.setParams({
        sfdclabels:allLabels,
        locale: 'fr_CA'
    });
        getLabelTranslation.setCallback(this, function(actionResult) {
            var results = actionResult.getReturnValue();
            let translationResult = new Object;
            for(let i=0;i<results.length;i++){
                let labelN = results[i].labelName;
                let leabelT = results[i].localeTranslation;
                //console.log("~~ labelN"+labelN);
                //console.log("~~ labelTT "+ leabelT);
                translationResult[labelN] = leabelT;
            }
            //console.log("~~~ "+ JSON.stringify(translationResult));
            component.set("v.frenchTranslation",translationResult);
            
        });
        $A.enqueueAction(getLabelTranslation);
    },
    displayTranslationTab: function (component, event, helper) {
           if(component.get('v.formSettings.Locale__c')!= undefined && component.get('v.formSettings.Locale__c').includes(component.get('v.ocaRegistration.OCA_Locale__c'))){
            component.set('v.countryLocale',true);
           }else{
               component.set('v.countryLocale',false);
           }
         
       },

       handleChangeCheckbox: function(component, event, helper) {
        // Check if the checkbox is checked 
        var isCheckedpart1 = component.get("v.agree_checkbox_part1");
        var isCheckedpart2 = component.get("v.agree_checkbox_part2");
        var isCheckedpart3 = component.get("v.agree_checkbox_part3");
        var isCheckedpart4 = component.get("v.agree_checkbox_part4");

        if ((!isCheckedpart1) || (!isCheckedpart2) || (!isCheckedpart3) || (!isCheckedpart4)) {
            component.set('v.DisableNextSection', true);
        } else {
            component.set('v.DisableNextSection', false);
        }
    }, 

      // helper method to call method for saving for MX US: 41324
      updateSubmitFieldsHelper: function(component) {
        //console.log('im inside the submit helper update 334')
        var submitFieldsUpdate = component.get("c.SubmitFieldsUpdate");
        var ocaRegistration = component.get('v.ocaRegistration.Id');
       //console.log('ocaRegistration List:' + JSON.stringify(ocaRegistration));
        submitFieldsUpdate.setParams({
            oca: ocaRegistration,
        });      
        submitFieldsUpdate.setCallback(this, function(actionResult) {
           var state = actionResult.getState();
           if(state == 'SUCCESS') {
            //console.log('oca actionResult:' + actionResult.Id);
            component.set('v.ocaRegistration.Id',actionResult.Id);    
           }
           else
           {
             //console.error("Error invoking Apex method: " + state);
           }
       })
       $A.enqueueAction(submitFieldsUpdate);       
    },

})