({
    stateCheck : function(component, country, enableState, inputComponent, stateList, stateDefault, stateField) {
   var getCountrySettings = component.get('c.getCountrySettings');
   var inputField = component.find(inputComponent);
   getCountrySettings.setParams({
       countryName: (country === 'United States'? 'US' : country).toUpperCase()
   });
    
   getCountrySettings.setCallback(this, function(actionResult) {
       var state = actionResult.getState();
       //console.log('here second');
       if(state == 'SUCCESS') {
           var getSettings = actionResult.getReturnValue();
           component.set('v.getCountrySettings', getSettings);
           
           if ((inputComponent === "ownerBirthState") && (component.get('v.primeOCAOwner.Country_of_Birth__c')!= null || component.get('v.primeOCAOwner.Country_of_Birth__c') != '' )){
               //console.log('yupieeee');
               component.set('v.BirthStateList', getSettings.states);              
               component.set('v.BirthEnableState', true);           
               component.set('v.regionName', getSettings.country.Region_Name__c);
               component.set('v.postalName', getSettings.country.Postal_Code_Name__c);     
               let stateList = component.get('v.BirthStateList').map(a => a.Abbreviation__c);
               if (!stateList.includes(component.get("v.primeOCAOwner.State_of_Birth__c"))){
                   //console.log('yupieeee zoommmmm');
                   component.set("v.primeOCAOwner.State_of_Birth__c", '');
                   component.set('v.StateBirthDefault', true);
               }
           }

         else
       {
           var status = getSettings.country.Has_States_or_Territories__c;
           //console.log('state list' + JSON.stringify(getSettings.State_or_Territory__r));
           component.set(stateList, getSettings.states);
           component.set('v.regionName', getSettings.country.Region_Name__c);
           component.set('v.postalName', getSettings.country.Postal_Code_Name__c);
           component.set(stateDefault, true);
           component.set(stateField, '');
           component.set(enableState, status);                 
       }
   }
       else{
           component.set(stateList, []);
           component.set(enableState, false);
       }
   })
   $A.enqueueAction(getCountrySettings);            
},
getUpdatedOCAfromChild: function (component, event, helper) {
return new Promise($A.getCallback(function(resolve) {
   var parentMethod = component.get('v.parentMethod');
   var ocaId = component.get('v.ocaRegistration.Id');
   var componentName = 'GC_OCA_Primary_Applicant';
  // console.log('dl required before helper = ' + component.get('v.formSettings.Display_Driver_s_License_State__c'));
  
   try{
       component.set('v.isLoading',true);
       parentMethod.getUpdatedOCA(ocaId, componentName, function(result){
         //  console.log('updated oca = ' + JSON.stringify(result.updatedOCA));                    
           if(result.ownerList != null || result.ownerList != undefined){
               //console.log('prime owner = ' + JSON.stringify(result.ownerList[0]));
               component.set('v.primeOCAOwner', result.ownerList[0]);
               //console.log('prime owner 1 = ' + JSON.stringify(component.get('v.primeOCAOwner')));
           }
           //console.log('dl required during helper = ' + component.get('v.formSettings.Display_Driver_s_License_State__c'));
           component.set('v.ocaRegistration', result.updatedOCA);

            // Added to remove default from Birth country and state for first time
       if (typeof(component.get('v.primeOCAOwner.Country_of_Birth__c')) === 'undefined' || component.get('v.primeOCAOwner.Country_of_Birth__c') === null || component.get('v.primeOCAOwner.Country_of_Birth__c') === '')
       {
        component.set('v.primeOCAOwner.Country_of_Birth__c','');
       }

      if (typeof(component.get('v.primeOCAOwner.State_of_Birth__c')) === 'undefined' || component.get('v.primeOCAOwner.State_of_Birth__c') === null || component.get('v.primeOCAOwner.State_of_Birth__c') === '')
      {
       component.set('v.primeOCAOwner.State_of_Birth__c','');
       }
       
           var businessContact = result.updatedOCA.Business_Contact__r;
           //console.log('phone country help= ' + businessContact.Mobile_Country_Code__c);
           component.set('v.portalLocale', businessContact.Portal_Locale__c);
           if (businessContact.Mobile_Country_Code__c != undefined){
               component.set('v.phoneCountry', businessContact.Mobile_Country_Code__c);
               component.set('v.phoneCountryCode', businessContact.Mobile_Country_Code__c.slice(0, 2));
           }else{
               //console.log('businessContact = ' + JSON.stringify(businessContact));
               //console.log('portal locale help = ' + businessContact.Portal_Locale__c);
               if (businessContact.Portal_Locale__c != 'fr'){
                   component.set('v.phoneCountryCode', businessContact.Portal_Locale__c.split('_')[1]);
               }else{
                   component.set('v.phoneCountryCode', businessContact.Portal_Locale__c.toUpperCase());
               }
               var defaultCountry = component.get("v.phoneCountryCode");
               //console.log('default country help= ' + defaultCountry);
               let countryCodeDefault= libphonenumber.getCountryCallingCode(defaultCountry);
               let countryAndCodeDefault = defaultCountry + ' (+' + countryCodeDefault + ')';
               component.set('v.phoneCountry', countryAndCodeDefault);
               //console.log('phone country help = ' + component.get('v.phoneCountry'));
           }
         //  console.log('cc country = ' + JSON.stringify(component.get('v.ocaRegistration')));
          // console.log('owner country = ' + component.get('v.ocaRegistration.Account__r.Billing_Country_OCA__c'));
          if (typeof(component.get('v.ocaRegistration.Business_Contact__r.MailingCountry')) === 'undefined' || component.get('v.ocaRegistration.Business_Contact__r.MailingCountry') === null || component.get('v.ocaRegistration.Business_Contact__r.MailingCountry') === ''){
           component.set('v.ocaRegistration.Business_Contact__r.MailingCountry',$A.get("$Locale.country"));}

           if (component.get('v.ocaRegistration.Business_Contact__r.MailingCountry')!= null){
             
               component.set('v.contactStateList', result.stateList);
               component.set('v.enableContactState', true);
               
               component.set('v.previousHomeStateList', result.stateList);
               component.set('v.enablePreviousHomeState', true);
           }
           if (component.get('v.primeOCAOwner.Previous_Home_Country__c')!= null)
            {
               component.set('v.previousHomeStateList', result.stateList);
               component.set('v.enablePreviousHomeState', true);
           }

           //console.log('heereeeeee');        
   if(component.get('v.primeOCAOwner.Country_of_Birth__c')!= null || component.get('v.primeOCAOwner.Country_of_Birth__c')!= 'undefined' || component.get('v.primeOCAOwner.Country_of_Birth__c')!= '')
      {
       //console.log('heereeeeee' + component.get('v.primeOCAOwner.Country_of_Birth__c'));
       var country = component.get('v.primeOCAOwner.Country_of_Birth__c');
       helper.stateCheck(component, country,"v.BirthEnableState","ownerBirthState","v.BirthStateList","v.StateBirthDefault","v.primeOCAOwner.State_of_Birth__c");
      }              

           resolve('Resolved');
           //console.log('dl required after helper = ' + component.get('v.formSettings.Display_Driver_s_License_State__c'));
           //console.log('updated oca = ' + component.get('v.ocaRegistration.Are_you_oca_owner__c'));
           //console.log('prime owner = ' + component.get('v.primeOCAOwner'));
       });
   }catch (e){
       //console.log('primary applicant get updated child error is:'+e.message);
   }
       
}));
},

validateAllFieldsHelper: function (component, event, helper) {
 //console.log('1111111111111');

   try {
   var requiredFields = new Map ();
   var isValidAge = true;
  // let currentEle = event.target.name;
   
   var allValid = (component.find('ocaRegistration') || []).reduce( (validSoFar, inputCmp) => {
      // console.log('1111'+allValid);
       if( inputCmp.get('v.name').includes("DOB_Requied__c") ){
        //console.log('151 ='+inputCmp.get('v.value'));

           if( inputCmp.get('v.value') != null && inputCmp.get('v.value') != undefined && inputCmp.get('v.value') != ''){
               var currentDate = new Date().toJSON().slice(0,10)+' 01:00:00';
               var optimizedBirthday = inputCmp.get('v.value').replace(/-/g, "/");
               var myBirthday = new Date(optimizedBirthday);
               
               //console.log('currentDate =' + currentDate);
               //console.log('myBirthday =' + myBirthday);
               
               var myAge = ~~((Date.now(currentDate) - myBirthday) / (31557600000));
               var target = event.getSource();
               //console.log('myAge =' + myAge);
               if(myAge < 18) {
                   isValidAge = false;
                   component.set('v.DisableNextSection', true);
                   inputCmp.setCustomValidity( $A.get( "$Label.c.GC_OCA_ErrorMessage_Age" ) );
                   inputCmp.reportValidity();
               }else{
                 //  component.set('v.DisableNextSection', false);
                   inputCmp.setCustomValidity('');
                   inputCmp.reportValidity();
               }
             // console.log('#######'+event.getSource().get("v.value"));
              
           }else{
               if(event.getSource().get('v.name').includes("DOB_Requied__c")){
                   //component.set('v.DisableNextSection', false);
                   inputCmp.setCustomValidity('');
                   inputCmp.reportValidity();   
               }
           }
       }


   //AK start 
     
       if ( inputCmp.get('v.name').includes("Tax_ID_Required__c") ) {
          if(component.get('v.ocaRegistration.Mexico_Business_type__c') == false){
        //      var regex = /^[a-zA-Z0-9]+$/;
        //      var value = inputCmp.get('v.value');
        //      if (value  && value != null && typeof value != 'undefined' ) {
        //   //  var containsAlphaNum = value.match(regex);
        //      if (target.get("v.name").includes("Tax_ID_Required__c") && containsAlphaNum == null) {
        //          console.log('target=388 ' );
        //          var errorLabel = $A.get("$Label.c.GC_OCA_CA_Invalid_SSN");
        //          target.setCustomValidity(errorLabel);
        //          target.reportValidity();
        //     }
        //      }
        // }
        // else{
           var regex = /[^\d]/;
           var value = inputCmp.get('v.value');
          
           if (value  && value != null && typeof value != 'undefined' ) {
               var containsAlpha = value.match(regex);
               //console.log('containsAlpha  1111 ' + containsAlpha);
               if (containsAlpha != null) {
               inputCmp.setCustomValidity($A.get("$Label.c.GC_OCA_CA_Invalid_SSN"));
             
                   inputCmp.reportValidity();
                   
               }
               else {
                   inputCmp.setCustomValidity('');
                   inputCmp.reportValidity();
               } 
           }
          else {

           // console.log('containsAlpha  333 ' + containsAlpha);
           inputCmp.setCustomValidity('');
        //   inputCmp.reportValidity();
             }

        }
    }
       
///AK end
       
       if(inputCmp.get('v.required') ){
        //    console.log('inside this loop11');
        //    console.log(inputCmp.get('v.name')+':::::::::::'+inputCmp.get('v.value'));
           if(!$A.util.isEmpty(inputCmp.get('v.value'))){
               requiredFields[inputCmp.get('v.name')] = inputCmp.get('v.value');
           }else{
               requiredFields[inputCmp.get('v.name')] = '';
           }                   
       }
       
   }, true);
   //console.log('~~~ required fields value is:'+JSON.stringify(requiredFields));
   component.set('v.requiredFields',requiredFields);
   
   var ownerList = new Array();
   //console.log('prime owner in validate = ' + component.get('v.UsedOption'));
  
   var ISthismobile = component.get('v.UsedOption');
   
   component.set('v.primeOCAOwner.Is_this_a_mobile_phone__c', component.get('v.UsedOption'));
   component.set('v.primeOCAOwner.Are_you_a_Homeowner__c', component.get('v.HomeOwnerOption'));

    if(component.get('v.AppSerialNumberOption')=='No'){
        component.set('v.primeOCAOwner.Applicant_Serial_Number__c','');
    }
   component.set('v.primeOCAOwner.Have_you_resided_at_this_address_for_3__c', component.get('v.ResidedAtthisAddressOption'));
 

   if(component.get('v.primeOCAOwner') != null){
       //console.log('years as owner = ' + component.get('v.primeOCAOwner.Contact__r.Years_As_Owner__c'));
       // console.log('social = ' + component.get('v.primeOCAOwner.Is_this_a_mobile_phone__c'));
       ownerList.push(component.get('v.primeOCAOwner'));
   }
   component.set('v.ocaOwners', ownerList);

   if(event.getSource().get('v.required')){
       var fieldValue = event.getSource().get('v.value');
       var fieldName = event.getSource().get('v.name');
       var fieldNameValueMap = component.get('v.requiredFields');
       fieldNameValueMap[fieldName] = fieldValue;
       component.set('v.requiredFields',fieldNameValueMap);
     //  console.log('map values is:'+JSON.stringify(fieldNameValueMap));
       
       var fieldValues = Object.values(fieldNameValueMap);
     //  console.log('fieldValues values is 270: '+JSON.stringify(fieldNameValueMap));
       var regExpEmailformat = /^(([^<>()\[\]\\.,;:\s@"]+(\.[^<>()\[\]\\.,;:\s@"]+)*)|(".+"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$/;                  	
       var validEmail = false;
       if(fieldNameValueMap['Email_Required__c'].match(regExpEmailformat)){
           validEmail = true;
       }else{
           validEmail = false;
           component.set('v.DisableNextSection', true);
       }
       if(validEmail == true && isValidAge){
           for(var i=0; i< fieldValues.length; i++){
               if(fieldValues[i] == null || fieldValues[i] == ''){
             //  console.log('map values is 282:'+fieldValues);
                   component.set('v.DisableNextSection', true);
                   break;
               }else{
             //   console.log('map values is 286:'+fieldValues);
                   component.set('v.DisableNextSection', false);
               }
           }
       }
       if(isValidAge == false){
           component.set('v.DisableNextSection', true);
       }
   }
   
}catch (e){
  // console.error(`Error ~~~ ${e.message}`);
} 
},
itemsChangeHelper: function (component, event) {
var target = event.getSource();
var inputVal = target.get("v.value");
//console.log('inside item change');

        if (!target.get("v.name").includes("Phone") && !target.get("v.name").includes("DOB_Requied__c")){ //&& !target.get("v.name").includes("politicallyExposed")
            /*if (inputVal == null || inputVal == '' || inputVal == 'undefined') { 
                target.set("v.variant", "label-hidden");
                target.set("v.class", "label-hidden");*/
                
                    //var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
                    var formList = component.find('ocaRegistration');
                    formList.forEach(function(inputCmp) {        
                        if (!inputCmp.get("v.name").includes("Phone") && !inputCmp.get("v.name").includes("DOB_Requied__c") && !inputCmp.get("v.name").includes("politicallyExposed")){
                            if (inputCmp.get('v.value') == null || inputCmp.get('v.value') == '' || inputCmp.get('v.value') == 'undefined' || inputCmp.get('v.value') === undefined){        
                                inputCmp.set('v.variant', "label-hidden");                            
                                
                            }else{
                                inputCmp.set('v.variant', "");
                            }   
                        //     if (target.get('v.name') == 'PriorBankruptcy'){
                        //         console.log('In itemsChangeHelper 315');
                        //         inputCmp.set("v.variant", "")
                        // }
                    }

                    if(inputCmp.get("v.name").includes("politicallyExposed")){
                        inputCmp.set('v.variant', "");
                    }
                    
                        if (inputVal == null || inputVal == '' || inputVal == 'undefined') {
                            
                            if (target.get('v.name') == 'Country_Required__c'){
                                if(inputCmp.get('v.name')== 'State_Required__c'){   
                                    ////console.log('in here');                         
                                    inputCmp.set("v.variant", "label-hidden")
                                    //inputCmp.set("v.class", "label-hidden")
                                }
                            }
                            if (target.get("v.name") == 'Previous_Home_Country_Required__c'){
                                if(inputCmp.get('v.name')== 'Previous_Home_State_Required__c'){                            
                                    inputCmp.set("v.variant", "label-hidden")
                                    //inputCmp.set("v.class", "label-hidden")
                                }
                            }
                        }  
                        if(inputCmp.get('v.name')== 'State_Required__c'){   
                            //console.log('event target--'+target.get("v.name") +'check val'+inputCmp.get('v.value'));
                            if (inputCmp.get('v.value') == null || inputCmp.get('v.value') == '' || inputCmp.get('v.value') == 'undefined' || inputCmp.get('v.value') === undefined){                     
                                    inputCmp.set("v.variant", "label-hidden")
                            }
                        }
        
                    });
        }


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
    //console.log('target 372= ' );
    var errorLabel = $A.get("$Label.c.GC_Mobile_Only_Nums_Error");
   //console.log('target = ' + target);
   //var phoneInput = component.find("Phone_Required__c");
   target.setCustomValidity(errorLabel);
   
   target.reportValidity();
}else if (target.get("v.name").includes("Phone")  && containsAlpha != null && component.get('v.ocaRegistration.Mexico_Business_type__c') == true) {
   // console.log('target 379= ' );
    var errorLabel = $A.get("$Label.c.GC_Mobile_Only_Nums_Error");
   //console.log('target = ' + target);
   //var phoneInput = component.find("Phone_Required__c");
   target.setCustomValidity(errorLabel);
   
   target.reportValidity();
}


else if(component.get('v.ocaRegistration.Mexico_Business_type__c') == false){
 if (target.get("v.name").includes("Tax_ID_Required__c") && containsAlpha != null) {
   var errorLabel = $A.get("$Label.c.GC_OCA_CA_Invalid_SSN");
   //console.log('target= ' + target);
   //var phoneInput = component.find("Social_Security_Number__c");
   target.setCustomValidity(errorLabel);
   
   target.reportValidity();
 }
}
else if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true){

    var regex = /^[a-zA-Z0-9]+$/;
    var containsAlphaNum = inputVal.match(regex);
    //console.log('target=397 '+containsAlphaNum );
     if (target.get("v.name").includes("Tax_ID_Required__c") && (containsAlphaNum == null)) {
         var errorLabel = $A.get("$Label.c.GC_OCA_CA_EighteenDigit_Error");
         target.setCustomValidity(errorLabel);
         
         target.reportValidity();
     }
     else{
        //console.log('target 407= ');
         target.setCustomValidity('');
         target.reportValidity();
     }
    
   if (target.get("v.name").includes("FederalTaxIDNumber") && containsAlpha != null) {

    var regex = /^[a-zA-Z0-9]+$/;
    var containsAlphaNum = inputVal.match(regex);
    //console.log('target=397 '+containsAlphaNum );
     if (target.get("v.name").includes("FederalTaxIDNumber") && (containsAlphaNum == null)) {
         var errorLabel = $A.get("$Label.c.GC_OCA_CA_ThirteenDigit_Error");
         target.setCustomValidity(errorLabel);
         
         target.reportValidity();
     }
     else{
        //console.log('target 407= ');
         target.setCustomValidity('');
         target.reportValidity();
     }
 }

}},
fetchDLStates: function (component, event, helper) {
var action = component.get('c.getDLStateList');
action.setCallback(this, function(actionResult) {
   var state = actionResult.getState();
   //////console.log('here second');
   if(state == 'SUCCESS') {
       component.set('v.DLStateList', actionResult.getReturnValue());
   }
   else{
       component.set('v.DLStateList', []);
   }
})
$A.enqueueAction(action);     
},
validatePhoneHelper: function (component, event, helper) {
//component.set("v.enableInfo", false);
var phoneCountry = component.get("v.phoneCountryCode");
//console.log('get country ' + phoneCountry);

var phoneInput = event.getSource();
var value = phoneInput.get("v.value");

//console.log("value " + value);

let isValidPhone = new libphonenumber.parsePhoneNumberFromString(value, phoneCountry);
//console.log('isValidPhone num ' + JSON.stringify(isValidPhone));
// MCF UI: princmr - use the method below to check type of phone entered for use with libphonenumberjsmax
//let phoneNumType = isValidPhone.getType();

let phoneNum = isValidPhone.isValid();
//console.log('phone num ' + phoneNum);
//console.log('phoneNumType ' + phoneNumType);

/*if (phoneNum) {
   component.set("v.errors", null);
   phoneInput.setCustomValidity("");
}*/   
//var ocaLocale = component.get('v.portalLocale');
//   console.log('oca locale = ' + ocaLocale);        

/* if (ocaLocale.includes('AU') && (phoneNum == false || phoneNumType === undefined || !phoneNumType.includes("MOBILE") )) {
   var errorLabel = $A.get("$Label.c.GC_Mobile_Invalid_Error");
   phoneInput.setCustomValidity(errorLabel);
}else */

if (!phoneNum || (component.get('v.ocaRegistration.Mexico_Business_type__c') == true && (isValidPhone =='' || isValidPhone == null)) ) {
   var errorLabel = $A.get("$Label.c.GC_Phone_Invalid_Error");
   phoneInput.setCustomValidity(errorLabel);   
}else {
   component.set("v.errors", null);
   phoneInput.setCustomValidity("");
   if(component.get('v.UsedOption') == 'Yes'){
       component.set('v.ocaRegistration.Business_Contact__r.MobilePhone', component.get('v.phoneNumber'));
   }else{
       component.set('v.ocaRegistration.Business_Contact__r.Phone', component.get('v.phoneNumber'));
   }
   
}  

phoneInput.reportValidity();
},

getUpdatedEquiFaxValues: function (component, event, helper) {
//console.log('In getUpdatedEquiFaxValues');
var oca = component.get('v.ocaRegistration');
var owners =  component.get('v.ocaOwners');
// console.log('owner 443', JSON.stringify(owners));


if (typeof oca.Ca_Id_Initiated__c != 'undefined' &&  (oca.Ca_Id_Initiated__c == 'Yes') && typeof owners != undefined && 
     typeof(owners[0]) != 'undefined' && (owners[0].ID_Check_Complete__c == 'Yes')) {
   component.set('v.showFailMsg', false);
   component.set('v.showSuccessMsg', true);


} else if (typeof oca.Ca_Id_Initiated__c != 'undefined' && oca.Ca_Id_Initiated__c == 'Yes' && typeof owners != undefined && 
typeof(owners[0]) != 'undefined' && (owners[0].ID_Check_Complete__c == 'No')) {
   component.set('v.showFailMsg', true);
   component.set('v.showSuccessMsg', false);

}

else if (typeof oca.Ca_Id_Initiated__c != 'undefined' && oca.Ca_Id_Initiated__c == 'Yes' && typeof owners != undefined && 
typeof(owners[0]) != 'undefined' && (owners[0].ID_Check_Complete__c== 'Callout Failed')) {
   component.set('v.showFailMsg', true);
   component.set('v.showSuccessMsg', false);


}
else if (typeof oca.Ca_Id_Initiated__c != 'undefined' && oca.Ca_Id_Initiated__c == 'Callout Failed'){
   component.set('v.showFailMsg', true);
   component.set('v.showSuccessMsg', false);
//  console.log('checking this console..');
   
} else{
   component.set('v.showFailMsg', false);
   component.set('v.showSuccessMsg', false);

  
} 
},

getLabelTranlations: function (cmp, event, helper) {
cmp.set("v.isSpinner", true);
// console.log('In getLabelTranlations');
let allLabels =['GC_OCA_Primary_Applicant_Information_Confirm_Identity','GC_OCA_Primary_Applicant_Information_Confirm_Identity_text_1','GC_OCA_Primary_Applicant_Information_Confirm_Identity_text_2','GC_OCA_Primary_Applicant_Information_Verify_Equifax','GC_OCA_CA_Failure_Confirmed','GC_OCA_CA_Success_Confirmed'];
var getLabelTranslation = cmp.get('c.getLabelTranslation');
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
       //  console.log("~~ labelN"+labelN);
       //  console.log("~~ labelTT "+ leabelT);
        translationResult[labelN] = leabelT;
    }
   //  console.log("translationResult "+ JSON.stringify(translationResult));
   // component.set("v.isSpinner",false);
    cmp.set("v.frenchTranslation",translationResult);
    cmp.set("v.isSpinner", false);
   
});
$A.enqueueAction(getLabelTranslation);
},
nextSectionHelper : function(component, event, coApplicantValid) {
//console.log('Fired11 567');
var validateCoApplicants = component.get("v.validateCoApplicants");
    //console.log('Fired22'+validateCoApplicants);
//console.log('Fired33'+isCoApplicantsValid);

var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
 inputCmp.showHelpMessageIfInvalid();
 return validSoFar && inputCmp.get('v.validity').valid;
}, true);
//  console.log('coApplicantValid='+coApplicantValid);
//  console.log('allValid='+allValid);

if ((validateCoApplicants  && allValid && coApplicantValid) || (validateCoApplicants == false && allValid) ) {
   var indexNumber = component.get('v.SectionIndex');
   var steps =  component.get('v.progressStepper');
   var countryPhoneCode = component.get('v.phoneCountry');
   indexNumber = indexNumber + 1;
   var currentStep = steps[indexNumber].name;     
       
   component.set('v.ocaRegistration.OCA_Saved_State_Index_Number__c', indexNumber);
   //component.set('v.ocaRegistration.Business_Contact__r.MailingCountry',component.get('v.countryVal'));
   component.set('v.ocaRegistration.Last_Saved_Step__c', currentStep);
   component.set('v.ocaRegistration.Business_Contact__r.Mobile_Country_Code__c', countryPhoneCode);
   var pb = component.get('v.ocaRegistration.Prior_Bankruptcy__c');
   if(pb == 'No'){
   component.set('v.ocaRegistration.Bankruptcy_Description__c','');
   }  
 //component.set('v.ocaRegistration.Business_Contact__r.MailingCountry',component.get('v.countryVal'));
   component.set('v.ocaRegistration.Prior_Bankruptcy__c', component.get('v.PriorBankruptcyOption'));
   //component.set('v.ocaRegistration.last_saved_step__c',currentStep);
   component.set('v.primeOCAOwner.Is_this_a_mobile_phone__c', component.get('v.UsedOption'));
      if((component.get('v.PEPOptionValue')!= undefined && component.get('v.PEPOptionValue')== 'Yes'))
            {
                //console.log('Polit expose next '+ component.get('v.PEPOptionValue'));
                component.set('v.primeOCAOwner.Politically_Exposed__c','true'); 
            }
            else if((component.get('v.PEPOptionValue')!= undefined && component.get('v.PEPOptionValue')== 'No')){
                //console.log('Polit expose next '+ component.get('v.PEPOptionValue'));
                component.set('v.primeOCAOwner.Politically_Exposed__c','false'); 
            }
   //Sconsole.log('Fired534'+component.get('v.valueOfAreYouOwner'));
//    if(component.get('v.valueOfAreYouOwner'=='No')){
//     console.log('Fired535');
//     component.set('v.primeOCAOwner.Related_Party_Type__c','Primary');
//    }
 //  component.set('v.primeOCAOwner.Individual_Tax_Id__c', component.get('v.individualTaxId'));
   if(component.get('v.UsedOption') == 'Yes' ){
       //console.log('Fired 530'+component.get('v.phoneNumber'));
       component.set('v.ocaRegistration.Business_Contact__r.MobilePhone', component.get('v.phoneNumber'));
       //console.log('Fired 532'+component.get('v.ocaRegistration.Business_Contact__r.MobilePhone'));
   }
   else{
       //console.log('Fired534'+component.get('v.phoneNumber'));
        component.set('v.ocaRegistration.Business_Contact__r.Phone', component.get('v.phoneNumber'));
   }

   var ownerList = new Array();
//    console.log('ssss '+JSON.stringify(component.get('v.primeOCAOwner')));
   if(component.get('v.primeOCAOwner') != null){
       //console.log('years as owner = ' + component.get('v.primeOCAOwner.Contact__r.Years_As_Owner__c'));
       // console.log('social = ' + component.get('v.primeOCAOwner.Is_this_a_mobile_phone__c'));
       ownerList.push(component.get('v.primeOCAOwner'));
   }
   component.set('v.ocaOwners', ownerList);
   component.set('v.ocaOwners', ownerList);
   var owner =  component.get('v.ocaOwners');
  //console.log('owner at next section = ' + JSON.stringify(owner));

   var nextSection = component.getEvent("nextSection");
   nextSection.fire();


// if ( component.get('v.formSettings.Physical_Zip_Code_Default_Value_Blank__c') ){
//     //console.log('ship code at Primary Applicant = ' + component.get('v.ocaRegistration.Account__r.ShippingPostalCode'));
//    // component.set('v.ocaRegistration.Account__r.ShippingPostalCode', '');              
// }
} else {
     var resultsToast = $A.get("e.force:showToast");
   resultsToast.setParams({
       "type": "error",
       "mode": "pester",
       "title": $A.get("$Label.c.GC_OCA_Application_Title"),
       "message": $A.get("$Label.c.GC_OCA_Invalid_Form_Error_Message"),
       "duration" : 5000
   }); 
   resultsToast.fire();
   // Close the action panel
   var dismissActionPanel = $A.get("e.force:closeQuickAction");
   dismissActionPanel.fire();
}
},

saveAndExitHelper: function (component, event, helper) {
component.set('v.ocaRegistration.OCA_Saved_State_Index_Number__c', component.get('v.SectionIndex'));
var indexNumber = component.get('v.SectionIndex');
var steps =  component.get('v.progressStepper');
var currentStep = steps[indexNumber].name;
var ownerList = new Array();

// console.log('I am here 652');
component.set('v.ocaRegistration.Last_Saved_Step__c', currentStep);
//component.set('v.primeOCAOwner.Individual_Tax_Id__c', component.get('v.individualTaxId'));
//console.log('I am here 652' + component.get('v.primeOCAOwner.Individual_Tax_Id__c'));

component.set('v.ocaRegistration.Prior_Bankruptcy__c', component.get('v.PriorBankruptcyOption'));
      if((component.get('v.PEPOptionValue')!= undefined && component.get('v.PEPOptionValue')== 'Yes'))
            {
                //console.log('Polit expose save nd exit '+ component.get('v.PEPOptionValue'));
                component.set('v.primeOCAOwner.Politically_Exposed__c','true'); 
            }
            else if((component.get('v.PEPOptionValue')!= undefined && component.get('v.PEPOptionValue')== 'No')){
                //console.log('Polit expose save nd exit '+ component.get('v.PEPOptionValue'));
                 component.set('v.primeOCAOwner.Politically_Exposed__c','false'); 
            }
// component.set('v.ocaRegistration.Business_Contact__r.MailingCountry',component.get('v.countryVal'));
// if(component.get('v.ocaRegistration.Are_you_oca_owner__c' != true)){
    if(component.get('v.isCatCard') == true)
    {
        //console.log('im in catcard primary app');
if((component.get('v.valueOfAreYouOwner')!= undefined && component.get('v.valueOfAreYouOwner')== 'Yes')||(component.get('v.ocaRegistration.Mexico_Business_type__c') == true))
{
   component.set('v.ocaRegistration.Are_you_oca_owner__c',true); 
   component.set('v.primeOCAOwner.Is_Primary__c',true);
   component.set('v.ocaRegistration.Owner_Type__c', 'Principal');  
   //component.set('v.primeOCAOwner.Related_Party_Type__c','Owner1');  

//    console.log('valueOfAreYouOwner if'+ component.get('v.ocaRegistration.Are_you_oca_owner__c'));
    // console.log('v.primeOCAOwner.Is_Primary__c'+ component.get('v.primeOCAOwner.Is_Primary__c'));
}
else
{  
   component.set('v.primeOCAOwner.Is_Primary__c',false);  
  // component.set('v.primeOCAOwner.Related_Party_Type__c','Primary');  

   component.set('v.ocaRegistration.Are_you_oca_owner__c',false); 
   component.set('v.ocaRegistration.Owner_Type__c', 'Owner');  
   //console.log('valueOfAreYouOwnerinside else '+ component.get('v.ocaRegistration.Are_you_oca_owner__c'));
}
    }

// Added for MX Catcard to create owner on save & exit
if(component.get('v.ocaRegistration.Mexico_Business_type__c') == true){
   if(component.get('v.ocaRegistration.Business_Type__c') == 'Sole Proprietor')
   {
   component.set('v.individualBusinessType',true);
   }
   else
   {
          //console.log('v.individualBusinessType '+ component.get('v.individualBusinessType' ));
       component.set('v.individualBusinessType',false);
   }
  
}
else{
  //component.set('v.ocaBusinessType',component.get('v.ocaRegistration.Business_Type__c'));
  component.set('v.individualBusinessType',false);
}
// }
var pb = component.get('v.ocaRegistration.Prior_Bankruptcy__c');
if(pb == 'No'){
 component.set('v.ocaRegistration.Bankruptcy_Description__c','');
 }
//added by ankita
component.set('v.primeOCAOwner.Is_this_a_mobile_phone__c', component.get('v.UsedOption'));
if(component.get('v.UsedOption') == 'Yes' ){
   component.set('v.ocaRegistration.Business_Contact__r.MobilePhone', component.get('v.phoneNumber'));
}
else{
    component.set('v.ocaRegistration.Business_Contact__r.Phone', component.get('v.phoneNumber'));
}

if(component.get('v.primeOCAOwner') != null){
   ownerList.push(component.get('v.primeOCAOwner'));
}
component.set('v.ocaOwners', ownerList);
var owner = component.get('v.ocaOwners');
//console.log('owner at go back = ' +   JSON.stringify(owner));
var saveAndExit = component.getEvent("saveAndExit");
saveAndExit.fire();
},

checkOwnerLabel: function (component, event, helper) {
var isCatCard = component.get('v.isCatCard')
var businessType = component.get('v.ocaRegistration.Business_Type__c');    
//console.log('Business Type: ' + component.get('v.ocaRegistration.Business_Type__c'));

if(isCatCard != null && (isCatCard == true && businessType == 'Partnership')){
   component.set('v.displayPartnerModified', true);                  
}

else if(isCatCard != null && (isCatCard == true && businessType == 'Limited Liability Corporation')){           
     component.set('v.displayLimitedliabilityModified',true);           
}       
else if(isCatCard != null && (isCatCard == true && businessType == 'Sole Proprietor')){           
       component.set('v.displaySoleProprietorModified',true);
       
}
else if(isCatCard != null && (isCatCard == true && businessType == 'Corporation')){           
       component.set('v.displayCorporationModified',true);             
}else{
       component.set('v.displaySoleProprietorModified',true);
     }     
},

checkifOwner:function(component,helper,event,selectedValue){
var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
   //console.log('in 643'+component.get('v.Middle_Name_Required__c'));
   if(inputCmp.get('v.name').includes("Middle_Name_Required__c")){
   if(component.get('v.ocaRegistration.Business_Contact__r.Middle_Name__c') == undefined){
                   inputCmp.set("v.variant", "label-hidden");
               }
               else{
                   inputCmp.set("v.variant", "");
               }
           }
           
});
if((component.get('v.ocaRegistration.Are_you_oca_owner__c') == true )||(selectedValue=='Yes')){
    component.set('v.primeOCAOwner.Related_Party_Type__c','');
component.set('v.isPrimaryorOwner', component.get('v.ocaRegistration.Owner_Type__c'));

if(component.get('v.ocaRegistration.Business_Contact__r.MobilePhone') != undefined){
   component.set('v.phoneNumber', component.get('v.ocaRegistration.Business_Contact__r.MobilePhone'));
}
if(component.get('v.ocaRegistration.Business_Contact__r.Phone') != undefined && component.get('v.phoneNumber') == undefined){
   component.set('v.phoneNumber', component.get('v.ocaRegistration.Business_Contact__r.Phone'));
}
if(!(component.get('v.primeOCAOwner.Is_this_a_mobile_phone__c')===undefined)){
   component.set('v.UsedOption', component.get('v.primeOCAOwner.Is_this_a_mobile_phone__c'));
}                       
if(!(component.get('v.primeOCAOwner.Are_you_a_Homeowner__c')===undefined)){
   component.set('v.HomeOwnerOption', component.get('v.primeOCAOwner.Are_you_a_Homeowner__c'));
}
if(!(component.get('v.primeOCAOwner.Have_you_resided_at_this_address_for_3__c')===undefined)){
   component.set('v.ResidedAtthisAddressOption', component.get('v.primeOCAOwner.Have_you_resided_at_this_address_for_3__c'));
}
} 
else{
    //console.log('in else');
    component.set('v.primeOCAOwner.Related_Party_Type__c','Primary');
   if(component.get('v.ocaRegistration.Business_Contact__r.MobilePhone') != undefined){
       component.set('v.phoneNumber', component.get('v.ocaRegistration.Business_Contact__r.MobilePhone'));
   }
   if(component.get('v.ocaRegistration.Business_Contact__r.Phone') != undefined && component.get('v.phoneNumber') == undefined){
       component.set('v.phoneNumber', component.get('v.ocaRegistration.Business_Contact__r.Phone'));
   }
   if(!(component.get('v.primeOCAOwner.Have_you_resided_at_this_address_for_3__c')===undefined)){
       component.set('v.ResidedAtthisAddressOption', component.get('v.primeOCAOwner.Have_you_resided_at_this_address_for_3__c'));
   }
   if (component.get('v.ocaRegistration.Prior_Bankruptcy__c') != 'No' && component.get('v.ocaRegistration.Prior_Bankruptcy__c') != undefined){
       component.set('v.displayBankruptcyReason', true);
       
   }
   if(!(component.get('v.primeOCAOwner.Is_this_a_mobile_phone__c')===undefined)){
       component.set('v.UsedOption', component.get('v.primeOCAOwner.Is_this_a_mobile_phone__c'));
   } 
   component.set('v.PriorBankruptcyOption', component.get('v.ocaRegistration.Prior_Bankruptcy__c'));
   if(component.get('v.ocaRegistration.Mexico_Business_type__c') == false){
   component.set('v.primeOCAOwner.Social_Security_Number__c',null);
   component.set('v.primeOCAOwner.Date_of_Birth__c',null);
   }
   component.set('v.primeOCAOwner.Drivers_Licence_Number__c',null);
   component.set('v.primeOCAOwner.of_Ownership__c',null);
   component.set('v.primeOCAOwner.Politically_Exposed__c',false);
   component.set('v.PEPOptionValue',undefined);
   // component.set('v.primeOCAOwner.Country_of_Birth__c',null);
   // component.set('v.primeOCAOwner.State_of_Birth__c',null);
   // component.set('v.primeOCAOwner.Second_Last_Name__c',null);
   // component.set('v.primeOCAOwner.Nationality__c',null);
   component.set('v.isPrimaryorOwner', 'none');

   // var percentOfOwner = component.get('v.primeOCAOwner.of_Ownership__c');
   // console.log('percentOfOwner11='+percentOfOwner);
   var appEvent = $A.get("e.c:OCA_CoApplicant_Evt"); 
   appEvent.setParams({"percentOfOwnership": 0 }); 
   appEvent.fire();       
   
}
},
      //to get country setting of login user
getCountrySettings : function(component, event, helper) {
var action = component.get('c.getCountrySettingvalue');        
action.setCallback(this, function(response){
    var state = response.getState(); // get the response state
    if(state == 'SUCCESS') {
        
        component.set('v.countrySettings', response.getReturnValue());
   }
});
$A.enqueueAction(action);
},
hideCoappPage:function(component,event,helper){
    var allValid = (component.find('ocaRegistration') || []).reduce(function (validSoFar, inputCmp) {
        inputCmp.showHelpMessageIfInvalid();
        return validSoFar && inputCmp.get('v.validity').valid;
       }, true);
        //console.log('coApplicantValid='+allValid);
       // console.log('allValid='+allValid);
       if(allValid){
        //console.log('coApplicantValid 353='+allValid);
        component.set('v.showAdditionalOwnerSection',true);
     var showCoApplicantPage = $A.get("e.c:GC_OCA_AdditionalCoappEvent");
     var showCoappPage = component.get('v.showAdditionalOwnerSection');
     //console.log('in 346'+showCoappPage);
     showCoApplicantPage.setParams({"showCoappPage": showCoappPage});
     showCoApplicantPage.fire();
       }else{
        //console.log('coApplicantValid in else='+allValid);
            var resultsToast = $A.get("e.force:showToast");
          resultsToast.setParams({
              "type": "error",
              "mode": "pester",
              "title": $A.get("$Label.c.GC_OCA_Application_Title"),
              "message": $A.get("$Label.c.GC_OCA_Invalid_Form_Error_Message"),
              "duration" : 5000
          }); 
          resultsToast.fire();
          // Close the action panel
          var dismissActionPanel = $A.get("e.force:closeQuickAction");
          dismissActionPanel.fire();
       }
},

// added so that first applicant gets updated before calling second applicant.
setownersformx : function(component, event, helper,buttonSelection) {
    var updateOwner = component.get("c.updateOwnerForMx");
    var ocaRegistration = component.get('v.ocaRegistration.Id');
    component.set('v.primeOCAOwner.Is_Primary__c',true);
    component.set('v.primeOCAOwner.Gender__c',component.get('v.genderSelectedValue'));

   component.set('v.primeOCAOwner.Second_Last_Name__c',component.get('v.ownersecondlast'));
   component.set('v.ocaRegistration.Business_Contact__r.Second_Last_Name__c',component.get('v.ownersecondlast'));

   component.set('v.ocaRegistration.Business_Contact__r.MobilePhone',component.get('v.phoneNumber'));
   component.set('v.primeOCAOwner.Related_Party_Type__c','Owner1');
  // component.set('v.ocaOwners.Is_Primary__c',true);
   var ocaOwners  = component.get('v.ocaOwners');
    // console.log('ocaOwners List:' + JSON.stringify(component.get('v.ocaRegistration')));
    //console.log('ocaOwners List1:' + JSON.stringify(ocaOwners));
    var contactList = [];
    var areuowner;
    if(component.get('v.ocaRegistration.Business_Contact__r') != null){
        contactList.push(component.get('v.ocaRegistration.Business_Contact__r'));
     }
   // console.log('Contact List:' + JSON.stringify(contactList));
   
    if(buttonSelection =='next')
    {
    component.set("v.isSpinner", true);
    }
    //console.log('ocaOwners:' + JSON.stringify(ocaOwners));
    updateOwner.setParams({
        ocaId: ocaRegistration,
        ownerList: JSON.stringify(ocaOwners),
        contactLists : JSON.stringify(contactList),
        areyouowner: true,
        buttonSelection:buttonSelection

    });
    
    updateOwner.setCallback(this, function(actionResult) {
       var state = actionResult.getState();
       if(state == 'SUCCESS') {
        //console.log('ocaOwners 884:' + actionResult.Id);

           component.set('v.ocaOwners.Id',actionResult.Id);
           component.set("v.isSpinner", false);
           helper.updateAccountName(component, event, helper);
           if(buttonSelection =='next'){
            helper.hideCoappPage(component, event, helper);  
            }           
       }
       else
       {
         //console.error("Error invoking Apex method: " + state);
       }
   })
   $A.enqueueAction(updateOwner); 
},
updateAccountName : function(component, event, helper) {
   
      var firstName = component.get('v.ocaRegistration.Business_Contact__r.FirstName');  
      var LastName = component.get('v.ocaRegistration.Business_Contact__r.LastName');  
      var middleName = component.get('v.ocaRegistration.Business_Contact__r.Middle_Name__c');     
      var SecondLastName = component.get('v.ocaRegistration.Business_Contact__r.Second_Last_Name__c');
      if(component.get('v.countryMexico') == true)
      { 
    //     console.log('in helper account combineVal 1'+middleName);
      if(middleName != null && middleName != '' && middleName!= 'undefined')
      {
          var combineVal = firstName + ' ' + middleName + ' ' + LastName + ' ' + SecondLastName;
      }
      else if(middleName == null || middleName == '' || middleName == 'undefined')
      {
          var combineVal = firstName + ' ' + LastName + ' ' + SecondLastName;
      }
      component.set('v.ocaRegistration.Account__r.Name',combineVal);
      //console.log('in helper account combineVal'+component.get('v.ocaRegistration.Account__r.Name'));
  }     

 }
})