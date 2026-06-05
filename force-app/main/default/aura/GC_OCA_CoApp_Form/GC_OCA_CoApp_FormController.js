({
    init: function(component, event, helper){
		try{            
            var formSettings = component.get('v.formSettings');
            ////console.log('country list = ' + JSON.stringify(component.get('v.countryList')));
            var UsedOptions = $A.get("$Label.c.GC_OCA_is_mobile");
			component.set('v.UsedOptions', (typeof UsedOptions === 'object') ? UsedOptions : JSON.parse(UsedOptions.replace(/\r\n/gi,'').replace(/\s+/g, ' ')))
            var isFrenchTabClicked = false;
        
            var locale = component.get('v.language');
           // console.log('v.language' + component.get('v.language'));
            //helper.getCountrySettings(component, event, helper); 
            var n = locale.lastIndexOf('_');
            var country = locale.substring(n + 1);
            component.set('v.mailingCountry', country);
            if(country != undefined && component.get('v.ocaOwner.Previous_Home_Country__c') == undefined){
                component.set('v.ocaOwner.Previous_Home_Country__c', country);
            }

            component.set('v.portalLocale', component.get('v.ocaOwner.Online_Credit_Application__r.Business_Contact__r.Portal_Locale__c')  );        
           // console.log('oca Locale 21 ' + component.get('v.ocaRegistration.OCA_Locale__c'));
            //helper.getUpdatedOCAfromChild(component, event, helper);
            helper.getDealerInfoByOCAId(component,event,helper);
            helper.stateCheck(component, country, "v.enableContactState", "Contact_State", "v.stateList");
            helper.stateCheck(component, country, "v.enableContactState", "Contact_State", "v.previousStateList");
            ////console.log('OCA Owner=',component.get('v.ocaOwner'));
            if (component.get('v.ocaRegistration.Account__r.BillingState') === undefined || component.get('v.ocaRegistration.Account__r.BillingState')=='' ){
                component.set('v.dlStateDefault', true);
            }
            if (component.get('v.mailingCountry') === undefined || component.get('v.mailingCountry')=='' ){
                component.set('v.countryDefault', true);
            }
            if (component.get('v.mailingState') === undefined || component.get('v.mailingState')=='' ){
                component.set('v.stateDefault', true);
            }
            if (component.get('v.ocaOwner.Previous_Home_Country__c') === undefined || component.get('v.ocaOwner.Previous_Home_Country__c')=='' ){
                component.set('v.prevCountryDefault', true);
            }
            if (component.get('v.ocaOwner.Previous_Home_State__c') === undefined || component.get('v.ocaOwner.Previous_Home_State__c')=='' ){
                component.set('v.prevStateDefault', true);
            }         
          
            if (component.get('v.ocaOwner.Online_Credit_Application__r.RecordTypeId') != undefined  && 
               component.get('v.ocaOwner.Online_Credit_Application__r.RecordType.DeveloperName') === 'Cat_Card_Record_Type')
             {
                component.set('v.hasCatCard', true);
              //   ////console.log('is card='+component.get('v.hasCatCard'));
               
             }   
            
            /* Added by DP for country list*/
            let countriesList = libphonenumber.getCountries();
            
            /* MCF UI: princmr - initialize new list to combine country with country code */
            let countryAndCodeList = [];
            ////console.log('country list from resource = ' + countriesList);
            /* Loop through country list and append country code */
            countriesList.forEach(function(item) {
                let countryCode= libphonenumber.getCountryCallingCode(item);
                let countryAndCode = item + ' (+' + countryCode + ')';
                
                countryAndCodeList.push(countryAndCode);
                
            });
            
            component.set('v.countriesList', countryAndCodeList);
            ////console.log('country list = ' + component.get('v.countriesList'));            
            var countryPhoneCode = component.get('v.ocaOwner.Online_Credit_Application__r.Business_Contact__r.Mobile_Country_Code__c');          
            if (countryPhoneCode != undefined){
                component.set( 'v.phoneCountry', countryPhoneCode );
                component.set('v.phoneCountryCode', countryPhoneCode.slice(0, 2));
            }
                
            var requiredFields = new Map ();
            ////console.log('ocaOwner'+component.find('ocaOwner'));
            var allValid = (component.find('ocaOwner') || []).reduce(function (validSoFar, inputCmp) {
                if( !inputCmp.get('v.name').includes("signFormCheck") && !inputCmp.get("v.name").includes("Phone") && !inputCmp.get('v.name').includes("DOB_Requied__c") && !inputCmp.get('v.name').includes("ResidedAtthisAddress")){
                    if (inputCmp.get('v.value') == null || inputCmp.get('v.value') == '' || inputCmp.get('v.value') == 'undefined' || inputCmp.get('v.value') === undefined){
                        inputCmp.set('v.variant', "label-hidden");
                    }else{
                        inputCmp.set('v.variant', "");
                    }
                }                
                if(inputCmp.get('v.required') ){
                    ////console.log(inputCmp.get('v.name')+':::::::::::'+inputCmp.get('v.value'));
                    if(!$A.util.isEmpty(inputCmp.get('v.value'))){
                        requiredFields[inputCmp.get('v.name')] = inputCmp.get('v.value');
                    }else{
                        requiredFields[inputCmp.get('v.name')] = '';
                    } 
                }
            }, true);
          //console.log('required fields value is:'+JSON.stringify(requiredFields));
            component.set('v.requiredFields',requiredFields);
            
            var fieldValues = Object.values(requiredFields);
          
			for(var i=0; i< fieldValues.length; i++){
				if(fieldValues[i] == null || fieldValues[i] == ''){
					component.set('v.DisableNextSection', true);
                    break;
                }else{
                    component.set('v.DisableNextSection', false);
                }
			}
          
          	////console.log('required fields value is:'+JSON.stringify(component.get('v.requiredFields')));
          
            var ocaOwner = component.get('v.ocaOwner');
            
            //san add for businesstype query to show percentage of ownership
            var businesstype = ocaOwner.Online_Credit_Application__r.Business_Type__c; 
            component.set('v.businesstype', businesstype);
            ////console.log('business type = ' + ocaOwner.Online_Credit_Application__r.Business_Type__c);

            ////console.log('dealer id = ' + ocaOwner.Online_Credit_Application__r.Dealer_Name__c);
            if (ocaOwner.Online_Credit_Application__r.isJointApp__c == true){
               // console.log('displayDealerTcs ');
                component.set('v.displayDealerTcs', true);
            }else{
                component.set('v.displayDealerTcs', false);

              }
           //console.log('display jointapp ' + component.get('v.displayDealerTcs'));
            
            var HomeOwnerOptions = $A.get("$Label.c.GC_OCA_is_mobile");
            component.set('v.HomeOwnerOptions', (typeof HomeOwnerOptions === 'object') ? HomeOwnerOptions : JSON.parse(HomeOwnerOptions.replace(/\r\n/gi,'').replace(/\s+/g, ' ')))
           // var isFrenchTabClicked = component.get('v.isFrenchTabClicked');
           // console.log('isFrenchTabClicked='+isFrenchTabClicked);
          //  if(isFrenchTabClicked == true){
           //     var language = 'fr_CA';
           // }
           
            var urlString = (window.location.href.replace(/\+/g, "%20"));
            var url = new URL(urlString);
            var urlParams = url.searchParams.get("link");
            var language = component.get('v.language');
            const params = {
                dealerId: ocaOwner.Online_Credit_Application__r.Dealer_Name__c,
                locale: language,
                isCatCard: component.get('v.hasCatCard'),
                urlParams :urlParams
            }
            this.params = btoa(JSON.stringify(params));
            
            helper.getsignedEncryption(component, event, helper, this.params).then(function(token){
                var getInitializationData = component.get('c.getTCS');
                getInitializationData.setParams({
                    "token": token
                });
               // console.log('token line 147: '+token);
                getInitializationData.setCallback(this, function(actionResult) {
                    var results = actionResult.getReturnValue();
                   // console.log('line 149');
                    if(results.isSuccess){ 
                       // console.log(` tcsId ${results.catAgreementId}`);
                        component.set('v.tcs', results.tcs);
                        component.set('v.catTcsId', results.catAgreementId);
                        helper.hideFieldLabel(component, event, helper);
                        if (results.isDealerSuccess == true){
                            // console.log('isDealerSuccess '+JSON.Stringify(results.isDealerSuccess));
                            component.set('v.dealerTcs', results.dealerTcs);
                          //  component.set('v.displayDealerTcs', true);
                        }else{
                          //  component.set('v.displayDealerTcs', false);
                        }
                        
                    }
                    else{
                       // console.error('error line 165'+results);
                        helper.showError(results.errorMessage);
                    }
                })
                $A.enqueueAction(getInitializationData);
                helper.getLabelTranlations(component, event, helper);

            }).catch(function (error){
                //console.log('token Error: '+error);
            });          
        }catch (e){
          //console.log('error is:'+e.message);
            //console.error('error is line:'+e.stack);
      }  
      //console.log('locale= '+ component.get('v.formSettings.Country_Locale__c'));
         // console.log('hasCatCard '+component.get('v.hasCatCard'));
          if(component.get('v.hasCatCard') == true){
        if(component.get('v.formSettings.Locale__c')!= undefined && component.get('v.formSettings.Locale__c').includes(locale)){
           // console.log('locale 1= '+ component.get('v.formSettings.Country_Locale__c'));
            component.set('v.countryLocale',true);
        }else{
            component.set('v.countryLocale',false);
        }
    }
    
    },
    
    
    validateAllFields : function(component, event, helper){
    
        helper.itemsChangeHelper (component, event);
        var target = event.getSource();
        var targetName = target.get("v.name");
        
        try{
            var requiredFields = new Map ();
            var isValidAge = true;
            
            var allValid = (component.find('ocaOwner') || []).reduce( (validSoFar, inputCmp) => {
               // ////console.log('i m 4');
                if(inputCmp.get('v.required') ){
                if (targetName == 'signFormCheck' && inputCmp.get('v.name') == 'signFormCheck'){
                inputCmp.showHelpMessageIfInvalid();
            } 
                ////console.log(inputCmp.get('v.name')+':::::::::::'+inputCmp.get('v.value'));
                if(!$A.util.isEmpty(inputCmp.get('v.value'))){
                requiredFields[inputCmp.get('v.name')] = inputCmp.get('v.value');
            }else{
                requiredFields[inputCmp.get('v.name')] = '';
            } 
                
                if(inputCmp.get('v.name').includes("DOB_Requied__c") && inputCmp.get('v.value')){
                var target = event.getSource();
                var inputVal = target.get("v.value");
                ////console.log('inputVal: ', inputVal);
                if(inputVal){
                if(!$A.util.hasClass(target,'value-added')){
                $A.util.addClass(target,'value-added');
            }
            }else{
                if($A.util.hasClass(target,'value-added')){
                $A.util.removeClass(target,'value-added');
            }
            }
                //   helper.itemsChangeHelper(component, event, helper);
                
                if(target.get('v.name').includes("DOB_Requied__c")){
                
                var currentDate = new Date().toJSON().slice(0,10)+' 01:00:00';
                var optimizedBirthday = inputVal.replace(/-/g, "/");
                var myBirthday = new Date(optimizedBirthday);
                
                ////console.log('currentDate =' + currentDate);
                ////console.log('myBirthday =' + myBirthday);
                
                var myAge = ~~((Date.now(currentDate) - myBirthday) / (31557600000));
                ////console.log('myAge =' + myAge);
                if(myAge < 18) {
           
                component.set('v.DisableNextSection', true);
                target.setCustomValidity( $A.get( "$Label.c.GC_OCA_ErrorMessage_Age" ) );
                target.reportValidity();
            }else if(myAge > 18){ 
                
              
               // component.set('v.DisableNextSection', false);
                target.setCustomValidity('');
                target.reportValidity();
            }        
            }        
            }
                
            }
                ////AK start 
                
                if (inputCmp.get('v.name').includes("Tax_ID_Required__c")) {
                var regex = /[^\d]/;
                var value = inputCmp.get('v.value');
                
                if (value  && value != null && typeof value != 'undefined' ){
                var containsAlpha = value.match(regex);
                //  ////console.log('containsAlpha  1111 ' + containsAlpha);
                if (containsAlpha != null) {
                
                //  ////console.log('containsAlpha  222 ' + containsAlpha);
                inputCmp.setCustomValidity($A.get("$Label.c.GC_OCA_CA_Invalid_SSN"));
                inputCmp.reportValidity();
            }
                else {
                inputCmp.setCustomValidity('');
                inputCmp.reportValidity();
            } 
            }else {
                
                inputCmp.setCustomValidity('');
                //   inputCmp.reportValidity();
            }
            }
                ///AK end
            }, true);
                //      ////console.log('required fields value is:'+JSON.stringify(requiredFields));
                component.set('v.requiredFields',requiredFields);
                //    ////console.log('containsAlpha  333 ' + containsAlpha);
                var ownerList = new Array();
                //////console.log('prime owner in validate = ' + component.get('v.ocaOwner'));
                /*if(component.get('v.primeOCAOwner') != null){
                ////console.log('years as owner = ' + component.get('v.primeOCAOwner.Contact__r.Years_As_Owner__c'));
                ////console.log('social = ' + component.get('v.primeOCAOwner.Social_Security_Number__c'));
                ownerList.push(component.get('v.primeOCAOwner'));
            }*/
                //component.set('v.ocaOwners', ownerList);
                ////console.log('is it checked? ' + component.get('v.SignFormCheck'));
                
                
                
                var isChecked = component.get('v.SignFormCheck');
                if(event.getSource().get('v.required')){
                var fieldValue = event.getSource().get('v.value');
                var fieldName = event.getSource().get('v.name');
                var hasAck = component.get('v.formSettings.Display_Acknowledgement__c');
                //console.log('value = ' + fieldValue);
                //console.log('field name = ' + fieldName); 
                //console.log('has ack = ' + hasAck);
                
                var fieldNameValueMap = component.get('v.requiredFields');
                //console.log('field map value = ' + fieldNameValueMap[fieldName]);
                fieldNameValueMap[fieldName] = fieldValue;
                
                //console.log('is checked =' + isChecked);
                if (hasAck == true){
                if( isChecked == true){
                fieldNameValueMap['signFormCheck'] = 'true';
            }else{
                ////console.log('why am i here');
                fieldNameValueMap['signFormCheck'] = '';
            }
            }
                ////console.log('signed? ' + fieldNameValueMap['signFormCheck'] );                
                ////console.log('has signed? ' + fieldNameValueMap.has('signFormCheck') );
                component.set('v.requiredFields',fieldNameValueMap);
                //console.log('map values is:'+JSON.stringify(fieldNameValueMap));
                
                var fieldValues = Object.values(fieldNameValueMap);
                var regExpEmailformat = /^(([^<>()\[\]\\.,;:\s@"]+(\.[^<>()\[\]\\.,;:\s@"]+)*)|(".+"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$/;                  	
                var validEmail = false;
                if(fieldNameValueMap['Email_Required__c'].match(regExpEmailformat)){
                validEmail = true;
            }else{
                validEmail = false;
                component.set('v.DisableNextSection', true);
            }
                
                if(validEmail == true && isValidAge){
                
                //     //console.log('card=' + component.get('v.hasCatCard'));   
                for(var i=0; i< fieldValues.length; i++){
                if(fieldValues[i] == null || fieldValues[i] == ''){
                
                component.set('v.DisableNextSection', true);
                break;
            }else{
                component.set('v.DisableNextSection', false);
            }
            }
                
                
            }
            }             
                
                
            }catch (e){
           //console.log(e.message);
            //console.log(e);
        } 
        
        helper.hideFieldLabel(component, event, helper);
    },
    checkContactCountry: function(component, event, helper) {
        var country = event.getSource().get('v.value');        
        helper.stateCheck(component, country, "v.enableContactState", "Contact_State", "v.stateList");
    },
    checkPreviousHomeCountry: function(component, event, helper) {
        var country = event.getSource().get('v.value');        
        helper.stateCheck(component, country, "v.enableContactState", "Contact_State", "v.previousStateList");
    },
    submitOwner: function(component, event, helper){
      //var
        var scrollOnce =  false;
        var PEP;
        //console.log('get pep:'+ component.get('v.PEPOptionValue'));
        if(component.get('v.PEPOptionValue') == 'Yes')
        {
          PEP = true;
        }
        else if(component.get('v.PEPOptionValue') == 'No')
        {
            PEP = false; 
        }
        //console.log('PEP:'+  PEP);
        var allValid = component.find('ocaOwner').reduce(function (validSoFar, inputCmp) {
            inputCmp.showHelpMessageIfInvalid();
            
            //console.log(inputCmp.get('v.name'));
            if(inputCmp.get('v.name')== 'Used'){
                //console.log(inputCmp.reportValidity());
            }
            /*if(!inputCmp.get('v.validity').valueMissing){
                if(!scrollOnce){
                    scrollOnce = true;
                    scrollTo({top: inputCmp.top-100, behavior: "smooth"});
                    //window.scrollBy(0,-200);
                }
            }*/
            return validSoFar && !inputCmp.get('v.validity').valueMissing && inputCmp.get('v.validity').valid;
             component.set('v.DisableNextSection', false);
        }, true);
         component.set("v.isSpinner", true);
        if (!allValid) {  
            component.set("v.isSpinner", false);
           var resultsToast = $A.get("e.force:showToast");
            resultsToast.setParams({
                "type": "error",
                "mode": "pester",
                "title": $A.get("$Label.c.GC_OCA_Application_Title"),
                "message": $A.get("$Label.c.GC_OCA_Required_Field_Error_Message"),
                "duration": 5000
            }); 
            resultsToast.fire();
        } 
        else {
            component.set("v.isSpinner", true);
            var owner = JSON.stringify(component.get('v.ocaOwner'));
            var ownerPhone = component.get('v.phone');
            var country = component.get('v.mailingCountry');
            var street = component.get('v.mailingAddress');
            var city = component.get('v.mailingCity');
            var state = component.get('v.mailingState');
            var postal = component.get('v.mailingPostal');
            var catTCS = component.get('v.tcs');
            var catTcsId = component.get('v.catTcsId');
            var signedName = component.get('v.SignName');
            
            if (!ownerPhone === undefined && ownerPhone != ''){
                component.set('v.ocaOwner.Contact__r.Phone', ownerPhone);
            }
			var urlString = (window.location.href.replace(/\+/g, "%20"))
        //console.log('current page = ' + urlString);
        var url = new URL(urlString);
        var urlParams = url.searchParams.get("link");
            var submitOwnerAction = component.get('c.submitOwnerForm');
            submitOwnerAction.setParams({
                ocaOwnerJSONString: owner,
                phone: ownerPhone,
                mailingCountry: country,
                mailingStreet: street,
                mailingCity: city,
                mailingState: state,
                mailingPostal: postal,
                TCSInformation: catTCS,
                tcsId: catTcsId,
                signName: signedName,
                params: urlParams,
                PEPValue: PEP
            });
            
            submitOwnerAction.setCallback(this, function(actionResult) {
                var results = actionResult.getReturnValue();
                var state = actionResult.getState();
                //console.log('results = ' + JSON.stringify(results));
                //console.log('state = ' + JSON.stringify(state));
                if(state === 'SUCCESS'){
                    //console.log('i am here');
                    component.set('v.hasValidId', false);
                    component.set('v.invalidReason', 'Already Signed');
                    //console.log('is valid = ' + component.get('v.hasValidId'));
                    helper.showSuccess('Successfully submitted');//$A.get('e.force:refreshView').fire();
                    
                }
                else{
                    helper.showError(results.errorMessage);
                }
            });
            $A.enqueueAction(submitOwnerAction);
        }

        
    },
    
    printAppChild: function (component, event, helper) {
    	//var printAppAction= component.get("c.generateOCALetter");
        //var currentUser = component.get('v.user');
        var currentOwner = component.get('v.ocaOwner');
        var primaryLetterType = '';
        printAppAction.setParams({
            ocaOwner: ocaOwner
        });
        
        printAppAction.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                //window.open("", "myUniqueWindow");
                var document = response.getReturnValue();
                if(document.docPublicUrl !=null )
                    window.open(document.docPublicUrl, "myUniqueWindow");
                else
                {
                    //console.log('PDF generation error'); 
                    
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        title : 'Error Message',
                        message:'Failed to Generate PDF, please try after sometime',
                        type: 'error',
                        mode: 'pester'
                    });
                    toastEvent.fire();
                }
                /*   var res = response.getReturnValue(); 
                   //console.log(res);
                    component.set('v.pdfURL',res);
                    helper.goToLink(component);
                    //var url = 'https://quoteapp-catfinancialna.cs66.force.com/CVA_QuoteGenerate';
                    window.open(res);
                  */  
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        //console.log("Error message: " + errors[0].message);
                    }
                } 
                else {
                    ////console.log("Unknown Error");
                }
            }
        });
        $A.enqueueAction(printAppAction);
    }, 
   
	closeModal: function(component, event, helper) {
		component.set('v.closeModal', false);
	},
    validatePhone : function(component, event, helper){
        helper.validatePhoneHelper(component, event, helper);
    },    
    updateCountryCode: function (component, event, helper) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        var code = inputVal.slice(0, 2);
        component.set('v.phoneCountryCode', code);
        component.set('v.ocaOwner.Online_Credit_Application__r.Business_Contact__r.Phone', '');
    },
    onChange: function(component, event, helper) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        ////console.log('inputVal: ', inputVal);
        if(inputVal){
            if(!$A.util.hasClass(target,'value-added')){
                $A.util.addClass(target,'value-added');
            }
        }else{
            if($A.util.hasClass(target,'value-added')){
                $A.util.removeClass(target,'value-added');
            }
        }
        helper.itemsChangeHelper(component, event, helper);
        
        if(target.get('v.name').includes("DOB_Requied__c")){
            
            var currentDate = new Date().toJSON().slice(0,10)+' 01:00:00';
            var optimizedBirthday = inputVal.replace(/-/g, "/");
            var myBirthday = new Date(optimizedBirthday);
            
            ////console.log('currentDate =' + currentDate);
            ////console.log('myBirthday =' + myBirthday);
            
            var myAge = ~~((Date.now(currentDate) - myBirthday) / (31557600000));
            ////console.log('myAge =' + myAge);
            if(myAge < 18) {
            
                component.set('v.DisableNextSection', true);
                target.setCustomValidity( $A.get( "$Label.c.GC_OCA_ErrorMessage_Age" ) );
                target.reportValidity();
            }else if(myAge > 18){ 
                
          
              component.set('v.DisableNextSection', false);
                target.setCustomValidity('');
                target.reportValidity();
            }        
        }
                
       
        
        
    },
    handleValidate : function (cmp, event, helper){
        var target = event.getSource();
        var inputVal = target.get("v.value");
        //console.log('value'+inputVal);
 
 if (inputVal != null &&  inputVal != 'undefined' && inputVal.length < 9){

   
    cmp.set("v.minValue",9);
    //console.log('val='+cmp.get("v.minValue"));
      
    } 

},
handleClick: function (cmp, event, helper) {
   // console.log('call lwc');
    var isFrenchTabClicked = event.getParam('isFrenchTabClicked');
  // console.log('is val='+isFrenchTabClicked);
    cmp.set("v.isFrenchTabClicked", isFrenchTabClicked);
    //  console.log(' set value ='+cmp.get("v.isFrenchTabClicked"));
      //var isCatCard = component.get('v.isCatCard');
    //  console.log(' set value1 =');
     helper.CallApexMethod(cmp,event,helper);
     helper.getLabelTranlations(cmp,event,helper);
   //  $A.get('e.force:refreshView').fire();
    }, 
    
})