({
    getUpdatedOCAfromChild: function (component, event, helper) {
        return new Promise($A.getCallback(function (resolve, reject) {
            var parentMethod = component.get('v.parentMethod');
            var componentName = 'GC_OCA_Business_Background';
            var ocaId = component.get('v.ocaRegistration.Id');
            var Cat_Card_Record_Type = 'Cat Card Record Type';
       //       var CatCard = component.get('v.ocaRegistration.RecordType.Name');
            parentMethod.getUpdatedOCA(ocaId, componentName, function(result){               	
                component.set('v.ocaRegistration', result.updatedOCA);
                console.log('oca business cmp '+component.get('v.ocaBusinessType'));
                if((component.get('v.ocaRegistration.RecordTypeId') != undefined) && (component.get('v.ocaRegistration.RecordType.Name') == Cat_Card_Record_Type)){
                    component.set('v.isCatCard', true);

               }
               if (component.get('v.ocaRegistration.Account__r.OCA_Industry__c')!= undefined){
                var industry = component.get('v.ocaRegistration.Account__r.OCA_Industry__c');
                component.set('v.selectedIndustry', industry);
            }
               // console.log('federal taxid = '+component.get('v.ocaRegistration.Federal_Tax_ID_Number__c'));
                component.set('v.federalTaxId', component.get('v.ocaRegistration.Federal_Tax_ID_Number__c'));
               
                console.log('in 35');
                 helper.OCABusiTypeSettings(component,helper,event);
                //console.log('@@@@ Resolve 44'+component.get('v.ocaBusinessType'));
               
               
           
         
                if (component.get('v.formSettings.State_Incorporated_Display__c')){
                    component.set('v.BusinessContact_StateList', result.stateList);
                    component.set('v.BusinessContact_enableState', true);
                }
                    var businessContact = result.updatedOCA.Business_Contact__r;
                    if (result.updatedOCA.Business_Phone_Country_Code__c != undefined){
                        component.set('v.phoneCountry', result.updatedOCA.Business_Phone_Country_Code__c);
                        component.set('v.phoneCountryCode', result.updatedOCA.Business_Phone_Country_Code__c.slice(0, 2));
                    }else{
                      
                        if (businessContact.Portal_Locale__c != '' && businessContact.Portal_Locale__c != undefined && businessContact.Portal_Locale__c != 'fr'){
                            component.set('v.phoneCountryCode', businessContact.Portal_Locale__c.split('_')[1]);
                        }else if(result.updatedOCA.OCA_Locale__c != 'fr'){
                            component.set('v.phoneCountryCode', result.updatedOCA.OCA_Locale__c.split('_')[1]);
                        }
                        else{
                            component.set('v.phoneCountryCode', businessContact.Portal_Locale__c.toUpperCase());
                        }
                        var defaultCountry = component.get("v.phoneCountryCode");
                        let countryCodeDefault= libphonenumber.getCountryCallingCode(defaultCountry);
                        let countryAndCodeDefault = defaultCountry + ' (+' + countryCodeDefault + ')';
                        component.set('v.phoneCountry', countryAndCodeDefault);
                    }
                resolve('Resolved');
            });
        }));
    },
    itemsChangeHelper: function (component, event) {
        var target = event.getSource();
        var inputVal = target.get("v.value");
        //console.log('target name = ' + target.get("v.name"));
        //console.log('target value = ' + target.get("v.value"));
        if (!target.get("v.name").includes("Country") && !target.get("v.name").includes("State") 
            && !target.get("v.name").includes("Phone") && !target.get("v.name").includes("PriorBankruptcy")){
            if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
             //   //console.log('inputVal = ' +inputVal);
                if(target.get("v.name").includes("Industry")){
                    component.set("v.hideIndustryLabel", "hideLabel");
                }else if (target.get("v.name").includes("businessType")){
                    component.set("v.hidebusinessTypeLabel", "hideLabel");
                }
                else if (target.get("v.name").includes("BusinessStartDate")){
                  //  //console.log('name = ' +target.get("v.name"));
                    if($A.util.hasClass(target,'value-added')){
                        $A.util.removeClass(target,'value-added');  
                    }
                }else   if(target.get("v.name").includes("Business_Name_Required__c")){
                    target.set("v.variant", "label-hidden");
                }
                else {
                    target.set("v.variant", "label-hidden");
                }
            }
            else {
                if(target.get("v.name").includes("businessType")){
                    component.set("v.hidebusinessTypeLabel", "");
                   
                }
                else if(target.get("v.name").includes("Industry")){
                    component.set("v.hideIndustryLabel", "");
                   
                }else if (target.get("v.name").includes("BusinessStartDate")){
                    if(!$A.util.hasClass(target,'value-added')){
                        $A.util.addClass(target,'value-added');  
                        //console.log('in else==');
                    }
                }else   if(target.get("v.name").includes("Business_Name_Required__c")){
                    target.set("v.variant", "");
                }
                 else{
                    target.set("v.variant", "");                    
                }
            }
        }
         /* if (target.get("v.name").includes("Phone")) {
                            if (target.get('v.value') == null || target.get('v.value') == '' || target.get('v.value') == 'undefined' || target.get('v.value') === undefined){
                               // target.set('v.variant', "label-hidden");
                                 $A.util.addClass(target,'phone-margin'); 
                            }else{
                                target.set('v.variant', "");
                                 $A.util.removeClass(target,'phone-margin');
                            }   
          }*/
        
        // Check if user is typing alphabetic chars in mobile num field
        var regex = /[a-zA-Z]/;
        var containsAlpha = inputVal.match(regex);
        
         // If input is phone, format phone number only when length is greater than 4 and length is != 6
         // Has to be done this way or it will not let you backspace/delete all digits from input
         // Verify inputVal does not contain a-z, A-Z
         //if (auraID == "phone" && inputVal.length > 4 && containsAlpha == null) {
        //console.log('containsAlpha: ' + containsAlpha);
        if (target.get("v.name").includes("Phone") && inputVal.length > 4 && inputVal.length != 6 && containsAlpha == null) {
            // Get country code
            
            var cmpTarget = component.get("v.phoneCountryCode")
            //console.log('cmpTarget = ' + cmpTarget);
            // Format phone number based on country code
            let phonenum = new libphonenumber.AsYouType(cmpTarget).input(inputVal);
            //console.log('phonenum = ' + phonenum);
            // Set value on input field
            target.set("v.value", phonenum);
         }
        
         // Runs if input field contains alphabetic chars
         else if (target.get("v.name").includes("Phone") && inputVal.length <= 4 && containsAlpha != null) {
            var errorLabel = $A.get("$Label.c.GC_Mobile_Only_Nums_Error");
            //console.log('target = ' + target);
            //var phoneInput = component.find("Phone_Required__c");
            target.setCustomValidity(errorLabel);
            
            target.reportValidity();
        }
    },
    
    validateAllFieldsHelper: function (component, event, helper){
        //console.log('147 = '+component.get('v.phoneNumber') );
        try{
           
            component.set('v.ocaRegistration.Invoice_Requested__c', component.get('v.InvoiceOption'));
            component.set('v.ocaRegistration.Federal_Tax_ID_Number__c',component.get('v.federalTaxId'));
            //console.log(`~~~ asdf  ${component.get('v.POWOption')}`);
            if (component.get('v.POWOption') == 'true') {
                component.set('v.ocaRegistration.PO_Required__c', true);
            }
            else {
                component.set('v.ocaRegistration.PO_Required__c', false);
            }
            component.set('v.ocaRegistration.Sales_Tax_Exempt__c', component.get('v.SalesTaxExemptOption'));
            component.set('v.ocaRegistration.Prior_Bankruptcy__c', component.get('v.PriorBankruptcyOption'));
            var pb = component.get('v.ocaRegistration.Prior_Bankruptcy__c');
            
            //console.log('pb = ' );
            if (pb == 'No' || pb === undefined){
                component.set('v.displayBankruptcyReason', false);
            }else{
                component.set('v.displayBankruptcyReason', true);
            }
            //console.log ('display bankruptcy reason? '+ component.get('v.displayBankruptcyReason'));
            //console.log ('prior bankruptcy field = ' + component.get('v.ocaRegistration.Prior_Bankruptcy__c'));
            if(event.getSource().get('v.required')){
                var fieldValue = event.getSource().get('v.value');
                var fieldName = event.getSource().get('v.name');
                var fieldNameValueMap = component.get('v.requiredFields');
                fieldNameValueMap[fieldName] = fieldValue;
                component.set('v.requiredFields',fieldNameValueMap);
                //console.log('required field 183'+JSON.stringify(component.get('v.formSettings')));
                //console.log('required field 184'+JSON.stringify(component.get('v.requiredFields')));
                // var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
                //     var fieldName = inputCmp.get('v.name');	
                // })
                var fieldValues = Object.values(fieldNameValueMap);
                //console.log ('disable next section 189 '+fieldValues);
                //console.log('map values is:'+fieldValues[i]);
                for(var i=0; i< fieldValues.length; i++){
                    if(fieldValues[i] == null || fieldValues[i] == ''){
                        //console.log('map values is:'+fieldValues[i]);
                        component.set('v.DisableNextSection', true);
                        //console.log ('disable next section 195 '+component.get('v.DisableNextSection'));
                        break;
                    }else{
                        component.set('v.DisableNextSection', false);
                    }
                }
                //console.log ('disable next section 189 '+component.get('v.ocaRegistration.Mexico_Business_type__c'));
            //     if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true  && component.get('v.selectedBusinessType') =='Company'){
                
            //      if(component.get('v.phoneNumber') == undefined){
            //         component.set('v.DisableNextSection', true);
            //         console.log('150= '+component.get('v.DisableNextSection') );
            //     }
            //     else{
            //         console.log('203 '+component.get('v.DisableNextSection') );
            //         component.set('v.DisableNextSection', false);
            //     }
            // }
            if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true){
            var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
                var fieldName = inputCmp.get('v.name');	
               
                if(inputCmp.get('v.name')=='Phone_Required__c'){
                   if(inputCmp.get('v.value')==''|| inputCmp.get('v.value')==null ||inputCmp.get('v.value')== undefined){
                    component.set('v.DisableNextSection', true);
                   }
                   else{
                    component.set('v.DisableNextSection', false);
                   }
                }
            },true);
        }
                if(fieldNameValueMap.has('BusinessStartDate')){
                    if(component.get('v.isDateValid') == false){
                        component.set('v.DisableNextSection', true);
                    }else{
                        component.set('v.DisableNextSection', false);
                    }
                }
                
            }
        //added by ankita for fedral tax id
        //Updated By Ashwini K
        // federal tax validation 
        if( component.get('v.isCatCard') != null &&  component.get('v.isCatCard') == true){
             //console.log('@@@ isCatCard555::--- '+ component.get('v.isCatCard'));
            var target = event.getSource();
            var inputVal = target.get("v.value");
            if (target.get("v.name").includes("FederalTaxIDNumber") ) {
                if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true){
      
                    component.set('v.maxValue','13'); 
                    component.set('v.minValue','1'); 
                    var value = target.get("v.value");    
                    var regex = /^[a-zA-Z0-9]+$/;
      
                    var containsAlpha = value.match(regex); 
                        if (value && value != null && typeof value != 'undefined') {
                            var containsAlpha = value.match(regex);                       
                            if (containsAlpha == null) {                    
                                target.setCustomValidity($A.get("$Label.c.GC_OCA_CA_Invalid_SSN"));
                                target.reportValidity();
                            }
                            else {                          
                                target.setCustomValidity('');
                                target.reportValidity();
                            } 
                        }
  
                }else{
                        var regex = /[^\d]/;
                        var value = target.get("v.value");               
                            if (value && value != null && typeof value != 'undefined') {
                                var containsAlpha = value.match(regex);                       
                                if (containsAlpha != null) {                    
                                    target.setCustomValidity($A.get("$Label.c.GC_OCA_CA_Invalid_SSN"));
                                    target.reportValidity();
                                }
                                else {                          
                                target.setCustomValidity('');
                                target.reportValidity();
                                } 
                            }
                }
            }

            if (target.get("v.name").includes("Industry") ) {
                if (inputVal && inputVal != null && typeof inputVal != 'undefined') {
                component.set('v.ocaRegistration.Account__r.OCA_Industry__c', component.get('v.selectedIndustry'));
                }
            }
        }
            

            var target = event.getSource();
            var inputVal = target.get("v.value");
            if (target.get("v.name").includes("ACNNumber") ) {
                var regex = /[^\d]/;
                var value = target.get("v.value");               
                if (value && value != null && typeof value != 'undefined') {
                    var containsAlpha = value.match(regex);                       
                    if (containsAlpha != null) {                    
                        target.setCustomValidity($A.get("$Label.c.GC_OCA_CA_Invalid_SSN"));
                        target.reportValidity();
                    }
                    else {                          
                        target.setCustomValidity('');
                        target.reportValidity();
                    } 
                }
            }
            

            
        }catch (e){
          
        } 
    },
    DatevalidationHelper : function(component, event, helper) {
        var target = event.getSource();        
        var today = new Date();  
        var dd = today.getDate();  
        var mm = today.getMonth() + 1; //January is 0!
        var yyyy = today.getFullYear();
        // if date is less then 10, then append 0 before date   
        if(dd < 10){
            dd = '0' + dd;
        } 
        // if month is less then 10, then append 0 before date    
        if(mm < 10){
            mm = '0' + mm;
        }
        var todayFormattedDate = yyyy+'-'+mm+'-'+dd;
        var currentdateselect = component.get("v.ocaRegistration.Account__r.Cust_Business_Start_Date__c");  
        
        //var resultsToast = $A.get("e.force:showToast");
        
        
        if (currentdateselect > todayFormattedDate ) {
            var errorLabel = $A.get("$Label.c.GC_DATE_VALIDATION");
            target.setCustomValidity(errorLabel);            
            target.reportValidity();
            component.set('v.isDateValid', false);
          
        }else if(currentdateselect ==  null){
           
            component.set('v.isDateValid', false);
        }
            else{
                target.setCustomValidity('');            
                target.reportValidity();
                component.set('v.isDateValid', true);
            }
        helper.itemsChangeHelper (component, event);
    },
    hideFieldLabel: function (component, event, helper) {
        var requiredFields = new Map();

        var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
            var fieldName = inputCmp.get('v.name');	
           
            if( inputCmp.get('v.name')!='BusinessStartDate' && inputCmp.get('v.name')!= 'Industry' && !inputCmp.get('v.name').includes("Country") 
               && !inputCmp.get('v.name').includes("State") && !inputCmp.get('v.name').includes("Industry")
               && inputCmp.get('v.name') != 'Phone_Required__c'
               && !inputCmp.get('v.name').includes("PriorBankruptcy")){
                if (inputCmp.get('v.value') == null || inputCmp.get('v.value') == '' || inputCmp.get('v.value') == 'undefined' || inputCmp.get('v.value') === undefined){
                    inputCmp.set('v.variant', "label-hidden");

                }else{
                    inputCmp.set('v.variant', "");
                   
                }
            }
            if(inputCmp.get('v.required') ){
                //console.log(inputCmp.get('v.name')+':::::::::::'+inputCmp.get('v.value'));
                if(!$A.util.isEmpty(inputCmp.get('v.value'))){
                    requiredFields[inputCmp.get('v.name')] = inputCmp.get('v.value');
                }else{
                    requiredFields[inputCmp.get('v.name')] = '';
                } 
            }
        }, true);
        component.set('v.requiredFields',requiredFields);
    },

    showFieldLabel: function (component, event, helper,fieldName) {
        var allFields = component.find('ocaRegistration') || [];
        for (var i = 0; i < allFields.length; i++){
            if (allFields[i].name === fieldName) {
                allFields[i].set('v.variant', "");
                break;
            }
        }
    },

        validatePhoneHelper: function (component, event, helper) {
        //component.set("v.enableInfo", false);
            var phoneCountry = component.get("v.phoneCountryCode");
            
        if(phoneCountry.includes('(')){
            phoneCountry = phoneCountry.slice(0,2);
        }
            
        //console.log('get country ' + phoneCountry);
        
        var phoneInput = event.getSource();
        var value = phoneInput.get("v.value");
        
        //console.log("value " + value);
        
        let isValidPhone = new libphonenumber.parsePhoneNumberFromString(value, phoneCountry);
       
        let phoneNumType = isValidPhone.getType();

        let phoneNum = isValidPhone.isValid();
         
        var ocaLocale = component.get('v.portalLocale');    
        
        if (!phoneNum) {
            var errorLabel = $A.get("$Label.c.GC_Phone_Invalid_Error");
            phoneInput.setCustomValidity(errorLabel);   
        }else {
            component.set("v.errors", null);
            phoneInput.setCustomValidity("");
            component.set('v.ocaRegistration.Business_Phone__c', component.get('v.phoneNumber'));
            
        }  
        
        phoneInput.reportValidity();
    },
    saveAndExitHelper : function(component, event, helper) {
       
        var indexNumber = component.get('v.SectionIndex');
        var steps =  component.get('v.progressStepper');
        var currentStep = steps[indexNumber].name;
            component.set('v.ocaRegistration.OCA_Saved_State_Index_Number__c', component.get('v.SectionIndex'));
            component.set('v.ocaRegistration.Last_Saved_Step__c', currentStep);   
        //console.log('in save exit helper method');
// Added to combine the value of Contact Full name add update the Account name US: 41110     
if(((component.get('v.selectedBusinessType') =='Individual') ||  component.get('v.ocaRegistration.Business_Type__c') == 'Sole Proprietor' || 
component.get('v.ocaRegistration.Business_Type__c') == 'Individual with business activity' || component.get('v.selectedBusinessType') =='Individual with business activity') && component.get('v.countryMexico') == true);
{
  var firstName = component.get('v.ocaRegistration.Business_Contact__r.FirstName');  
  var LastName = component.get('v.ocaRegistration.Business_Contact__r.LastName');  
  var middleName = component.get('v.ocaRegistration.Business_Contact__r.Middle_Name__c');     
  var SecondLastName = component.get('v.ocaRegistration.Business_Contact__r.Second_Last_Name__c');
  
  if(component.get('v.countryMexico') == true)
  {
  if(middleName != null && middleName != '' && middleName!= undefined && middleName!= 'undefined')
  {
      var combineVal = firstName + ' ' + middleName + ' ' + LastName + ' ' + SecondLastName;
  }
  else if(middleName == null || middleName == '' || middleName == undefined || middleName == 'undefined')
  {
      var combineVal = firstName + ' ' + LastName + ' ' + SecondLastName;
  }
  component.set('v.ocaRegistration.Account__r.Name',combineVal);
}  
}    
        if((component.get('v.selectedBusinessType') =='Individual')){
            component.set('v.ocaRegistration.Business_Type__c','Sole Proprietor');
            component.set('v.ocaRegistration.Business_Phone__c', '');
         }
         else if(component.get('v.selectedBusinessType') == 'Individual with business activity')
         {
            component.set('v.ocaRegistration.Business_Type__c','Individual with business activity');
            component.set('v.ocaRegistration.Business_Phone__c', '');
         }
         else if(component.get('v.selectedBusinessType') =='Company'){
            component.set('v.ocaRegistration.Business_Type__c','Corporation');
           // console.log('in event 527'+component.get('v.ocaRegistration.Business_Type__c'));
            component.set('v.ocaRegistration.Business_Phone__c', component.get('v.phoneNumber'));
           // component.set('v.individualBusinessType',false);
         }
         else {
            component.set('v.ocaRegistration.Business_Phone__c', component.get('v.phoneNumber'));
            component.set('v.ocaRegistration.Business_Type__c',component.get('v.selectedBusinessType'));
         }
               
         //  console.log("value 317");
      //  component.set('v.ocaRegistration.Business_Type__c', component.get('v.selectedBusinessType'));
        // console.log("value 317" + component.get('v.ocaRegistration.Business_Type__c'));
        component.set('v.ocaRegistration.Invoice_Requested__c', component.get('v.InvoiceOption'));
        component.set('v.ocaRegistration.PO_Required__c', component.get('v.POWOption'));
        component.set('v.ocaRegistration.Sales_Tax_Exempt__c', component.get('v.SalesTaxExemptOption'));
       
        component.set('v.ocaRegistration.Federal_Tax_ID_Number__c', component.get('v.federalTaxId'));
       // component.set('v.ocaRegistration.Account__r.Name', component.get('v.ocaBusinessName'));

        
		var saveAndExit = component.getEvent("saveAndExit");
		saveAndExit.fire();
	},
    // OCABusiTypeSettings:function(component,helper,event){
      
    //     var businessList = component.get('v.businessTypeList');
    //       var businessTypeLabels = [];
    //      // console.log('businessList = '+JSON.stringify(businessList));
    //       var item;
    //       for (var i = 0; i < businessList.length; i++){
    //        item = businessList[i];
    //        businessTypeLabels.push(item.Business_Type__c);
           
    //       }
      
    //     component.set('v.businessTypeLabels',businessTypeLabels);
    
    // },
    OCABusiTypeSettings: function (component,helper,event) {
         console.log('+++ OCABusiTypeSettings');
        //return new Promise($A.getCallback(function (resolve, reject) {
          
            var getOCABusiTypeSettings = component.get('c.getOCABusinessTypeSettings');
          
           //var isCatCardFlag = helper.isCatCardApplication(component);
          
            // console.log('check catcard value later--'+ component.get('v.ocaRegistration.Business_Type__c'));

            getOCABusiTypeSettings.setParams({
                isCatCard: component.get('v.isCatCard')
            });

            getOCABusiTypeSettings.setCallback(this, function (ocaBusinessTypeResponse) {
                var state = ocaBusinessTypeResponse.getState();
             console.log('check state==');
                if (state == "SUCCESS") {
          //  var businessList = component.get('v.businessTypeList');
                    var businessList =  ocaBusinessTypeResponse.getReturnValue();
                    var businessTypeLabels = [];
                 console.log('in if of helper 385'+JSON.stringify(businessList));
                  //  var ocaBusinessType = component.get('v.ocaBusinessType');
                 
                  var ocaBusinessType;
                    // if(component.get('v.ocaBusinessType') =='Sole Proprietor' && component.get('v.ocaRegistration.OCA_Locale__c')=='es_MX'){
                   
                    //     ocaBusinessType ='Individual';
                    //     console.log('@@@@ Resolve 39'+component.get('v.ocaBusinessType') =='Corporation');
                    // }else if(component.get('v.ocaBusinessType') =='Corporation' && component.get('v.ocaRegistration.OCA_Locale__c')=='es_MX'){
                    //     //component.set('v.ocaBusinessType','Company');
                    //     ocaBusinessType ='Company';
                        // console.log('@@@@ Resolve 429'+component.get('v.ocaRegistration.Mexico_Business_type__c'));
                    // }  
                    if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true){
                        if(component.get('v.ocaRegistration.Business_Type__c') =='Sole Proprietor') {
                       //console.log('Im inside the on load:' + component.get('v.selectedBusinessType')); 
                        ocaBusinessType = 'Individual';
                        component.set('v.individualBusinessType',false);
                        }else if(component.get('v.ocaRegistration.Business_Type__c')=='Corporation'){
                            ocaBusinessType = 'Company';
                            component.set('v.individualBusinessType',true);
                        }
                        else if(component.get('v.ocaRegistration.Business_Type__c')=='Individual with business activity')
                        {
                            ocaBusinessType = 'Individual with business activity';
                            component.set('v.individualBusinessType',false);   
                        }
                }
                    else{
                        ocaBusinessType = component.get('v.ocaRegistration.Business_Type__c');
                   //component.set('v.ocaBusinessType',component.get('v.ocaRegistration.Business_Type__c'));
                    }
                    //console.log('@@@@ Resolve 425'+ocaBusinessType);
                    if(ocaBusinessType !== '' && ocaBusinessType !== null && ocaBusinessType !== undefined ){
                  
                        for (var i = 0; i < businessList.length; i++) {
                            var item = businessList[i];
                            var businessType = item.Business_Type__c;
                        
                            // Check if the businessType matches ocaBusinessType
                             //console.log('in if of helper 393'+businessType);
                            if (ocaBusinessType === businessType) {
                                businessTypeLabels.push(item);
                                console.log('in if of helper 422'+businessTypeLabels);
                            }
                        }
                    
                        // Add other items after matching items
                        for (var i = 0; i < businessList.length; i++) {
                            var item = businessList[i];
                            var businessType = item.Business_Type__c;
                           
                            // Check if the businessType is not the same as ocaBusinessType
                            if (ocaBusinessType !== businessType) {
                                businessTypeLabels.push(item);
                               console.log('in if of helper 433'+businessTypeLabels);
                            }
                        }
                    }else{
                        component.set('v.DisableNextSection', true);
                        for (var i = 0; i < businessList.length; i++){
                        item = businessList[i];
                        //console.log('in if of helper 487'+item);
                       
                        businessTypeLabels.push(item);
                        //console.log("item.Business_Type__c 375" +item.Credit_App_Setting__c);    
                    if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true ){

                        component.set('v.individualBusinessType',false);
                        }
                        }
                    }
                        //  businessTypeLabels.push(item.Business_Type__c); 
                      component.set('v.businessTypeLabels',businessTypeLabels);
                       console.log("item.Business_Type__c time"+component.get('v.businessTypeLabels'));
                      component.set("v.hidebusinessTypeLabel", "");
                      //  component.set('v.isLoading',true);
            
               }
                });
           $A.enqueueAction(getOCABusiTypeSettings);
      
    },
    
    //  setAccountName:function(component,helper,event){
    //     //console.log('check state 491==');
    //     var firstName = component.get('v.ocaRegistration.Business_Contact__r.FirstName');  
    //     var SecondName = component.get('v.ocaRegistration.Business_Contact__r.LastName');  
    //     //console.log('check state 494==');
    //     var combineVal =  SecondName+firstName;
    //     component.set('v.ocaRegistration.Account__r.Name',combineVal);
    //  },
    
                
})